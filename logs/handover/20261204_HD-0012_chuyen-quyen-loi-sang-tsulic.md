# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - Chuyển quyền lợi Pro sang `.tsulic`/cửa hàng (`tsumind_ui` v0.14.0)

- **Mã phiếu**: HD-0012
- **Từ**: tsumind-ui-flutter (Phase NB1) - **Đến**: qulythuchi
- **Thời điểm**: 20:29 04/12/2026
- **Trạng thái**: ĐANG XỬ LÝ (chờ khoá công khai thật)
- **Ưu tiên / hạn**: cao - trước bản phát hành kế tiếp của app (phiếu `20261202-NB1R`, ADR-0008)
- **AKB**: không

## 1. Bối cảnh

ADR-0008 bỏ tài khoản và máy chủ quyền lợi. `tsumind_ui` v0.14.0 có đường thay thế không dùng mạng. JWS quyền lợi, JWKS,
`TsuMindEntitlementsApi`, DPoP, `InstallationId`, đăng nhập (`TsuSignInScreen`, `TsuXdApprover`, `TsuAccountTile`) sẽ bị **gỡ ở bản MAJOR
kế tiếp** của `tsumind_ui`. Bản MAJOR chỉ phát hành khi app này đã chuyển xong và báo lại trong phiếu này.

## 2. Việc / đề xuất cụ thể

- [ ] Nâng `ref: v0.14.0` trong `apps/app/pubspec.yaml` (gồm cả HD-0010/HD-0011 v0.13.0), chạy test.
- [ ] Thay `EntitlementsRepository`/`EntitlementState` bằng `TsuLicenseStore` + `TsuProStatus` (README `tsumind_ui`, mục "Quyền lợi trên
      thiết bị"). `TsuLicenseVerifier(product: 'qulythuchi', publicKeys: {'tsu-lic-<năm>': <khoá công khai THẬT>})`. Khoá công khai do chủ dự án cấp
      (chưa có ⇒ ghi việc 👤 vào STATE). KHÔNG ghim khoá mẫu của `templates/tsulic/vectors.json`.
- [ ] `revokedIds` = `revoked_lic` của bản kê phiên bản đã kiểm chữ ký, app lưu gần nhất.
- [ ] Nhập `.tsulic` từ chọn tệp, dán chuỗi hoặc quét QR (PRODUCT_POLICY 7.4).
- [ ] Bản Play: Play Billing `queryPurchasesAsync` có `tsudev_pro` đang hiệu lực ⇒ `status.merge(const TsuProStatus.activeNow())`.
      Play không trả ngày hết hạn phía app, nên bản Play không có nhắc 7 ngày cuối (đúng 7.6: không có thời hạn ⇒ không hiện).
- [ ] Huy hiệu: `status.badge(now, display: <lựa chọn hiện/ẩn lưu cục bộ>)`. Chủ đề Pro: `hasPro: status.isPro(now)`.
      Nhắc gia hạn: `maybeShowProRenewal(state: status, ...)`.
- [ ] Gỡ đăng nhập, gọi `/me/entitlements`, mã cài đặt khỏi app. Xoá các khoá cục bộ `tsu.entitlements.jws`, `tsu.entitlements.jwks`,
      `tsu.installation_id` ở lần chạy đầu của bản mới. Người đã mua Pro theo tài khoản ⇒ báo chủ dự án cấp `.tsulic` (NB1R mục 3).
- [ ] Điền mục 7, báo phiên tsumind-ui-flutter.

## 3. Bằng chứng

- PR #50 (`TsuProStatus`, `TsuLicenseStore`), PR #51 (v0.14.0): https://github.com/tsumind-org/tsumind-ui-flutter/releases/tag/v0.14.0
- Tài liệu `com.android.billingclient.api.Purchase`: chỉ có `getPurchaseTime()` (lần mua đầu), `isAutoRenewing()`, không có ngày hết hạn.

## 4. Bài học rút ra

- Thư viện cửa hàng phía app không phải lúc nào cũng trả ngày hết hạn. Mô hình quyền lợi phải có trạng thái "có Pro, không rõ hạn", và
  trạng thái đó không được tự bật lời nhắc gia hạn.

## 5. Phương án và lý do

Không phải phiếu XD.

## 6. Tiêu chí xong

- App không còn gọi máy chủ quyền lợi/đăng nhập; huy hiệu, chủ đề Pro, nhắc gia hạn chạy từ `.tsulic`/cửa hàng; test đạt.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: NB1b-2 (nhánh `feat/nb1b-2-go-dong-bo`): `ref: v0.14.0`; `ProController` dùng `TsuLicenseStore` +
  `TsuLicenseVerifier(product: 'qulythuchi')` + `TsuProStatus` (Play `queryPurchasesAsync` có `tsudev_pro` đã acknowledge ⇒
  `merge(TsuProStatus.activeNow())`); nhập `.tsulic` tệp/dán/QR (giới hạn 8 KiB); huy hiệu `status.badge(now, display:)` lưu cục bộ;
  `maybeShowProRenewal(state: status)`. Gỡ đăng nhập, `/me/entitlements`, `InstallationId`, `EntitlementsRepository`; lần chạy đầu xoá
  `tsu.entitlements.jws/jwks`, `tsu.installation_id`, `tsu.dpop.key`. App KHÔNG còn dùng JWS/JWKS/DPoP/đăng nhập của `tsumind_ui`.
  CHƯA xong: khoá công khai THẬT (👤 - `apps/app/lib/pro/license_keys.dart` đang rỗng ⇒ chưa nhận `.tsulic`, không ghim khoá mẫu);
  `revokedIds` rỗng tới khi có bản kê phiên bản ký (HD9R).
- **Ngày**: 05/12/2026
- **Ghi chú cho phiên gửi**: sau khi PR NB1b-2 gộp, app không còn chặn bản MAJOR gỡ API cũ của `tsumind_ui`. Không có khách mua Pro
  theo tài khoản (XD-0004) ⇒ không cần cấp `.tsulic` bù.
