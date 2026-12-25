# KẾ HOẠCH TỔNG - Quly Thu Chi

> Mỗi phase = **một phiên làm việc**. Cuối phase: cập nhật `logs/STATE.md`, viết phiếu `logs/handover/`,
> nhả khóa `logs/LOCKS.md`, dừng mọi Monitor/tiến trình nền, cây làm việc sạch, rồi đóng phiên.
> Phiên mới mở bằng khối lệnh ở `.standards/docs/AGENT_PROTOCOL.md` mục 2.

## Mục tiêu

App quản lý thu chi **local-first, mã hóa đầu-cuối (E2EE)**, chạy trên Android, iOS, Windows, macOS, Linux và
web (`https://qulythuchi.tsumind.com`); dữ liệu chỉ ở thiết bị, không tài khoản (ADR-0025, từ 04/12/2026). Chi phí vận hành 0 đồng.

## Ràng buộc đã chốt với chủ dự án (17/11/2026)

| Mục | Quyết định |
| --- | --- |
| Repo | `tsumind-org/qulythuchi`, Public |
| Bảo vệ dữ liệu | E2EE - máy chủ chỉ giữ bản mã (ADR-0002) |
| Phát hành di động | Android miễn phí (GitHub Releases, sau đó F-Droid); iOS viết sẵn mã, chờ tài khoản Apple; iPhone tạm dùng PWA |
| Tự nhập giao dịch | Thông báo ngân hàng (Android), file sao kê, OCR hóa đơn, giọng nói, email chuyển tiếp (ADR-0006) |
| Ngôn ngữ | Tiếng Việt (mặc định) + tiếng Anh |
| Ví chung gia đình | Có, ở phase sau; khóa theo từng ví thiết kế từ đầu |
| Giấy phép | AGPL-3.0 (ADR-0005) |
| Tên miền / mã app | `qulythuchi.tsumind.com` / `com.tsumind.qulythuchi` (B8, TM7b) |
| Phân loại dữ liệu | **D3** (tài chính) ⇒ rà soát bảo mật bắt buộc, ghim chứng chỉ |

## Các phase

| # | Phase | Kết quả nghiệm thu |
| --- | --- | --- |
| P0 | Nền móng | Bộ quy ước, tài liệu kiến trúc, ADR 0001-0006, ma trận tính năng, repo GitHub + bảo vệ nhánh + CI khung |
| P1 | Lõi `packages/core` (Dart thuần) | Mô hình miền, tiền tệ số nguyên, phong bì mã hóa + phân cấp khóa, HLC, vector đối chiếu, test ≥ 90% nhánh lõi |
| P2 | App Flutter khung | 6 đích build; drift + SQLCipher; i18n vi/en; token thiết kế; khóa app sinh trắc/PIN; ví, danh mục, giao dịch, chuyển ví |
| P3 | Nghiệp vụ nâng cao | Ngân sách (danh mục/phong bì/6 hũ), giao dịch định kỳ, hóa đơn + nhắc, sổ nợ/vay, mục tiêu tiết kiệm, sự kiện/chuyến đi, đa tiền tệ |
| P4 | Báo cáo + dữ liệu | Biểu đồ, dòng tiền, lịch chi tiêu, "an toàn để tiêu", tìm kiếm không dấu, xuất/nhập CSV/XLSX/PDF, sao lưu tệp mã hóa |
| P5 | Máy chủ `services/sync-api` | Workers + D1 + R2: RP OIDC TsuMIND, token app, thiết bị, API đồng bộ bản mã, tệp đính kèm, giới hạn tần suất, header bảo mật; triển khai production |
| P6 | Đồng bộ trong app | Đăng nhập, thiết lập mật khẩu mã hóa + khóa khôi phục 24 từ, đồng bộ nền, quản lý/thu hồi thiết bị, ghim chứng chỉ |
| P7 | Tự nhập + thông minh | Bộ đọc thông báo ngân hàng VN, bộ phân tích sao kê, OCR trên máy, giọng nói tiếng Việt, email chuyển tiếp niêm phong, tự xếp danh mục, widget |
| P8 | Web + site | Flutter web (PWA) tại `/app`, trang giới thiệu Astro, tải về, chính sách riêng tư; thẻ ở tsumind.com/apps |
| P9a | Tiện ích tài chính cá nhân (yêu cầu 19/11/2026) | Số dư theo kỳ + chuyển số dư, khoản thu nhiều đợt + cộng thu, thuế TNCN (ước tính, gross/net, hạn, nhắc), QR thanh toán VietQR/EMVCo (quét, mở app ngân hàng, tạo mã nhận), đủ tiền tệ ISO 4217, nhập theo tệp mẫu, ba lối đăng nhập + chế độ khách (ADR-0014) |
| P9 | Ví chung gia đình | Khóa danh tính X25519, mời/nhận thành viên, phân quyền xem/ghi, thu hồi + xoay khóa ví (ADR-0015) |
| P10 | Phát hành + kiểm định | Release ký, SBOM, chứng thực nguồn gốc; APK, MSIX/zip, dmg, deb/rpm/AppImage; Scoop/brew/APT/winget; rà soát mối đe dọa, quét DAST (ZAP), kiểm thử khôi phục |

Thứ tự phụ thuộc: P0 → P1 → P2 → (P3, P4) → P5 → P6 → (P7, P8) → P9 → P10. P3/P4 và P7/P8 có thể song song theo
ranh giới file ở `AGENTS.md` B.3.

## Việc cần chủ dự án (không tự làm được)

- Đăng ký client OIDC `qulythuchi` ở tsudev.com, redirect `https://qulythuchi.tsudev.com/auth/callback` (P5).
- Token Cloudflare (Workers, D1, R2, Email Routing, DNS cho `qulythuchi.tsudev.com`) đặt ở thư mục ngoài repo; thu hồi sau khi xong.
- Khóa ký Android (giữ ngoại tuyến) → secret Environment `release` (P10).
- Duyệt logo riêng (`BRAND_ASSETS.md` mục 15) - tạm dùng logo TsuMIND.

## Phase TM7 - Đổi tên TsuDEV → TsuMIND (phiếu `logs/handover/20261130-TM7_*.md`)

- [x] B11: URL GitHub `tsudev-org` → `tsumind-org`; bộ quy ước `v10.7.0` (PR #99).
- [x] B0-B5, B12 phần 1: chữ hiển thị TsuMIND (app, l10n, website, máy chủ, tài liệu), định danh mã `tsuMind*`, logo
      "nhà làm" TsuMIND (BRAND_ASSETS 16.2), winget `tsumind.QulyThuChi` (kênh gói chưa từng phát hành), tên miền gom
      về `apps/app/lib/config/ecosystem.dart` + `apps/site/src/lib/site.ts`, `allowlist-legacy.txt`.

Nghiệm thu phần 1: test app/lõi/máy chủ xanh; `NAMING_LEGACY=full` giảm 1312 → 390 dòng (còn lại thuộc TM7b). Cổng
`NAMING_STRICT=1` thoát 0 là nghiệm thu của TM7b.

## Phase TM7b - Phần chờ của TM7 (làm ngay khi điều kiện mở khoá đạt)

- [x] **B8 định danh app** `com.tsudev.qulythuchi` → `com.tsumind.qulythuchi` (Android applicationId + namespace + gói
      Kotlin, bundle ID iOS/macOS + widget, Linux APPLICATION_ID, kênh MethodChannel, URL scheme). Mở khoá: phiếu rà soát
      bảo mật (D3: kho bí mật OS + CSDL mã hoá theo ID cũ ⇒ bước chuyển lần chạy đầu có test) + IdP (TM5) đăng ký
      redirect `com.tsumind.qulythuchi:/auth/callback` song song tên cũ. Android: đổi ID = app mới trên Play ⇒ 👤 tạo
      listing + sản phẩm `tsudev_pro`/`ung_ho_*` mới (ID sản phẩm Play không đổi được), máy chủ chấp nhận cả hai
      `packageName`; KHÔNG gỡ listing cũ. Keystore/khoá ký giữ nguyên.
      Tiến độ 01/12/2026: rà soát `docs/security-reviews/20261201-b8-thu-muc-du-lieu-windows.md` mục 4 (Linux libsecret
      `account` biên dịch cứng theo ID, macOS sandbox không đọc được container cũ ⇒ đề xuất giữ ID Linux/macOS); Windows
      (`CompanyName`, PR #100) đã có bước chép lần chạy đầu.
      Xong 05/12/2026 (nhánh `feat/tm7b-b8-dinh-danh-tsumind`, rà soát `docs/security-reviews/20261205-b8-dinh-danh-tsumind.md`):
      ADR-0025 bỏ đăng nhập ⇒ hết chờ IdP; NAMING_CONVENTION 21.1 ⇒ đổi thẳng không cầu nối. Android/iOS + kênh + URL scheme
      sang `com.tsumind.qulythuchi`; Linux/macOS GIỮ ID cũ (TSUMIND_MIGRATION 0.5.1, ngoại lệ ghi tại chỗ + allowlist); SKU
      `tsudev_pro`/`ung_ho_*` GIỮ (ADR-0008 bộ quy ước). Test `apps/app/test/b8_app_id_test.dart`. Còn 👤: ứng dụng Play mới
      (`docs/store/google-play.md` đầu tệp, theo quy trình Play sau 25/12/2026).
- [x] **B9 tên miền** (04/12/2026: ADR-0025 bỏ đăng nhập ⇒ không còn chờ IdP TM5. Website ĐÃ đổi sang `qulythuchi.tsumind.com` - canonical, sitemap,
      security.txt, liên kết chính sách; email `security@`/`contact@` giữ tsudev.com tới TM10; phần app gỡ cùng mã đồng bộ ở NB1b): đổi `ecosystemDomain` (app) + `ECOSYSTEM_DOMAIN` (site) + `astro.config.mjs` `site` +
      `security.txt` + `wrangler.jsonc` (route/biến IdP) + ghim CA (`tool/gen_pinned_roots.sh`) sang `tsumind.com`. Mở khoá:
      `curl -sI https://qulythuchi.tsumind.com` và `https://tsumind.com` trả 200 (TM4/TM6), IdP `id.tsumind.com` (TM5).
      CORS/CSP/OAuth redirect giữ tên cũ tới TM11. Văn bản trang `bao-mat`, `security`, `tai-ve`, tài liệu đổi cùng lúc.
      Tiến độ 01/12/2026: `qulythuchi.tsumind.com` ĐÃ phục vụ song song (TMD1, #107 + #109; `/auth/*` ở host mới 302 về
      `PUBLIC_ORIGIN`); `tsumind.com` 200. Còn chờ: IdP TM5 (issuer vẫn `https://tsudev.com/oidc`, `id.tsumind.com` chưa có).
      Tiến độ 05/12/2026 (nhánh `feat/tm7b-b9-issuer-tsumind`, gộp việc phiếu HD-0027): `sync-api` `OIDC_ISSUER` +
      `ENTITLEMENTS_URL`/`_STATUS_URL` sang `https://tsumind.com` (cùng `kid` JWKS - rà soát
      `docs/security-reviews/20261205-b9-issuer-tsumind.md`); app/site đã ở `tsumind.com` từ NB1b-2. Ghim CA app đã gỡ cùng mã
      đồng bộ. Còn: email (mục kế, TM10), `PUBLIC_ORIGIN`/route/CORS host cũ giữ tới TM11/NB1d, 👤 đo đăng nhập thật sau deploy.
- [x] **Email** `security@`/`contact@tsudev.com` → `@tsumind.com`. Mở khoá: TM10.
      Xong 06/12/2026 (nhánh `feat/tm7b-email-tsumind`): TM10 phần email đã xong (Email Routing `contact@`/`security@` trong
      `tsumind-infra` `iac/zone-tsumind/zone.json`). Đổi `security.txt` + `check-dist.mjs`, trang `bao-mat`/`privacy`/`security`,
      hồ sơ cửa hàng, `package-linux.sh`. Kèm URL sót của B9: README, `packaging/package.json`, mẫu báo lỗi, DAST (ZAP quét host mới,
      VirusTotal kiểm cả hai), `brand.json` `domain` (og-image sinh lại). GIỮ: dòng lịch sử `antivirus.md` (thư đã gửi), `trust.json`
      (liên kết số đo theo ngày, đo lại khi làm mới), kiểm 301 host cũ trong `deploy.yml`.
- [x] **B10 updater + gói**: kênh cập nhật `*.tsumind.com`; manifest gói lần đầu phát hành dùng `tsumind.QulyThuChi`.
      Mở khoá: B8 + B9. Xong 06/12/2026 (kiểm, không cần đổi mã): `packaging/package.json` winget `tsumind.QulyThuChi`,
      publisher TsuMIND, homepage `qulythuchi.tsumind.com` (#132); `network-egress.json` chỉ cho cập nhật qua `tsumind.com` + GitHub;
      app CHƯA có mã updater (bản kê phiên bản + cập nhật một chạm là phiếu HD9R/DP-0003 - dựng thẳng trên `tsumind.com`); chưa repo
      gói nào có bản kê qulythuchi (đăng ký ở bản chính thức đầu, `docs/RELEASE.md` mục 6). Cổng B7 chặn tên cũ quay lại.
- [x] **Gói `tsumind_ui`** thay `tsudev_ui` (import, khoá `tsu-sign-in-tsudev`). Xong 01/12/2026 (phiếu UIF2): ghim
      `tsumind_ui` v0.12.0; bỏ `ProNotice` (7.3), `proWebUrl` về app, gọi `removeLegacyLocalKeys` khi mở app. Còn lại
      thuộc LG4: `TsuSignInScreen` ngừng dùng (0.11.0) - màn chào đang `ignore_for_file: deprecated_member_use`, khoá
      `tsu-sign-in-tsudev` (id lối vào đã lưu ở máy người dùng) giữ trong allowlist tới khi thay màn chào.
- [x] **B7 cổng CI** `NAMING_LEGACY=full NAMING_STRICT=1` trong `ci.yml` sau khi B8-B9 xong (trước đó cổng đỏ thường trực).
      Xong 06/12/2026 (nhánh `chore/tm7b-b7-cong-ten-cu`): 207 → 0 dòng. Sửa chú thích `tsudev-standards`, SECURITY.md + ARCHITECTURE +
      IDENTITY + FEATURES theo ADR-0025 (không tài khoản), `PrivacyInfo.xcprivacy` hết khai dữ liệu thu thập, NOTICE nhãn TsuMIND.
      Allowlist VĨNH VIỄN: SKU `tsudev_pro`, danh tính ký bản cũ, ID Linux/macOS, lịch sử (PLAN, antivirus, THREAT_MODEL T25/T31/T34);
      TẠM: `services/sync-api/` (gỡ ở NB1d), `docs/store/google-play.md` (đợt Play DP-0008), `docs/security/trust.json` (đo lại).
- [x] **Play Console**: tên sản phẩm "TsuDEV Pro" → "TsuMIND Pro" (ID `tsudev_pro` giữ) - CHUYỂN sang Phase PC1 (06/12/2026, DP-0010); chưa làm trên Play.

## Phase NB1a - Dữ liệu ở thiết bị: quyết định + khai báo (ADR-0025, phiếu NB1R)

- [x] Chủ dự án chốt 04/12/2026: bỏ máy chủ hoàn toàn, không E5 (ADR-0025).
- [x] Gỡ khoá RP `RP_PRIVATE_JWK` (phiếu XK-0002; thu hồi phía IdP: phiếu tsudev `XD-0004`).
- [x] `network-egress.json` ở gốc (E1 `tsumind.com`/GitHub, E3 Play, E4 mạng nội bộ; `services/sync-api/**` loại trừ tới NB1d),
      `check-network-egress.sh` ĐẠT (04/12/2026). Lưu ý: cổng tĩnh không bắt URL ghép chuỗi - mã đồng bộ app (`lib/sync`, host từ
      `config/ecosystem.dart`) vẫn còn tới NB1b; nghiệm thu thật bằng test chế độ máy bay + đo proxy.

## Phase NB1b - App: gỡ đăng nhập/đồng bộ máy chủ, Pro ngoại tuyến

- [x] Nâng `tsumind_ui` v0.14.0 (HD-0010, HD-0012); thay `EntitlementsRepository` bằng `TsuLicenseStore` + `TsuProStatus`; Play
      Billing ⇒ `TsuProStatus.activeNow()`; nhập `.tsulic` (tệp/dán/QR). 👤 cấp khoá công khai `.tsulic` thật.
      NB1b-2 (05/12/2026): `lib/pro/pro_controller.dart` (`.tsulic` + Play `queryPurchasesAsync`, hoàn tất giao dịch trên máy,
      huy hiệu ẩn/hiện lưu cục bộ), `lib/ui/pro/license_import.dart`; khoá công khai ở `lib/pro/license_keys.dart` CÒN RỖNG ⇒ bản
      ngoài cửa hàng chưa bán Pro web/chưa nhận `.tsulic` tới khi 👤 cấp khoá (HD-0012). `revoked_lic` rỗng tới khi có bản kê
      phiên bản ký (HD9R). Test `test/t7_pro_test.dart` (`.tsulic` ký thật bằng khoá thử).
- [x] Gỡ `lib/sync/*`, `state/sync_controller.dart`, `attachments/file_sync.dart`, `ui/account`, màn chào đăng nhập (LG4/UIF3),
      ghim CA, email chuyển tiếp; chế độ khách là mặc định duy nhất; xoá khoá cục bộ `tsu.entitlements.*`, `tsu.installation_id`,
      token máy chủ ở lần chạy đầu bản mới (có test).
      NB1b-2 (05/12/2026): gỡ cả lời mời/thành viên ví chung (ví chung cũ thành ví của máy, giữ khoá), `tool/sync_smoke.dart`,
      `tool/gen_pinned_roots.sh`, 190 chuỗi thừa; `ecosystemDomain` = `tsumind.com`; bước dọn `lib/state/legacy_cleanup.dart`
      (cờ `qt.nb1b.cleaned`, test `test/nb1b_cleanup_test.dart` theo phiếu rà soát mục 4 ca 1-3).
- [x] Bản cuối còn đồng bộ (nếu người dùng đã đăng nhập): thông báo ngừng + nút "Kéo về và xuất `.tsubak`" trước khi gỡ.
      NB1b-1 (05/12/2026): `SyncShutdownCard` ở trang Tài khoản + Tổng quan; `pullForShutdown()` = `syncNow()` + tải mọi ảnh
      còn thiếu vào CSDL cục bộ (kiểm mở được mới lưu) rồi lưu `.qtbak` (`.tsubak` thay ở NB1c). Test
      `test/nb1b_shutdown_pull_test.dart`. 👤 phát hành một bản beta từ NB1b-1 trước NB1b-2. Giới hạn: `.qtbak` chưa gồm ảnh ⇒
      tới NB1c (`.tsubak`) ảnh chỉ còn trong CSDL của máy đã kéo về (đổi máy là mất ảnh); màn Tổng quan chưa có ví không hiện thẻ
      (trang Tài khoản luôn hiện). Rà độc lập opus 05/12: ĐẠT, 3 điểm nên sửa đã sửa cùng PR.
- [x] "Xuất báo lỗi ra tệp"; `/privacy` + trang `bao-mat` website theo ADR-0008; bỏ quyền `INTERNET` nếu E1/E2 chưa cần.
      NB1b-3 (05/12/2026): `lib/diagnostics/error_log.dart` (chỉ loại lỗi + vết ngăn xếp đã che thư mục người dùng, ≤ 30 mục,
      không thông điệp lỗi) + hộp thoại xem/lưu/sao chép ở Cài đặt và màn lỗi khởi động; `apps/site/src/pages/privacy.astro`,
      `bao-mat` viết lại (bản cũ/máy chủ đang đóng), trang chủ/tính năng hết nói đồng bộ; Android release `INTERNET`
      `tools:node="remove"` (chặn cả số liệu ML Kit); gỡ liên kết `dl.vietqr.io` (URL kèm số tài khoản/số tiền - ADR-0008 2.2).
- [x] Test chế độ máy bay (mọi tính năng trừ kiểm cập nhật). NB1b-3: `test/airplane_mode_test.dart` thêm dữ liệu thật, QR,
      hộp thoại báo lỗi (2 kênh direct/play, 0 HttpClient, 0 Socket). Đo proxy trên máy thật trước phát hành: 👤/bước phát hành.
Nghiệm thu: test app/lõi xanh; `grep` không còn host máy chủ trong `apps/app/lib`; cổng egress đạt.

## Phase NB1r - ⏰ Phát hành bản NB1b (chủ dự án ủy quyền chọn thời điểm 05/12/2026)

- [x] (24/12/2026, `v26.12.2401-beta.1`) GitHub Releases (kênh trực tiếp, beta): cắt thẻ beta từ `main` sau khi gộp PR #127, **không sớm hơn 12/12/2026** (7 ngày sau
      `v26.12.0502-beta.1` để người dùng đồng bộ kịp "Kéo về và sao lưu"); ghi số phiên bản vào phiếu con HD-0027.qulythuchi mục 7
      + nhắn phiên tsumind (điều kiện 1 của 301 `/oidc`, `/api`).
- [ ] Phần Google Play: chuyển sang Phase `PC1 - ⏰ Play Console (sau 25/12/2026)` ngay dưới.
Nghiệm thu: thẻ GitHub phát hành đủ job (ký, VirusTotal); HD-0027 mục 7 đã điền.

## Phase PC1 - ⏰ Play Console (sau 25/12/2026)

Chủ dự án chốt 05/12/2026 (DP-0008), chuẩn `.standards/docs/STORE_SUBMISSION.md` mục 4.1.1 (bộ quy ước v13.50.0, phiếu DP-0010).
`MUST NOT` gửi bản/sửa hồ sơ/đổi bất kỳ trường nào trên Play Console **trước 26/12/2026**; bản Android sẵn sàng sớm ⇒ GitHub Releases.
Bảng điền: `docs/store/google-play.md` mục "Đợt Play Console 26/12/2026".

- [x] Hồ sơ `docs/store/google-play.md` + `IDENTITY.md` khớp hành vi bản NB1b (06/12/2026, DP-0010): không tài khoản, An toàn dữ liệu
      không thu thập/không chia sẻ, `/privacy/`, bỏ người duyệt/URL xoá tài khoản, IARC hết chia sẻ nội dung, trang cửa hàng chỉ vi.
- [ ] Trước khi gửi: thẻ phát hành NB1b có AAB ký; `processReleaseMainManifest` không có `datatransport` (INTERNET chỉ cho LAN, ADR-0027); đo proxy trên máy Android thật
      (0 yêu cầu ngoài E1-E5); cập nhật lại bảng từ mã của đúng thẻ đó + đọc trang trợ giúp Google, điền "Ngày đối chiếu chính sách".
- [ ] Bước 1: báo trước 👤 (thẻ, danh sách thay đổi, thời lượng), chờ 👤 sẵn sàng.
- [ ] Bước 3-4: mở trình duyệt hồ sơ riêng, 👤 tự đăng nhập; tạo ứng dụng mới `com.tsumind.qulythuchi` (B8, giữ app cũ tới TM11), điền
      theo bảng, đọc lại từng màn. Không tạo sản phẩm bán hàng (ADR-0028); email Liên hệ/IARC `contact@tsumind.com`. Ứng dụng cũ: ngừng bán
      gói Pro và các sản phẩm ủng hộ.
- [ ] Bước 5: trước "Gửi để xem xét"/"Phát hành"/giá-sản phẩm/tuyên bố pháp lý ⇒ tóm tắt, chờ 👤 đồng ý bằng một câu rõ ràng.
- [ ] Bước 6: `logs/store/google-play.md` (ngày, giá trị đã khai, mã bản, trạng thái duyệt) + STATE; bị từ chối ⇒ chép nguyên văn,
      sửa, AKB `issue` tag `store-submission` + phiếu `KN` cho bộ quy ước.
Nghiệm thu: Play nhận bản ở kênh thử nghiệm kín, hồ sơ trên Play khớp từng dòng bảng; nhật ký `logs/store/google-play.md` đủ.

## Phase NB1c - Đồng bộ mạng nội bộ + sao lưu `.tsubak` (LOCAL_SYNC.md)

- [x] **NB1c-1** `.tsubak` qua `tsulink` Dart (phiếu TL2; ghim v0.13.1 = `5e44d6b`, vá cargokit LO-0021), nhập/xuất ở Cài đặt.
      Nội dung (lược đồ 1): `records.jsonl` (mỗi dòng một `SyncRecord` bản rõ chuẩn tắc, kèm bia mộ + HLC ⇒ nhập = hợp nhất
      LWW theo trường, nhập lại lũy đẳng, nhập vào máy đã có dữ liệu được), `giao-dich.csv` (định dạng mở), `anh/<id>.jpg` (ảnh
      gốc đã làm sạch; nhập thì niêm phong lại bằng khoá tệp trong bản ghi). Mã hoá BẮT BUỘC (D3). Web không có `tsulink` ⇒ giữ
      `.qtbak`; nhập `.qtbak` cũ (bản NB1b-1 "Kéo về và sao lưu") vẫn giữ. Vector chéo do `tsulink` lo (L7, không tự viết mật mã).
      Xong 06/12/2026 (nhánh `feat/nb1c-1-tsubak`, ADR-0026, rà soát `docs/security-reviews/20261206-nb1c-1-tsubak.md`, THREAT_MODEL
      T35): `TsubakLayout` (lõi), `lib/backup/` (cầu `tsulink` + bản web), thẻ Sao lưu ở Dữ liệu, `importRecords` hợp nhất trong một
      giao tác. Test `test/nb1c_tsubak_test.dart` (ca `tsulink` thật chạy khi đặt `TSULINK_LIB`). Rà độc lập opus: ĐẠT CÓ ĐIỀU KIỆN,
      đã sửa cùng PR. Còn: đo cỡ APK trên thẻ; nút Xuất ở modal khoá/không chính thức (APP_INTEGRITY I6) làm cùng HD9R.
- [ ] NB1c-2 (từ rà độc lập vòng 2 NB1c-1): trần cỡ tệp `.tsubak` trước khi đọc + niêm phong theo lô ngoài luồng giao diện;
  từ chối bản ghi có trường tiền sai kiểu (`double`/vượt int64) khi nhập thay vì thành 0.
  Đường nhận LAN PHẢI dùng `HlcClock.receive` (trần 5 phút), không `absorb`; dữ liệu đã nhập `.tsubak` có thể mang HLC tới +24 giờ
  ⇒ thiết kế xử lý `ClockDriftException` khi đồng bộ (vd. báo giờ máy sai thay vì từ chối im lặng).
  Giới hạn LWW còn lại: trường có sẵn trong CSDL mang HLC > giờ máy + 24 giờ (dữ liệu cũ) thì bản sửa trên máy vẫn thua tới khi
  giờ máy đuổi kịp (`absorb` kẹp đồng hồ) - cân nhắc công cụ "đặt lại HLC" có xác nhận khi làm đồng bộ LAN.
- [x] **NB1c-2a** đồng bộ LAN giữa các máy CỦA CÙNG MỘT NGƯỜI (08/12/2026, nhánh `feat/nb1c-2a-dong-bo-lan`, ADR-0027, rà soát
      `docs/security-reviews/20261208-nb1c-2a-dong-bo-lan.md`, THREAT_MODEL T36): `LanBridge` sổ ↔ kho `LinkNode` (mỗi `SyncRecord` một
      khoá, hợp nhất `mergeFromPeer` LWW theo trường, HLC > giờ máy + 5 phút ⇒ bỏ + báo), màn `TsuLinkSyncScreen` bọc
      `BridgedLinkController`, thẻ ở trang Dữ liệu; Android bật lại `INTERNET` + gỡ `datatransport` của ML Kit. Test
      `test/nb1c_lan_test.dart` (kho giả). Còn: 👤 thử hai máy thật cùng LAN; **NB1c-2b** ví chung với người khác (chờ `tsulink` lọc
      phía gửi, phiếu `XD`); **NB1c-2c** ảnh qua kho tệp BLAKE3 (bản mã); gỡ `dependency_overrides` khi `tsumind_ui_link` ghim v0.13.1.
- [ ] **NB1c-2** CI dựng `libtsulink_dart` từ commit ghim (có cache) để chạy test khứ hồi thật (LOCAL_SYNC 10) - hiện chỉ chạy tay.
      Màn "Đồng bộ thiết bị" của `tsumind_ui` + `tsulink` (ghép đôi QR, mTLS, chỉ mạng nội bộ); ví chung qua ghép đôi; dùng lại
      CRDT/HLC + khoá theo ví của lõi.
Nghiệm thu: hai thiết bị cùng LAN đồng bộ được; địa chỉ công cộng bị từ chối (test); `LOCAL_SYNC.md` mục 10 đạt.

## Phase NB1d - Đóng máy chủ (Luật 91/2025, ADR-0025 mục 2.4)

- [ ] Thông báo trên website + trong app >= 30 ngày; API chỉ cho kéo về.
- [ ] Xoá D1/R2 có nhật ký xoá; gỡ Email Routing, secret Worker, client OIDC (phiếu tsudev); Worker chỉ còn tài nguyên tĩnh.
- [ ] Gỡ `services/sync-api` khỏi repo (giữ lịch sử), cập nhật CI/check bắt buộc (phiên điều phối đổi ruleset).

## Kế hoạch huy hiệu

| Mã | Huy hiệu | Trạng thái | Hồ sơ | Hạn | Người làm |
| --- | --- | --- | --- | --- | --- |
| C1 | OpenSSF Best Practices | đạt passing (id 16946) ⇒ silver; cần sửa `homepage_url` sang `tsumind.com` | `docs/best-practices.md`, `docs/best-practices.json` | 31/01/2027 | agent |
| C2 | OpenSSF Scorecard | đang chạy (`scorecard.yml`) - đích >= 7 | `.github/workflows/scorecard.yml` | liên tục | agent |
| C3 | Sigstore + attestation + SBOM | đạt (mọi tệp phát hành) | `.github/workflows/release.yml` | mỗi bản | agent (CI) |
| C4 | Microsoft Store | chưa (chỉ đường miễn phí) | `docs/certification/microsoft-store.md` (chưa lập) | sau bản chính thức | 👤 + agent |
| C5 | winget-pkgs / Scoop | chưa (kênh gói chưa phát hành, `docs/RELEASE.md` mục 6) | `packaging/` | bản chính thức đầu | agent (CI) |
| C6 | Ký mã Windows (SignPath Foundation) | chưa | - | khi đủ điều kiện SignPath | 👤 |
| C7 | WDSI báo nhầm | theo dõi VirusTotal mỗi bản | `docs/store/antivirus.md` | mỗi bản | agent + 👤 |
| C8 | Google Play Console | đang soạn (Thử nghiệm kín) | `docs/store/google-play.md` | bản chính thức | 👤 + agent |
| C9 | Search Console + Bing (Domain `tsumind.com`) | website có sitemap/robots/canonical/JSON-LD | `apps/site/public/robots.txt` | khi đổi tên miền | phiên điều phối + agent |
| C10 | Nhãn hiệu | không áp dụng: có phí (nguyên tắc chi phí 0) | - | - | - |
| C11 | Quyền tác giả | không áp dụng: có phí (nguyên tắc chi phí 0) | - | - | - |

## Phase CN1 - Cổng bắt buộc cập nhật (APP_INTEGRITY 2, 6, 8.1; HD-0261)

- [x] Dùng `TsuUpdateGateView` của `tsumind_update_gate` (gói con của `tsumind_ui` v2.1.0); nút Xuất dữ liệu gọi bản sao lưu `.tsubak` có sẵn, màn khoá PIN hiện trước
- [x] Test: có bản mới mà chưa dưới mức tối thiểu vẫn khoá, không có nút bỏ qua; mất mạng thì không khoá; nút Quay lại không mở lại chức năng
- [x] Khai `update_gate`, `version_raise`; `nang-ban-ke.py --kiem-da-noi` và job `nang-latest` trong `release.yml`; workflow `kenh-phat-hanh.yml`
- [ ] Phiên website chính cấp bí mật riêng ở Environment `versions` và thêm mục `qulythuchi` vào bản kê, rồi bật biến repo `PHAT_HANH_SAN_SANG=true`. Chưa xong thì `--kiem-da-noi` chặn phát hành

## Phase CN2 - Phiên bản không chính thức và huy hiệu bản cũ (APP_INTEGRITY 2.3, 2.6; HD-0235)

- [x] Android: gói chung v2.3.0 so chứng thư ký với vân tay ghim lúc dựng APK, hộp thoại "Phiên bản không chính thức"; khai `update_gate.unofficial_test` (25/12/2026)
- [ ] Bản Google Play chưa kiểm chữ ký: có vân tay khoá ký app của Play thì truyền `TSU_APK_CERT_SHA256` cho bước dựng AAB
- [ ] Thử trên máy Android thật ở lượt phát hành kế: APK chính thức mở được, APK ký lại thì bị khoá
- [x] Huy hiệu bản cũ từ gói chung `tsumind_update_gate` v2.2.0; khai `update_gate.badge` (25/12/2026). Thử trên Windows thật cùng lượt phát hành kế

## Phase CN3 - Cập nhật một chạm (APP_INTEGRITY 2.7; DP-0003, HD-0070)

- [ ] Windows: bộ cài theo người dùng đúng `INSTALL_LOCATIONS.md`, cập nhật trong app, tự mở lại; thử trên Windows thật
- [ ] Android ngoài cửa hàng: tải gói đã ký, giao cho trình cài của hệ thống

