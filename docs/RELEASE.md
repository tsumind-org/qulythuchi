# Phát hành app cài đặt - Quly Thu Chi

Web app, website và máy chủ triển khai liên tục (`wrangler deploy`, thẻ `deploy-YYYY.MM.DD.N`, `scripts/release-tag.mjs`).
Tài liệu này dành cho **app cài đặt** (Android, Windows, macOS, Linux): thẻ `vYY.M.DDNN`, workflow
[`.github/workflows/release.yml`](../.github/workflows/release.yml). Chuẩn: `.standards/docs/VERSIONING.md` mục 2,
`.standards/docs/DISTRIBUTION_TRUST.md` mục 2 và 7.

## 1. Cắt một bản

1. `main` xanh CI (kể cả Apple). Ghi mục mới vào `CHANGELOG.md` trong PR trước đó.
2. Thẻ ANNOTATED trên commit của `main`: `git tag -a v26.11.2201 -m "Quly Thu Chi 26.11.2201"` rồi `git push origin
   v26.11.2201`. Bản thử: `v26.11.2201-beta.1` ⇒ Release đánh dấu Pre-release. Thẻ đã đẩy KHÔNG đổi tên, KHÔNG xoá.
3. Workflow dựng trên runner sạch, tạo Release NHÁP, quét VirusTotal (khi có `VT_API_KEY`), không engine nào gắn cờ thì
   tự công bố. `versionCode` = `YYMDDNN` (bỏ dấu chấm), Windows FileVersion = `YY.M.DDNN.0` (workflow kiểm).

## 2. Tệp trên Release

| Tệp | Nền tảng | Trạng thái ký |
| --- | --- | --- |
| `qulythuchi_<V>_windows-x64-portable.zip` | Windows 10/11 x64 | Chưa Authenticode (chờ SignPath/Certum) - SmartScreen có thể hỏi |
| `qulythuchi_<V>_macos-universal.zip` | macOS 12+ (Intel + Apple Silicon) | Ad-hoc + sandbox; chưa notarize (chờ Apple Developer 2027) |
| `qulythuchi_<V>_linux-x64.deb` / `.tar.gz` | Ubuntu 22.04+, Debian 12+ | Kiểm bằng SHA256SUMS + chứng thực |
| `qulythuchi_<V>_android-universal.apk` | Android (minSdk của Flutter) | Khoá APK riêng (chỉ khi đã có bí mật, mục 4) |
| `qulythuchi_<V>_sbom.spdx.json` | SBOM SPDX của mã nguồn | |
| `qulythuchi_<V>_provenance.intoto.jsonl` | Bundle chứng thực SLSA (kiểm ngoại tuyến) | |
| `SHA256SUMS.txt` + `SHA256SUMS.txt.sigstore.json` | Mã băm mọi tệp, ký Sigstore keyless | |

AAB cho Google Play (`TSU_CHANNEL=play`) chỉ là artifact của lần chạy (30 ngày), nộp tay vào Play Console - KHÔNG lên
Release. APK trên Release dùng `TSU_CHANNEL=direct` và khoá khác bản Play nên KHÔNG cập nhật chéo được.

## 3. Người dùng kiểm tệp tải về

```bash
sha256sum -c SHA256SUMS.txt --ignore-missing
cosign verify-blob SHA256SUMS.txt --bundle SHA256SUMS.txt.sigstore.json \
  --certificate-identity-regexp '^https://github.com/tsumind-org/qulythuchi/.github/workflows/release.yml@refs/tags/v' \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com
gh attestation verify qulythuchi_<V>_linux-x64.deb --repo tsumind-org/qulythuchi
```

Bản phát hành trước 30/11/2026 (đến `v26.11.2501-beta.1`) được ký khi repo còn tên cũ: chứng chỉ Sigstore và
chứng thực mang danh tính `github.com/tsudev-org/qulythuchi` (TMNC-EXCEPTION: trích danh tính đã ký, không đổi được).
Kiểm các bản đó bằng `--certificate-identity-regexp '^https://github.com/tsudev-org/qulythuchi/.github/workflows/release.yml@refs/tags/v26\.11\.'`
(TMNC-EXCEPTION: như trên) VÀ đối chiếu `SHA256SUMS.txt` đã công bố; KHÔNG dùng một regexp chấp nhận cả hai tên cho bản
mới (tên org cũ chỉ được giữ chỗ, không ký bản mới).

Windows PowerShell: `Get-FileHash .\qulythuchi_<V>_windows-x64-portable.zip -Algorithm SHA256` rồi so với `SHA256SUMS.txt`.

## 4. Bí mật (Environment `release`, chỉ thẻ `v*` dùng được)

| Bí mật | Dùng cho | Ai đặt |
| --- | --- | --- |
| `ANDROID_APK_KEYSTORE_BASE64`, `_KEYSTORE_PASSWORD`, `_KEY_ALIAS`, `_KEY_PASSWORD` | APK trên Release | 👤 `scripts/android-keys.sh` |
| `ANDROID_UPLOAD_*` (cùng bốn hậu tố) | AAB nộp Play | 👤 `scripts/android-keys.sh` |
| `APPLE_CERT_P12_BASE64`, `APPLE_CERT_PASSWORD`, `APPLE_SIGNING_IDENTITY`, `APPLE_ID`, `APPLE_TEAM_ID`, `APPLE_APP_PASSWORD` | Ký Developer ID + notarize macOS | 👤 khi có Apple Developer |
| `VT_API_KEY` (repo) | Quét VirusTotal | 👤 |

Thiếu bí mật nào thì bước đó tự bỏ qua (có cảnh báo); Gradle chặn mọi tệp ký bằng khoá debug
(`QLTC_REQUIRE_RELEASE_KEY=1`). Khi nạp khoá Android, 👤 `SHOULD` bật "Required reviewers" cho Environment `release`.

Dấu vân tay SHA-256 chứng chỉ ký (ghi khi 👤 tạo khoá; người dùng đối chiếu bằng `apksigner verify --print-certs`):

- APK trên Release (`qulythuchi-apk`, tạo 23/11/2026):
  `34:41:64:51:7B:22:3B:DB:8A:3D:E3:26:7D:BE:1C:87:0B:73:34:58:BF:F9:DA:B3:19:EE:DB:A7:62:FC:4E:98`
- Upload Play (`qulythuchi-upload`, tạo 23/11/2026; Play App Signing giữ khoá ký app thật):
  `41:86:5C:BF:CC:B2:0A:11:C8:18:72:3A:5B:68:E3:6C:D7:8A:D6:3E:1B:2D:02:BB:54:4F:BB:2A:59:49:64:84`

## 4b. Triển khai production (web app + website + máy chủ)

**Đường chính (ADR-0024)**: workflow `Deploy` (`.github/workflows/deploy.yml`) tự chạy sau khi CI xanh trên `main` -
gộp PR là lên production, có thẻ `deploy-*` và kiểm khói. Chạy lại tay: Actions → Deploy → Run workflow (nhánh `main`).
Token nằm trong secret `CLOUDFLARE_API_TOKEN` + `CLOUDFLARE_ACCOUNT_ID` của Environment `production` (chỉ `main`).
Đổi token: tạo như dưới rồi `gh secret set CLOUDFLARE_API_TOKEN --env production < <(...)` hoặc Settings → Environments
→ production. **Đường dự phòng** (GitHub Actions sự cố) là script trên máy dưới đây.

Chạy `./scripts/deploy.sh` ở gốc repo: dựng web, kiểm token đủ quyền (chỉ đọc), áp migration D1, `wrangler deploy`,
gắn thẻ `deploy-YYYY.MM.DD.N`. `./scripts/deploy.sh --kiem` chỉ kiểm token. Script lấy token từ bó `cloudflare-tsumind-workers`
trong kho qua `tsu-kv` (ADR-0058 bộ quy ước), không đọc tệp trên máy, không dùng phiên OAuth chung của wrangler trên máy; `account_id` ghim trong `services/sync-api/wrangler.jsonc` nên token/phiên của
tài khoản khác bị từ chối thay vì deploy nhầm.

Bó trong kho hết hạn: cập nhật kho, chạy `tsu-kv --tai-khoan may-agent-ghi xac-minh cloudflare-tsumind-workers` thấy `sống`, rồi `./scripts/deploy.sh --kiem`.

**Tạo token cho CI** (secret `CLOUDFLARE_API_TOKEN` của Environment `production`; không ghi ra tệp trên máy):

1. <https://dash.cloudflare.com/profile/api-tokens> → **Create Token** → **Create Custom Token**.
2. Tên: `qulythuchi-deploy-<YYYYMMDD>`. **Permissions** (chỉ chừng này):
   - Account · **D1** · Edit
   - Account · **Workers Scripts** · Edit
   - Account · **Workers R2 Storage** · Edit
   - Account · **Account Settings** · Read
   - Zone · **Workers Routes** · Edit, Zone · **Zone** · Read (custom domain `qulythuchi.tsumind.com`; host cũ giữ route tới TM11)
3. **Account Resources**: Include → chỉ tài khoản có `account_id` trong `wrangler.jsonc`. **Zone Resources**: Include →
   Specific zone → `tsumind.com` (+ zone tên miền cũ tới TM11 cho route host cũ).
4. **TTL**: hạn 30-90 ngày (bảng hạn bí mật trong SECURITY_BASELINE). Tuỳ chọn: Client IP Address Filtering = IP mạng nhà.
5. Dán thẳng vào secret `CLOUDFLARE_API_TOKEN` của Environment `production`, KHÔNG dán vào chat hay tệp:
   `gh secret set CLOUDFLARE_API_TOKEN --env production --repo tsumind-org/qulythuchi` (lệnh hỏi giá trị, không hiện ra màn hình).

6. Hết hạn/thu hồi: tạo token mới, đặt lại secret như bước 5, chạy lại workflow đạt rồi mới xoá token cũ trên dashboard.
7. **Thêm zone cho token đang dùng** (vd. `tsumind.com`, phiếu TMD1): dashboard → API Tokens → token
   `qulythuchi-deploy-*` → **Edit** → Zone Resources: thêm `tsumind.com` → Continue → Update. Giá trị token KHÔNG đổi ⇒
   không phải đặt lại secret của CI. Kiểm (chỉ đọc):
   `./scripts/deploy.sh --kiem` rồi GET `zones/<id tsumind.com>/workers/routes` phải `success: true`.

**Tên miền (custom domain của Worker)**: khai trong `routes` của `services/sync-api/wrangler.jsonc`. `wrangler deploy`
đồng bộ ĐÈ danh sách này - host nào không khai bị GỠ, nên KHÔNG gắn domain qua dashboard/API rồi deploy từ cấu hình
thiếu. Host phụ (không phải `PUBLIC_ORIGIN`) chỉ phục vụ site + `/api/*`; `/auth/*` tự chuyển 302 về `PUBLIC_ORIGIN`
(phiếu rà soát `docs/security-reviews/20261201-host-phu-tsumind.md`).



- DAST: [`.github/workflows/dast.yml`](../.github/workflows/dast.yml) - ZAP baseline (thụ động) với `/` và `/app/`
  hằng tuần; cảnh báo chưa ghi lý do trong `.zap/rules.tsv` ⇒ đỏ.
- Khôi phục: test `.qtbak` (sao lưu/khôi phục mã hoá) và đồng bộ chạy trong CI mỗi PR; kiểm tay trên bản phát hành:
  cài mới ⇒ "Khôi phục từ tệp sao lưu" ⇒ số dư trùng máy gốc.

## 6. Kênh trình quản lý gói (Scoop, Homebrew, winget, APT/RPM, MSIX)

Nguồn khai báo duy nhất: [`packaging/package.json`](../packaging/package.json) (`.standards/docs/PACKAGING.md` mục 3).
Bucket `tsumind-org/scoop-bucket`, tap `tsumind-org/homebrew-tap` và kho `tsumind-org/linux-packages` (APT/RPM
`pkg.tsumind.com`) tự sinh manifest từ GitHub Release - repo này KHÔNG giữ token ghi vào chúng.

Hiện `channels` để trống, mọi kênh ở `planned`: các bản đến nay đều là `-beta` (Pre-release) và Scoop/Homebrew đọc
`releases/latest` (bỏ qua Pre-release); `tagRegex` cũng chỉ nhận thẻ chính thức. Khi có bản chính thức đầu tiên
(sau khi 👤 nghiệm thu P9/P7b): chuyển kênh từ `planned` sang `channels`, mở PR thêm sản phẩm vào bucket/tap
(`bucket/qulythuchi.json`, `Casks/qulythuchi.rb`) và `linux-packages/products.json` theo AGENTS.md của từng repo đó.
winget/MSIX cần tài khoản Microsoft Partner Center (👤).
