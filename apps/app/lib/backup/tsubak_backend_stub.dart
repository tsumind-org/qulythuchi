import 'dart:typed_data';

import 'tsubak_backend.dart';

/// Web: `tsulink` là FFI, không chạy trên trình duyệt ⇒ web giữ sao lưu `.qtbak` (ADR-0026).
TsubakBackend create() => const _Unsupported();

final class _Unsupported implements TsubakBackend {
  const _Unsupported();

  static Never _no() => throw const TsubakBackendException(TsubakFailure.unsupported);

  @override
  bool get supported => false;

  @override
  Future<int> minPasswordLength() async => _no();

  @override
  Future<Uint8List> write({
    required String app,
    required int schemaVersion,
    required Map<String, Uint8List> files,
    required String password,
    void Function(double fraction)? onProgress,
  }) async => _no();

  @override
  Future<TsubakPeek> inspect(String path) async => _no();

  @override
  Future<TsubakContent> read({
    required String path,
    required String app,
    required String password,
    void Function(double fraction)? onProgress,
  }) async => _no();
}
