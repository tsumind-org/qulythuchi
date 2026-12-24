import 'package:shared_preferences/shared_preferences.dart';
import 'package:tsumind_ui/tsumind_ui.dart' show removeLegacyLocalKeys;

import '../data/key_storage.dart';
import '../data/record_store.dart';
import 'prefs_store.dart';

/// NB1b-2 (ADR-0025): xoá dấu vết đăng nhập/đồng bộ máy chủ ở lần chạy đầu của bản đã gỡ đồng bộ.
///
/// Phiếu rà soát `docs/security-reviews/20261205-nb1b-go-dong-bo-may-chu.md` mục 2 + 4:
/// - CHỈ xoá các khoá liệt kê ở đây. Khoá ví (`wallet_keys`), khoá ví chung (`shared_wallets`/`shared_keys`), khoá tài
///   khoản và bản ghi sổ KHÔNG bao giờ bị đụng - mất chúng là mất dữ liệu D3.
/// - Mỗi khoá xoá độc lập; lỗi bị nuốt (không ghi giá trị ra log) và thử lại lần mở sau. Cờ [doneFlag] chỉ đặt khi
///   mọi bước thành công. Gọi lại vô hại.
abstract final class LegacyServerCleanup {
  /// Cờ trong SharedPreferences: đã dọn xong.
  static const doneFlag = 'qt.nb1b.cleaned';

  /// Kho bí mật của hệ điều hành: refresh token đồng bộ, khoá DPoP (nếu từng tạo).
  static const secureKeys = ['qt.sync.refresh', 'tsu.dpop.key'];

  /// SharedPreferences: JWS/JWKS quyền lợi, mã cài đặt, lối đăng nhập dùng gần nhất, email chuyển tiếp, liên kết VietQR.io.
  static const prefsKeys = [
    'tsu.entitlements.jws',
    'tsu.entitlements.jwks',
    'tsu.installation_id',
    'lastLoginProvider',
    'autoImport.email',
    'autoImport.emailWallet',
    // NB1b-3: đồng ý + app ngân hàng của liên kết dl.vietqr.io đã gỡ.
    'vietqrLinkConsent',
    'vietqrBankApp',
    // ADR-0028: gói Pro và ủng hộ đã gỡ. `tsu.licenses` để yên: giấy phép người dùng nhập, không app nào tự xoá.
    'tsu.pro_expired.notified_until',
    'tsu.pro_renewal.seen_pro_until',
    'qt.pro.badge_display',
    'qt.pro.store_donor',
  ];

  /// Bảng `meta` của CSDL: con trỏ kéo, tài khoản đã gắn, ghim danh tính, hồ sơ người dùng.
  static const metaKeys = ['sync.cursor', 'sync.maxRev', 'sync.user', 'sync.idPin', 'sync.profile'];

  /// Trả `true` khi đã dọn xong (lần này hoặc trước đó).
  static Future<bool> run({
    required SharedPreferences prefs,
    required KeyStorage keys,
    required RecordStore store,
  }) async {
    if (prefs.getBool(doneFlag) ?? false) return true;
    var ok = true;
    Future<void> step(Future<void> Function() f) async {
      try {
        await f();
      } on Object {
        ok = false;
      }
    }

    if (keys.supported) {
      for (final k in secureKeys) {
        await step(() => keys.delete(k));
      }
    }
    for (final k in prefsKeys) {
      await step(() => prefs.remove(k));
    }
    // `tsu.pro_notice.*`, `tsu.signin_reminder.*` của `tsumind_ui`.
    await step(() => removeLegacyLocalKeys(PrefsKeyValueStore(prefs)));
    for (final k in metaKeys) {
      await step(() async => store.deleteMeta(k));
    }
    // Ảnh chờ xoá trên máy chủ: bản mã cục bộ đã bỏ từ lúc xoá, còn dòng đánh dấu - không còn máy chủ để xoá.
    await step(() async {
      for (final b in store.blobsIn(BlobState.deleting, withBytes: false)) {
        store.deleteBlob(b.id);
      }
    });
    if (ok) await step(() => prefs.setBool(doneFlag, true));
    return ok && (prefs.getBool(doneFlag) ?? false);
  }
}
