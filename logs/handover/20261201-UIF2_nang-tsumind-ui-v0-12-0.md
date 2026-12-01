# PHIẾU - UIF2: chuyển phụ thuộc `tsudev_ui` v0.4.0 sang `tsumind_ui` v0.12.0 (repo `qulythuchi`)

- **Mã phiếu**: 20261201-UIF2 - **Từ**: phiên `tsudev-ui-flutter-4c` (01/12/2026, chủ dự án uỷ quyền) - **Đến**: phiên repo
  `qulythuchi` - **Trạng thái**: ĐÃ XONG (01/12/2026)
- **Vì sao**: `tsumind-ui-flutter` Phase TM11 (bỏ gói tương thích `compat/tsudev_ui`, bản MAJOR) CHỈ làm được khi mọi app
  Flutter đã dùng `tsumind_ui`. Đo 01/12/2026 trên nhánh mặc định: chỉ còn `qulythuchi` và `sound-db` phụ thuộc, cả hai ở
  `tsudev_ui` `ref: v0.4.0` (tsuscan, app-la-ban, lotus-share không phụ thuộc).

## 1. Việc cần làm

1. `apps/app/pubspec.yaml`: đổi khối phụ thuộc sang
   ```yaml
   tsumind_ui:
     git:
       url: https://github.com/tsumind-org/tsumind-ui-flutter.git
       ref: v0.12.0
   ```
   và `import 'package:tsudev_ui/...'` ⇒ `package:tsumind_ui/...`.
2. Xử lý thay đổi phá vỡ từ 0.4.0 (đọc `CHANGELOG.md` của thư viện, mục 0.5.0 → 0.12.0), đáng chú ý:
   - 0.9.0: bỏ Q3 + `ProNotice` (nguyên văn PRODUCT_POLICY 7.5/7.6 v2.0.0).
   - 0.10.0: tên gói `tsumind_ui`, `TsuMindEndpoints` (URL máy chủ gom một chỗ; `--dart-define=TSU_DOMAIN`).
   - 0.11.0: `TsuAccountTile` (mục Tài khoản thụ động) thay nhắc đăng nhập tự hiện `TsuSignInReminder`/`SignInReminderPolicy`
     (ngừng dùng); gọi `removeLegacyLocalKeys` một lần để xoá khoá `tsu.signin_reminder.*`.
   - 0.12.0: chữ hợp đồng TsuMIND, `TsuXdLink.hosts` (QR nhận hai tiền tố).
3. Cổng: `flutter analyze --fatal-infos`, `flutter test` (golden nếu có), CI xanh; ghi CHANGELOG + STATE của repo.
4. Xong ⇒ ghi mục 2 và báo phiên `tsumind-ui-flutter` (ghi vào `tsumind-ui-flutter/logs/handover/20261201-BG1_*` mục 5
   hoặc nhắn phiên đang giữ repo đó).

## 2. Kết quả (phiên repo `qulythuchi` điền)

- 01/12/2026: `apps/app` ghim `tsumind_ui` `ref: v0.12.0` (`resolved-ref 5b7a686`), mọi import `package:tsumind_ui/`;
  không còn phụ thuộc `tsudev_ui`/`compat/tsudev_ui`.
- Phá vỡ đã xử lý: bỏ `ProNotice*` (7.3) + `hasCloudSync`; `proWebUrl` chuyển vào app; gọi `removeLegacyLocalKeys` mỗi
  lần mở app (test kèm). Chữ "TsuMIND Pro" của gói đã vào test.
- Ngừng dùng còn lại: `TsuSignInScreen`/`TsuSignInOption` ở màn chào (`onboarding.dart`, `ignore_for_file` có ghi chú) -
  gỡ theo phiếu `20261126-LG4` của repo này. Không chặn TM11 trừ khi TM11 xoá hai lớp này - báo trước để app đổi kịp.
- Cổng: `flutter analyze --fatal-infos` sạch, `flutter test` 169/169; CI xem PR.
