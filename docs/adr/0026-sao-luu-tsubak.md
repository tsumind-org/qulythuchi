# ADR-0026: Sao lưu và chuyển máy bằng `.tsubak` (thay `.qtbak` trên đích có FFI)

- **Trạng thái**: ĐÃ CHẤP NHẬN
- **Ngày**: 06/12/2026
- **Người quyết định**: agent-qulythuchi (chủ dự án ủy quyền chọn phương án kỹ thuật, ADR-0018 bộ quy ước), Phase NB1c-1
- **Căn cứ**: ADR-0025 mục 3 (sao lưu/chuyển máy ⇒ `.tsubak`), `LOCAL_SYNC.md` mục 9-10 (quy tắc L7), phiếu TL2, ADR-0004
  (hợp nhất LWW theo trường)

## 1. Bối cảnh

`.qtbak` (P4) là JSON chứa gói khoá tài khoản + bản ghi đã niêm phong bằng khoá chủ: chỉ khôi phục được vào máy CHƯA có
tài khoản, không gồm ảnh, không phải định dạng mở. Bỏ máy chủ (ADR-0025) khiến tệp sao lưu là đường duy nhất để chuyển máy
khi chưa có đồng bộ LAN. Bộ quy ước yêu cầu `.tsubak` (zip + bản kê + mã hoá Argon2id/secretstream) qua thư viện chung
`tsulink`, không tự viết mật mã.

## 2. Quyết định

1. Đích có FFI (Android, Windows, Linux, macOS, iOS) sao lưu bằng `.tsubak` qua `tsulink` (ghim commit của thẻ - v0.12.0 lúc chấp nhận, v0.13.1 từ 08/12/2026 vá cargokit LO-0021).
   Mã app `qulythuchi`, lược đồ bên trong `1` (`TsubakLayout` trong `packages/core`):
   - `records.jsonl`: mỗi dòng là bản rõ chuẩn tắc của một `SyncRecord` (`toBytes`), kể cả bia mộ và HLC từng trường, sắp
     theo id.
   - `giao-dich.csv`: bảng giao dịch (định dạng mở, chỉ để đọc - nhập không dùng).
   - `anh/<id>.jpg`: ảnh đính kèm gốc (đã làm sạch EXIF lúc thêm).
2. **Mã hoá bắt buộc** (D3): không có lựa chọn tắt. Mật khẩu sao lưu do người dùng đặt (nhập hai lần, tối thiểu theo
   `tsulink`), độc lập với mật khẩu mã hoá kho - tệp mở được trên máy mới đã có kho khác.
3. **Nhập = hợp nhất** vào kho đang mở bằng đúng quy tắc đồng bộ (LWW theo trường, ADR-0004): nhập lại lũy đẳng, bản sửa
   mới hơn trên máy giữ nguyên, dữ liệu riêng của máy không bị xoá (trừ bia mộ mới hơn trong tệp). Ví chưa có khoá ⇒ tạo khoá
   ví mới trên máy. Cùng id khác kiểu/ví ⇒ bỏ qua bản ghi đó. Ảnh chỉ ghi khi máy chưa có, khớp kích thước bản ghi; niêm
   phong lại bằng khoá tệp trong bản ghi (ADR-0017). Toàn bộ trong một giao tác SQLite.
4. Máy mới: tạo kho trước, rồi nhập ở Dữ liệu › Nhập bản sao lưu (màn chào chọn `.tsubak` thì hướng dẫn như vậy).
5. **Web giữ `.qtbak`** (`tsulink` là FFI). Khôi phục `.qtbak` vào máy chưa có kho vẫn giữ trên mọi đích - người dùng đã
   "Kéo về và sao lưu" ở bản NB1b-1 phải mở được tệp của mình.
6. Lược đồ đổi ⇒ tăng `TsubakLayout.schemaVersion`; app gặp lược đồ lớn hơn báo cập nhật app, không nhập dở.

## 3. Hệ quả

- Bản rõ toàn bộ sổ + ảnh nằm trong bộ nhớ khi xuất/nhập (tệp tạm trên đĩa chỉ là bản đã mã hoá, xoá ngay). Sổ rất nhiều
  ảnh trên máy yếu có thể tốn RAM; khi `tsulink` ≥ 0.13.0 có nguồn/đích luồng trong ràng buộc Dart thì chuyển ảnh sang luồng.
- APK/gói cài nặng thêm thư viện Rust (~4-5 MB mỗi ABI) - ghi vào điểm lệch B.4 khi đo trên thẻ phát hành.
- Máy dựng cần `rustup` (cargokit). Runner GitHub có sẵn.
- Tệp `.tsubak` chứa bản rõ bên trong lớp mã hoá của `tsulink`: an toàn phụ thuộc mật khẩu sao lưu (Argon2id ≥ 64 MiB làm
  chậm dò). Ghi trong THREAT_MODEL T35.
