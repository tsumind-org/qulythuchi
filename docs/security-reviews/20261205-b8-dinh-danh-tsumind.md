# PHIẾU RÀ SOÁT BẢO MẬT - B8 đổi định danh app `com.tsudev.qulythuchi` → `com.tsumind.qulythuchi`

- **PR / nhánh**: `feat/tm7b-b8-dinh-danh-tsumind`
- **Người thực hiện**: agent-qulythuchi - **Người rà soát**: chủ dự án (uỷ quyền cho agent, AGENT_PROTOCOL 6.5)
- **Ngày**: 05/12/2026
- **Căn cứ**: `docs/PLAN.md` Phase TM7b mục B8; `.standards/docs/TSUMIND_MIGRATION.md` mục 0.5 + 0.5.1 (D-16);
  `.standards/docs/NAMING_CONVENTION.md` mục 21.1 (chủ dự án xác nhận 04/12/2026: chưa có người dùng thật ⇒ đổi thẳng, không
  cầu nối); ADR-0025 (app không tài khoản, không máy chủ); phiếu trước `20261201-b8-thu-muc-du-lieu-windows.md` mục 4.

## 1. Phạm vi

| Nền tảng | Đổi | Lý do |
| --- | --- | --- |
| Android | `applicationId`, `namespace`, gói Kotlin `com.tsumind.qulythuchi`, kênh `…/notifications`, URL scheme ghi nhanh | Bắt buộc theo D-16; = app mới |
| iOS (tạm dừng, UT1) | Bundle ID app/widget/test, URL scheme, lối tắt `….quick.*` | Chưa phát hành ⇒ đổi tự do |
| Windows | Chỉ tên kênh OCR (nội bộ, cả hai đầu cùng PR) | Thư mục dữ liệu theo `CompanyName`, đã chuyển ở PR #111 |
| macOS (tạm dừng) | Chỉ tên kênh OCR; **GIỮ** bundle ID | Sandbox: app ID mới không đọc được container + keychain cũ (0.5.1) |
| Linux (tạm dừng) | **GIỮ** `APPLICATION_ID` (+ `wmClass`, `package-linux.sh`) | `~/.local/share/<id>` + libsecret `account=<id>.secureStorage` biên dịch cứng (0.5.1 `SHOULD` giữ) |

Không đổi: mã SKU Play `tsudev_pro`, `ung_ho_*` (ADR-0008 bộ quy ước - đổi SKU làm mất giao dịch), keystore Android/khoá tải
lên, khoá ký Windows, khoá updater.

## 2. Câu hỏi rà soát

| Câu hỏi | Kết luận |
| --- | --- |
| Dữ liệu D3 trên Android có bị mất? | App ID mới = app riêng, sandbox riêng: app cũ và dữ liệu cũ còn nguyên, app mới bắt đầu trống. Chưa có người dùng thật (21.1); người thử nghiệm chuyển bằng **Xuất `.qtbak` ở app cũ → Nhập ở app mới** (mã hoá, có sẵn). Không thêm mã chuyển nào ⇒ không có đường đọc chéo sandbox. |
| Kho khoá Android (`flutter_secure_storage`, Android Keystore) | Khoá gắn UID app ⇒ app mới không đọc được khoá app cũ (đúng mong muốn). Không xuất khoá ra ngoài Keystore. |
| URL scheme mới có mở bề mặt tấn công? | Scheme chỉ mang `mode=type|voice|scan`, không dữ liệu; Dart chỉ nhận đúng scheme + đường `/quick` (giữ nguyên logic). App mới không nghe scheme cũ; app lạ đăng ký scheme cũ chỉ nhận được `mode=…` từ widget app cũ (không có dữ liệu). |
| Kênh MethodChannel lệch hai đầu ⇒ lỗi im lặng? | `test/b8_app_id_test.dart` so khớp Dart ↔ Kotlin/C++/Swift/manifest/plist; CI build Android + Windows. |
| Linux/macOS giữ ID cũ có rủi ro? | Không thêm rủi ro: không đổi nơi lưu, không mã chuyển khoá native. Test canh hai ID này không bị đổi nhầm sau này. |
| Play Billing: giao dịch theo tên gói cũ? | Ứng dụng Play cũ chỉ có Thử nghiệm nội bộ, sản phẩm ở trạng thái nháp, chưa giao dịch thật ⇒ không ai mất quyền lợi. Pro trên thiết bị (NB1b-2) đọc giao dịch của chính app ⇒ không máy chủ nào cần chấp nhận hai `packageName`. |
| Có làm yếu bảo mật (12.4)? | Không: không nới quyền, không thêm nơi lưu bản rõ, không đổi khoá ký, không thêm kết nối mạng. |

## 3. Test

- `apps/app/test/b8_app_id_test.dart` (7 ca): kênh OCR/thông báo, URL scheme khớp mọi đầu; Android ID + gói Kotlin mới; iOS
  bundle ID mới; Linux/macOS giữ ID cũ; `lib/` hết ID cũ.
- CI: build APK (Kotlin đã chuyển thư mục), Windows (kênh OCR).
- 👤 khi có bản beta kế tiếp: cài APK mới cạnh APK cũ ⇒ hai app riêng; Xuất `.qtbak` ở app cũ, Nhập ở app mới ⇒ đủ dữ liệu.

## 4. Việc ngoài repo

- 👤 + agent (quy trình Play sau 25/12/2026, DP-0008): tạo ứng dụng Play mới `com.tsumind.qulythuchi`, sản phẩm `tsudev_pro`
  (gói `nam`) + `ung_ho_*`; GIỮ ứng dụng cũ tới TM11. Ghi chú phát hành bản beta kế tiếp: "đổi định danh - cài như app mới,
  chuyển dữ liệu bằng Xuất/Nhập `.qtbak`".

## 5. Kết luận

ĐẠT. Thay đổi chỉ là định danh; nơi lưu dữ liệu D3 trên Windows/Linux/macOS không đổi, Android/iOS thành app mới đúng D-16.
