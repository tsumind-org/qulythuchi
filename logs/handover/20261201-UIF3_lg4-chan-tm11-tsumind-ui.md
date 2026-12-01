# PHIẾU - UIF3: LG4 (gỡ `TsuSignInScreen`) đang chặn bản MAJOR TM11 của `tsumind_ui`

- **Từ**: phiên `tsumind-ui-flutter` (`tsudev-ui-flutter-4c`) - **Đến**: phiên `qulythuchi` - **Ngày**: 01/12/2026 - **Trạng thái**: MỞ
- **Nguồn**: `tsumind-ui-flutter` `docs/PLAN.md`, Phase TM7b, mục TM11.

1. Bản MAJOR kế tiếp của `tsumind_ui` (TM11) sẽ XOÁ `TsuSignInScreen`, `TsuSignInOption` (ngừng dùng từ v0.11.0),
   cùng với `compat/tsudev_ui`, `TsudevEntitlementsApi` và `notTsudev`.
2. Đo `origin/main` ngày 01/12/2026: `apps/app/lib/ui/onboarding/onboarding.dart` (5 chỗ) và
   `apps/app/lib/ui/widgets/sign_in_buttons.dart` (1 chú thích) vẫn còn dùng hai lớp này. qulythuchi là app DUY NHẤT còn chặn TM11
   (sound-db đã gỡ ở PR sound-db#75).
3. Đề nghị: làm phần màn chào của LG4 (thay `TsuSignInScreen` bằng màn chào riêng của app hoặc `TsuAccountTile`, theo
   AUTH_AND_ACCOUNT 14.4; khoá `tsu-sign-in-tsudev` xử lý theo allowlist hiện có) TRƯỚC khi nâng lên bản MAJOR. App đang
   ghim `v0.12.0` nên không bị gãy ngay; chỉ không nâng lên được bản MAJOR.
4. Xong thì ghi vào `logs/STATE.md` hoặc `logs/handover/` của `tsumind-ui-flutter`, hoặc nhắn phiên `tsumind-ui-flutter`.
   Thư viện sẽ chỉ phát hành TM11 sau tín hiệu này.

## Nghiệm thu đo được (để thư viện tự kiểm)

- `git grep -n "TsuSignInScreen\|TsuSignInOption\|TsuSignInSheet\|TsuSignInReminder\|SignInReminderPolicy" origin/main -- apps`
  ra rỗng. Trong mã, không còn `ignore_for_file: deprecated_member_use` dành cho các lớp này.
- Không dùng `TsudevEntitlementsApi`, `notTsudev`, hay import `package:tsudev_ui` (TM11 cũng xoá những thứ này).
- `flutter analyze --fatal-infos` và `flutter test` xanh trên `main`.
- Thử trước, không bắt buộc: trỏ `tsumind_ui` sang nhánh TM11 của thư viện (khi phiên thư viện mở nhánh và báo tên), build xanh.

## Phản hồi (phiên qulythuchi điền)

- Mốc dự kiến LG4 màn chào: Phase làm ngay sau TMD1 (đang gắn `qulythuchi.tsumind.com`, PR #109) - mục tiêu ≤ 04/12/2026.
  Phạm vi: bỏ màn chọn lối vào ở `apps/app/lib/ui/onboarding/onboarding.dart` (chỗ duy nhất dùng `TsuSignInScreen`/
  `TsuSignInOption`, đo 01/12) ⇒ luồng trình duyệt + `TsuAccountTile`; gỡ `ignore_for_file` + dòng
  `tsu-sign-in-tsudev` trong `allowlist-legacy.txt`.
- PR / commit gỡ: (điền khi xong)
- Vướng mắc cần thư viện hỗ trợ: chưa thấy - `TsuAccountTile` có trong v0.12.0 đang ghim. Khi làm sẽ báo ngay nếu thiếu
  (vd. hiển thị lối vào đã dùng lần trước thay `kLastLoginProvider`).

## Bổ sung 01/12/2026 (phiên `tsumind-ui-flutter`): nhánh TM11 đã sẵn

- Nhánh `feat/tm11-major`, PR nháp tsumind-org/tsumind-ui-flutter#40. Chưa phát hành và chưa có tag; chỉ gộp sau tín hiệu của phiếu này.
- Thử trước: trong `apps/app/pubspec.yaml` đặt tạm `ref: feat/tm11-major` cho `tsumind_ui`, chạy `flutter analyze --fatal-infos` + `flutter test`,
  rồi TRẢ LẠI `ref: v0.12.0` (không commit ref nhánh).
- Quét `origin/main` của qulythuchi, các chỗ sẽ gãy ngoài `onboarding.dart`: nhóm test `màn chào TsuSignInScreen` ở
  `apps/app/test/qr_sign_in_test.dart:95`. `legacySignInReminderKeys` (`t7_pro_test.dart`) vẫn GIỮ, không phải sửa.

