# PHIẾU RÀ SOÁT BẢO MẬT - NB1b: gỡ đăng nhập/đồng bộ máy chủ, Pro ngoại tuyến (ADR-0025)

> Lập TRƯỚC khi sửa mã (AGENTS.md B.1: dữ liệu D3). Mẫu: `.standards/docs/templates/SECURITY_REVIEW.md`.

- **PR / nhánh**: NB1b-1 (bản cuối còn đồng bộ: thông báo + "Kéo về và sao lưu"), NB1b-2 (gỡ hẳn + Pro `.tsulic`/Play)
- **Người thực hiện**: agent-qulythuchi - **Người rà soát**: subagent opus rà độc lập (ADR-0020) + chủ dự án hậu kiểm
- **Ngày**: 05/12/2026

## 1. Thay đổi này đụng vào đâu

- [x] Xác thực hoặc quản lý phiên - GỠ đăng nhập OIDC/QR, refresh token, ghim CA, DPoP/mã cài đặt.
- [ ] Phân quyền hoặc kiểm tra quyền sở hữu đối tượng
- [x] Tải tệp lên hoặc phục vụ tệp - GỠ tải ảnh đính kèm lên R2; NB1b-1 tải về mọi ảnh còn thiếu trước khi gỡ.
- [ ] Truy vấn cơ sở dữ liệu có dữ liệu do người dùng nhập
- [ ] Hiển thị nội dung do người dùng tạo ra HTML
- [x] Gọi ra dịch vụ ngoài - GỠ toàn bộ gọi `qulythuchi.tsumind.com/api`, `/auth`, `tsudev.com/oidc`; còn E1/E3 (ADR-0025 mục 1).
- [x] Xử lý dữ liệu cá nhân (D2) hoặc bí mật (D3) - khoá cục bộ, bản mã sổ, khoá ví chung, quyền lợi Pro.

## 2. Phân loại dữ liệu

| Dữ liệu chạm tới | Mức | Đã mã hóa khi truyền | Đã mã hóa khi lưu | Thời hạn lưu |
| --- | --- | --- | --- | --- |
| Bản ghi sổ (bản mã phong bì) | D3 | Không còn truyền | SQLCipher + phong bì libsodium (không đổi) | Tới khi người dùng xoá |
| Khoá tài khoản/khoá ví (kể cả ví chung) | D3 | Không còn truyền | Bọc bằng khoá chủ trong SQLCipher (không đổi) | GIỮ - mất là mất dữ liệu |
| Refresh token `qt.sync.refresh` | D3 | - | Kho bí mật OS | XOÁ ở lần chạy đầu NB1b-2 |
| Meta `sync.cursor/maxRev/user/idPin/profile` | D2 | - | SQLCipher | XOÁ ở lần chạy đầu NB1b-2 |
| `tsu.entitlements.jws/jwks`, `tsu.installation_id`, `tsu.dpop.key`, `tsu.signin_reminder.*`, `tsu.pro_notice.*` | D2 | - | SharedPreferences | XOÁ ở lần chạy đầu NB1b-2 |
| `.tsulic` đã nhập (`tsu.licenses`) | D2 | Không truyền (nhập tệp/dán/QR) | SharedPreferences; kiểm chữ ký Ed25519 mỗi lần đọc | Tới khi hết hạn/thu hồi |
| Tệp sao lưu `.qtbak` | D3 | Người dùng tự giữ | Phong bì `backup` (khoá chủ, AAD = backupId) | Người dùng quyết |

## 3. Đối chiếu OWASP

| Rủi ro | Có liên quan | Biện pháp đã áp dụng |
| --- | --- | --- |
| A01 Kiểm soát truy cập | Có | Không còn API ⇒ không còn bề mặt; ví chung trở thành ví cục bộ của máy (dữ liệu + khoá giữ nguyên). |
| A02 Mật mã | Có | Không đổi định dạng phong bì/khoá (ADR-0002); chỉ XOÁ khoá máy chủ. `.tsulic` kiểm bằng `TsuLicenseVerifier` (`tsumind_ui`), khoá công khai ghim lúc dựng, KHÔNG ghim khoá mẫu. |
| A03 Tiêm mã | Thấp | Chuỗi `.tsulic` dán/QR: giới hạn độ dài + `TsuLicenseException` không lưu gì khi lỗi. |
| A05 Cấu hình sai | Có | Cổng `check-network-egress.sh` + test `grep` không còn host máy chủ trong `apps/app/lib`; bỏ `INTERNET` chỉ khi E1/E3 chưa cần. |
| A07 Định danh | Có | Gỡ hẳn định danh; chế độ khách là duy nhất; không còn mã cài đặt gửi đi. |
| A10 SSRF | Không | Không còn gọi URL do máy chủ trả. |

## 4. Ca tấn công / sự cố đã cân nhắc

1. **Ca**: Xoá nhầm khoá ví chung khi gỡ đồng bộ ⇒ bản ghi ví chung không giải mã được (mất dữ liệu D3).
   **Chặn ở**: bước dọn lần chạy đầu CHỈ xoá danh sách khoá liệt kê ở mục 2; khoá ví (`walletKeys`, khoá ví chung) không nằm trong
   danh sách. **Test**: tạo ví chung giả (khoá + bản ghi) ⇒ chạy bước dọn ⇒ bản ghi vẫn giải mã, khoá vẫn còn.
2. **Ca**: Refresh token còn trong kho bí mật OS sau khi gỡ (dùng lại được tới khi máy chủ đóng).
   **Chặn ở**: bước dọn xoá `qt.sync.refresh`; NB1d thu hồi phía máy chủ. **Test**: kho giả có token ⇒ sau bước dọn `read` = null.
3. **Ca**: Bước dọn lỗi giữa chừng (kho bí mật OS ném lỗi) làm app không mở được.
   **Chặn ở**: mỗi khoá xoá độc lập, lỗi bị nuốt và thử lại lần mở sau (cờ `qt.nb1b.cleaned` chỉ đặt khi xong). **Test**: kho ném
   lỗi ⇒ app vẫn mở khoá được, cờ chưa đặt.
4. **Ca**: Ảnh đính kèm chỉ có trên R2 (tải từ máy khác, chưa tải về) bị mất khi máy chủ đóng.
   **Chặn ở**: NB1b-1 "Kéo về và sao lưu" kéo bản ghi + tải mọi ảnh còn thiếu về CSDL cục bộ rồi tạo `.qtbak`. **Test**: máy chủ giả
   có ảnh chưa tải ⇒ sau nút, blob có trong CSDL cục bộ. **Đã làm (NB1b-1)**: `test/nb1b_shutdown_pull_test.dart` - tải đủ + mở được
   khi máy chủ đã tắt; ảnh không còn trên máy chủ; máy chủ độc tráo bản mã ⇒ không lưu; mất mạng ⇒ báo, bấm lại tải tiếp.
5. **Ca**: `.tsulic` giả (ký khoá khác / sản phẩm khác / đã thu hồi) mở Pro.
   **Chặn ở**: `TsuLicenseVerifier(product: 'qulythuchi')` + `revokedIds`. **Test**: vector sai chữ ký/sản phẩm ⇒ không Pro, không lưu.
6. **Ca**: Còn đường mạng ẩn (URL ghép chuỗi) sau gỡ - cổng tĩnh không bắt (AKB `LES-20261204-2132-0ef3`).
   **Chặn ở**: gỡ `config/ecosystem.dart` phần host máy chủ; test chạy app với `HttpOverrides` ném lỗi mọi kết nối (chế độ máy bay).
   **Đã làm (NB1b-2)**: `test/airplane_mode_test.dart` chặn mọi `HttpClient` + `Socket.connect` (`IOOverrides`), mở khoá và đi qua
   12 màn chính + làm mới Pro ở bản ngoài cửa hàng và bản Play: 0 lần thử kết nối. Bước dọn: `test/nb1b_cleanup_test.dart` (ca 1-3).

## 5. Kiểm tra bắt buộc

- [x] Đầu vào được kiểm tra tại biên: `.tsulic` qua `TsuLicenseVerifier`; tệp `.qtbak` qua phong bì có AAD (không đổi).
- [x] Đầu ra: không thêm HTML/SQL mới.
- [ ] Quyền phía máy chủ - không áp dụng (gỡ máy chủ khỏi app); máy chủ còn lại xử lý ở NB1d.
- [ ] Sở hữu đối tượng - không áp dụng.
- [ ] Giới hạn tần suất - không áp dụng (không endpoint mới).
- [x] Giới hạn kích thước: chuỗi `.tsulic` dán/QR <= 8 KiB.
- [x] Không secret trong mã/log/thông báo lỗi; khoá công khai `.tsulic` không phải bí mật.
- [x] Thông báo lỗi không lộ chi tiết.
- [x] Không ghi giá trị D3 ra log khi dọn khoá.
- [ ] `gitleaks detect --redact` sạch (CI).
- [x] Không phụ thuộc mới: chỉ nâng `tsumind_ui` v0.12.0 → v0.14.0 (gói nội bộ, đã rà ở repo đó); gỡ bớt phụ thuộc mạng nếu thừa.

## 6. Rủi ro còn lại

- `.qtbak` chưa gồm ảnh đính kèm (giới hạn sẵn có của `createBackup`); `.tsubak` (NB1c, phiếu TL2) sẽ gồm ảnh. Chấp nhận: ảnh vẫn
  nằm trong CSDL cục bộ sau "Kéo về".
- Chưa có khoá công khai `.tsulic` THẬT (👤 HD-0012) ⇒ bản dựng chưa nhận `.tsulic`, chỉ Play Billing; không ghim khoá mẫu.
- Người dùng cập nhật thẳng lên NB1b-2 mà bỏ qua NB1b-1: dữ liệu trên máy giữ nguyên (local-first); chỉ mất ảnh/bản ghi CHƯA từng
  về máy này. Giảm bằng: API kéo về còn >= 30 ngày (NB1d) + bản cũ vẫn kéo được. Lưu ý: Google Play không cho hạ phiên bản ⇒ máy đã
  lên NB1b-2 chỉ kéo về được bằng một thiết bị khác còn bản cũ (hoặc APK/bản desktop cũ trên GitHub Releases).
- Bỏ kiểm quyền vai trò ví chung: người từng chỉ có quyền xem nay sửa được bản sao trên máy mình - chấp nhận, không còn máy chủ để đẩy.
- Bản Play kiểm Pro bằng `queryPurchasesAsync` trên máy, không xác minh biên nhận phía máy chủ (ADR-0008 mục 2.4); Pro chỉ là huy hiệu/
  giao diện (PRODUCT_POLICY 3.7.1) nên giả mạo không mở tính năng hay dữ liệu nào.

## 7. Kết luận của người rà soát

- [x] Đạt - được merge (rà độc lập subagent opus 05/12/2026: "Đạt có điều kiện", không mục CHẶN; hai điều kiện đã sửa cùng PR:
  `_buy`/`PlayPurchases.buy` không còn kẹt nút khi Play ném lỗi, thêm test chế độ máy bay ca 6; ghi chú đã xử lý: gỡ mã lỗi
  `readOnly`/`ownerOnly`, `ownsPro` chỉ tính giao dịch đã acknowledge, mục 6 ghi rõ Play không hạ phiên bản. Test máy bay còn bắt
  thêm một lỗi: kênh Play không có cửa hàng ⇒ màn Pro quay vòng mãi - đã sửa.)
- [ ] Đạt có điều kiện - phải sửa các điểm ghi ở mục 6 trước khi phát hành
- [ ] Không đạt - lý do:

## 8. Bổ sung NB1b-3 (05/12/2026): báo lỗi ra tệp, gỡ quyền mạng Android, gỡ liên kết dl.vietqr.io

| Thay đổi | Rủi ro đã cân nhắc | Biện pháp + kiểm chứng |
| --- | --- | --- |
| `lib/diagnostics/error_log.dart`: bắt lỗi Flutter/nền tảng/khởi động, lưu ≤ 30 mục trong SharedPreferences (`qt.diag.log`) | Thông điệp lỗi chứa D3 (số tiền, ghi chú, đường dẫn, khoá) lọt ra tệp người dùng gửi đi; đường dẫn lộ tên người dùng máy | KHÔNG ghi `toString()`/thông điệp - chỉ `runtimeType`, `FlutterErrorDetails.library` (chuỗi cố định), ≤ 25 khung ngăn xếp đã che `/home/<…>`, `C:\Users\<…>`, `/data/user/N/<…>`. Không đường mạng (người dùng tự lưu/sao chép). Ghi nhật ký lỗi không bao giờ ném; ghi đĩa gom tối đa 1 lần/2 s (lỗi dồn dập mỗi khung hình); che cả `/data/app/~~<ngẫu nhiên>` (định danh lần cài); `library` lạ ⇒ `other` (rà độc lập opus 05/12). Test `test/nb1b3_error_log_test.dart` (8 ca: không thông điệp ở báo cáo lẫn kho, che đường dẫn, gộp lặp + giới hạn, giữ qua lần chạy, kho hỏng, báo cáo rỗng) |
| `AndroidManifest.xml` main: `INTERNET` `tools:node="remove"` | Thư viện cần mạng hỏng im lặng | Không tính năng nào cần mạng (Play Billing qua IPC tới ứng dụng Play - E3; nhận dạng giọng nói là dịch vụ hệ thống). Debug/profile giữ INTERNET cho công cụ Flutter. Đã kiểm `processReleaseMainManifest` 05/12: release không còn INTERNET (file_saver, ML Kit từng gộp vào), debug còn; test chế độ máy bay |
| Gỡ `VietQr.bankAppLink` + `VnBank.appId` + nút `qr.openBank` | Mở URL `dl.vietqr.io` kèm số tài khoản/số tiền/nội dung - ADR-0008 mục 2.2 cấm | Gỡ hẳn ở lõi và app; khoá prefs `vietqrLinkConsent`/`vietqrBankApp` dọn ở bước NB1b-2 (`legacy_cleanup.dart`); test p9a + máy bay kiểm không còn nút |

Kết luận NB1b-3: ĐẠT (agent tự rà theo bảng trên; không đụng mã hoá/khoá/định dạng phong bì).

