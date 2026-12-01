# PHIẾU RÀ SOÁT BẢO MẬT - Thư mục dữ liệu Windows sau khi đổi `CompanyName` (TM7) + phân tích B8

- **PR / nhánh**: `fix/windows-thu-muc-du-lieu-tm7`
- **Người thực hiện**: agent-qulythuchi - **Người rà soát**: chủ dự án (uỷ quyền cho agent)
- **Ngày**: 01/12/2026
- **Căn cứ**: `docs/PLAN.md` Phase TM7b mục B8, ADR-0001 mục 4 (CSDL mã hoá cả tệp), ADR-0002, `.standards/docs/SECURITY_BASELINE.md`
  mục 12.4, PR #100 (đổi tên TsuDEV → TsuMIND phần 1)

## 1. Sự cố tiềm ẩn (chưa tới tay người dùng)

PR #100 (30/11/2026) đổi `CompanyName` trong `apps/app/windows/runner/Runner.rc` từ `TsuDEV` thành `TsuMIND`.
`path_provider_windows` đặt `getApplicationSupportDirectory()` = `%APPDATA%\<CompanyName>\<ProductName>`, và cả ba nơi
lưu trữ của app dùng thư mục đó:

| Dữ liệu | Tệp | Mức |
| --- | --- | --- |
| Khoá CSDL + khoá thiết bị (flutter_secure_storage_windows 4.2.2, DPAPI phạm vi người dùng) | `flutter_secure_storage.dat` | D3 (khoá) |
| CSDL SQLite3MultipleCiphers | `qulythuchi.db` (+ `-wal`, `-shm`) | D3 (mã hoá cả tệp) |
| SharedPreferences | `shared_preferences.json` | cài đặt |

Bản kế tiếp có `CompanyName = TsuMIND` sẽ không thấy khoá ⇒ `bootstrap()` tạo khoá + CSDL TRỐNG ⇒ người dùng thấy mất
toàn bộ dữ liệu (dữ liệu cũ vẫn nằm ở `%APPDATA%\TsuDEV\Quly Thu Chi` nhưng app không bao giờ đọc lại). Bản phát hành
cuối `v26.11.2501-beta.1` (25/11) có trước #100 ⇒ CHƯA người dùng nào bị.

## 2. Cách sửa

`lib/data/legacy_dir_native.dart` - chạy ĐẦU `main()`, trước SharedPreferences/kho khoá/CSDL, chỉ trên Windows:

- Thư mục cũ có `flutter_secure_storage.dat` VÀ thư mục mới chưa có ⇒ chép toàn bộ (kể cả `-wal`, thư mục con) sang
  thư mục mới; `flutter_secure_storage.dat` chép CUỐI ⇒ là dấu "đã xong". Mỗi tệp chép qua `*.tsumind-tmp` rồi đổi tên đè.
- Thư mục cũ GIỮ NGUYÊN làm bản dự phòng (không xoá, không sửa).
- Bị ngắt giữa chừng ⇒ lần sau chép lại (thư mục cũ không đổi, chưa có dấu xong).
- Lỗi khi chép ⇒ dừng ở `StartupErrorApp` (không có thao tác), KHÔNG chạy `bootstrap()` - tránh tạo khoá mới làm thư mục
  mới "đã dùng" và bỏ rơi dữ liệu cũ. Log chỉ in loại lỗi.

| Câu hỏi | Kết luận |
| --- | --- |
| Chép tệp DPAPI sang chỗ khác có giải mã được? | Có: `CryptProtectData` gọi không entropy, phạm vi người dùng (`flutter_secure_storage_windows_ffi.dart` dòng 430) ⇒ không gắn đường dẫn. Máy/người dùng khác vẫn không giải mã được (không đổi). |
| Có hạ mức bảo vệ lúc lưu trữ? | Không: chép nguyên bản mã hoá; không giải mã, không ghi bản rõ; thư mục đích cùng hồ sơ người dùng `%APPDATA%` (ACL như cũ). |
| Bản sao cũ còn lại có rủi ro? | Bằng đúng rủi ro trước khi nâng cấp (cùng ACL, vẫn mã hoá). Xoá dữ liệu trong app chỉ xoá thư mục mới ⇒ ghi vào ghi chú phát hành + mục "Xoá dữ liệu" của tài liệu hỗ trợ: thư mục `TsuDEV` cũ cần xoá tay nếu muốn. |
| Liên kết tượng trưng | Bỏ qua, không đi theo (không chép ra ngoài thư mục dữ liệu). |
| Đường dẫn trong log | Không in. |

## 3. Test

- `apps/app/test/legacy_dir_test.dart` (6 ca): chép đủ kể cả `-wal`/thư mục con và giữ thư mục cũ; thư mục mới đã có kho
  khoá ⇒ không đè; chạy lần hai không làm gì; bị ngắt giữa chừng ⇒ chép lại đè tệp dở; không có thư mục/kho khoá cũ;
  cùng thư mục (không phân biệt hoa thường).
- 👤/CI: bản Windows kế tiếp - cài `v26.11.2501-beta.1`, tạo dữ liệu, nâng lên bản mới ⇒ dữ liệu còn nguyên.

## 4. Phân tích cho B8 (đổi định danh `com.tsudev.qulythuchi` → `com.tsumind.qulythuchi`) - CHƯA làm

Cùng loại rủi ro, mỗi nền tảng khác nhau. B8 vẫn chờ IdP (TM5) đăng ký redirect scheme mới.

| Nền tảng | Định danh quyết định | Hệ quả khi đổi | Hướng |
| --- | --- | --- | --- |
| Windows | `CompanyName` (không dùng app ID) | Đã xử lý ở phiếu này | - |
| Linux | `APPLICATION_ID` (CMake): thư mục `~/.local/share/<id>` + thuộc tính libsecret `account=<id>.secureStorage` biên dịch cứng trong plugin | Mất khoá + CSDL | Không sandbox ⇒ chuyển được: chép thư mục như Windows + cần mã native đọc mục libsecret theo `account` cũ rồi ghi lại (plugin không cho chọn `account`) - HOẶC giữ `APPLICATION_ID` cũ (chỉ hiện trong `.desktop`/D-Bus), ghi allowlist |
| macOS | Bundle ID: app sandbox ⇒ container `~/Library/Containers/<id>`; keychain cũ (`usesDataProtectionKeychain: false`) ACL theo chữ ký | App mới KHÔNG đọc được container cũ | Chỉ khôi phục qua đồng bộ (E2EE) hoặc xuất/nhập; hoặc giữ bundle ID tới khi có Apple Developer (bản hiện tại ad-hoc, chưa notarize) |
| Android | `applicationId` = app mới trên Play | Không chuyển trên máy | Listing mới + khôi phục qua đồng bộ/xuất-nhập; giữ listing cũ (PLAN B8) |
| iOS | Chưa phát hành | Không ảnh hưởng | Đổi tự do |

⇒ Đề xuất cho chủ dự án khi mở khoá B8: đổi ID trên Android/iOS (bắt buộc cho listing mới) nhưng **cân nhắc giữ** ID
Linux/macOS cũ (định danh kỹ thuật, người dùng không thấy) để tránh mã chuyển khoá native rủi ro cho dữ liệu D3.

## 5. Kết luận

Không làm yếu bảo mật (12.4): không giải mã, không thêm nơi lưu bản rõ, không nới quyền; sửa lỗi mất dữ liệu trước khi
phát hành.
