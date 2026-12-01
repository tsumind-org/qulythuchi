# PHIẾU RÀ SOÁT BẢO MẬT - Gắn host phụ `qulythuchi.tsumind.com` song song tên cũ (TMD1)

- **PR / nhánh**: `chore/tmd1-host-tsumind` (mã) + PR gắn `routes` sau khi 👤 mở rộng token (mục 5)
- **Người thực hiện**: agent-qulythuchi - **Người rà soát**: chủ dự án (uỷ quyền cho agent)
- **Ngày**: 01/12/2026
- **Căn cứ**: phiếu `logs/handover/20261201-TMD1_gan-subdomain-tsumind-com.md`, ADR-0003 (OIDC qua máy chủ), ADR-0013
  (một Worker phục vụ site + API), `.standards/docs/SECURITY_BASELINE.md` mục 7, 12.4

## 1. Thay đổi này đụng vào đâu

- [x] Xác thực: `/auth/*` gọi ở host khác `PUBLIC_ORIGIN` ⇒ 302 sang cùng đường + truy vấn trên `PUBLIC_ORIGIN`
  (`services/sync-api/src/index.ts`). Không đổi OIDC, PKCE, cookie, CSRF, CORS, token.
- [x] Hạ tầng (PR sau): `wrangler.jsonc` `routes` thêm custom domain `qulythuchi.tsumind.com` (cùng Worker, cùng D1/R2).
- [ ] Phân quyền - [ ] Tải tệp - [ ] Truy vấn CSDL mới - [ ] Hiển thị HTML - [ ] Gọi dịch vụ ngoài - [ ] Định dạng D3

## 2. Phân tích

| Câu hỏi | Kết luận |
| --- | --- |
| Có nới gốc tin cậy không? | KHÔNG. CORS + kiểm `Origin` của CSRF (`auth/middleware.ts`, `web-logout`) vẫn CHỈ nhận `PUBLIC_ORIGIN` (cũ). Web app mở ở host mới gọi `/api/*` cùng gốc mới ⇒ không có cookie phiên (`__Host-` buộc theo host) ⇒ 401 ⇒ đăng nhập ⇒ chuyển về host chuẩn. |
| Vì sao cần chuyển `/auth/*`? | Cookie ràng buộc đăng nhập đặt ở host bắt đầu, còn `redirect_uri` đăng ký ở IdP là `${PUBLIC_ORIGIN}/auth/callback` ⇒ bắt đầu ở host mới thì callback mất cookie ⇒ đăng nhập luôn lỗi. Chuyển trước khi đặt cookie sửa đúng gốc. |
| Open redirect? | Không: đích luôn là `PUBLIC_ORIGIN` (biến cấu hình) + `pathname` + `search` của chính yêu cầu; host do Cloudflare định tuyến chỉ có thể là host đã khai trong `routes`. `return_to` vẫn qua `safeReturnTo` ở host chuẩn. |
| App gốc (Bearer) | Không ảnh hưởng: app đã cài gọi host cũ; ghim CA (`pinned_roots.g.dart`) cùng nhà phát hành Cloudflare cho cả hai host. |
| Header bảo mật | Giống hệt host cũ (cùng Worker, cùng `_headers`); HSTS của zone mới do zone quyết. |
| Bước sau (B9/TM11) | Khi IdP đăng ký `https://qulythuchi.tsumind.com/auth/callback` (TM5) mới đổi `PUBLIC_ORIGIN`; lúc đó host cũ tự chuyển `/auth/*` sang host mới nhờ cùng cơ chế. Phiên web cũ (cookie host cũ) phải đăng nhập lại - ghi vào ghi chú phát hành. |

## 3. Test

- `test/auth.test.ts` "host phụ qulythuchi.tsumind.com (TMD1)": host phụ ⇒ 302 đúng đích, không Set-Cookie; host chuẩn
  vẫn bắt đầu OIDC; `/api/*` ở host phụ không bị chuyển.
- `npm run check` (typecheck + eslint + 89 test) xanh.

## 4. Kết luận

Không làm yếu bảo mật (12.4): không thêm gốc tin cậy, không đổi xác thực; chỉ chuyển hướng luồng đăng nhập về gốc chuẩn.
