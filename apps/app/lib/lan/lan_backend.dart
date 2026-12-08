import 'package:tsumind_ui/tsumind_ui.dart' show TsuLinkController;

import '../data/key_storage.dart';
// Web (dart2js lẫn dart2wasm) ⇒ không có `tsulink` (FFI, không mở cổng nghe được); còn lại ⇒ `LinkNode`.
import 'lan_backend_io.dart' if (dart.library.js_interop) 'lan_backend_stub.dart' as impl;
import 'lan_bridge.dart';

/// Một lần mở màn "Đồng bộ thiết bị": controller cho màn của `tsumind_ui` + kho cho [LanBridge]. Đóng khi rời màn (L4).
abstract interface class LanSession {
  TsuLinkController get controller;
  LanStore get store;

  /// Kho vừa được tạo (lần đầu, hoặc tạo lại vì thư mục mất) ⇒ trạng thái cầu nối cũ không còn khớp, phải đặt lại.
  bool get freshStore;
  Future<void> dispose();
}

abstract final class LanBackend {
  /// Máy này đồng bộ LAN được không (web: không).
  static bool get supported => impl.supported;

  /// Mở kho `tsulink` (mã hoá, ADR-0007 của tsulink) với danh tính thiết bị trong kho khoá của hệ điều hành.
  /// [ledgerHasState] = sổ đã từng soi gương; `false` mà kho còn ⇒ kho của sổ trước, bị xoá trước khi mở.
  static Future<LanSession> open(KeyStorage keys, {required bool ledgerHasState}) =>
      impl.open(keys, ledgerHasState: ledgerHasState);

  /// Xoá kho `tsulink` + danh tính thiết bị (khi xoá toàn bộ dữ liệu trên máy).
  static Future<void> wipe(KeyStorage keys) => impl.wipe(keys);
}
