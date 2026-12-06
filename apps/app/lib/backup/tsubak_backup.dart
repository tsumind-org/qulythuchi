import 'dart:typed_data';

import 'package:flutter/foundation.dart' show compute;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qulythuchi_core/qulythuchi_core.dart';

import 'tsubak_backend.dart';

/// Tệp `.tsubak` đã mở và kiểm xong, chờ hợp nhất vào sổ (`LedgerNotifier.importRecords`).
final class TsubakImport {
  const TsubakImport(this.records, this.images);
  final List<SyncRecord> records;

  /// id đính kèm → JPEG gốc.
  final Map<String, Uint8List> images;
}

/// Ghép bố cục lõi ([TsubakLayout]) với vỏ `tsulink` (NB1c-1, ADR-0026). Mã hoá luôn BẬT: dữ liệu tài chính D3.
final class TsubakBackupService {
  TsubakBackupService(this.backend);
  final TsubakBackend backend;

  bool get supported => backend.supported;

  Future<int> minPasswordLength() => backend.minPasswordLength();

  /// Tạo tệp sao lưu (byte đã mã hoá). [csv]: bảng giao dịch để mở bằng bảng tính (không dùng khi nhập).
  Future<Uint8List> export({
    required List<SyncRecord> records,
    required Map<String, Uint8List> images,
    required Uint8List csv,
    required String password,
    void Function(double fraction)? onProgress,
  }) => backend.write(
    app: TsubakLayout.app,
    schemaVersion: TsubakLayout.schemaVersion,
    files: {
      TsubakLayout.recordsPath: TsubakLayout.encodeRecords(records),
      TsubakLayout.csvPath: csv,
      for (final e in images.entries) TsubakLayout.imagePath(e.key): e.value,
    },
    password: password,
    onProgress: onProgress,
  );

  /// Kiểm sơ bộ trước khi hỏi mật khẩu: đúng app và có mã hoá (bản không mã hoá không phải do app này tạo).
  Future<void> check(String path) async {
    final peek = await backend.inspect(path);
    if (peek.app != TsubakLayout.app) throw const TsubakBackendException(TsubakFailure.wrongApp);
    if (!peek.encrypted) throw const TsubakBackendException(TsubakFailure.notBackup);
  }

  /// Mở và giải mã: lược đồ mới hơn ⇒ [TsubakFailure.newerVersion]; thiếu/hỏng `records.jsonl` ⇒ [TsubakFailure.corrupt].
  /// Tệp lạ bên trong (bản sau thêm) bị bỏ qua.
  Future<TsubakImport> open({
    required String path,
    required String password,
    void Function(double fraction)? onProgress,
  }) async {
    final c = await backend.read(path: path, app: TsubakLayout.app, password: password, onProgress: onProgress);
    if (c.schemaVersion > TsubakLayout.schemaVersion) {
      throw const TsubakBackendException(TsubakFailure.newerVersion);
    }
    final raw = c.files[TsubakLayout.recordsPath];
    if (raw == null) throw const TsubakBackendException(TsubakFailure.corrupt);
    final List<SyncRecord> records;
    try {
      records = await compute(TsubakLayout.decodeRecordsAt, (raw, DateTime.now().millisecondsSinceEpoch));
    } on FormatException {
      throw const TsubakBackendException(TsubakFailure.corrupt);
    }
    final images = <String, Uint8List>{};
    c.files.forEach((path, data) {
      final id = TsubakLayout.attachmentIdOf(path);
      if (id != null) images[id] = data;
    });
    return TsubakImport(records, images);
  }
}

/// Dịch vụ `.tsubak` của nền tảng (test ghi đè bằng bản giả).
final tsubakServiceProvider = Provider<TsubakBackupService>((ref) => TsubakBackupService(platformTsubakBackend()));
