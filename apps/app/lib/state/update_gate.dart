import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tsumind_update_gate/tsumind_update_gate.dart';

import '../config/dist_channel.dart';
import '../ui/settings/settings_page.dart' show appVersion;
import 'prefs_store.dart';
import 'settings.dart';

/// Tên kênh trong bản kê phiên bản chung (APP_INTEGRITY 2.1).
String manifestChannel(DistChannel c) => switch (c) {
  DistChannel.play => 'play',
  DistChannel.appStore => 'appstore',
  DistChannel.direct => 'github',
};

/// Mã app trên Android (`applicationId` ở `android/app/build.gradle.kts`).
const androidAppId = 'com.tsumind.qulythuchi';

/// Trang của app trên Google Play. APK trên website ký bằng khoá khác nên không cài đè được lên bản cài từ Play.
const playPage = 'https://play.google.com/store/apps/details?id=$androidAppId';

/// Cổng bắt buộc cập nhật; `null` trên web vì web luôn phục vụ bản mới nhất.
final updateGateProvider = Provider<TsuUpdateGate?>((ref) {
  if (kIsWeb) return null;
  final gate = TsuUpdateGate(
    product: 'qulythuchi',
    channel: manifestChannel(DistChannel.resolve()),
    platform: defaultTargetPlatform.name.toLowerCase(),
    version: appVersion,
    store: PrefsKeyValueStore(ref.read(sharedPreferencesProvider)),
  );
  ref.onDispose(gate.dispose);
  return gate;
});

/// App đang bị khoá chờ cập nhật: mọi việc chạy ngoài lớp phủ (ghi nhanh từ widget, tự nhập thông báo, cổng TsuLink) phải dừng.
final updateLockedProvider = NotifierProvider<UpdateLocked, bool>(UpdateLocked.new);

final class UpdateLocked extends Notifier<bool> {
  @override
  bool build() {
    final gate = ref.watch(updateGateProvider);
    if (gate == null) return false;
    void doi() => state = gate.isLocked;
    gate.addListener(doi);
    ref.onDispose(() => gate.removeListener(doi));
    return gate.isLocked;
  }
}

/// Nút Quay lại của Android đi vào lớp khoá khi app đang bị khoá.
final gateBackButtonProvider = Provider<TsuGateBackButtonDispatcher?>((ref) {
  final gate = ref.watch(updateGateProvider);
  return gate == null ? null : TsuGateBackButtonDispatcher(gate);
});
