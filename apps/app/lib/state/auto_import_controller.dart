import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/auto_import.dart';
import '../services/notification_bridge.dart';
import 'providers.dart';
import 'settings.dart';
import 'update_gate.dart';

/// Cầu nối thông báo (ghi đè trong test).
final notificationBridgeProvider = Provider<NotificationBridge>(
  (ref) =>
      AndroidNotificationBridge.platformSupported ? const AndroidNotificationBridge() : const NoopNotificationBridge(),
);

/// Cài đặt tự nhập. Chỉ chứa tên gói app và id ví ngẫu nhiên (không phải dữ liệu tài chính) nên lưu
/// SharedPreferences được.
@immutable
final class AutoImportSettings {
  const AutoImportSettings({this.notifications = false, this.apps = const {}, this.autoConfirm = false});

  /// Bật đọc thông báo ngân hàng (Android).
  final bool notifications;

  /// Gói app ngân hàng được nghe ⇒ id ví nhận giao dịch.
  final Map<String, String> apps;

  /// Ghi thẳng vào số dư, không qua hàng chờ (ADR-0006: tắt mặc định).
  final bool autoConfirm;

  AutoImportSettings copyWith({bool? notifications, Map<String, String>? apps, bool? autoConfirm}) =>
      AutoImportSettings(
        notifications: notifications ?? this.notifications,
        apps: apps ?? this.apps,
        autoConfirm: autoConfirm ?? this.autoConfirm,
      );
}

/// Kết quả lượt nhập thông báo gần nhất (hiển thị trên màn Tự nhập).
@immutable
final class AutoImportState {
  const AutoImportState({required this.settings, this.lastAdded = 0, this.lastIgnored = 0, this.lastRun});
  final AutoImportSettings settings;
  final int lastAdded;
  final int lastIgnored;
  final DateTime? lastRun;
}

final autoImportProvider = NotifierProvider<AutoImportController, AutoImportState>(AutoImportController.new);

final class AutoImportController extends Notifier<AutoImportState> {
  static const _kNotif = 'autoImport.notifications';
  static const _kApps = 'autoImport.apps';
  static const _kAutoConfirm = 'autoImport.autoConfirm';
  Future<void>? _running;

  @override
  AutoImportState build() {
    final p = ref.watch(sharedPreferencesProvider);
    var apps = <String, String>{};
    try {
      final raw = p.getString(_kApps);
      if (raw != null) apps = (jsonDecode(raw) as Map).map((k, v) => MapEntry(k as String, v as String));
    } on Object {
      apps = {};
    }
    ref.listen(sessionProvider, (_, s) {
      if (s == SessionStatus.unlocked) unawaited(pull());
    });
    ref.listen(updateLockedProvider, (_, khoa) {
      if (!khoa) unawaited(pull());
    });
    final s = AutoImportSettings(
      notifications: p.getBool(_kNotif) ?? false,
      apps: apps,
      autoConfirm: p.getBool(_kAutoConfirm) ?? false,
    );
    if (ref.read(sessionProvider) == SessionStatus.unlocked) Future.microtask(pull);
    return AutoImportState(settings: s);
  }

  Future<void> _save(AutoImportSettings s) async {
    state = AutoImportState(
      settings: s,
      lastAdded: state.lastAdded,
      lastIgnored: state.lastIgnored,
      lastRun: state.lastRun,
    );
    final p = ref.read(sharedPreferencesProvider);
    await p.setBool(_kNotif, s.notifications);
    await p.setString(_kApps, jsonEncode(s.apps));
    await p.setBool(_kAutoConfirm, s.autoConfirm);
    final bridge = ref.read(notificationBridgeProvider);
    if (bridge.supported) await bridge.setWatched(s.notifications ? s.apps.keys.toSet() : const {});
  }

  Future<void> setNotifications(bool v) => _save(state.settings.copyWith(notifications: v));
  Future<void> setAutoConfirm(bool v) => _save(state.settings.copyWith(autoConfirm: v));

  Future<void> setApp(String packageName, String? walletId) {
    final apps = {...state.settings.apps};
    if (walletId == null) {
      apps.remove(packageName);
    } else {
      apps[packageName] = walletId;
    }
    return _save(state.settings.copyWith(apps: apps));
  }

  /// Lấy thông báo đang chờ ⇒ giao dịch chờ xác nhận. Chỉ chạy khi đã mở khóa; gọi chồng ⇒ dùng chung một lượt.
  Future<void> pull() => _running ??= _pull().whenComplete(() => _running = null);

  Future<void> _pull() async {
    // Khoá PIN hoặc khoá chờ cập nhật: để nguyên thông báo trong hàng chờ mã hoá.
    if (ref.read(sessionProvider) != SessionStatus.unlocked || ref.read(updateLockedProvider)) return;
    final bridge = ref.read(notificationBridgeProvider);
    if (!bridge.supported) return;
    final settings = state.settings;
    if (!settings.notifications) return;
    final raws = await bridge.drain();
    if (raws.isEmpty || ref.read(sessionProvider) != SessionStatus.unlocked) return;
    final ledger = ref.read(ledgerProvider.notifier);
    final r = txnsFromNotifications(
      raws,
      ref.read(ledgerProvider),
      (pkg) => settings.apps[pkg],
      ledger.newId,
      autoConfirm: settings.autoConfirm,
    );
    // Một lần ghi cho cả lô ⇒ một lượt đồng bộ.
    if (r.txns.isNotEmpty) ledger.importTxns(r.txns);
    state = AutoImportState(
      settings: state.settings,
      lastAdded: r.txns.length,
      lastIgnored: r.ignored + r.duplicates,
      lastRun: DateTime.now(),
    );
  }
}
