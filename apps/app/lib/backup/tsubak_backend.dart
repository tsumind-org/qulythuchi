import 'dart:typed_data';

// Web (dart2js lẫn dart2wasm - wasm cũng báo `dart.library.ffi`) ⇒ bản không hỗ trợ; còn lại ⇒ `tsulink`.
import 'tsubak_backend_io.dart' if (dart.library.js_interop) 'tsubak_backend_stub.dart' as impl;

/// Vì sao mở/ghi `.tsubak` thất bại - giao diện dịch theo loại, không hiện thông điệp thô.
enum TsubakFailure {
  wrongPassword,
  passwordTooShort,
  notBackup,
  newerVersion,
  wrongApp,
  corrupt,
  io,
  cancelled,
  unsupported,
  other,
}

final class TsubakBackendException implements Exception {
  const TsubakBackendException(this.failure);
  final TsubakFailure failure;
  @override
  String toString() => 'TsubakBackendException(${failure.name})';
}

/// Phần công khai của tệp (đọc không cần mật khẩu).
typedef TsubakPeek = ({String app, bool encrypted});

/// Nội dung đã mở: lược đồ của app + các tệp bên trong (mọi tệp đã kiểm SHA-256).
typedef TsubakContent = ({int schemaVersion, Map<String, Uint8List> files});

/// Cầu sang `tsulink` (FFI). Web không có ⇒ [supported] = false. Test dùng bản giả.
abstract interface class TsubakBackend {
  bool get supported;

  /// Độ dài mật khẩu tối thiểu (ký tự sau NFKC) do `tsulink` quy định.
  Future<int> minPasswordLength();

  /// Ghi tệp (đã mã hoá) vào thư mục tạm rồi trả về byte và xoá tệp tạm - nơi gọi tự lưu qua hộp thoại "Lưu thành".
  Future<Uint8List> write({
    required String app,
    required int schemaVersion,
    required Map<String, Uint8List> files,
    required String password,
    void Function(double fraction)? onProgress,
  });

  Future<TsubakPeek> inspect(String path);

  Future<TsubakContent> read({
    required String path,
    required String app,
    required String password,
    void Function(double fraction)? onProgress,
  });
}

/// Bản thật của nền tảng đang chạy.
TsubakBackend platformTsubakBackend() => impl.create();
