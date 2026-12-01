# PHIẾU BÀN GIAO 20261201-TMD1 - Gắn tên miền `*.tsumind.com` cho repo `qulythuchi`

- **Từ:** phiên `tsuswico` (01/12/2026, theo yêu cầu trực tiếp của chủ dự án)
- **Tới:** phiên agent của repo `qulythuchi`
- **Trạng thái:** XONG phần repo (01/12/2026) - B9 chờ TM5
- **Phiếu chủ (điều phối):** `~/projects/tsudev-standards/tsudev-standards/logs/handover/20261201-TMD1_hoan-thien-ten-mien-tsumind-com-va-subdomain-toan-he.md` - phiên `tsudev-standards` theo dõi, gắn chuyển hướng 301 và Access.
- **Liên quan:** phiếu `20261130-TM7_doi-ten-tsudev-tsumind.md` của repo này (mục B9), `.standards/docs/TSUMIND_MIGRATION.md`
  mục 3.1 + 4 (Giai đoạn A8: P1-T39, P1-T40) + 5 (Phase 5, 9).

## 0. Vì sao

Chủ dự án yêu cầu (01/12/2026) mỗi dự án **hoàn thiện tên miền `<nhãn>.tsumind.com`** của mình (D-15: cùng nhãn subdomain,
`*.tsudev.com` chỉ còn 301). Zone `tsumind.com` đã active (NS Cloudflare, Email Routing, TLS Full strict, WAF) nhưng **chưa có bản
ghi web nào** - không ai gắn thì mục B9 của phiếu TM7 kẹt mãi ở điều kiện "host mới trả 200".

## 1. Tên miền của repo này (kiểm kê API + DoH 01/12/2026)

| Host cũ | Host mới | Loại tài nguyên | Cấu hình |
| --- | --- | --- | --- |
| `qulythuchi.tsudev.com` | `qulythuchi.tsumind.com` | Worker custom domain `qulythuchi` | `services/sync-api/wrangler.jsonc` |

Lưu ý riêng:

- `account_id` ghim trong wrangler đã được đo là CÙNG tài khoản với zone `tsumind.com` - gắn trực tiếp được.
- Deploy bằng `scripts/deploy.sh` (token dự án, `--kiem` trước). API đồng bộ: liệt kê đường miễn trừ 301 như `sound-db`.

## 2. Việc cần làm

> **Chế độ 6b (phiếu chủ):** phiên điều phối có thể đã gắn hộ domain bằng API. Kiểm trước: `curl -sI https://<host>.tsumind.com`.
> Nếu đã gắn: bỏ bước gắn, nhưng **BẮT BUỘC** thêm dòng custom domain mới vào wrangler/cấu hình Pages của repo TRƯỚC lần deploy kế
> (deploy từ cấu hình cũ có thể gỡ domain vừa gắn), rồi làm tiếp các bước còn lại.

- [ ] **Gắn song song** tên miền mới cạnh tên cũ (KHÔNG xoá tên cũ):
  - Worker: thêm `{ "pattern": "<host>.tsumind.com", "custom_domain": true }` vào `routes` cạnh dòng cũ trong wrangler (wrangler tự tạo
    DNS + chứng chỉ; zone `tsumind.com` cùng tài khoản Cloudflare - đã đo).
  - Pages: thêm custom domain `<host>.tsumind.com` vào dự án Pages (API `pages/projects/<tên>/domains` hoặc dashboard); ghi tên dự án
    Pages + cách gắn vào tài liệu triển khai của repo để lần sau không phải dò.
  - R2: *Bucket → Settings → Custom Domains*.
- [ ] **Deploy bằng token của dự án** (`~/.config/tsumind/<repo>-cloudflare.env`, `KEY=VALUE`, 600) qua script deploy có bước kiểm chỉ-đọc.
  KHÔNG `wrangler login`/`logout`, không dùng phiên OAuth chung. Chưa có token/thiếu quyền ⇒ ghi việc 👤 vào `logs/STATE.md` với đúng
  quyền cần (`Workers Scripts:Edit` + `Workers Routes:Edit` trên zone `tsumind.com`, hoặc `Cloudflare Pages:Edit`) rồi làm phần mã trước.
- [ ] **Kiểm (P1-T40):** `curl -sI https://<host>.tsumind.com` trả **cùng mã** với host cũ, chứng chỉ khớp tên, có header bảo mật
  (HSTS do zone quyết - không tự thêm `preload`); nội dung trang giống host cũ.
- [ ] **Ứng dụng nhận cả hai tên** (giữ tên cũ tới TM11, gắn `TMNC-EXCEPTION`): CSP, CORS, OAuth redirect, danh sách host tin cậy,
  origin WebSocket/WebAuthn nếu có.
- [ ] **Bật B9** (phiếu TM7 của repo): canonical, `og:url`, `sitemap.xml`, `robots.txt`, link trong app/README/manifest đổi sang host mới
  qua MỘT chỗ cấu hình. Tên cũ vẫn phục vụ được.
- [ ] **Danh sách miễn trừ 301**: liệt kê mọi tiền tố đường mà bản app ĐÃ CÀI còn gọi vào host cũ (updater, API, tải tệp, kho gói).
  Phiên điều phối dùng danh sách này khi bật 301 `tsudev.com` → `tsumind.com` (TM10). Không có thì ghi "không có".
- [ ] Điền mục 5, nhắn phiên `tsudev-standards` (ListAgents → SendMessage; không có phiên thì để phiếu, phiên điều phối đo định kỳ).

## 3. KHÔNG được làm

- Không gỡ custom domain/route `*.tsudev.com`, không tự đặt 301 trên `tsudev.com` (phiên điều phối làm ở TM10 qua `tsumind-infra`).
- Không sửa bản ghi DNS/rule zone `tsumind.com` bằng tay hay từ repo này (IaC ở `tsumind-infra`); cần rule zone ⇒ nhắn phiên điều phối.
- Không gắn host nằm sau Cloudflare Access trước khi phiên điều phối xác nhận hostname mới đã vào ứng dụng Access.
- Không in/ghi giá trị token; không tạo/xoay token nền tảng. Không đổi tên repo/org; tên `tsudev*` cũ vẫn bất khả xâm phạm.

## 4. Tiêu chí nghiệm thu

- [ ] Mọi host mục 1: `curl -sI https://<host>.tsumind.com` = mã như host cũ, chứng chỉ hợp lệ - dán bảng đo vào mục 5.
- [ ] Host cũ `*.tsudev.com` vẫn chạy như trước.
- [ ] Build/test/cổng kiểm của repo xanh; `check-naming.sh` không báo tên mới sai.
- [ ] Mục B9 phiếu TM7 đánh dấu xong (hoặc ghi lý do chờ); danh sách miễn trừ 301 đã gửi.

## 5. Kết quả xử lý (agent repo `qulythuchi` điền)

- **01/12/2026 - phần mã xong, gắn domain CHỜ 👤 mở rộng token.**
  - Đo (chỉ đọc) token dự án `~/.config/tsumind/qulythuchi-cloudflare.env` (cũng là secret CI `production`): thấy zone
    `tsumind.com` (Zone Read) nhưng `GET zones/<tsumind.com>/workers/routes` ⇒ "No access to the specified resource"
    (thiếu **Zone · Workers Routes · Edit** trên `tsumind.com`; `tsudev.com` đạt). Thêm `routes` lúc này ⇒ workflow Deploy
    trên `main` đỏ ⇒ CHƯA thêm.
  - 👤 Việc: Cloudflare → API Tokens → `qulythuchi-deploy-*` → Edit → Zone Resources thêm `tsumind.com` (giữ quyền như cũ:
    Workers Routes Edit + Zone Read). Giá trị token không đổi ⇒ không cần cập nhật tệp/secret (`docs/RELEASE.md` 4b bước 7).
  - Đã làm (PR `chore/tmd1-host-tsumind`): `/auth/*` gọi ở host khác `PUBLIC_ORIGIN` ⇒ 302 về host chuẩn (không thì đăng
    nhập bắt đầu ở host mới luôn hỏng vì cookie ràng buộc buộc theo host). CORS/CSRF KHÔNG nới. Rà soát:
    `docs/security-reviews/20261201-host-phu-tsumind.md`. Test 89/89.
  - Bước sau khi token đạt (agent tự làm): thêm vào `routes` của `services/sync-api/wrangler.jsonc` CẢ HAI host (cũ +
    `qulythuchi.tsumind.com`) trong cùng PR ⇒ merge ⇒ Deploy (Actions) ⇒ đo `check-hosts.sh qulythuchi` ⇒ điền bảng dưới.
- **Danh sách miễn trừ 301** (host cũ `qulythuchi.tsudev.com`, mọi đường KHÔNG được 301 trước TM11):

  | Đường | Ai gọi | Vì sao không 301 |
  | --- | --- | --- |
  | `/api/*` | app đã cài (Android/desktop, Bearer) + web app | POST/PUT qua 301 mất thân yêu cầu; ghim CA theo host cũ |
  | `/auth/*` (`/auth/app/start`, `/auth/web/start`, `/auth/callback`) | app đã cài + IdP | `redirect_uri` đăng ký ở IdP là host cũ; cookie ràng buộc buộc theo host |
  | `/app/*` | web app/PWA đã cài, liên kết mời ví `/app/#/moi/...` | CSDL mã hoá + khoá của web app nằm trong IndexedDB THEO GỐC ⇒ 301 làm người dùng web "mất" dữ liệu chưa đồng bộ |
  | `/.well-known/security.txt` | máy quét | giữ tới khi `security.txt` mới có `Canonical` host mới (B9) |
  | Email `*@in.qulythuchi.tsudev.com` (MX, không phải HTTP) | người dùng gửi thư chuyển tiếp | địa chỉ nhận thư riêng đã phát cho người dùng; KHÔNG gỡ Email Routing |

  Các trang Astro tĩnh khác (`/`, `/bao-mat/`, `/tai-ve/`, `/security/`...) 301 được.
- **01/12/2026 - ĐÃ GẮN.** Chủ dự án thêm zone `tsumind.com` vào token (đo chỉ đọc đạt) ⇒ PR #109 (`routes` khai đủ 2 host)
  ⇒ workflow Deploy `249fc30` SUCCESS. Phiên điều phối KHÔNG cần deploy hộ (đã báo).
- Bảng đo (01/12/2026 ~15:06):

  | Kiểm | Host cũ `qulythuchi.tsudev.com` | Host mới `qulythuchi.tsumind.com` |
  | --- | --- | --- |
  | `check-hosts.sh qulythuchi` | - | ĐẠT: mã 200 (cũ 200), chứng chỉ đạt, header thiếu: không |
  | `/`, `/app/`, `/bao-mat/`, `/tai-ve/`, `/.well-known/security.txt` | 200 | 200 |
  | `/api/v1/health` | 200 | 200 (`"ok":true`) |
  | `/auth/web/start?return_to=%2Fapp%2F` | bắt đầu OIDC | 302 ⇒ `https://qulythuchi.tsudev.com/auth/web/start?return_to=%2Fapp%2F` (đúng thiết kế #107) |

  Ghi chú: HSTS `max-age=63072000; includeSubDomains; preload` là header SẴN CÓ của Worker + `_headers` (giống host cũ),
  không thêm mới; trên subdomain `preload` không có tác dụng đăng ký.
- 01/12/2026 ~15:1x phiên điều phối áp 301 `qulythuchi.tsudev.com` ⇒ `qulythuchi.tsumind.com` (tsumind-infra#18), giữ miễn
  trừ. Phiên repo đo lại: `/`, `/bao-mat/` 301 sang host mới (giữ đường); `/api/v1/health` 200, `POST /api/v1/sync/push`
  401 (không bị 301); `/app/`, `/app/#/moi/...`, `/.well-known/security.txt` 200; `/auth/web/start` 302 tới IdP với
  `redirect_uri` host cũ - app đã cài + web app chạy như trước.
- B9 (đổi `PUBLIC_ORIGIN`/canonical/`ecosystemDomain` sang tên mới): `https://tsumind.com` 200 nhưng IdP
  `tsumind.com/oidc` vẫn phát `issuer` = `https://tsudev.com/oidc`, `id.tsumind.com` chưa phân giải ⇒ CHỜ TM5 (đăng ký
  redirect `https://qulythuchi.tsumind.com/auth/callback` + issuer mới). Không đổi canonical trước TM5 để tránh hai gốc
  đăng nhập lệch nhau.
- 01/12/2026 phiên điều phối báo: miễn trừ 301 `qulythuchi.tsudev.com` `/api/`, `/auth/`, `/app/` đã vào IaC và đã áp
  (`tsumind-infra#16`); `/.well-known/` miễn chung; MX `in.qulythuchi.tsudev.com` không qua rule HTTP. Host qulythuchi CHỈ
  vào danh sách 301 sau khi `qulythuchi.tsumind.com` gắn xong.

## Ghi chú phiên điều phối (01/12/2026, TMD1)

- Host `*.tsumind.com` của repo này là Worker ⇒ phiên điều phối KHÔNG gắn hộ qua API (lần deploy kế sẽ gỡ). Repo tự thêm vào `routes` rồi deploy; báo phiên điều phối host + mã curl + danh sách đường miễn 301.
- **Đã thử thực tế (Worker tạm, wrangler 4.160):** config CÓ `routes` ⇒ `wrangler deploy` ĐỒNG BỘ ĐÈ custom domain: host nào không khai trong `routes` bị GỠ. Khai ĐỦ host cũ + host mới trong cùng một lần deploy; đừng gắn qua API/dashboard rồi deploy từ config thiếu (AKB `tsumind-infra#LES-20261201-0910-9f92`).
Kiểm: `~/projects/tsumind-infra/scripts/check-hosts.sh <nhãn>` (mã giống host cũ, chứng chỉ, 4 header).
