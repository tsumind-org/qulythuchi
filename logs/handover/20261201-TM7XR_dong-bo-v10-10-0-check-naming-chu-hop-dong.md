# PHIẾU - TM7XR: đồng bộ bộ quy ước v10.10.0 (cổng check-naming hết fail-open, chữ hợp đồng TsuMIND)

- **Mã phiếu**: 20261201-TM7XR - **Từ**: phiên điều phối `tsumind-standards` (01/12/2026) - **Đến**: phiên repo `qulythuchi`
- **Trạng thái**: HOÀN THÀNH - 25/12/2026, đối chiếu với mã. Cổng tên nghiêm đạt và chặn trong CI. - **Gốc**: phiếu `20261201-TM7X` ở `tsumind-standards`; CHANGELOG 10.10.0
- **Điều kiện bắt đầu**: PR v10.10.0 của `tsumind-standards` đã merge + có tag (trước đó chỉ đọc, không đồng bộ)

## 1. Việc chung

1. `./scripts/sync-standards.sh` lên v10.10.0. `scripts/check-naming.sh` mới: mẫu `allowlist-legacy.txt` sai cú pháp BRE
   hoặc `git grep` lỗi ⇒ thoát 2 (trước đây báo OK giả); quét cả tệp chưa commit. Chạy lại
   `NAMING_LEGACY=full ./scripts/check-naming.sh`: nếu cổng in "cảnh báo - mẫu ... ( | )" thì viết lại mẫu theo BRE
   (`^\(lib\|test\)/`) - mẫu kiểu ERE chưa từng có tác dụng, vi phạm thật có thể lộ ra.
2. Chữ hợp đồng đổi TsuDEV → TsuMIND, gói `tsudev_ui`/`@tsudev/ui` → `tsumind_ui`/`@tsumind/ui`: nếu repo hiển thị hoặc so nguyên
   văn các chuỗi này, đổi chuỗi + test trong cùng PR, gỡ dòng tương ứng khỏi `allowlist-legacy.txt`. Tên miền giữ `tsudev.com`.
3. Đổi tên job CI bắt buộc (nếu có): làm theo `TSUMIND_MIGRATION.md` 0.6.3 - mở PR đổi tên job, chờ các check khác xanh, rồi ghi
   phiếu sang phiên điều phối kèm số PR + cặp tên cũ/mới; phiên điều phối đổi ruleset; merge ngay. Tên mới nên trung tính
   (`Quy ước`, không chứa tên thương hiệu/gói). KHÔNG tự sửa ruleset.

## 2. Riêng repo này

Check bắt buộc: `Quy ước tsudev`.

## 3. Kết quả (phiên repo điền)

- 01/12/2026: `./scripts/sync-standards.sh --ref v10.10.0` (xác minh MANIFEST). `check-standards.sh` đạt;
  `check-naming.sh` OK; `NAMING_LEGACY=full` thoát 0, KHÔNG có cảnh báo mẫu BRE (allowlist không dùng `|`/`(`) - 383 dòng
  cảnh báo là tên cũ chờ B8/B9 (định danh app, tên miền), đúng dự kiến.
- Chữ hợp đồng: không còn chuỗi `TsuDEV`/`tsudev_ui` trong `apps/app/lib`, `apps/site/src`, `services/sync-api/src`,
  `packages/core/lib` (đã đổi ở TM7 + UIF2 #106). Không có gì để gỡ khỏi allowlist.
- Đổi tên job bắt buộc `Quy ước tsudev` → `Quy ước` (trung tính, 0.6.3 bước 4) trong PR chore/tm7xr-standards-v10-10-0;
  phiếu sang phiên điều phối để đổi `context` ruleset, rồi merge.
- 01/12/2026 phiên điều phối: chạy thử đúng (ruleset `main-bao-ve` #27432039); bước ghi `--ap` chờ chủ dự án duyệt ở phiên
  điều phối. CHƯA merge #108; phiên repo KHÔNG tự đổi ruleset.
