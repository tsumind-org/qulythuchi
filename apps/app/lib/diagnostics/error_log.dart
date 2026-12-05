import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// "Xuất báo lỗi ra tệp" (ADR-0008 mục 2.2, ADR-0025): nhật ký lỗi CHỈ ở trên máy, người dùng tự xem rồi tự gửi.
///
/// Chỉ ghi loại lỗi, nơi phát sinh (chuỗi cố định của framework) và vết ngăn xếp đã làm sạch. KHÔNG ghi thông điệp lỗi
/// (`toString()` có thể chứa số tiền, ghi chú, đường dẫn, khoá - AGENTS.md B.5), không định danh máy/người dùng.
/// Không có đường mạng nào: không gửi đi, không tải lên.
final class ErrorLog {
  ErrorLog._();

  /// Một nhật ký cho cả tiến trình (bộ bắt lỗi toàn cục cài trước khi có [SharedPreferences]).
  static final ErrorLog instance = ErrorLog._();

  /// Khoá lưu trong SharedPreferences.
  static const prefsKey = 'qt.diag.log';

  /// Số mục tối đa giữ lại (mục cũ nhất bị bỏ).
  static const maxEntries = 30;

  /// Số khung ngăn xếp tối đa mỗi mục.
  static const maxFrames = 25;

  /// Gom các lần ghi đĩa khi lỗi dồn dập (lỗi ở mỗi khung hình ⇒ tối đa một lần ghi mỗi [persistDelay]).
  static const persistDelay = Duration(seconds: 2);

  final List<ErrorEntry> _entries = [];
  SharedPreferences? _prefs;
  Timer? _pending;

  /// Gắn kho lưu: nạp mục của các lần chạy trước, ghi bù mục phát sinh trước khi gắn.
  void attach(SharedPreferences prefs) {
    _prefs = prefs;
    final earlier = <ErrorEntry>[];
    for (final raw in prefs.getStringList(prefsKey) ?? const <String>[]) {
      final e = ErrorEntry.tryDecode(raw);
      if (e != null) earlier.add(e);
    }
    _entries.insertAll(0, earlier);
    _trim();
    _persistNow();
  }

  /// Gỡ kho lưu và xoá bộ nhớ (chỉ dùng trong test).
  @visibleForTesting
  void resetForTest() {
    _pending?.cancel();
    _pending = null;
    _prefs = null;
    _entries.clear();
  }

  List<ErrorEntry> get entries => List.unmodifiable(_entries);

  /// Ghi một lỗi. [where] là mô tả cố định của nơi phát sinh (vd. `widgets library`), không lấy từ dữ liệu.
  void record(Object error, StackTrace? stack, {required String source, String? where, DateTime? now}) {
    try {
      final frames = sanitizeStack(stack);
      final type = error.runtimeType.toString();
      final last = _entries.isEmpty ? null : _entries.last;
      if (last != null && last.type == type && last.source == source && listEquals(last.frames, frames)) {
        _entries[_entries.length - 1] = last.repeated((now ?? DateTime.now()).toUtc());
      } else {
        _entries.add(
          ErrorEntry(at: (now ?? DateTime.now()).toUtc(), source: source, type: type, where: where, frames: frames),
        );
      }
      _trim();
      _persist();
    } on Object {
      // Ghi nhật ký không bao giờ được làm hỏng app.
    }
  }

  /// Xoá toàn bộ nhật ký (trên máy).
  Future<void> clear() async {
    _pending?.cancel();
    _pending = null;
    _entries.clear();
    await _prefs?.remove(prefsKey);
  }

  void _trim() {
    if (_entries.length > maxEntries) _entries.removeRange(0, _entries.length - maxEntries);
  }

  void _persist() {
    if (_prefs == null || _pending != null) return;
    _pending = Timer(persistDelay, _persistNow);
  }

  /// Ghi ngay (gắn kho, test). Bình thường đi qua [_persist] để gom.
  @visibleForTesting
  void flush() => _persistNow();

  void _persistNow() {
    _pending?.cancel();
    _pending = null;
    final prefs = _prefs;
    if (prefs == null) return;
    prefs.setStringList(prefsKey, [for (final e in _entries) e.encode()]).ignore();
  }

  /// Cài bộ bắt lỗi của Flutter + nền tảng; giữ hành vi cũ (in lỗi khi debug).
  void installGlobalHandlers() {
    final previousFlutter = FlutterError.onError;
    FlutterError.onError = (details) {
      record(details.exception, details.stack, source: 'flutter', where: safeLibraryLabel(details.library));
      if (previousFlutter != null) {
        previousFlutter(details);
      } else {
        FlutterError.presentError(details);
      }
    };
    final previousPlatform = PlatformDispatcher.instance.onError;
    PlatformDispatcher.instance.onError = (error, stack) {
      record(error, stack, source: 'platform');
      return previousPlatform?.call(error, stack) ?? false;
    };
  }
}

/// Một lỗi đã ghi.
@immutable
final class ErrorEntry {
  const ErrorEntry({
    required this.at,
    required this.source,
    required this.type,
    required this.frames,
    this.where,
    this.count = 1,
  });

  final DateTime at;
  final String source;
  final String type;
  final String? where;
  final List<String> frames;
  final int count;

  ErrorEntry repeated(DateTime when) =>
      ErrorEntry(at: when, source: source, type: type, where: where, frames: frames, count: count + 1);

  String encode() => jsonEncode({
    'at': at.toIso8601String(),
    'src': source,
    'type': type,
    if (where != null) 'where': where,
    'frames': frames,
    'n': count,
  });

  static ErrorEntry? tryDecode(String raw) {
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      return ErrorEntry(
        at: DateTime.parse(m['at'] as String).toUtc(),
        source: m['src'] as String,
        type: m['type'] as String,
        where: m['where'] as String?,
        frames: [for (final f in m['frames'] as List<dynamic>) f as String],
        count: (m['n'] as int?) ?? 1,
      );
    } on Object {
      return null;
    }
  }
}

final _homePath = RegExp(
  r'(/home/|/Users/|[A-Za-z]:[/\\]Users[/\\]|/data/user/\d+/|/data/data/|/data/app/)[^/\\\s:]+',
  caseSensitive: false,
);

/// Thư mục cài app Android `/data/app/~~<ngẫu nhiên>==/<gói>-<ngẫu nhiên>==/`: chuỗi ngẫu nhiên theo lần cài ⇒ gần như định danh máy.
final _androidInstall = RegExp(r'/data/app/[^\s)]*?/lib/');

/// `FlutterErrorDetails.library` của framework là chuỗi cố định ("widgets library"); gói khác đặt gì cũng được ⇒ chỉ giữ khi đúng
/// khuôn chữ thường ngắn.
String safeLibraryLabel(String? library) {
  if (library == null) return 'other';
  return RegExp(r'^[a-z ]{1,40}$').hasMatch(library) ? library : 'other';
}

/// Làm sạch vết ngăn xếp: tối đa [ErrorLog.maxFrames] khung, che phần thư mục người dùng/gói trong đường dẫn.
List<String> sanitizeStack(StackTrace? stack) {
  if (stack == null) return const [];
  final lines = stack.toString().split('\n').map((l) => l.trimRight()).where((l) => l.isNotEmpty);
  return [
    for (final l in lines.take(ErrorLog.maxFrames))
      l.replaceAll(_androidInstall, '/data/app/<…>/lib/').replaceAllMapped(_homePath, (m) => '${m[1]}<…>'),
  ];
}

/// Văn bản báo lỗi để người dùng tự xem, lưu tệp, rồi tự gửi.
String buildErrorReport({
  required List<ErrorEntry> entries,
  required String appVersion,
  required String channel,
  required String platform,
  required String os,
  required DateTime now,
}) {
  final b = StringBuffer()
    ..writeln('Báo lỗi Quly Thu Chi (tệp chẩn đoán cục bộ)')
    ..writeln('Tạo lúc (UTC): ${now.toUtc().toIso8601String()}')
    ..writeln('Phiên bản: $appVersion · kênh: $channel · nền tảng: $platform')
    ..writeln('Hệ điều hành: $os')
    ..writeln(
      'Tệp này chỉ có loại lỗi và vết ngăn xếp; không có số tiền, ghi chú, tên ví, mật khẩu, khoá hay định danh máy.',
    )
    ..writeln('App không tự gửi tệp này. Muốn báo lỗi: gửi kèm tệp qua email hoặc GitHub Issues.')
    ..writeln();
  if (entries.isEmpty) {
    b.writeln('Chưa ghi nhận lỗi nào.');
    return b.toString();
  }
  b.writeln('Số lỗi đã ghi: ${entries.length} (tối đa ${ErrorLog.maxEntries}, mới nhất ở cuối)');
  for (var i = 0; i < entries.length; i++) {
    final e = entries[i];
    b
      ..writeln()
      ..writeln(
        '#${i + 1} ${e.at.toIso8601String()} [${e.source}] ${e.type}'
        '${e.where == null ? '' : ' - ${e.where}'}${e.count > 1 ? ' (lặp ${e.count} lần)' : ''}',
      );
    for (final f in e.frames) {
      b.writeln('    $f');
    }
  }
  return b.toString();
}
