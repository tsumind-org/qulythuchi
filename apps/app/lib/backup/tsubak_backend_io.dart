import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated_io.dart' show ExternalLibrary;
import 'package:tsulink/tsulink.dart';

import 'tsubak_backend.dart';

/// Test trên máy dựng: đường dẫn `libtsulink_dart.*` dựng từ đúng bản ghim (app thật nạp thư viện đi kèm plugin).
@visibleForTesting
String? tsulinkLibraryOverride;

/// Máy có FFI: `.tsubak` qua `tsulink` (LOCAL_SYNC.md mục 9, quy tắc L7 - không tự viết mật mã sao lưu).
TsubakBackend create() => _Tsulink();

final class _Tsulink implements TsubakBackend {
  static Future<void>? _init;

  /// Nạp thư viện Rust một lần, chỉ khi người dùng thật sự sao lưu/nhập (không làm chậm khởi động).
  static Future<void> _ready() => _init ??=
      RustLib.init(
        externalLibrary: tsulinkLibraryOverride == null ? null : ExternalLibrary.open(tsulinkLibraryOverride!),
      ).catchError((Object e) {
        _init = null;
        throw e;
      });

  static Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      await _ready();
      return await body();
    } on TsubakException catch (e) {
      throw TsubakBackendException(switch (e) {
        TsubakWrongPassword() => TsubakFailure.wrongPassword,
        TsubakPasswordTooShort() => TsubakFailure.passwordTooShort,
        TsubakNotTsubak() => TsubakFailure.notBackup,
        TsubakUnsupportedVersion() => TsubakFailure.newerVersion,
        TsubakWrongApp() => TsubakFailure.wrongApp,
        TsubakUnsafePath() ||
        TsubakTooLarge() ||
        TsubakChecksumMismatch() ||
        TsubakDuplicatePath() ||
        TsubakCorrupt() => TsubakFailure.corrupt,
        TsubakIo() || TsubakDestinationUnavailable() || TsubakSourceChanged() => TsubakFailure.io,
        TsubakCancelled() => TsubakFailure.cancelled,
        TsubakInvalidArgument() || TsubakOther() => TsubakFailure.other,
      });
    }
  }

  @override
  bool get supported => true;

  @override
  Future<int> minPasswordLength() => _guard(() async => tsubakMinPasswordLength);

  @override
  Future<Uint8List> write({
    required String app,
    required int schemaVersion,
    required Map<String, Uint8List> files,
    required String password,
    void Function(double fraction)? onProgress,
  }) => _guard(() async {
    // Thư mục tạm riêng của app (Android/iOS: bộ đệm của app). Tệp đã mã hoá; xoá ngay cả khi lỗi.
    final dir = await Directory.systemTemp.createTemp('qt-tsubak-');
    try {
      final out = '${dir.path}${Platform.pathSeparator}sao-luu.tsubak';
      await tsubakWrite(
        app: app,
        schemaVersion: schemaVersion,
        entries: [for (final e in files.entries) TsubakSource(path: e.key, data: e.value)],
        password: password,
        outPath: out,
        onProgress: onProgress == null ? null : (p) => onProgress(p.fraction),
      );
      return await File(out).readAsBytes();
    } finally {
      await dir.delete(recursive: true);
    }
  });

  @override
  Future<TsubakPeek> inspect(String path) => _guard(() async {
    final info = await tsubakInspect(path);
    return (app: info.app, encrypted: info.encrypted);
  });

  @override
  Future<TsubakContent> read({
    required String path,
    required String app,
    required String password,
    void Function(double fraction)? onProgress,
  }) => _guard(() async {
    final b = await tsubakRead(
      path: path,
      app: app,
      password: password,
      onProgress: onProgress == null ? null : (p) => onProgress(p.fraction),
    );
    return (schemaVersion: b.manifest.schemaVersion, files: {for (final e in b.entries) e.path: e.data});
  });
}
