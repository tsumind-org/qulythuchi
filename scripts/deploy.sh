#!/usr/bin/env bash
# deploy.sh - triển khai production qulythuchi (Worker + site + web app) bằng token CỦA DỰ ÁN, không dựa vào phiên
# đăng nhập OAuth chung của wrangler trên máy (có thể đang ở tài khoản Cloudflare khác).
#
#   ./scripts/deploy.sh            # build-web.sh + kiểm token + migration D1 + wrangler deploy + gắn thẻ deploy-*
#   ./scripts/deploy.sh --bo-build # dùng apps/site/dist có sẵn
#   ./scripts/deploy.sh --kiem     # chỉ kiểm token đủ quyền (không đổi gì)
#
# Token: tệp KEY=VALUE (quyền 600) có CLOUDFLARE_API_TOKEN + CLOUDFLARE_ACCOUNT_ID, tìm theo thứ tự:
#   $QULYTHUCHI_CF_ENV, ~/.config/tsumind/qulythuchi-cloudflare.env, ~/.config/tsumind/cloudflare.env
# Quyền tối thiểu + cách tạo: docs/RELEASE.md mục 4b. Script KHÔNG in giá trị token (SECURITY_BASELINE 12.1).
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

BO_BUILD=0; CHI_KIEM=0
for a in "$@"; do
  case "$a" in
    --bo-build) BO_BUILD=1 ;;
    --kiem) CHI_KIEM=1 ;;
    *) echo "Tham số lạ: $a" >&2; exit 2 ;;
  esac
done

TEP=""
for t in "${QULYTHUCHI_CF_ENV:-}" "$HOME/.config/tsumind/qulythuchi-cloudflare.env" "$HOME/.config/tsumind/cloudflare.env"; do
  [[ -n "$t" && -f "$t" ]] && { TEP="$t"; break; }
done
[[ -n "$TEP" ]] || { echo "Không thấy tệp token Cloudflare (xem docs/RELEASE.md mục 4b)." >&2; exit 1; }
quyen=$(stat -c %a "$TEP")
[[ "$quyen" == 600 ]] || { echo "Tệp token $TEP có quyền $quyen, cần 600 (chmod 600)." >&2; exit 1; }
set -a; # shellcheck disable=SC1090
. "$TEP"; set +a
[[ -n "${CLOUDFLARE_API_TOKEN:-}" && -n "${CLOUDFLARE_ACCOUNT_ID:-}" ]] || { echo "$TEP thiếu CLOUDFLARE_API_TOKEN/CLOUDFLARE_ACCOUNT_ID." >&2; exit 1; }

GHIM=$(sed -n 's/^[[:space:]]*"account_id":[[:space:]]*"\([0-9a-f]*\)".*/\1/p' services/sync-api/wrangler.jsonc | head -1)
[[ "$CLOUDFLARE_ACCOUNT_ID" == "$GHIM" ]] || { echo "Token thuộc tài khoản khác account_id ghim trong wrangler.jsonc - dừng." >&2; exit 1; }
echo "Token: $TEP (tài khoản khớp wrangler.jsonc)."

cd services/sync-api
# Kiểm từng quyền cần cho deploy bằng lệnh CHỈ ĐỌC; thiếu quyền nào báo đúng quyền đó.
kiem() { # $1 = tên quyền, còn lại = lệnh
  local ten="$1"; shift
  if "$@" >/dev/null 2>&1; then echo "  ĐẠT  $ten"; else echo "  THIẾU $ten" >&2; THIEU=1; fi
}
THIEU=0
kiem "Workers Scripts (Edit)" npx wrangler deployments list
kiem "D1 (Edit)" npx wrangler d1 migrations list qulythuchi --remote
kiem "Workers R2 Storage (Edit)" npx wrangler r2 bucket list
[[ "$THIEU" == 0 ]] || { echo "Token thiếu quyền - sửa token theo docs/RELEASE.md mục 4b rồi chạy lại." >&2; exit 1; }
[[ "$CHI_KIEM" == 1 ]] && exit 0
cd ../..

[[ "$BO_BUILD" == 1 ]] || ./scripts/build-web.sh
cd services/sync-api
npm run deploy
