# STATE.md - Trạng thái project Quly Thu Chi

> **Phiên kế tiếp (phiếu toàn hệ 20261117-P2):** đọc `~/projects/logs/handover/20261117-P2_ke-hoach-phan-phoi-tin-cay-da-nen-tang.md` hàng 10 (`qulythuchi`) ở mục 3,
> rồi `.standards/docs/DISTRIBUTION_TRUST.md` (chuẩn v3.7.0) và `.standards/docs/VERSIONING.md` mục 2. Khuôn thẻ/tên tệp mới
> chỉ áp cho bản phát hành KẾ TIẾP, đọc mục 2.4 (updater đã cài) trước khi đổi.

> Agent đọc file này ở đầu mỗi phiên và cập nhật ở cuối mỗi phiên.
> Quy trình: `.standards/docs/AGENT_PROTOCOL.md`. Kế hoạch tổng: `docs/PLAN.md`.

## Hàng đợi task (làm từ trên xuống)

- [ ] **NB1 (ƯU TIÊN, ADR-0025, chủ dự án chốt 04/12/2026 "bỏ máy chủ hoàn toàn")**: Phase NB1a (kiểm kê + `network-egress.json`) →
  NB1b (gỡ đăng nhập/đồng bộ máy chủ, Pro `.tsulic`/Play, `tsumind_ui` v0.14.0 - phiếu HD-0010/HD-0012) → NB1c (LAN `tsulink` + `.tsubak`)
  → NB1d (đóng máy chủ có nhật ký xoá). 👤 cấp khoá công khai `.tsulic` thật (HD-0012).
- [ ] Phiếu còn MỞ 03-04/12 chưa xử lý (HD-0007 ĐÓNG 07/12: cổng `NAMING_STRICT` đạt + đã trong CI): HD9R/DP-0003
  (bản kê phiên bản + huy hiệu bản cũ + cập nhật một chạm), DP-0001 (sổ định danh), DP-0004 (kho bí mật tầng 2), DP-0005 (tuyên bố liên tục
  khoá ký), RQ1 (rà quét bảo mật repo), KN5R, KN9R, HD3, TL2 (thông tin), NN1, TK1. HH1 còn mục 2-3.
- [x] **NB1b-1** (05/12/2026, PR #120 đã gộp qua `duyet-pr.py --gop`): thẻ "Đồng bộ qua máy chủ sắp ngừng" (Tài khoản + Tổng quan,
  chỉ khi đăng nhập) + "Kéo về và sao lưu" = `pullForShutdown()` (kéo bản ghi + tải mọi ảnh còn thiếu, kiểm mở được mới lưu) rồi
  `.qtbak`. Test `test/nb1b_shutdown_pull_test.dart` (6 ca). Bản beta **`v26.12.0502-beta.1`** (lượt release 47483817936; chủ dự án
  ủy quyền 05/12). Thẻ `v26.12.0501-beta.1` trượt job Windows (FileVersion ngày 01-09, sửa PR #123, AKB `ISS-20261205-1207-f0c1`,
  phiếu KN-0026 gửi bộ quy ước) - giữ thẻ, không Release. Kế: NB1b-2 (phiếu BG-0003 mục 2.3).
- [x] **NB1b-2** (05/12/2026, PR #125 đã gộp qua `duyet-pr.py --gop` - 41f358a): gỡ đăng nhập/đồng bộ máy chủ/email chuyển tiếp/ví chung qua máy chủ;
  Pro `.tsulic` + Play trên thiết bị (`tsumind_ui` v0.14.0); bước dọn lần chạy đầu `qt.nb1b.cleaned`; `ecosystemDomain` = `tsumind.com`.
  Rà độc lập opus ĐẠT (điều kiện đã sửa), CI xanh. Web app `/app/` tự deploy sau CI main (ADR-0024) ⇒ web cũng hết đồng bộ.
  Chưa cắt thẻ beta (chờ chủ dự án chọn thời điểm: người dùng vừa nhận NB1b-1 cần thời gian Kéo về). Đã báo phiên tsudev (HD-0027).
  👤 khoá công khai `.tsulic` THẬT ⇒ điền `apps/app/lib/pro/license_keys.dart` (tới lúc đó bản ngoài
  cửa hàng ẩn nút mua Pro web). Kế: NB1b-3 (mục 3-4 Phase NB1b: xuất báo lỗi ra tệp, `/privacy` + `bao-mat` theo ADR-0008, bỏ
  `INTERNET` nếu được, test chế độ máy bay). Lưu ý cho NB1b-3: `qr_pay_page` gửi tới `dl.vietqr.io` (có hộp đồng ý) - đối chiếu E1-E5.
- [x] **NB1b-3** (05/12/2026, nhánh `feat/nb1b-3-bao-loi-privacy`): "Xuất báo lỗi ra tệp" (`lib/diagnostics/error_log.dart`, Cài đặt +
  màn lỗi khởi động, không thông điệp lỗi/dữ liệu); trang `/privacy/` + `bao-mat` viết lại + trang chủ/tính năng hết nói đồng bộ;
  Android release gỡ `INTERNET` (`tools:node="remove"`, chặn cả số liệu ML Kit); gỡ nút `dl.vietqr.io` (URL kèm số tài khoản - ADR-0008
  2.2); test máy bay mở rộng. Rà soát: `docs/security-reviews/20261205-nb1b-go-dong-bo-may-chu.md` mục 8. 👤 khi phát hành bản NB1b:
  khai lại An toàn dữ liệu Play = không thu thập + đổi URL chính sách sang `/privacy/` (`docs/store/google-play.md`); đo proxy trên
  máy thật. Phiếu **WEB-0007** (website chính: không tài khoản + `/privacy/`) ĐÓNG 05/12 - tagline thẻ `/apps` đã đổi, PR tsumind#506. Kế: Phase NB1c (`.tsubak` + đồng bộ LAN) - cần `tsulink` (phiếu TL2).
- [x] **NB1c-1** (08/12/2026, PR **#143 ĐÃ GỘP** squash `3cd0ca6` qua `duyet-pr.py --gop`, ADR-0026): sao lưu/nhập `.tsubak` qua `tsulink`
  **v0.13.1** (`5e44d6b`, vá cargokit `compileSdk = 37` - LO-0021 ĐÓNG ở tsulink) - bản ghi rõ chuẩn tắc + CSV + ảnh, mã hoá bắt buộc, nhập =
  hợp nhất LWW một giao tác; web giữ `.qtbak`. Rà độc lập opus 2 vòng ĐẠT (đã sửa: `HlcClock.absorb` kẹp giờ máy + 24 giờ để bản sửa sau khi
  nhập thắng LWW, test lùi giao tác + ví bị khoá, thông báo mật khẩu ngắn). Test: lõi 116, app 164 + 1 bỏ qua; `tsulink` thật 162/162 với thư viện
  dựng từ thẻ. CI xanh toàn bộ. GitGuardian bắt `password: '<giả>'` trong test ⇒ đưa vào hằng + gom nhánh (duyet-pr đòi mọi check xanh, AKB).
  Kế: **NB1c-2** (đồng bộ LAN `LinkNode` + ghép đôi QR, CI dựng `libtsulink_dart`, trần cỡ tệp, trường tiền sai kiểu - PLAN). Đo cỡ APK thêm
  thư viện Rust ở thẻ phát hành kế ⇒ cập nhật AGENTS B.4.
- [x] **NB1c-2a** (08/12/2026, PR **#145 ĐÃ GỘP** qua `duyet-pr.py --gop`, ADR-0027): đồng bộ LAN giữa máy của cùng một người qua `tsulink`
  (`LanBridge` + màn `TsuLinkSyncScreen`, Android bật lại `INTERNET` + gỡ `datatransport`/`WebViewActivity`, cổng CI manifest gộp).
  Rà độc lập opus vòng 1 ĐẠT CÓ ĐIỀU KIỆN - đã sửa đủ 3 phải sửa + 6 nên sửa (phiếu `docs/security-reviews/20261208-nb1c-2a-dong-bo-lan.md`).
  Rà vòng 2 ĐẠT. Test: lõi 117, app 176 + 1 bỏ qua (LAN 12/12); CI xanh (cổng manifest gộp chạy thật ở job Android). Kế: **NB1c-2** còn lại (CI dựng `libtsulink_dart`, trần cỡ `.tsubak`, trường tiền sai kiểu - PLAN), NB1c-2c ảnh qua LAN. Phiếu gửi: **XD-0028** (tsulink: lọc dữ liệu GỬI
  theo thiết bị - chặn NB1c-2b ví chung), **XD-0029** (tsumind-ui-flutter: `tsumind_ui_link` ghim tsulink v0.13.1 ⇒ gỡ
  `dependency_overrides`). 👤 thử hai máy thật cùng LAN + đo proxy bản Android (kèm bản nâng cấp từ bản cũ).
- [ ] **NB1r lịch phát hành** (chủ dự án ủy quyền 05/12/2026, PLAN Phase NB1r): beta GitHub từ `main` sau khi gộp #126/#127, không sớm
  hơn 12/12/2026 ⇒ báo số phiên bản cho HD-0027; **Play Console sau 25/12/2026** theo quy trình báo trước + chủ dự án đăng nhập
  trình duyệt + agent tự điền (phiếu toàn hệ **DP-0008** gửi bộ quy ước 05/12, chờ phiên điều phối). #126/#127 đã gộp.
  **Gộp PR**: agent tự gộp bằng `duyet-pr.py --repo tsumind-org/qulythuchi --pr <n> --gop` chạy ĐỨNG RIÊNG (không `cd`/`&&`/pipe - ghép
  thì lệnh rơi sang bộ phân loại và bị chặn; DP-0009 mục 7). Làn C thêm `--da-ra` + `--ra-doc-lap` (subagent opus). Phiếu **KN-0028**
  (bộ quy ước, 05/12): ghi quy tắc này cho mọi agent + rà mẫu quyền - phiên điều phối gộp vào Phase BQ24.
- [x] **qulythuchi#129** (05/12/2026): dòng bản quyền tsudev → TsuMIND (NOTICE + macOS), chủ dự án Approve tay, đã gộp (9276ed1).
- [x] **HD-0025** (ADR-0022): PR #121 đồng bộ v13.38.0 đã gộp. `duyet-moi-truong.py` có ở thư mục hook của máy.
- [ ] `[OWNER]` Environment `release` (khoá ký APK) và `production` chỉ có `branch_policy`, KHÔNG có required reviewer ⇒ job ký chạy không
  chờ duyệt, công cụ ADR-0022 không có tác dụng (rà độc lập opus 05/12). `production` bỏ người duyệt có chủ đích (ADR-0024); `release`:
  `docs/RELEASE.md` mục 4 khuyến nghị bật. Agent KHÔNG sửa cấu hình Environment (HD-0025 mục 2) - chủ dự án quyết.
- [x] **TM7b B9** (05/12/2026, nhánh `feat/tm7b-b9-issuer-tsumind`): `sync-api` issuer OIDC + kênh RP sang `tsumind.com` (gộp phần máy chủ
  của HD-0027); rà soát `docs/security-reviews/20261205-b9-issuer-tsumind.md`. PR #131 (rà độc lập opus ĐẠT); deploy tự chạy sau CI. 👤 đo một lần
  đăng nhập thật trên bản app cũ bằng tài khoản đã có (không thêm dòng `users`). Kế TM7b: Email (chờ TM10), B10 (updater `*.tsumind.com` - làm được, B8+B9 xong), B7 cổng CI.
- [x] **TM7b Email** (06/12/2026, nhánh `feat/tm7b-email-tsumind`): `security@`/`contact@` → `@tsumind.com` (TM10 email đã xong) + URL sót
  B9 (README, gói, DAST, og-image) - PR #132 đã gộp. **B10** xong (kiểm, app chưa có updater - HD9R/DP-0003). **B7** cổng
  `NAMING_LEGACY=full NAMING_STRICT=1` trong CI (nhánh `chore/tm7b-b7-cong-ten-cu`). Còn TM7b: Play Console đổi tên "TsuMIND Pro" +
  email Liên hệ/IARC `contact@tsumind.com` - chủ dự án ủy quyền 06/12 và CHỐT gom đợt Play sau 25/12/2026 (phiếu BG-0005).
  B7 đã gộp #136; bộ quy ước v13.47.0 (#137); HD-0042 ĐÓNG.
- [x] (06/12/2026, HD-0042) `duyet-pr.py` bản ADR-0024: đã kiểm lại - mọi tệp trong thư mục hook của máy (kể cả `kiem-tai-khoan-may.sh`)
  trùng khớp bộ quy ước `v13.48.1` (cài 07:15 06/12), `test-duyet-pr.py` 91/91 đạt, có nhánh Dependabot (thoát 3 ⇒ `--da-ra`, MAJOR thêm
  `--ra-doc-lap`). Không cần cài lại. PR Dependabot kế: gộp thẳng bằng `duyet-pr.py` (không gom vào PR của máy nữa).
- [x] (06/12/2026) Đồng bộ bộ quy ước `v13.49.0` (KN-0029 đã đóng ở bộ quy ước): repo không có bản `check-naming.sh` chép riêng (CI gọi
  `.standards/`). Theo NAMING_CONVENTION mục 13 mới: `pdf_table_test.dart` + `scripts/android-keys.sh` chuyển sang `TMNC-EXCEPTION` tại dòng,
  `pbxproj` đổi mẫu theo định danh sang theo số dòng, bỏ mẫu chết `tsu-sign-in-tsudev`. Còn miễn theo tệp TẠM: `services/sync-api/` (gỡ ở NB1d),
  `docs/store/google-play.md` (đợt Play sau 25/12), `docs/security/trust.json` (đo lại trên host mới, HD-0007), `docs/PLAN.md`.
- [x] (06/12/2026) **DP-0010** ĐÓNG: bộ quy ước `v13.50.0`; Phase **PC1 - ⏰ Play Console (sau 25/12/2026)** trong PLAN (gom Play của
  NB1r + TM7b); `docs/store/google-play.md` bảng điền đợt 26/12 cho app mới `com.tsumind.qulythuchi`; `IDENTITY.md` mô tả hết nói đồng
  bộ/Pro cần tài khoản. KHÔNG thao tác Play Console trước 26/12/2026.
- [ ] **HD-0027** (phiên tsumind TM11, 05/12/2026): `services/sync-api` đổi issuer OIDC + `/api/rp/entitlements*` sang
  `https://tsumind.com` (issuer phải đổi cùng deploy). PR máy chủ riêng; app không cần bản mới vì NB1b-2 gỡ hẳn đăng nhập ⇒ báo phiên
  tsumind "phiên bản app tối thiểu = bản NB1b-2". Máy chủ đóng ở NB1d.
- [ ] (07/12/2026) Chủ dự án ủy quyền làm tiếp tới hết task/Phase + muốn nới quyền máy; agent không tự sửa quyền (KN9R/ADR-0014) ⇒
  phiếu **XD-0022** - bộ quy ước XONG `v13.52.0` (bỏ 4 `ask` D1 production; xoay khoá KHÔNG nới, ADR-0003 giữ) ⇒ 👤 chạy
  `ap-mau-quyen.py --ghi` để máy áp mẫu mới; sync repo lên v13.52.0 ở phiên kế.
- [x] **XK-0002** ĐÓNG hẳn (07/12/2026): XD-0004 đã NULL `rpPublicJwk`, tệp khoá đã xoá, CI không dùng; bảng XK3 bộ quy ước đã sửa (PR #323).
- [x] XD-0004 xong (phiên tsudev 05/12/2026): `rpPublicJwk` client `qulythuchi` ở Neon = NULL, client OIDC còn giữ; không khách mua Pro
  theo tài khoản (chỉ dòng OWNER) ⇒ không cần cấp `.tsulic` bù. Việc 👤 còn: khoá công khai `.tsulic` THẬT cho app (HD-0012).

- [x] Deploy production qua GitHub Actions (ADR-0024, `deploy.yml`): tự chạy sau CI xanh trên `main`; secret ở
  Environment `production` (chỉ `main`). Token Cloudflare hết hạn ~28/02/2027 ⇒ 👤 tạo token mới (RELEASE 4b) rồi
  `gh secret set -f ~/.config/tsumind/qulythuchi-cloudflare.env --env production` (tài khoản admin `tsudev-tsudev`).
- [ ] **TK1** (phiếu `20261201-TK1`): chờ ADR-0003 (tsumind-standards) chấp nhận + phiên điều phối báo bắt đầu; qulythuchi
  có D3 production ⇒ cân nhắc giữ token tầng 2 (ghi lý do). Deploy đã qua CI (ADR-0024).
- [ ] **UIF3** (phiếu `20261201-UIF3`, không gấp): LG4 thay màn chào - gỡ `TsuSignInScreen`/`TsuSignInOption` ở
  `onboarding.dart` (TM11 của `tsumind_ui` sẽ xoá); xong nhắn phiên `tsudev-ui-flutter` hoặc ghi STATE repo đó.
- [ ] **TM7b** (phần chờ đổi tên TsuMIND, `docs/PLAN.md` Phase TM7b): kiểm điều kiện mở khoá đầu mỗi phiên
  (`curl -sI https://qulythuchi.tsumind.com`, tag `tsumind-ui-flutter` có gói `tsumind_ui`, phiếu TM5/TM10). Đạt ⇒ làm ngay.
- [x] **B8 `com.tsumind.qulythuchi`** (05/12/2026, PR #128 đã gộp - 3919982): Android/iOS/kênh/URL scheme đổi; Linux/macOS
  giữ ID (0.5.1); SKU giữ. Rà soát `docs/security-reviews/20261205-b8-dinh-danh-tsumind.md`. 👤 ứng dụng Play MỚI `com.tsumind.qulythuchi`
  (giữ app cũ tới TM11) - gộp vào đợt Play sau 25/12 (NB1r). Ghi chú beta kế: cài như app mới, chuyển dữ liệu bằng Xuất/Nhập `.qtbak`.
- [ ] **PRO3 + PRODUCT_POLICY 7.5 (v10.7.0 bỏ Q3)**: điều khoản app đã đổi (hết Pro giữ mọi tính năng) nhưng mã máy chủ
  vẫn có cổng 402 đồng bộ khi `PRO_ENFORCE=on` ⇒ gỡ cổng đồng bộ/tệp (giữ huy hiệu/giao diện Pro); 👤 KHÔNG bật
  `PRO_ENFORCE` cho tới khi xong.
- [ ] **Phiếu `20261126-QT6` (chủ dự án 26/11, ưu tiên)** - `logs/handover/20261126-QT6_*.md`; kèm `20261126-LG4` (chuẩn v8.0.0, bỏ nhắc đăng nhập tự động) và `20261126-SEC3`.

> **Phiên kế tiếp:** đọc phiếu `logs/handover/20261125-03_viec-phien-sau.md` (hiện trạng, việc, bẫy mới). Bảng việc
> chờ 👤 vẫn ở phiếu `20261124-03` mục 2.

Agent tự làm:
- [ ] Theo dõi VirusTotal/AV của `v26.11.2501-beta.1` (bản đầu trên Flutter 3.50); theo dõi upstream
  libsodium_dart_bindings#245 để gỡ `third_party/sodium`.
- [ ] UI2 còn: kiểm font dự phòng trên máy có Arial; `tsudev_ui` theo bảng Sáng v6.0.0 khi gói nâng.
- [ ] Ngân sách APK: chờ 👤 chọn phương án (a)/(b)/(c) (phiếu 20261125-01 mục 1.4).
- [ ] Chuyển `material_ui` khi `tsudev_ui` chuyển (phiếu tsudev-ui-flutter 20261125-MUI1; v0.5.0 chưa).
- [ ] QR vai XÁC NHẬN: `tsudev_ui` v0.5.0 đã có `TsuXdApprover` - kiểm QR2b phía tsudev.com.
- [ ] Sau mỗi tính năng: cắt thẻ beta mới, theo dõi job VirusTotal.

Chờ 👤 (agent xử lý khi 👤 báo kết quả - phiếu 20261124-03 mục 2):
- [ ] 👤 Mua thử Pro + Ủng hộ trên điện thoại (`docs/store/google-play.md` bước 4b); kết quả ⇒ phiên tsudev ghi QT5 mục 4.
- [ ] 👤 Nghiệm thu P9 ví chung bằng HAI tài khoản tsudev thật (`logs/handover/20261119-03_p9-xong.md` mục 2b); thử
  đăng nhập `/app/`; gửi thử một thư tới địa chỉ chuyển tiếp thật.
- [ ] 👤 Nghiệm thu P7b ảnh hoá đơn (`logs/handover/20261120-03_p7b-tep-dinh-kem-xong.md` mục 2b).
- [ ] 👤 Thử Quét hóa đơn trên máy tính với ảnh hóa đơn thật (bản `v26.11.2403-beta.1`, phiếu 20261124-03 mục 2).
- [ ] 👤 Thử "Quét để đăng nhập" trên điện thoại (APK `v26.11.2403-beta.1`) với QR ở tsudev.com (phiếu 20261124-03 mục 2).
- [ ] (Tuỳ chọn) 👤 uỷ quyền gửi thư Cynet (`docs/store/antivirus.md` mục 2).
- [ ] ~~👤 Bật `PRO_ENFORCE=on`~~ HOÃN: mâu thuẫn PRODUCT_POLICY 7.5 v10.7.0 (xem hàng đợi PRO3). Xoá dữ liệu thử nghiệm D1/R2 vẫn chờ 👤.
- [ ] 👤 Play: tài khoản tsudev cho người duyệt Google (có Pro) + điền ở "Quyền truy cập ứng dụng"; Thử nghiệm kín
  12 người × 14 ngày khi có bản chính thức.
- [ ] Apple: 👤 Apple Developer Program (đầu 2027) ⇒ tsudev.com bật Apple; workflow đã sẵn bước notarize (bí mật APPLE_*).

Sau khi 👤 nghiệm thu P9 + P7b + mua Pro (phiếu 20261124-02 mục 3):
- [ ] Bản chính thức `vYY.M.DDNN` ⇒ bật kênh gói (`docs/RELEASE.md` mục 6) ⇒ AAB Thử nghiệm kín ⇒ trang Tải về.

Phiên khác làm:
- [ ] Thẻ tsudev.com/apps: phiếu `~/projects/tsudev/logs/handover/20261118-QT3_*` (phiên tsudev).

## Đang thực hiện

| Task | Agent | Bắt đầu |
| --- | --- | --- |

## Đã hoàn thành (mới nhất trên cùng)

- 05/12/2026 (phiên `qulythuchi-d3`): **PR #117, làn C (workflow: xoá apple.yml, ma trận chỉ Windows), rà độc lập: opus ĐẠT** - không nới quyền,
  không action mới, ký Windows/Android nguyên vẹn; góp ý không chặn (link tsudev.com ở release.yml, lý do loại trừ sync-api) đã xử lý ở PR
  sync v13.37.0. Siết kiểm JSON-LD (`check-dist.mjs`). CI main đỏ vì Maven Central 429 ⇒ thêm đệm Gradle cho job Android; kiểm khói
  deploy chuyển sang `qulythuchi.tsumind.com` (host cũ nay 301). Bộ quy ước v13.36.0 → **v13.37.0**.

- 04/12/2026 (phiên `qulythuchi-d2`): bộ quy ước v10.10.0 → **v13.36.0**; **UT1** dừng Linux/macOS/iOS (gỡ `apple.yml`, ma trận chỉ
  Windows, website trạng thái "Tạm dừng"); **XK-0002** gỡ khoá RP (xoá secret Worker + `shred` tệp); **ADR-0025** + Phase NB1a-d;
  Kế hoạch huy hiệu (HH1/HD4R); JSON-LD website. Phiếu đóng: UT1, HD4R, CT0, XK-0002 (phần repo).

- 01/12/2026: **MH1 xong phần agent** (chủ dự án uỷ quyền): mật khẩu keystore Android RAW_TOKEN ⇒ KEY=VALUE ở
  `~/.config/tsumind/qulythuchi-android-{upload,apk}.env`, tách khỏi `~/khoa-ky/qulythuchi`; `android-keys.sh` đọc tệp
  mới; `rp.jwk` về `~/.config/tsumind/`. Vân tay khoá không đổi. 👤 đã sao lưu ngoại tuyến bằng `age` (hai tệp
  `.age` tách nơi) ⇒ MH1 ĐÓNG. Chi tiết phiếu MH1 mục 4.

- 01/12/2026: **Chặn lỗi mất dữ liệu Windows trước phát hành** - PR #100 đổi `CompanyName` TsuDEV→TsuMIND làm
  `%APPDATA%\<CompanyName>\Quly Thu Chi` (khoá DPAPI + CSDL + cài đặt) đổi chỗ ⇒ bản kế tiếp sẽ hiện app trống. Thêm
  bước chép lần chạy đầu `lib/data/legacy_dir_native.dart` (6 test; rà soát `docs/security-reviews/20261201-b8-thu-muc-du-lieu-windows.md`,
  kèm phân tích B8 từng nền tảng). 👤 nghiệm thu khi có bản Windows mới: nâng từ `v26.11.2501-beta.1` giữ nguyên dữ liệu.

- 01/12/2026: **TMD1 xong phần repo** - `qulythuchi.tsumind.com` gắn song song (PR #109, Deploy `249fc30`), đo ĐẠT (phiếu
  TMD1 mục 5). CI `App Flutter` từng đỏ do GitHub release-assets `618 jwt:expired` khi tải `libsqlite3mc` (lỗi hạ tầng,
  chạy lại xanh). B9 chờ TM5 (issuer IdP vẫn `tsudev.com`).

- 01/12/2026: PR #108 (bộ quy ước v10.10.0, check bắt buộc đổi tên `Quy ước`; ruleset do phiên điều phối đổi,
  TM7XR-CK2) tự merge theo ADR-0002.

- 01/12/2026: PR #106 (UIF2 `tsumind_ui` v0.12.0) tự merge theo ADR-0002 (phiếu AM1) - mọi check xanh. Repo chỉ cho
  squash merge. TMD1 phần mã: `/auth/*` ở host phụ ⇒ 302 về `PUBLIC_ORIGIN` (rà soát `docs/security-reviews/20261201-host-phu-tsumind.md`).

- 01/12/2026 - **UIF2** (phiếu `20261201-UIF2`): `tsudev_ui` v0.4.0 → `tsumind_ui` v0.12.0; bỏ `ProNotice` 7.3 +
  `hasCloudSync`, `proWebUrl` về `lib/pro/channel.dart`, `removeLegacyLocalKeys` khi mở app (có test). `flutter analyze
  --fatal-infos` sạch, `flutter test` 169/169, naming 390 → 383. Còn lại cho **LG4**: màn chào `TsuSignInScreen` (ngừng
  dùng, đang `ignore_for_file`) ⇒ luồng trình duyệt + `TsuAccountTile`.

- 30/11/2026 - Phiên `qulythuchi-30` (agent-qulythuchi, AKB `SES-20261130-1802-c037`): **TM7 B11** PR #99 (URL GitHub
  → `tsumind-org`, 13 dòng gãy cosign/attestation/virustotal, bộ quy ước v6.0.0 → **v10.7.0**, điều khoản Pro 7.5 mới);
  **TM7 phần 1** PR #100 (TsuDEV → TsuMIND hiển thị + định danh + logo nhà làm, tên miền gom một chỗ, winget
  `tsumind.QulyThuChi`, allowlist; 1312 → 390 dòng; Phase TM7b ở PLAN). LÊN PRODUCTION `deploy-2026.11.30.1` (chỉ
  `wrangler deploy` bằng token - xem việc 👤 Cloudflare). Phiếu TM7 mục 7 đã ghi. 👤 cài clang (kho gương bizflycloud vì mạng không tới archive.ubuntu.com) ⇒
  `flutter test` cục bộ 169/169 xanh.
- 25/11/2026 - Phiên `qulythuchi-11` (agent-qulythuchi, AKB `SES-20261125-1124-2cfb`): gộp toàn bộ PR tồn (#89 do 👤,
  #96, #92, #93 + #94, #95, #91, #97). #90 bị gộp nhầm vào nhánh của #89 (GitHub chưa đổi đích) ⇒ cherry-pick thành #96
  (AKB `LES-20261125-1143-8975`). **UI2 đợt 2** PR #97: hoạ tiết đầu/chân trang, nền thẻ theo thể loại bằng hoạ tiết CSS
  thuần, icon chuyển động khi rê (tắt dưới reduced-motion). **Beta `v26.11.2501-beta.1`** - bản đầu trên Flutter 3.50.1:
  đủ 3 desktop + APK, Sigstore + SLSA, VirusTotal đạt, đã công bố. LÊN PRODUCTION `deploy-2026.11.25.2`: 200 mọi đường
  chính; Playwright 30 tổ hợp 0 lỗi; trang chủ 4G chậm + CPU ×4 LCP 1,18 s, CLS 0; `/app/` nền giấy v6.0.0. Phiếu mới
  `20261125-03`.
- 25/11/2026 - Phiên `qulythuchi-10` (agent-qulythuchi, AKB `SES-20261125-0937-994b`): **UI2 đợt 1** (Playwright
  headless, quay khung hình tải lạnh, 6 trang × 3 khổ × Sáng/Tối + `/app/`): PR #92 site - preload Be Vietnam Pro
  400/600 + `@font-face` dự phòng đo thật (hết đổi bề rộng chữ khi Ctrl+F5), tràn ngang 45 px trang chủ 360 px
  (`minmax(0, 1fr)`); PR #93 `/app/` - màn chờ theo Sáng/Tối (trước: nền đen trống 13-15 s), chữ "TsuDEV"; PR #94 sync
  tsudev-standards **v6.0.0** (nền Sáng giấy `#EEF1F5`, sinh lại `tokens.g.dart`). Phiếu 01 mục 1.5: bản phát hành Linux
  KHÔNG sập khi thiếu Secret Service (sập chỉ ở bản dựng clang cục bộ) ⇒ PR #95 hướng dẫn GNOME Keyring/KeePassXC trên
  màn lỗi. gitleaks đỏ ở PR mới là do quét `--all` gặp nhánh #89. #89 chưa gộp ⇒ chưa cắt beta. Phiếu mới `20261125-02`.
- 25/11/2026 - Phiên `qulythuchi-09` (agent-qulythuchi, AKB `SES-20261125-0104-52cc`): **Flutter 3.50.1 / Dart 3.14.0**
  + sodium 4.1.5+1 + pdfrx 3.1.0 + sqlite3 3.9.2 (sqlite3mc 2.7.0) - PR #87 (đã gộp): vector conformance khớp, minisign
  libsodium hợp lệ, test CSDL mẫu từ sqlite3 3.9.1, 167 test app, phiếu rà soát `20261125-nang-flutter-sodium`; Flutter
  3.50 đánh dấu lỗi thời `flutter/material` ⇒ chặn từng dòng (76) chờ `tsudev_ui` (phiếu MUI1); AGP 9.1.1. Hook sodium
  hỏng macOS/iOS (posix_spawn, upstream #245) ⇒ vá tạm `third_party/sodium` PR #89 (17/17 xanh). **SEC2** PR #88 (đã
  gộp): `/security/` + `docs/security/trust.json` (SSL Labs A+, Observatory A+ 150, Scorecard 7.1, BP passing, Sigstore
  + VirusTotal 0/73), `security.txt` mailto security@. LÊN PRODUCTION `deploy-2026.11.25.1` (Playwright `/app/` Sáng +
  Tối 0 lỗi console). Đo khởi động desktop PR #90 (chạy lại: Windows 429, macOS 323, Linux 415 ms). APK thin đo 38,5 MB.

- 24/11/2026 - Phiên `qulythuchi-08` (agent-qulythuchi, nối phiên bị tắt đột ngột 22:32): khôi phục sau sự cố (5
  object git + `refs/stash` + `.github/dependabot.yml` + 4251 tệp `apps/site/node_modules` bị cắt về 0 byte ⇒ chuyển
  object rỗng ra ngoài, `git fetch`, fsck sạch; `npm ci` lại; AKB `ISS-20261124-2309-41e4`). PR #80: dependabot bỏ qua
  typescript major (#79 đỏ: TS 7 vs peer typescript-eslint `<6.1.0`) ⇒ #83 (npm sync-api) + #82 (actions) gộp; #84/#85
  đóng (cần Dart 3.14). **AhnLab-V3 đã gỡ cờ** ⇒ bỏ nháp `v26.11.2401-beta.1` + `v26.11.2402-beta.1` (zip 0/7x; DLL
  còn Cynet). Ngân sách tốc độ: website LCP trung vị 1,9 s, CLS ≤ 0,053, JS 2,2 KB (đạt); APK arm64 ~57 MB cài /
  ~27,5 MB tải (vượt, ghi B.4). Vision macOS có tiếng Việt `vi-VT` (ADR-0021 mục 5, PR #81). LÊN PRODUCTION
  `deploy-2026.11.24.3` (Worker `db6c9687`, màn chào TsuSignInScreen; Playwright `/app/` Sáng + Tối 0 lỗi console) và
  `deploy-2026.11.24.4` (Worker `5ff4dc02`, #83; máy chủ 87 test): `/`, `/app/`, `/tai-ve/`, health, providers 200,
  `/auth/web/start` 302.
- 24/11/2026 - QR3 + chuẩn v5.3.0 (agent-qulythuchi, phiên `qulythuchi-07`, PR #78, ADR-0023, phiếu rà soát
  `20261124-qr3`, THREAT_MODEL T34): màn chào `TsuSignInScreen` (`tsudev_ui` v0.4.0, ô đồng ý 13.4), "Quét để đăng nhập"
  Android/iOS (`TsuXdLink.parse` ⇒ `/x/<id>` trong trình duyệt hệ thống ⇒ OIDC; QR không mang khoá E2EE); theme điều
  hướng `tsuNavigationBarTheme`; knip 6.44.2 + ruff ghim, bước CI. Thẻ `v26.11.2403-beta.1` tự công bố (VirusTotal sạch).

- 24/11/2026 - OCR desktop + widget iOS + UI1 + chuẩn v5.1.0 (agent-qulythuchi, phiên `qulythuchi-07`):
  **OCR hóa đơn trên desktop** (ADR-0021, phiếu rà soát `20261124-ocr-desktop`, T33): Windows.Media.Ocr (C++/WinRT trong
  runner), Vision (macOS, + entitlement `files.user-selected.read-only`), Tesseract hệ thống (Linux, `.deb` Recommends
  `tesseract-ocr-vie`); không thêm DLL vào gói; job CI `desktop-ocr` chạy engine THẬT ⇒ đúng nguyên văn trên cả 3 (PR
  #74). **Widget "Ghi nhanh" + Quick Actions iOS** (ADR-0022, phiếu `20261124-widget-ios`): target WidgetKit thêm vào
  pbxproj, không dữ liệu/App Group; `apple.yml` kiểm `.appex` (PR #75). **UI1** (phiếu `20261124-QR1`): biểu tượng
  thanh điều hướng ≥ 3:1 Sáng/Tối + test chặn tái phát; `.standards` v5.1.0 + cổng cây sạch sau build (PR #73).
  CHANGELOG #76. App 159 test. LÊN PRODUCTION `deploy-2026.11.24.2` (Worker `fa8d1759`): `/`, `/app/`, health,
  `/tai-ve/`, providers 200. Thẻ `v26.11.2402-beta.1`: dựng đủ 3 desktop + APK, ký Sigstore + SLSA; NHÁP vì AhnLab-V3 gắn cờ zip Windows (cùng DLL). AhnLab quét lại
  24/11 chiều: `v26.11.2401-beta.1` vẫn cờ ⇒ giữ nháp.

- 24/11/2026 - Nhập sao kê PDF, kể cả có mật khẩu (agent-qulythuchi, phiên `qulythuchi-1f`, ADR-0020, phiếu rà soát
  `20261124-sao-ke-pdf`, THREAT_MODEL T32): `pdfrx` 3.0.0 (PDFium, ghim) chỉ lấy chữ; lõi `pdfGlyphsToRows` dựng bảng
  (cột theo hồ sơ chiếu dòng giao dịch + tiêu đề; gộp diễn giải xuống dòng chỉ ở cột chữ + cùng trang; bỏ tiêu đề lặp);
  đi tiếp luồng ghép cột CSV/XLSX. CSP `/app/` thêm `blob:` vào `connect-src` (đo bằng Playwright). Lõi 7 test, test app
  khứ hồi PDF do app xuất (60 dòng, 3 trang, PDFium thật trên CI). PR #68 CI xanh (cả iOS/macOS/Android). LÊN PRODUCTION
  `deploy-2026.11.24.1` (Worker `499f067b`): `/`, `/app/`, health, `/tai-ve/`, `pdfium.wasm` 200; Playwright trên
  production nhập PDF thử ra 3 giao dịch, 0 lỗi console. Linux dev cần clang cho `flutter test` (AGENTS.md B.2).

- 24/11/2026 - Play mở bán thử (agent-qulythuchi, phiên `qulythuchi-1f`, 👤 uỷ quyền): tài khoản dịch vụ
  `play-billing-b2@tsudev-com` mời vào Play Console (chỉ Quly Thu Chi: xem tài chính + quản lý đơn); lợi ích gói Pro;
  Thử nghiệm giấy phép = "TsuDev Compass noi bo" (cấp tài khoản, đã báo phiên app-la-ban); kích hoạt `tsudev_pro`/`nam`
  + `ung_ho_*`. Kênh B2 ĐẠT (`thu-b2-play.mjs`: 422 với token giả). Còn 👤 mua thử trên điện thoại.

- 23/11/2026 - Play sản phẩm + kênh gói + dọn (agent-qulythuchi, phiên `qulythuchi-1f`): Play nội bộ ĐÃ xuất bản
  (👤 xác nhận); hồ sơ thanh toán có sẵn ⇒ tạo `tsudev_pro`/`nam` + `ung_ho_*` ở bản nháp (PR #62, #63). Test máy chủ
  chập chờn sửa bằng `CLEANUP_SAMPLE_RATE` (PR #60). Phiếu SEC1 ĐÓNG (PR #61). `packaging/package.json` (PR #64, kênh
  `planned` tới bản chính thức). LÊN PRODUCTION `deploy-2026.11.23.3` (Worker `18200764`): `/`, `/app/`, health,
  `/tai-ve/`, providers 200.

- 23/11/2026 - Android release đầu tiên (agent-qulythuchi, phiên `qulythuchi-1f`): 👤 tạo khoá APK + upload
  (`scripts/android-keys.sh`); vân tay ghi `docs/RELEASE.md` + ghim trong `release.yml` (PR #57, #59). Lần đầu dựng
  Android release lộ 2 lỗi: compileSdk 37 (flutter_local_notifications 23, androidx.core 1.19) + R8 thiếu lớp ML Kit
  Trung/Nhật/Hàn ⇒ `proguard-rules.pro`; thêm job CI Android (PR #58). `v26.11.2304-beta.1` có APK (ký `34:41:64:51...`,
  versionCode 26112304, 0/73 VirusTotal); thẻ `v26.11.2302-beta.1`, `v26.11.2303-beta.1` hỏng, không Release.
  `deploy-2026.11.23.2` (Worker `c118a6e7`): trang Tải về có Android. Play: AAB vào bản nháp Thử nghiệm nội bộ
  (`docs/store/google-play.md` bước 4a); 👤 xác nhận ⇒ agent xuất bản cho danh sách "TsuDev Compass noi bo" (21:03).

- 23/11/2026 - P10 phần desktop + kiểm định (agent-qulythuchi, phiên `qulythuchi-1f`): `release.yml` (thẻ
  `vYY.M.DDNN[-beta.N]` ⇒ Windows zip, macOS zip sandbox, Linux deb + tar.gz; Android APK/AAB chỉ khi có khoá, Gradle
  chặn khoá debug; SBOM SPDX, SHA256SUMS ký Sigstore, chứng thực SLSA + bundle; Release nháp ⇒ VirusTotal ⇒ công bố),
  Environment `release` (chỉ thẻ `v*`), `scripts/package-linux.sh`, `scripts/android-keys.sh` (👤), `docs/RELEASE.md`;
  DAST `dast.yml` (ZAP baseline `/`, `/app/` + VirusTotal tên miền, hằng tuần). Sửa: Windows STL1011 (VS 18,
  local_auth_windows), thêm COEP `require-corp` (ZAP 90004; đã thử /app/ cục bộ + production: Argon2/sinh 24 từ chạy).
  PR #53 (log STD50), #54, #55 gộp. LÊN PRODUCTION `deploy-2026.11.23.1` (Worker `38c7ef91`): `/`, `/app/`, health,
  `/tai-ve/`, providers 200, `/auth/web/start` 302. RELEASE ĐẦU TIÊN `v26.11.2301-beta.1` (Pre-release): 4 tệp 0/74
  VirusTotal, `sha256sum -c` + `gh attestation verify` đạt. Thẻ `v26.11.2201-beta.1` lần chạy hỏng Windows, KHÔNG có
  Release (giữ thẻ, không xoá). Phiếu AV1 ĐÓNG.

- 22/11/2026 - STD50 bản sắc sản phẩm v5.0.0 (agent-qulythuchi, phiên `qulythuchi-2012`), phiếu
  `logs/handover/20261121-STD50_*` ĐÓNG. PR #51 (`.standards` v5.0.0; website nạp `tokens.css` + `products.css`,
  `data-product="qulythuchi"`, xoá `apps/site/src/styles/tokens.css`; app `gen_tokens.dart` gộp đè
  `products/qulythuchi.json` + bo góc `mem`, tiêu đề/số tiền lớn Be Vietnam Pro 600/700 kèm OFL; màu navy cứng ở web
  app/widget Android đổi sang nền chung) gộp `153ab16`. PR #52 (bố cục `bang-dieu-khien` trang chủ website: thanh mục
  trái + thẻ số liệu; hoạ tiết `cot-tang-truong` một hình học cho hero, og-image, thẻ tổng số dư app) gộp `c599394`.
  Cả hai CI xanh (cả iOS/macOS); app 143 test. Ảnh trước/sau `logs/anh/20261121-STD50/`. LÊN PRODUCTION
  `deploy-2026.11.22.1` (Worker `68af605a`): `/`, `/app/`, health, `/tai-ve/`, `/og-image.png`, providers 200; trang
  chủ có `data-product="qulythuchi"`. Ảnh nổi bật Google Play GIỮ bản cũ (đã nộp) - đổi khi cập nhật hồ sơ Play.

- 21/11/2026 - STD43 + việc dở phiên 429b (agent-qulythuchi, phiên `qulythuchi-fa79`): `.standards` v4.3.0; máy chủ
  `GET /api/v1/auth/providers` (hỏi IdP tsudev.com, đệm 5 phút, danh sách trắng google/apple/github, IdP lỗi ⇒ Google +
  GitHub, không bao giờ Apple), `idp_hint=apple` được nhận; app dựng nút theo danh sách + nút Apple theo HIG. Phiếu rà
  soát `20261121-std43-idp-providers`. Lúc làm, tsudev chưa đưa endpoint lên production (404 ⇒ dự phòng, như cũ).
  BP 16946 `crypto_pfs` sửa lời giải thích theo đo thật (TLS 1.3 mặc định có PFS; edge còn nhận bộ mã TLS 1.2 RSA
  cũ - gói Cloudflare miễn phí không tuỳ chỉnh bộ mã; đặt Minimum TLS 1.3 là việc của cả zone tsudev.com, không
  tự làm) - đã nộp, vẫn passing 100%. Đối chiếu hợp đồng Play B2: 409 `purchase_pending` từng bị coi là biên nhận
  hỏng ⇒ sửa thành `purchase_unavailable` (thử lại), ADR-0019 bổ sung. PR #47 CI xanh (cả iOS/macOS), gộp `4606657`.
  LÊN PRODUCTION `deploy-2026.11.21.1` (Worker `d19d3ac0`): `/`, `/app/`, health, `/bao-mat/` 200;
  `/api/v1/auth/providers` = Google, GitHub (`source: idp`, endpoint tsudev #351 đã sống). Lúc đo, discovery OIDC
  tsudev.com trả 429 ⇒ `/auth/*/start` 502 mọi lối (lớp Cloudflare trước Render; tsudev vá #353). Phía ta PR #49:
  thử lại 429/503, discovery/JWKS đệm cũ ≤ 24 giờ, POST /token chỉ thử lại 429 - `deploy-2026.11.21.2` (Worker
  `fd413096`); đo lại `/auth/web/start` 302, `/`, `/app/`, health, providers 200.
- 21/11/2026 - Phiên `qulythuchi-429b` (bị cắt ngang): dependabot bỏ qua vitest major (#44), `.standards` v4.2.0 (#45).

- 21/11/2026 - GP1 Play Console bước 1-3 (agent-qulythuchi, phiên `qulythuchi-dd7b`): tạo app `com.tsudev.qulythuchi`
  (mã Play 4975262284467716976); 11/11 tờ khai Nội dung ứng dụng, danh mục Tài chính, liên hệ, trang thông tin vi+en
  (biểu tượng, ảnh nổi bật, 3 ảnh điện thoại) - tất cả LƯU, chưa gửi. Bước 4 (sản phẩm Play) DỪNG: chưa có hồ sơ thanh
  toán + chưa có AAB có BILLING. Hồ sơ: `docs/store/google-play.md`. Trang `/bao-mat` sửa (email/tên/ảnh đại diện,
  mục xóa tài khoản) - CHƯA lên production.

- 20/11/2026 - LG1 logo riêng Quly Thu Chi (agent-qulythuchi, PR #41, `deploy-2026.11.20.2`): ảnh gốc
  `assets/brand/source/logo-qulythuchi.png`; `no-white` + `iconTile`; dây chuyền sinh icon app 5 nền tảng + bộ đóng
  gói desktop; logo trong app, khối nhà làm TsuDEV, PDF xuất mang logo + chân trang tsudev; đã báo URL logo cho tsudev.
- 20/11/2026 - T7 app + PRO2 phần app (agent-qulythuchi, ADR-0019, phiếu rà soát `20261120-t7-app-pro`): `tsudev_ui`
  v0.2.0 ghim tag; quyền lợi qua `/me/entitlements` kiểm ES256 + JWKS, đệm ≤ 7 ngày; `X-Tsu-Installation`/`X-Tsu-Platform`;
  màn Pro 1 năm + điều khoản 7.5 nguyên văn; kênh `TSU_CHANNEL` (Android mặc định Play, không liên kết web); Play
  Billing `tsudev_pro`/`nam` + `ung_ho_*`; máy chủ `POST /api/v1/me/purchases/play` + `badge` thành viên; 402 theo
  `reason`; nhắc 7.6 (`maybeShowProRenewal`), mốc xoá 30/7 ngày, 7.3; THREAT_MODEL T30-T31. App đủ test (t7 25 ca, gồm
  6 ca 7.6), máy chủ 81 test; PR #36 CI xanh (cả iOS/macOS, ảnh đã xem), gộp `30c08fe`. LÊN PRODUCTION (Worker
  `6f4de037`): `/`, `/app/`, health 200; `purchases/play` 401 khi chưa đăng nhập.

- 20/11/2026 - PRO2 máy chủ (agent-qulythuchi, ADR-0018, phiếu rà soát `20261120-pro2-may-chu`): đồng bộ chuẩn
  v4.0.0 (Pro kỳ 1 năm không tự gia hạn); `purgeLapsedPro` chỉ chọn ứng viên theo đệm rồi hỏi `POST
  /api/rp/entitlements/status` ngay trước khi xoá (đã gia hạn ⇒ giữ + cập nhật hạn; ok quá 90 ngày/deleted ⇒ xoá;
  lỗi/unknown ⇒ hoãn 24 giờ; bỏ luật xoá theo 404 kênh RP); migration 0006 `pro_purge_checks`; máy chủ 76 test. PR #34
  gộp `f772b67`; LÊN PRODUCTION (Worker `434b4cc5`, 0006 áp D1 remote): `/`, `/app/`, health 200; đường Pro 401.

- 20/11/2026 - P7b Tệp đính kèm ảnh hóa đơn E2EE (agent-qulythuchi, ADR-0017, phiếu rà soát
  `20261120-p7b-tep-dinh-kem`): lõi `Attachment` + `AttachmentCipher` (khóa tệp riêng trong bản ghi `attachment` bọc bởi
  khóa ví, ngữ cảnh `attf|ví|giao dịch|tệp`, đệm 64 KiB) + `ImageSanitizer` (bỏ EXIF/GPS/ICC, JPEG ≤ 2000 px ≤ 2 MiB,
  trần 25 MiB/50 triệu điểm ảnh), vector `attachment-file`; máy chủ migration 0005 `wallet_files` + `/wallets/:wid/files/:id`
  (quyền thành viên, Pro chủ ví, hạn mức chung, dọn R2 ví chung); app schema v3 `blobs`, `FileSync`, 402 giữ ảnh cục bộ,
  mục "Ảnh hóa đơn" vi+en, đổi ví mã hóa lại ảnh. Lõi 101, máy chủ 71, app đủ test đạt; PR #32 CI xanh (cả iOS/macOS,
  ảnh chụp đã xem), gộp `aa7fff2`. LÊN PRODUCTION (Worker `f4291be8`, migration 0005 áp D1 remote): `/`, `/app/`, health
  200; đường tệp 401 khi chưa đăng nhập. CHƯA nghiệm thu bằng tài khoản thật (👤).

- 20/11/2026 - AP1 Apple CI (agent-qulythuchi): `.github/workflows/apple.yml` + `scripts/apple-simulator-run.sh` theo mẫu
  lotus-share#80 - iOS release `--no-codesign` ⇒ `.ipa` không ký (artifact 14 ngày), iPhone + iPad 13" giả lập `vi` (còn
  chạy 45 giây, không có `Khởi động thất bại: `, ảnh 2064x2752), macOS release giữ chữ ký ad-hoc của Xcode KÈM
  entitlements (sandbox bật thật, không ký lại `--deep`), kiểm tĩnh Info.plist/entitlements/không `aps-environment`/không
  khai `ITSAppUsesNonExemptEncryption=false`. Thêm `apps/app/ios/Runner/PrivacyInfo.xcprivacy` (UserID + email, không
  theo dõi). Lần chạy đầu xanh cả 2 job (run 44658455602, iOS ~20 phút, macOS ~8 phút); ảnh: iPhone màn chào tiếng
  Việt, macOS mở app (tiếng Anh vì máy chạy đặt en). PR #30 gộp `6394dab`.

- 20/11/2026 - T7 máy chủ Pro (agent-qulythuchi, phiên qulythuchi-28, ADR-0016 ĐÃ CHẤP NHẬN, phiếu rà soát
  `20261120-t7-may-chu-pro`): đồng bộ chuẩn v3.9.1; migration 0004 (đệm quyền lợi ≤ 24 giờ + băm mã cài đặt); kênh RP
  tsudev.com (`private_key_jwt`, kiểm JWS ES256/iss/aud/typ/sub); gate 402 `pro_required` (đẩy, tệp, tạo/mời ví chung,
  email; ví chung theo Pro chủ ví); `GET /api/v1/me/entitlements`; dọn bản mã khi Pro hết > 90 ngày; hạn mức 200 MiB +
  1 GiB; cờ `PRO_ENFORCE` (production `off`). Máy chủ 68 test đạt; PR #27 CI xanh, gộp `adc5e8c`. LÊN PRODUCTION
  (Worker version `cdc9a0d7`, migration 0004 áp D1 remote): `/`, `/app/`, health 200, `/api/v1/me/entitlements` 401
  khi chưa đăng nhập. 👤 đã đặt secret `RP_PRIVATE_JWK` + đăng ký khoá công khai (`kid` `qulythuchi-rp-c5128cae`) ở
  Neon tsudev; agent thử kênh RP thật: assertion đúng ⇒ `404 unknown_subject` cho sub giả, không token ⇒ 401. 👤 thử tài khoản thật: `/me/entitlements` ⇒ `status: ok` + JWS thật (nghiệm thu kênh RP).

- 19/11/2026 - T7 dừng trước khi viết mã (agent-qulythuchi, phiên qulythuchi-b2): T5/T6 ở tsudev chưa có mã, và tsudev
  ADR-0002 bác phương án app tự xác minh Play ⇒ 👤 chọn "phiếu trước, chờ T5". 👤 chốt thêm cho toàn hệ: miễn phí chỉ lưu
  cục bộ, đồng bộ/sao lưu đám mây là Pro, nhắc mỗi 30 ngày khi ≥ 2 thiết bị. Đã viết phiếu gốc
  `~/projects/logs/handover/20261119-PRO1_*` + phiếu con ở 22 repo + ADR-0016 (ĐỀ XUẤT); nhắn tsudev-55, tsucwico-c4,
  lotus-share-1c; tsuscan-56 đã xác nhận nhận phiếu.

- 19/11/2026 - P9 Ví chung gia đình (agent-qulythuchi, ADR-0015, phiếu rà soát `20261119-p9-vi-chung`): lõi
  `WalletSharing` (mã mời UUID + bí mật 32 B, bằng chứng BLAKE2b có khóa, khối chia sẻ `QS 01` = X-Wing + KEK trộn bí
  mật cặp, bọc theo phiên bản `swk|ví|ver`, mã an toàn); máy chủ migration 0003 (không gian bản ghi theo ví, quyền
  chủ/ghi/xem, xoay khóa trong một giao tác, `stale_key`, `shared_wallet`); app (CSDL schema v2, đồng bộ không gian ví,
  chủ ví kiểm bằng chứng trước khi chia khóa, tự xoay khi có người rời, màn Chia sẻ và thành viên + Tham gia ví chung,
  vi+en). Lõi 95, máy chủ 59, app 99 test đạt; PR #23 CI xanh, gộp `cc003d6`. LÊN PRODUCTION (Worker version `1665dbe4`, migration 0003 áp D1 remote): `/`, `/app/`, `/api/v1/health` 200; `/api/v1/wallets`, `/api/v1/invites/:id` 401 khi chưa đăng nhập; web app chứa màn ví chung. CHƯA nghiệm thu bằng hai tài khoản thật (👤).

- 19/11/2026 - P9a Tiện ích tài chính cá nhân (agent-qulythuchi, ADR-0014, phiếu rà soát `20261119-p9a-tien-ich`):
  số dư theo kỳ (chuyển số dư hiển thị, không bút toán), khoản thu nhiều đợt + thuế khấu trừ, thuế TNCN 2020/2026 +
  gross/net + nhắc hạn, QR VietQR/EMVCo (kiểm CRC, mở app ngân hàng qua dl.vietqr.io có đồng ý, tạo mã nhận), 157 tiền
  tệ ISO 4217, nhập theo tệp mẫu CSV/XLSX, ba lối đăng nhập + chế độ khách, máy chủ gửi `idp_hint`. IdP tsudev.com nhận
  `idp_hint` ở tsudev#326 (QT4, phiên tsudev). Lõi 85, app đủ, máy chủ 53 test đạt; PR #21 CI xanh, gộp `adf7374`.
  LÊN PRODUCTION (Worker version `f14986a1`, gồm luôn T3): `/`, `/app/` 200, `/auth/web/start?provider=google` ⇒
  `idp_hint=google`. Dependabot #2 (picomatch, apps/site) là advisory ĐÃ RÚT - không cần xử lý.

- 18/11/2026 - Email Routing (chủ dự án chạy lệnh, agent kiểm): miền con `in.qulythuchi.tsudev.com` bật (MX route1/2/3 +
  SPF đã lan truyền); catch-all của ZONE tsudev.com ⇒ Worker `qulythuchi` (trước đó tắt/drop). Worker từ chối ngay thư
  không thuộc INBOX_DOMAIN nên địa chỉ lạ của tsudev.com vẫn bị trả lại như cũ; 4 quy tắc chuyển tiếp contact@/
  privacy@/abuse@/security@ giữ nguyên. Sản phẩm khác cần catch-all ⇒ phải tách lại (ghi ADR-0012).
- 18/11/2026 - P8 Web + site (agent-qulythuchi): `apps/site` Astro (trang chủ, Tính năng, Bảo mật và quyền riêng tư,
  Tải về, 404, sitemap; đen + tím, bộ chọn giao diện), dây chuyền thương hiệu từ logo tsudev, web app Flutter ở `/app/`
  (`--csp --no-web-resources-cdn`, không service worker, CSP `<meta>`), MỘT Worker phục vụ tĩnh + API (Static Assets),
  `scripts/build-web.sh`, chặn deploy thiếu tệp tĩnh, job CI Website. LÊN PRODUCTION cùng migration 0002 + Email
  Worker của P7; Playwright với production đạt. ADR-0013, phiếu rà soát P8. Đăng nhập thật trên app đạt 18/11 (QT2).
- 18/11/2026 - P7 Tự nhập + thông minh (agent-qulythuchi): lõi `autoimport/` (số tiền tiếng Việt nói/viết, câu ghi
  nhanh, bộ đọc thông báo ngân hàng chung, hóa đơn OCR, gợi ý danh mục học trên máy, trùng/bất thường); app: màn Tự
  nhập + Ghi nhanh (gõ/giọng nói `onDevice`/OCR ML Kit), sao kê CSV/XLSX (dòng tiêu đề, ghi nợ/có, chống trùng, hàng
  chờ), thông báo Android (listener + hàng đợi AES-GCM Keystore), widget Ghi nhanh; máy chủ: email niêm phong
  (migration 0002, `/api/v1/inbox`, Email Worker, tweetnacl + BLAKE2b kiểm với libsodium). ADR-0012, phiếu rà soát P7.
  Tệp đính kèm, PDF, OCR desktop dời lại.
- 18/11/2026 - P6 Đồng bộ trong app (agent-qulythuchi): `apps/app/lib/sync/` (ApiClient bearer + refresh xoay vòng,
  chỉ tin CA gốc ghim, PKCE, vòng lặp 127.0.0.1 / scheme di động / cookie web), `SyncEngine` (khóa ⇒ kéo hợp nhất theo
  trường ⇒ đẩy; chặn trộn khóa chủ, ghim vân tay danh tính, phát hiện quay lui, bỏ bản ghi bị tráo, ràng buộc tài
  khoản tsudev), `SyncController` (tự đồng bộ khi mở khóa/sửa/10 phút/quay lại app), màn "Tài khoản & đồng bộ" (thiết
  bị, thu hồi, dung lượng, xuất, xóa tài khoản, đăng xuất), màn chào "Đăng nhập để lấy dữ liệu đã đồng bộ". 21 test mới
  (máy chủ giả theo hợp đồng P5); 67 test app đạt; build web đạt; TLS ghim với production đạt. Đăng nhập thật CHƯA
  nghiệm thu (hết giờ chờ chủ dự án). ADR-0011, phiếu rà soát P6. Máy chủ không đổi.
- 18/11/2026 - P5 Máy chủ `services/sync-api` (agent-qulythuchi): Workers + Hono + D1 + R2 LÊN PRODUCTION
  `https://qulythuchi.tsudev.com` (Worker `qulythuchi`, D1 `qulythuchi` APAC, R2 `qulythuchi-files` APAC, secret
  SESSION_SECRET/IP_HASH_SALT đã đặt). RP OIDC + mã một lần PKCE cho app, refresh xoay vòng, phiên web cookie,
  đẩy/kéo bản mã theo rev, gói khóa/khóa ví, tệp R2, thiết bị, xuất, xóa tài khoản 30 ngày, giới hạn tần suất/hạn
  mức. 44 test (dữ liệu mẫu THẬT từ lõi), job CI `Máy chủ (services/sync-api)`. ADR-0010, phiếu rà soát P5.
  18/11: client OIDC chèn vào Neon (phiếu tsudev QT1 ĐÓNG); ruleset `main-bao-ve` thêm check Máy chủ.
- 17/11/2026 - P4 Báo cáo + dữ liệu (agent-qulythuchi): báo cáo theo kỳ + so với kỳ trước, thu chi 6 tháng, cơ cấu
  danh mục, tài sản ròng, lịch chi tiêu (mọi biểu đồ có bảng thay thế, màu token), "An toàn để tiêu"; lọc nhiều điều
  kiện + lưu bộ lọc; xuất CSV/XLSX/PDF có cảnh báo, nhập CSV ghép cột, sao lưu/khôi phục `.qtbak` mã hóa (ADR-0009).
  43 test app; Playwright 13 bước P4 đạt 390x844 và 1280x800. Phiếu rà soát P4.
- 17/11/2026 - P3 Nghiệp vụ nâng cao (agent-qulythuchi): ngân sách (kỳ, danh mục/ví, chuyển dư, cảnh báo), 6 hũ,
  mục tiêu, định kỳ (tự ghi/chờ xác nhận), hóa đơn + nhắc (thông báo không lộ nội dung), sổ nợ, sự kiện, tỉ giá nhập
  tay + tổng quy đổi; điều hướng Kế hoạch/Thêm. 28 test; Playwright 19 bước P3 đạt 2 khổ. Phiếu rà soát P3.
- 17/11/2026 - P2 App Flutter khung (agent-qulythuchi): 6 đích, kho khóa (mật khẩu/24 từ/PIN/sinh trắc, tự khóa 60 s,
  FLAG_SECURE), CSDL sqlite3mc (web: WASM + IndexedDB, chỉ bản niêm phong), ví/danh mục 2 tầng/giao dịch/chuyển ví,
  máy tính số tiền, tìm không dấu, token Sáng/Tối, vi+en. 14 test; chạy thật bản web bằng Playwright đạt. Build Linux
  chỉ kiểm trên CI (máy dev thiếu CMake/GTK dev). ADR-0008, phiếu rà soát `docs/security-reviews/20261117-p2-app.md`.
- 17/11/2026 - P1 Lõi `packages/core` (agent-qulythuchi): tiền số nguyên (allocate không mất đồng, quy đổi làm tròn
  chẵn, định dạng/đọc vi+en), ngày lịch, ví/danh mục/giao dịch (chuyển ví = 2 bản ghi)/ngân sách (kỳ, chuyển dư,
  cảnh báo)/định kỳ RRULE/nợ/mục tiêu/sự kiện/6 hũ, HLC + hợp nhất theo trường, phong bì E2EE v1 + phân cấp khóa
  (Argon2id NFKC, 24 từ BIP39, khóa ví, X-Wing chia sẻ, mở email niêm phong). 39 test, độ phủ 95,5%. Vector đối chiếu
  kiểm bằng libsodium 1.0.18 hệ thống (độc lập bản 1.0.22 của Dart): đạt. `docs/THREAT_MODEL.md` (15 kịch bản), ADR-0007.
- 17/11/2026 - P0 Nền móng (agent-qulythuchi): bộ quy ước v3.6.0, `docs/PLAN.md`, `docs/ARCHITECTURE.md`,
  `docs/FEATURES.md`, ADR 0001-0006, LICENSE AGPL-3.0, SECURITY/README/NOTICE/CHANGELOG, CI (quy ước + gitleaks),
  Dependabot. Repo tsudev-org/qulythuchi Public + ruleset `main-bao-ve` + secret scanning/push protection + CodeQL; CI xanh.

## Quyết định quan trọng

- 17/11/2026 - Chủ dự án chốt: repo Public tsudev-org/qulythuchi, E2EE, Android miễn phí + iOS hoãn, 5 cách tự nhập,
  vi+en, ví chung ở phase sau, tên miền qulythuchi.tsudev.com, mã app com.tsudev.qulythuchi (`docs/PLAN.md`).
- 17/11/2026 - Flutter cho mọi đích + lõi Dart + Workers/D1/R2: `docs/adr/0001-*`
- 17/11/2026 - E2EE phân cấp khóa libsodium: `docs/adr/0002-*`
- 17/11/2026 - Đăng nhập qua máy chủ (mẫu sound-db) + ghim chứng chỉ: `docs/adr/0003-*`
- 17/11/2026 - Đồng bộ HLC ghi sau thắng theo trường: `docs/adr/0004-*`
- 17/11/2026 - AGPL-3.0-only: `docs/adr/0005-*`
- 17/11/2026 - 5 cách tự nhập, email là ngoại lệ E2EE có báo trước: `docs/adr/0006-*`
- 17/11/2026 - X-Wing chia sẻ khóa ví, mật khẩu NFKC, Argon2id 64 MiB/3 (sàn 19 MiB/2), phong bì v1: `docs/adr/0007-*`

- 17/11/2026 - sqlite3 3.x + sqlite3mc thay drift/sqlcipher_flutter_libs (EOL); PIN bọc bằng khóa thiết bị: `docs/adr/0008-*`
- 17/11/2026 - Xuất bản rõ có cảnh báo; sao lưu `.qtbak` = gói khóa + phong bì `bak|<id>`, khôi phục chỉ trên máy chưa có tài khoản: `docs/adr/0009-*`
- 18/11/2026 - Máy chủ: không gian bản ghi = tài khoản, rev trong giao tác, tệp xuyên Worker, xóa tài khoản 30 ngày: `docs/adr/0010-*`
- 18/11/2026 - Đồng bộ app: không trộn khóa chủ, gói máy chủ chỉ nhận khi mở được bằng khóa chủ, ghim CA gốc: `docs/adr/0011-*`
- 19/11/2026 - Ví chung: không gian bản ghi theo ví, mã mời có bí mật cặp, thu hồi = xoay khóa: `docs/adr/0015-*`
- 18/11/2026 - Một Worker phục vụ site + web app `/app/` + API, CSP riêng cho app bằng `<meta>`: `docs/adr/0013-*`
- 18/11/2026 - Tự nhập: bộ đọc chung, mọi nguồn vào hàng chờ, hàng đợi thông báo Keystore, email niêm phong tweetnacl: `docs/adr/0012-*`
- 19/11/2026 - Pro (👤 chốt): đồng bộ/sao lưu đám mây, tạo ví chung, hạn mức, xuất PDF/XLSX + báo cáo nâng cao, tự nhập nâng cao; CSV + `.qtbak` vẫn miễn phí: `docs/adr/0016-*` (ĐỀ XUẤT)
- 17/11/2026 - Phiên bản theo phiếu toàn hệ 20261117-V1: `YY.M.DDNN`, thẻ `vYY.M.DDNN`, versionCode `YYMDDNN`

## Sự cố bảo mật

- (chưa có)
