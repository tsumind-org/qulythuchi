# ADR-0027: Đồng bộ mạng nội bộ qua `tsulink` - sổ ↔ kho `LinkNode`, quyền mạng Android

- **Trạng thái**: ĐÃ CHẤP NHẬN
- **Ngày**: 08/12/2026
- **Người quyết định**: agent-qulythuchi (chủ dự án ủy quyền chọn phương án kỹ thuật, ADR-0018 bộ quy ước); chủ dự án CHỐT
  08/12/2026 phần quyền mạng Android ("Bật lại + chặn ML Kit")
- **Căn cứ**: ADR-0025 (dữ liệu chỉ ở thiết bị, E4), ADR-0026 (bản rõ chuẩn tắc `SyncRecord`), ADR-0004 (LWW theo trường),
  `LOCAL_SYNC.md` v1.2.0 (L1-L7, mục 10), `tsulink` ADR-0004/0007/0008, `tsumind_ui` v0.17.0 (màn "Đồng bộ thiết bị")

## 1. Bối cảnh

Bỏ máy chủ (ADR-0025) ⇒ nhiều thiết bị của cùng một người đồng bộ trực tiếp trong mạng nội bộ qua thư viện chung `tsulink`
(mTLS ghim vân tay, ghép đôi QR/so mã số, từ chối địa chỉ công cộng). `tsulink` có kho riêng (`LinkNode`: bảng LWW theo HLC
của nó + nhật ký `seq`), còn sổ có mô hình riêng (`SyncRecord`, LWW theo TRƯỜNG bằng HLC của sổ, niêm phong theo khoá ví).
Hai ràng buộc phát hiện khi thiết kế:

- `tsulink` (0.13.1) GỬI toàn bộ kho cho mọi thiết bị đã ghép đôi; quyền theo thiết bị (ADR-0008 của tsulink) chỉ giới hạn
  phía NHẬN. Ghép đôi với máy của người khác = trao toàn bộ sổ.
- Android không cho mở socket (kể cả mạng nội bộ) khi thiếu `INTERNET`; NB1b-3 đã gỡ quyền này, một phần để chặn ML Kit gửi
  số liệu sử dụng qua `datatransport`.

## 2. Quyết định

1. **Phạm vi NB1c-2a**: đồng bộ giữa các máy CỦA CÙNG MỘT NGƯỜI. Màn nói rõ "chỉ ghép đôi máy của chính bạn". **Ví chung
   với người khác (NB1c-2b) hoãn** tới khi `tsulink` lọc được dữ liệu GỬI theo thiết bị (phiếu `XD` gửi repo tsulink).
2. **Ánh xạ**: mỗi `SyncRecord` = một khoá `<id>` trong bảng `r` của `LinkNode`; giá trị = `SyncRecord.toBytes()` (bản rõ
   chuẩn tắc kèm HLC từng trường, như `records.jsonl` của `.tsubak`). Kho `LinkNode` mở bằng `openEncrypted` (ADR-0007 của
   tsulink); khoá kho 32 byte + danh tính thiết bị (chứng thư + PKCS#8) trong kho khoá hệ điều hành (`KeyStorage`, khoá
   `qt.lan.storekey`, `qt.lan.identity`); thư mục `<app support>/tsulink`. Lược đồ trao đổi `lanSchemaVersion = 1` (L5).
3. **Cầu nối `LanBridge`** (`apps/app/lib/lan/lan_bridge.dart`):
   - `push`: ghi vào kho mọi bản ghi có băm (SHA-256 cắt 128 bit của bản rõ chuẩn tắc) khác lần soi gương trước.
   - `pull`: đọc `changesAfter(con trỏ)`, bỏ giá trị máy này đã soi gương, giá trị quá 256 KiB, hỏng, khoá ≠ `id`; hợp nhất
     bằng `LedgerRepository.mergeFromPeer` (cùng luật `importRecords`: LWW theo trường, một giao tác, không đè hàng niêm
     phong không mở được). Bản hợp nhất khác giá trị trong kho ⇒ ghi lại ⇒ lượt sau máy kia nhận phần của máy này. LWW
     theo trường giao hoán/kết hợp/lũy đẳng nên hai máy hội tụ. Mỗi lần bấm đồng bộ chạy HAI vòng phiên: máy đầu nghe ghi
     ngược vào kho của nó mà máy chủ động không thấy được, vòng hai mang bản hợp nhất về (cố gắng tốt nhất: máy kia ghi
     ngược chậm hơn vòng hai thì lần bấm sau mới đủ, không mất dữ liệu). Hàng chờ có trần 10 000 id.
   - Bản ghi HOÃN (HLC vượt trần, hoặc bản ghi/ví trên máy chưa mở được) vào hàng chờ trong trạng thái; mỗi lượt kéo đọc lại
     giá trị hiện tại của chúng trong kho (`LinkNode.read`) trước - con trỏ đã vượt qua nên không có hàng chờ là mất. Không ghi
     ngược đè lên giá trị bị hoãn. Bỏ VĨNH VIỄN (cùng `id` khác danh tính, ảnh đổi khoá/cỡ): không ghi ngược (tránh hai máy
     ghi qua ghi lại mãi). Lô đọc nhật ký 64 thay đổi (mỗi thay đổi nạp vào bộ nhớ trước khi lọc trần cỡ).
   - Trạng thái (con trỏ + băm + hàng chờ) nằm trong bảng `meta` của CSDL mã hoá; hỏng ⇒ soi gương lại từ đầu (lũy đẳng).
     Kho `tsulink` vừa tạo (lần đầu/thư mục mất) ⇒ đặt lại trạng thái; sổ chưa từng soi gương mà kho còn ⇒ kho của sổ trước,
     xoá trước khi mở. Sổ bị khoá ⇒ mọi thao tác của cầu nối ném lỗi (không lưu con trỏ), màn đóng cổng ngay.
4. **Đồng hồ**: đường nhận LAN dùng `HlcClock.receive` (trần 5 phút), KHÔNG `absorb`. Bản ghi vượt trần bị lọc TRƯỚC khi ghi
   (`HlcClock.accepts`) và đếm `clockAhead` ⇒ giao diện báo "ngày giờ hai máy lệch nhau" thay vì từ chối im lặng. `tsulink`
   còn tự từ chối phiên lệch đồng hồ > 1 giờ (mã 18).
5. **Giao diện**: màn `TsuLinkSyncScreen` của `tsumind_ui` + `LinkNodeController` của `tsumind_ui_link`, bọc bởi
   `BridgedLinkController`: đẩy trước `open`/`sync`, kéo sau mỗi phiên (kể cả phiên máy kia chủ động nối tới, qua `changes`),
   tuần tự; đóng cầu nối chờ lượt dở xong rồi mới giải phóng kho, mở lại (app quay về tiền cảnh) đăng ký nghe lại. L4: kho
   và cổng chỉ mở khi màn hiện; Android giữ `MulticastLock` chỉ khi màn mở VÀ app ở tiền cảnh. Bí danh quảng bá mDNS là tên
   chung theo hệ điều hành ("Máy tính Windows"...), không dùng tên máy (thường chứa tên thật). Lối vào: thẻ "Đồng bộ thiết
   bị" ở trang Dữ liệu (máy có FFI; web không có).
6. **Android**: bật lại `INTERNET`, thêm `ACCESS_WIFI_STATE`, `CHANGE_WIFI_MULTICAST_STATE`; gỡ ba thành phần
   `datatransport` (`TransportBackendDiscovery`, `JobInfoSchedulerService`, `AlarmManagerSchedulerBroadcastReceiver`) bằng
   `tools:node="remove"` ⇒ ML Kit không còn backend/lịch gửi; gỡ cả `WebViewActivity` của url_launcher (app chỉ mở trình duyệt
   ngoài). Cổng CI `scripts/kiem-manifest-android.sh` kiểm manifest GỘP của bản release (thành phần cấm + quyền mạng đúng bộ).
   Trước phát hành: đo proxy trên máy thật
   (0 yêu cầu ngoài mạng nội bộ). `network-egress.json` đã khai `local_network: true` (E4).
7. **Xoá toàn bộ dữ liệu** trên máy xoá kho `tsulink` và danh tính thiết bị TRƯỚC sổ; lỗi không chặn xoá sổ (lần mở màn kế
   tự xoá kho cũ theo mục 3).
8. **Ảnh đính kèm** chưa đi qua LAN ở NB1c-2a (bản ghi ảnh đi, tệp thì chưa ⇒ máy kia báo ảnh chưa có); làm ở NB1c-2c bằng
   kho tệp BLAKE3 của `tsulink` với BẢN MÃ đã niêm phong (khoá tệp nằm trong bản ghi), không ghi ảnh rõ ra đĩa.
9. **Phụ thuộc tạm**: `tsumind_ui_link` v0.17.0 ghim `tsulink` v0.12.0, app cần v0.13.1 ⇒ `dependency_overrides` (API
   `LinkNode` không đổi giữa hai bản); gỡ khi `tsumind_ui_link` ghim v0.13.1 (phiếu `XD` ở tsumind-ui-flutter).

## 3. Hệ quả

- (+) Nhiều thiết bị của một người đồng bộ không cần máy chủ, miễn phí (L6); dùng lại luật hợp nhất đã kiểm của `.tsubak`.
- (+) Không tự viết mật mã/giao thức (L7): vận chuyển, ghép đôi, kho mã hoá là của `tsulink`.
- (-) Kho `tsulink` giữ BẢN RÕ của sổ (trong kho mã hoá bằng khoá riêng ở kho khoá hệ điều hành) - cùng mức bảo vệ với CSDL
  SQLCipher; dung lượng sổ trên đĩa gấp khoảng đôi.
- (-) Bản Android lại có quyền `INTERNET`: lời hứa "không có quyền mạng" đổi thành "mạng chỉ cho mạng nội bộ" (website
  `/privacy/`, `bao-mat`, `SECURITY.md`, hồ sơ Play đã sửa). Thư viện khác lén dùng mạng sẽ không bị hệ điều hành chặn nữa ⇒
  đo proxy mỗi bản phát hành và cổng `check-network-egress.sh` là rào chắn.
- (-) Kho chỉ LWW theo khoá ⇒ sửa đồng thời hai trường khác nhau cần hai vòng phiên để cả hai máy đủ (mỗi lần bấm chạy hai vòng).
- (-) Máy đã ghép đôi đọc được toàn bộ sổ ⇒ chưa có ví chung với người khác (mục 2.1).

## 4. Rà soát

Phiếu `docs/security-reviews/20261208-nb1c-2a-dong-bo-lan.md`; THREAT_MODEL T36.
