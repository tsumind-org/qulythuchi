# PHIẾU RÀ SOÁT BẢO MẬT - NB1c-2a: đồng bộ mạng nội bộ qua `tsulink` (ADR-0027)

> Mẫu: `.standards/docs/templates/SECURITY_REVIEW.md`. AGENTS.md B.1: dữ liệu D3, đụng đồng bộ + quyền mạng Android.

- **PR / nhánh**: `feat/nb1c-2a-dong-bo-lan`
- **Người thực hiện**: agent-qulythuchi - **Người rà soát**: subagent opus rà độc lập (làn C, ADR-0024) + chủ dự án hậu kiểm
- **Ngày**: 08/12/2026

## 1. Thay đổi này đụng vào đâu

- [x] Xác thực hoặc quản lý phiên - ghép đôi thiết bị (QR một lần / so 6 số), danh tính thiết bị mTLS - đều do `tsulink`.
- [x] Phân quyền - mọi máy đã ghép đôi đọc được TOÀN BỘ sổ (tsulink gửi toàn kho) ⇒ phạm vi chỉ máy của chính người dùng.
- [ ] Tải tệp lên hoặc phục vụ tệp - ảnh chưa đi qua LAN (NB1c-2c).
- [ ] Truy vấn CSDL có dữ liệu do người dùng nhập (chỉ tham số hoá qua `RecordStore`; trạng thái cầu nối ở `meta`)
- [ ] Hiển thị nội dung HTML
- [x] Gọi ra mạng - CHỈ mạng nội bộ (E4, `network-egress.json` `local_network: true`); Android bật lại `INTERNET`.
- [x] Xử lý dữ liệu D3 - toàn bộ sổ ở dạng bản rõ chuẩn tắc trong kho `tsulink` (mã hoá) và trên đường truyền (mTLS).

## 2. Phân loại dữ liệu

| Dữ liệu chạm tới | Mức | Đã mã hóa khi truyền | Đã mã hóa khi lưu | Thời hạn lưu |
| --- | --- | --- | --- | --- |
| Bản ghi sổ trong kho `LinkNode` (`<app support>/tsulink`) | D3 | mTLS 1.3 ghim vân tay (`tsulink`) | `openEncrypted` (ADR-0007 tsulink), khoá 32 byte trong kho khoá hệ điều hành | Tới khi "Xoá toàn bộ dữ liệu" |
| Danh tính thiết bị (chứng thư + PKCS#8) | D3 | Không truyền khoá riêng | Kho khoá hệ điều hành (`qt.lan.identity`) | Như trên |
| Trạng thái cầu nối (con trỏ + băm 128 bit) | D2 | - | Bảng `meta` của CSDL SQLCipher | Như trên |
| Tên máy (bí danh) | D2 | Quảng bá mDNS trong LAN khi màn mở | - | Chỉ khi màn mở |

## 3. Đối chiếu OWASP

| Rủi ro | Có liên quan | Biện pháp đã áp dụng |
| --- | --- | --- |
| A01 Phân quyền | Có | Chỉ máy đã ghép đôi (vân tay ghim) mới nối được; màn ghi rõ "chỉ ghép đôi máy của chính bạn"; ví chung với người khác hoãn (NB1c-2b) tới khi `tsulink` lọc phía gửi. |
| A02 Mật mã | Có | Không tự viết mật mã/giao thức (L7): vận chuyển, ghép đôi, kho mã hoá là `tsulink` v0.13.1 ghim commit. Băm SHA-256 cắt 128 bit chỉ dùng phát hiện thay đổi, không làm bảo mật. |
| A03 Dữ liệu độc | Có | Giá trị nhận: > 256 KiB (tính theo BYTE UTF-8) / JSON hỏng / khoá ≠ `id` / cùng `id` khác danh tính ⇒ bỏ, đếm `rejected`; `SyncRecord.fromBytes` kiểm khuôn, cấm số thực; bảng khác `r` bị bỏ. |
| A04 Thiết kế | Có | Hợp nhất = cùng luật `.tsubak` (LWW theo trường, một giao tác, không đè hàng niêm phong không mở được). HLC > giờ máy + 5 phút ⇒ bỏ TRƯỚC khi ghi (`HlcClock.accepts`), báo người dùng, và KHÔNG ghi ngược bản máy này đè lên giá trị đó trong kho. |
| A05 Cấu hình | Có | L4: kho + cổng + `MulticastLock` chỉ mở khi màn hiện; app vào nền ⇒ màn đóng cổng, cầu nối chờ lượt kéo dở xong rồi mới đóng kho. Android gỡ 3 thành phần `datatransport` (ML Kit) bằng `tools:node="remove"`. |
| A09 Ghi log | Có | Không log dữ liệu/thông điệp lỗi thô; giao diện chỉ hiện số đếm. |
| A10 SSRF / mạng | Có | `tsulink` từ chối địa chỉ công cộng; app không mở kết nối nào khác. Đo proxy trên máy thật mỗi bản phát hành (PLAN Phase PC1). |

## 4. Ca kiểm (`apps/app/test/nb1c_lan_test.dart`, kho giả mô phỏng hợp đồng `LinkNode`)

1. Máy mới nhận đủ ví + giao dịch; máy nhận ghi tiếp được; lượt lặp lại = 0 thay đổi, 0 ghi ngược.
2. Hai máy sửa hai trường khác nhau ngoại tuyến ⇒ hội tụ, giữ cả hai, bản rõ chuẩn tắc trùng từng byte.
3. Xoá ở máy này + sửa ở máy kia ⇒ hai máy cùng kết quả.
4. Giá trị hỏng / khoá khác `id` / HLC vượt giờ / bảng khác ⇒ bỏ, không ghi, không ném.
5. HLC vượt giờ ⇒ không ghi ngược đè giá trị máy kia trong kho; giá trị > trần tính theo byte ⇒ bỏ.
6. Trạng thái cầu nối hỏng ⇒ soi gương lại, kết quả như cũ (lũy đẳng).
7. `BridgedLinkController`: đẩy trước khi mở cổng, kéo sau phiên máy kia nối tới; đóng rồi mở lại (app vào nền) vẫn kéo.

Mật mã/ghép đôi/từ chối địa chỉ công cộng: test ở repo `tsulink` (LOCAL_SYNC mục 10). Hai máy thật cùng LAN: 👤 kiểm trước
phát hành (PLAN Phase NB1c nghiệm thu).

## 5. Rủi ro còn lại

- Kho `tsulink` giữ bản rõ sổ (trong kho mã hoá) ⇒ dung lượng gấp đôi; cùng mức bảo vệ với SQLCipher.
- Bản Android có lại `INTERNET`: thư viện lén dùng mạng không bị hệ điều hành chặn ⇒ rào chắn là cổng `check-network-egress.sh`
  + đo proxy mỗi bản phát hành.
- Sửa đồng thời hai trường cần hai vòng phiên (màn tự chạy vòng hai khi có ghi ngược).
- Máy đã ghép đôi rồi bị mất: người dùng gỡ thiết bị trong màn; dữ liệu đã đồng bộ trước đó vẫn ở máy mất (như mọi bản sao).

## 6. Kết luận rà độc lập

(điền sau khi subagent opus rà)
