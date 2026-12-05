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
- `jwks` hai host cùng một `kid` ⇒ cùng IdP, cùng khoá ký. `sub` không đổi là suy luận (cùng IdP), CHƯA đo - bảng `users` khoá
  theo `oidc_sub UNIQUE`, `sub` khác sẽ tạo dòng mới (tách tài khoản, dữ liệu cũ không mất). Tiêu chí đo ở mục 4.
- `GET https://tsumind.com/oidc/auth?client_id=qulythuchi&redirect_uri=https://qulythuchi.tsudev.com/auth/callback` ⇒ 303 sang
  `id.tsumind.com/oidc/interaction`; redirect_uri lạ ⇒ 400 ⇒ IdP mới nhận redirect_uri host cũ và vẫn khớp chặt.
- `https://tsumind.com/api/v1/auth/providers` 200 (lấy theo `origin` của issuer); `/api/rp/entitlements/status` 405 với GET (chỉ POST - đúng).
- `tsc --noEmit` sạch; `vitest` 89/89 (test dùng `wrangler.test.jsonc` với IdP giả, không phụ thuộc host thật).

## 3. Rủi ro và xử lý

- **Phiên đang mở**: phiên/refresh token là chuỗi mờ của Worker (chỉ lưu SHA-256), access token `iss = PUBLIC_ORIGIN` ⇒ không ai bị
  đăng xuất. Cả hai host IdP đều chuyển sang `id.tsumind.com/oidc/interaction` ⇒ cookie IdP dùng chung, không phải đăng nhập IdP lại.
- **Lần đăng nhập đang dở lúc deploy** (sống ≤ 10 phút): có thể lỗi `idp_rejected`/`invalid_token`; thử lại là được, không phải lỗ hổng.
- **redirect_uri host cũ**: KHÔNG xoá `https://qulythuchi.tsudev.com/auth/callback` khỏi client ở IdP, KHÔNG gỡ route host cũ trước khi
  đổi `PUBLIC_ORIGIN` (tới TM11/NB1d).
- **RFC 9207** (tham số `iss` ở phản hồi uỷ quyền) chưa kiểm - có từ trước, rủi ro mix-up thấp vì chỉ một IdP; máy chủ đóng ở NB1d.
- **App cũ tự kiểm JWS quyền lợi** (`EntitlementVerifier`): nếu đòi `iss` tsudev thì sẽ từ chối JWS mới - hiện không áp dụng vì kênh RP
  tắt; xét lại nếu bật.
- **`aud` client assertion** = URL kênh mới. Kênh RP đang không dùng được (khoá `RP_PRIVATE_JWK` đã gỡ - XK-0002, `rpPublicJwk` = NULL -
  XD-0004; `PRO_ENFORCE=off`) ⇒ không ảnh hưởng người dùng; nếu bật lại phải đăng ký khoá ở IdP với `aud` tên mới.
- **Không hạ bảo mật**: vẫn chỉ ES256, kiểm `iss`/`aud`, PKCE S256, redirect duy nhất. Không thêm issuer thứ hai (không chấp nhận song song).
- **Hoàn tác**: đổi lại 3 biến + deploy (CI `deploy.yml`).

## 4. Kết luận

ĐẠT (rà độc lập opus 05/12/2026: ĐẠT, chỉ phát hiện mức Thấp/Thông tin - đã đưa vào mục 2-3). `deploy.yml` thêm bước kiểm
`/api/v1/auth/providers` `source = idp` sau deploy. Còn 👤 đo một lần đăng nhập thật trên bản app cũ bằng tài khoản ĐÃ có: bảng
`users` không thêm dòng mới, `last_login_at` của dòng cũ được cập nhật - ghi STATE.
