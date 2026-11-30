# ADR-0024: Triển khai production qua GitHub Actions (Environment `production`)

- **Trạng thái**: ĐÃ CHẤP NHẬN
- **Ngày**: 30/11/2026
- **Người quyết định**: chủ dự án (yêu cầu trong phiên `qulythuchi-30`: "chuyển deploy sang GitHub Actions"),
  agent-qulythuchi soạn
- **Liên quan**: `.github/workflows/deploy.yml`, `scripts/deploy.sh`, `docs/RELEASE.md` mục 4b,
  `services/sync-api/wrangler.jsonc` (`account_id` ghim), SECURITY_BASELINE mục 12

## 1. Bối cảnh

Web app, website và máy chủ (`qulythuchi.tsudev.com`, một Worker) triển khai liên tục bằng `wrangler deploy` chạy trên
máy agent. 30/11/2026 phiên OAuth chung của wrangler trên máy chuyển sang tài khoản Cloudflare khác ⇒ deploy nhắm sai
tài khoản rồi dừng giữa phiên. Bản vá tạm (PR #103) dùng token riêng của dự án trên máy; nhưng deploy vẫn phụ thuộc máy
nào đang mở phiên, token nằm trên ổ máy cá nhân, và "đã gộp" chưa chắc là "đã lên production".

## 2. Quyết định

1. Workflow `deploy.yml` deploy **tự động sau khi workflow `CI` xanh trên `main`** (`workflow_run`, chỉ sự kiện `push`),
   và chạy tay được (`workflow_dispatch`, chỉ từ `main`). Job luôn checkout `main` (không dùng ref lấy từ sự kiện) và
   chỉ deploy khi đỉnh `main` trùng commit CI vừa xanh; `main` đã tiến thì bỏ qua (lần CI sau sẽ deploy) - production
   luôn là đỉnh `main` đã qua toàn bộ cổng CI.
2. Token Cloudflare (`CLOUDFLARE_API_TOKEN`, `CLOUDFLARE_ACCOUNT_ID`) là secret của **Environment `production`**, chỉ
   nhánh `main` được dùng (deployment branch policy). Quyền token giữ tối thiểu như `docs/RELEASE.md` mục 4b (D1, Workers
   Scripts, R2, Workers Routes của zone sản phẩm), có hạn 90 ngày.
3. Job chỉ có `contents: write` (đẩy thẻ `deploy-YYYY.MM.DD.N`); action ghim SHA; Flutter ghim commit; npm ghim phiên
   bản + `npm ci` theo lockfile - giống `ci.yml`. Không có bước nào đọc mã từ PR của fork.
4. Sau deploy: kiểm khói các đường chính (`/`, `/app/`, `/api/v1/health`...) phải 200, sai ⇒ job đỏ.
5. `./scripts/deploy.sh` trên máy giữ làm đường dự phòng (sự cố GitHub Actions), cùng `account_id` ghim.

## 3. Hệ quả

- (+) Không còn phụ thuộc phiên đăng nhập trên máy; gộp PR = lên production có nhật ký (tab Deployments + thẻ).
- (+) Token rời ổ máy cá nhân sang kho secret mã hoá của GitHub, chỉ job trên `main` đọc được.
- (-) Ai gộp được vào `main` là deploy được production - đã có bảo vệ nhánh bắt buộc PR + CI xanh. Không bật duyệt tay
  (required reviewers) theo yêu cầu "không thao tác thủ công" của chủ dự án; bật lại được bất cứ lúc nào ở
  Settings → Environments → production.
- (-) Lộ token qua log: wrangler không in token; workflow không `echo` biến secret; GitHub tự che giá trị secret.
- Migration D1 đã áp dụng vẫn BẤT BIẾN (AGENTS.md B.3); migration mới chạy tự động trước `wrangler deploy` như cũ.

## 4. Phương án đã loại

- **OIDC thay token dài hạn**: Cloudflare chưa nhận token OIDC của GitHub cho API ⇒ chưa áp dụng được; xem lại khi có.
- **Deploy ngay trên `push` không chờ CI**: có thể đưa bản đỏ lên production.
- **Cloudflare Workers Builds (Git integration)**: không dựng được web app Flutter (cần SDK ghim) và bỏ qua cổng CI của repo.
