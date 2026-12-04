# ADR-0025: Dữ liệu tuyệt đối ở thiết bị - bỏ máy chủ đồng bộ, đăng nhập, email chuyển tiếp

- **Trạng thái**: ĐÃ CHẤP NHẬN
- **Ngày**: 04/12/2026
- **Người quyết định**: chủ dự án (phiên `qulythuchi-d2`, chọn "Bỏ máy chủ hoàn toàn" khi được hỏi giữa ba phương án:
  bỏ hẳn / giữ đồng bộ E2EE làm ngoại lệ E5 / đồng bộ máy chủ tự bật), agent-qulythuchi soạn
- **Căn cứ**: bộ quy ước ADR-0008 (D-NB1 "tuyệt đối - chỉ kiểm phiên bản"), `PRODUCT_POLICY.md` mục 7, `LOCAL_SYNC.md`,
  `APP_INTEGRITY.md`, phiếu `logs/handover/20261202-NB1R_*`, `20261204_HD-0012_*`
- **Thay thế một phần**: ADR-0003 (xác thực qua IdP), ADR-0006 mục email chuyển tiếp, ADR-0014 (ba lối đăng nhập), ADR-0015
  (ví chung qua máy chủ), ADR-0016/0018 (quyền lợi Pro qua máy chủ), ADR-0023 (đăng nhập QR). Các ADR đó giữ làm lịch sử.

## 1. Bối cảnh

Quly Thu Chi được thiết kế local-first + E2EE: máy chủ `services/sync-api` (Workers + D1 + R2) chỉ giữ bản mã, nhưng vẫn
là một đường đưa dữ liệu D3 (bản mã, siêu dữ liệu thiết bị, địa chỉ chuyển tiếp email, quyền lợi Pro theo tài khoản)
lên internet. Bộ quy ước v12.0.0 (ADR-0008) cấm mọi đường như vậy trừ E1-E5.

## 2. Quyết định

1. **Không ngoại lệ E5.** App chỉ dùng mạng cho E1 (bản kê phiên bản có chữ ký), E2 (tải gói đã ký), E3 (Play Billing),
   E4 (đồng bộ mạng nội bộ theo `LOCAL_SYNC.md` qua thư viện `tsulink`).
2. **Gỡ khỏi app**: đăng nhập TsuMIND (OIDC, QR, chế độ khách thành mặc định duy nhất), đồng bộ qua máy chủ, quản lý/thu
   hồi thiết bị phía máy chủ, tệp đính kèm lên R2, email chuyển tiếp (hộp thư niêm phong), quyền lợi `/me/entitlements`,
   ghim chứng chỉ máy chủ. Dữ liệu và khoá cục bộ (SQLCipher, kho bí mật OS) KHÔNG đổi.
3. **Thay thế**:
   - Nhiều thiết bị + ví chung gia đình ⇒ đồng bộ mạng nội bộ (`tsulink`, ghép đôi QR, mTLS) - miễn phí, không phải Pro.
     Lõi CRDT/HLC + khoá theo ví (ADR-0015) dùng lại làm tầng dữ liệu.
   - Sao lưu/chuyển máy ⇒ tệp `.tsubak` mã hoá (tsulink v0.7.0 cho Dart, phiếu TL2) + nút "Xuất dữ liệu" luôn có.
   - Pro ⇒ Play Billing (bản Play) hoặc mã kích hoạt ngoại tuyến `.tsulic` (`tsumind_ui` v0.14.0, phiếu HD-0012).
   - Báo lỗi ⇒ "Xuất báo lỗi ra tệp".
4. **Máy chủ**: Worker chỉ còn phục vụ tài nguyên tĩnh (website Astro + web app `/app/`). API `/api/*`, `/auth/*`, Email
   Routing, D1, R2 đóng theo lịch báo trước (Luật 91/2025/QH15 + ADR-0008 mục 3): (a) bản app cuối còn đồng bộ hiện thông
   báo + nút xuất `.tsubak`; (b) API chỉ cho kéo về tối thiểu 30 ngày sau thông báo; (c) xoá D1/R2 có nhật ký xoá (số bản
   ghi, thời điểm, người duyệt - không dữ liệu); (d) gỡ secret Worker, client OIDC ở IdP (phiếu tsudev XD1).
5. Khoá RP (`RP_PRIVATE_JWK`) đã gỡ 04/12/2026 (phiếu XK-0002).

## 3. Hệ quả

- (+) Bề mặt tấn công máy chủ về 0; không còn dữ liệu D3 rời thiết bị; chi phí vận hành 0; không còn phụ thuộc IdP (B9 của
  TM7b bỏ điều kiện TM5).
- (-) Đồng bộ chỉ khi hai thiết bị cùng mạng nội bộ; web app (`/app/`) không đồng bộ được với app cài (WebRTC nội bộ của
  `@tsumind/link` chưa có cho Flutter web) - web dùng xuất/nhập `.tsubak`.
- (-) Người dùng đang đồng bộ phải chuyển: hướng dẫn trong app + trang website; người đã mua Pro theo tài khoản ⇒ chủ dự án
  cấp `.tsulic`.
- Lộ trình: `docs/PLAN.md` Phase NB1a-NB1d.
