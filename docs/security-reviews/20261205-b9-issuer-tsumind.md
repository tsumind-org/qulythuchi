# Rà soát bảo mật - B9/HD-0027: issuer OIDC + kênh RP của `services/sync-api` sang `tsumind.com`

- **Ngày**: 05/12/2026 - **Phạm vi**: `services/sync-api/wrangler.jsonc` (biến `OIDC_ISSUER`, `ENTITLEMENTS_URL`,
  `ENTITLEMENTS_STATUS_URL`), chú thích `src/env.ts`, script thủ công `scripts/thu-b2-play.mjs`. Không đổi mã logic.
- **Phân loại dữ liệu**: D3 (máy chủ giữ bản mã đồng bộ của bản app cũ tới NB1d).

## 1. Thay đổi

| Biến | Cũ | Mới |
| --- | --- | --- |
| `OIDC_ISSUER` | `https://tsudev.com/oidc` | `https://tsumind.com/oidc` |
| `ENTITLEMENTS_URL` | `https://tsudev.com/api/rp/entitlements` | `https://tsumind.com/api/rp/entitlements` |
| `ENTITLEMENTS_STATUS_URL` | `https://tsudev.com/api/rp/entitlements/status` | `https://tsumind.com/api/rp/entitlements/status` |
| `PUBLIC_ORIGIN`, `INBOX_DOMAIN`, routes | giữ | giữ (redirect_uri đã đăng ký ở IdP, app đã cài gọi host cũ; email theo TM10) |

## 2. Kiểm chứng (05/12/2026)

- `https://tsumind.com/oidc/.well-known/openid-configuration` 200, `issuer` = `https://tsumind.com/oidc`, endpoint
  `auth`/`token`/`jwks` cùng host ⇒ khớp kiểm tra `value.issuer !== env.OIDC_ISSUER` ở `src/auth/oidc.ts` (lệch ⇒ từ chối).
- `jwks` hai host cùng một `kid` ⇒ cùng IdP, cùng khoá ký, `sub` không đổi ⇒ tài khoản/bản ghi đồng bộ không bị tách.
- `https://tsumind.com/api/v1/auth/providers` 200 (lấy theo `origin` của issuer); `/api/rp/entitlements/status` 405 với GET (chỉ POST - đúng).
- `tsc --noEmit` sạch; `vitest` 89/89 (test dùng `wrangler.test.jsonc` với IdP giả, không phụ thuộc host thật).

## 3. Rủi ro và xử lý

- **Phiên đang mở**: phiên là cookie riêng của Worker (không lưu `iss`) ⇒ không bị đăng xuất. Đăng nhập MỚI đi qua
  `tsumind.com/oidc/auth`; cookie IdP ở host cũ không mang theo ⇒ người dùng có thể phải đăng nhập IdP lại một lần.
- **`aud` client assertion** = URL kênh mới. Kênh RP đang không dùng được (khoá `RP_PRIVATE_JWK` đã gỡ - XK-0002, `rpPublicJwk` = NULL -
  XD-0004; `PRO_ENFORCE=off`) ⇒ không ảnh hưởng người dùng; nếu bật lại phải đăng ký khoá ở IdP với `aud` tên mới.
- **Không hạ bảo mật**: vẫn chỉ ES256, kiểm `iss`/`aud`, PKCE S256, redirect duy nhất. Không thêm issuer thứ hai (không chấp nhận song song).
- **Hoàn tác**: đổi lại 3 biến + deploy (CI `deploy.yml`).

## 4. Kết luận

ĐẠT. Còn lại sau deploy: 👤 đo một lần đăng nhập thật trên bản app cũ (cần trình duyệt của chủ dự án) - ghi STATE.
