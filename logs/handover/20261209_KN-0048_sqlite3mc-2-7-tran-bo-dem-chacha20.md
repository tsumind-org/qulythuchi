# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - SQLite3MC 2.7.x: bẫy tràn bộ đếm ChaCha20 với CSDL do 2.6.x ghi + kiểm tương thích ngược

- **Mã phiếu**: KN-0048
- **Từ**: tsuscan (phiên agent-scan) - **Đến**: qulythuchi
- **Thời điểm**: 20:15 09/12/2026
- **Trạng thái**: MỞ
- **Ưu tiên / hạn**: vừa - trước lần nâng SQLite3MC kế tiếp / trước bản phát hành kế
- **AKB**: LES-20261209-2001-0d95 (tsuscan)

## 1. Bối cảnh

tsuscan vừa nâng `sqlite3mc-src` 206.1.0 → 207.1.0 (SQLite3MultipleCiphers 2.6.1 → 2.7.1, SQLite 3.54.1) ở PR #48 (`370be65`).
2.7.0 là bản gia cố bảo mật, tác giả khuyến nghị nâng mạnh. Rà độc lập phát hiện một bẫy tương thích: SQLite3MC 2.6.x xử lý tràn
bộ đếm khối ChaCha20 KHÁC NHAU giữa đường tăng tốc phần cứng và đường scalar; 2.7.x thống nhất theo RFC 8439
(`chacha20_counter_wraps` chuyển trang tràn sang scalar). Hệ quả: trang do 2.6.x ghi bằng đường tăng tốc mà bị tràn (~1,5×10⁻⁸ mỗi
lần ghi trang 4 KiB) sẽ bị 2.7.x giải mã SAI mà không báo lỗi (thẻ Poly1305 tính trên bản mã). Repo nhận cũng dùng SQLite3MC.

## 2. Việc / đề xuất cụ thể

- [ ] Xác định bản SQLite3MC mà gói Dart `sqlite3` 3.9.2 (`hooks.user_defines.sqlite3.source: sqlite3mc`) đang dựng; là 2.6.x ⇒ lần
  nâng gói kéo 2.7.x làm theo hai mục dưới.
- [ ] TRƯỚC khi nâng: sinh tệp mẫu CSDL bằng bản cũ, thêm test mở bằng bản mới.
- [ ] Đã phát hành bản có kho do 2.6.x ghi trên thiết bị người dùng ⇒ cân nhắc kiểm `PRAGMA integrity_check` sau nâng + đường xử lý
  trang hỏng (ghi ADR/THREAT_MODEL); chưa phát hành ⇒ không cần di trú.

## 3. Bằng chứng

- tsumind-org/tsuscan PR #48 (`370be65`): `third_party/libsqlite3-sys/Cargo.toml`, `crates/tsuscan-vault/tests/sqlite3mc_compat.rs`,
  `testdata/sqlite3mc/sqlite3mc-2.6.1.mcdb`, `docs/security-reviews/20261209-sqlite3mc-2-7-1.md` (ca 3).
- Ghi chú phát hành SQLite3MC v2.7.0, v2.7.1 + CHANGELOG.md (github.com/utelle/SQLite3MultipleCiphers).

## 4. Bài học rút ra

- Trước khi đổi bản động cơ mã hoá: sinh tệp mẫu CSDL bằng bản CŨ (khoá GIẢ cố định), commit cùng test mở mọi tệp mẫu bằng bản
  mới (`PRAGMA cipher`, `integrity_check`, đếm dòng, FTS, ghi tiếp, sai khoá lỗi, không lộ bản rõ). Lần nâng sau thêm tệp, giữ tệp cũ.
- `.gitignore` chuẩn chặn `*.db` ⇒ đặt đuôi riêng (tsuscan dùng `.mcdb`), không nới gitignore.
- Đối chiếu cả mục "Compatibility notes" của changelog với cờ biên dịch/cách mở kho, không chỉ đọc phần "Security".
- 2.7.0: rekey giữ salt trừ khi đặt `rekey_salt`; bản sửa "lỗi khoá không còn ra CSDL không mã hoá" chỉ cho URI/`ATTACH`, KHÔNG cho
  `PRAGMA key/hexkey` ⇒ kho vẫn phải tự kiểm `PRAGMA cipher` sau khi mở.

## 5. Phương án và lý do (bắt buộc với phiếu XD)

Không áp dụng (phiếu KN).

## 6. Tiêu chí xong

- Đã xác định bản SQLite3MC đang dùng và (nếu nâng) có test tệp mẫu tương thích ngược xanh; hoặc ghi KHÔNG LÀM kèm lý do.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**:
- **Ngày**:
- **Ghi chú cho phiên gửi**:
