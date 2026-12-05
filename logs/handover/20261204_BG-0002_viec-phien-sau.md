# PHIẾU BÀN GIAO - Phiên sau: Phase NB1b (gỡ đăng nhập/đồng bộ máy chủ, Pro ngoại tuyến)

- **Mã phiếu**: BG-0002

- **Từ**: phiên `qulythuchi-d2` (04/12/2026) - **Đến**: phiên kế của `qulythuchi` - **Trạng thái**: MỞ

## 1. Đã xong phiên này (PR #117)

- Bộ quy ước v13.36.0 (v13.37.0 đã có: "sản phẩm chỉ tiếng Việt", ADR-0021 bộ quy ước - sync ở phiên sau, gỡ EN ở bản phát hành kế).
- UT1 (dừng Linux/macOS/iOS), ADR-0025 (chủ dự án chốt bỏ máy chủ hoàn toàn), website sang `qulythuchi.tsumind.com`, `network-egress.json`,
  XK-0002 (khoá RP đã gỡ), Kế hoạch huy hiệu, vá `ws`.

## 2. Việc kế (theo thứ tự)

1. Sync bộ quy ước mới nhất; đọc ADR-0021 bộ quy ước (chỉ tiếng Việt) - gộp vào NB1b: bỏ `app_en.arb`, không dò ngôn ngữ hệ thống.
2. **Phase NB1b** (`docs/PLAN.md`): nâng `tsumind_ui` v0.14.0 (HD-0010, HD-0012), `TsuLicenseStore`/`TsuProStatus`, gỡ `lib/sync`,
   `state/sync_controller.dart`, `attachments/file_sync.dart`, `ui/account`, màn chào đăng nhập (UIF3/LG4), ghim CA; xoá khoá cục bộ cũ lần
   chạy đầu (có test). Phiếu rà soát bảo mật D3 trước khi sửa (`docs/security-reviews/`). Bản cuối còn đồng bộ: thông báo + xuất `.tsubak`.
3. 👤 cấp khoá công khai `.tsulic` thật (HD-0012) - chưa có thì dùng `TsuProStatus` từ Play trước, ghi việc 👤.
4. Phiếu còn MỞ: HD9R/DP-0003 (bản kê phiên bản + huy hiệu bản cũ, `paused: true` Linux/macOS), DP-0001, DP-0004, DP-0005, RQ1, KN5R,
   KN9R (mục 4: nhóm A/B/C trong STATE), HD3, TL2, NN1, TK1, HH1 mục 2-3 (hồ sơ BP 16946 `homepage_url` → tsumind.com).
5. NB1c: dùng `TsuLinkSyncScreen` của `tsumind_ui` v0.15.0 (PR #54 tsumind-ui-flutter, MINOR) - không tự vẽ màn đồng bộ.
6. Chờ phiên tsumind: `~/projects/tsudev/logs/handover/20261204_XD-0004_*` (NULL `rpPublicJwk`).

## 3. Bẫy

- `check-network-egress.sh` không bắt URL ghép chuỗi (AKB `LES-20261204-2132-0ef3`); site dùng hằng chuỗi đầy đủ.
- Job `Máy chủ` đỏ khi có GHSA mới cho phụ thuộc dev ⇒ ghim `overrides` trong `services/sync-api/package.json`.
