# PHIẾU BÀN GIAO - Phiên sau: NB1b-1 rồi NB1b-2

- **Mã phiếu**: BG-0003
- **Từ**: phiên `qulythuchi-d3` (05/12/2026) - **Đến**: phiên kế của `qulythuchi` - **Trạng thái**: MỞ
- **Thay**: BG-0002 (đã xong mục 1, 6; mục 2 chuyển vào đây)

## 1. Đã xong phiên này

- PR #117 gộp (làn C, rà độc lập opus ĐẠT) + siết kiểm JSON-LD (`check-dist.mjs`).
- PR #119: bộ quy ước v13.37.0, đệm Gradle cho job Android (Maven Central 429), kiểm khói deploy sang `qulythuchi.tsumind.com`
  (host cũ nay 301), lý do loại trừ `services/sync-api` ở `docs/ARCHITECTURE.md` mục 7.
- XD-0004 xong (phiên tsudev): `rpPublicJwk` NULL; không khách mua Pro theo tài khoản ⇒ không cần cấp `.tsulic` bù.
- Phiếu rà soát D3 NB1b: `docs/security-reviews/20261205-nb1b-go-dong-bo-may-chu.md` (lập trước khi sửa mã).

## 2. Việc kế (theo thứ tự)

1. Kiểm CI `main` + Deploy production xanh sau PR #119 (CI main 992e9d5 đỏ 3 lần vì Maven 429 ⇒ chưa deploy bản PR #117).
2. **NB1b-1** (PR riêng, ADR-0025 mục 4a "bản cuối còn đồng bộ"): khi đã đăng nhập ⇒ thẻ thông báo ngừng đồng bộ ở trang Tài khoản +
   màn chính; nút "Kéo về và sao lưu" = `syncNow()` + tải mọi ảnh còn thiếu (`FileSync.download`) vào CSDL cục bộ + tạo `.qtbak`
   (`vault.createBackup`, như `_BackupCard` ở `ui/data/data_page.dart`). `.tsubak` thay `.qtbak` ở NB1c. Test máy chủ giả
   (`test/fake_sync_server.dart`). Chuỗi chỉ tiếng Việt (ADR-0021). 👤 phát hành một bản beta từ NB1b-1 trước NB1b-2.
3. **NB1b-2**: nâng `tsumind_ui` v0.14.0; `TsuLicenseStore` + `TsuProStatus` thay `EntitlementsRepository` (`lib/pro/pro_controller.dart`);
   gỡ `lib/sync/*`, `state/sync_controller.dart`, `attachments/file_sync.dart`, `ui/account`, `ui/wallets/join_wallet_page.dart` +
   phần mời của `shared_wallet_page.dart`, `ui/widgets/sign_in_buttons.dart`, màn chào đăng nhập (`ui/onboarding/onboarding.dart`),
   hộp thư email (`ui/auto_import/email_inbox_section.dart`), test liên quan (`sync_test`, `p9_shared*`, `account_page_test`,
   `qr_sign_in_test`, `loopback_login_test`, `fake_sync_server`). Bước dọn lần chạy đầu + test theo phiếu rà soát mục 2 và 4
   (KHÔNG xoá khoá ví chung; cờ `qt.nb1b.cleaned`). Có thể gộp HD-0018 (gỡ `app_en.arb`) thành PR riêng `refactor(i18n)`.
4. Còn mở: HD-0012 mục 7 (báo phiên tsumind-ui-flutter sau NB1b-2), HD-0010, HD-0018, HD9R/DP-0003, DP-0001/0004/0005, RQ1, KN5R, KN9R,
   HD3, TL2, NN1, TK1, HH1 mục 2-3. 👤 khoá công khai `.tsulic` THẬT.

## 3. Bẫy

- `duyet-pr.py --gop` bị bộ phân loại auto mode chặn `[Undermining Oversight]` ⇒ đưa chủ dự án dòng `!` (hoặc chủ dự án áp
  `ap-mau-quyen.py --ghi`, ADR-0020 mục 2.5). Hook chặn heredoc nhắc đường dẫn hook.
- `.qtbak` không gồm ảnh đính kèm (giới hạn `createBackup`).
- `sync-standards.sh` nhận `--ref vX`, không nhận đối số trần.
