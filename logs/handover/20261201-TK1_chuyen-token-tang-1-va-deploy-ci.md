# PHIẾU BÀN GIAO - TK1: chuyển token Cloudflare sang tầng 1 + deploy production qua CI (CHỜ ADR-0003)

- **Mã phiếu**: 20261201-TK1
- **Từ**: phiên `tsugamelabs/tsudev-game-kit` (tsudev-game-kit-3a), theo hướng chủ dự án chốt 01/12/2026 - **Đến**: phiên repo `qulythuchi`
- **Thời điểm**: 01/12/2026
- **Trạng thái**: MỞ - **LÀM ĐƯỢC NGAY**: ADR-0003 ĐÃ CHẤP NHẬN 02/12/2026 (chủ dự án merge PR #134, bộ quy ước v10.11.0). Kèm HT1: báo phiên điều phối tên tệp + hạn + tên dashboard của token mới để ghi sổ hạn (12.6 điểm 4).
- **Nhánh git**: chưa tạo

## 1. Bối cảnh

ADR-0003 (nháp: `~/projects/tsudev-standards/tsudev-standards/logs/handover/20261201-TK1_*.md` mục 4) thay quy tắc "mỗi dự án
một token" (30/11/2026): Cloudflare Pages/Workers/D1 chỉ cấp quyền theo cả account ⇒ token riêng dự án không cô lập được gì
mà nhân số token phải xoay. Repo này đang đọc `~/.config/tsumind/qulythuchi-cloudflare.env` (`scripts/deploy.sh`).

## 2. Việc cần làm (sau khi ADR chấp nhận)

- [ ] Xếp tầng cho token hiện dùng: chỉ Pages/Workers/D1 ⇒ tầng 1 `~/.config/tsumind/cloudflare-tsumind-<nhom-quyen>.env`;
      có R2 theo bucket/zone riêng/dữ liệu cá nhân production ⇒ GIỮ tầng 2 (ghi lý do vào phiếu).
- [ ] `scripts/deploy.sh`: thứ tự đọc = tệp dự án (tầng 2, nếu còn lý do) → tệp tầng 1; giữ ghim `CLOUDFLARE_ACCOUNT_ID` + bước `--kiem`
      chỉ đọc báo lỗi khi account của token khác giá trị ghim. Không in giá trị token.
- [ ] Đích tầng 0: workflow deploy production trong GitHub Actions (`environment: production`, protection rules, Environment
      secret, action ghim SHA); deploy từ máy chỉ còn cho xem trước/khẩn cấp. Ghi ADR repo nếu đổi luồng phát hành.
- [ ] Kiểm chứng deploy chạy với token mới ⇒ báo phiên điều phối để thu hồi `~/.config/tsumind/qulythuchi-cloudflare.env` (agent KHÔNG tự thu hồi/xoay).

## 5. Cảnh báo

- Không gộp khoá ký phát hành (updater, keystore, code signing) vào bất kỳ tầng nào.
- Kiểm kê chỉ bằng `python3 ~/.claude/hooks/noleak-inspect.py <tệp>`.
