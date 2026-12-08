# Google Play Console - hồ sơ Quly Thu Chi (`com.tsudev.qulythuchi`)

> **B8 (05/12/2026)**: app đổi `applicationId` sang `com.tsumind.qulythuchi` ⇒ trên Play là **ứng dụng MỚI** (tên gói Play không
> đổi được). Hồ sơ dưới đây (`com.tsudev.qulythuchi`, mã 4975262284467716976) chỉ có Thử nghiệm nội bộ, GIỮ nguyên, KHÔNG gỡ
> (TSUMIND_MIGRATION 0.5: gỡ sau TM11). 👤 + agent (quy trình Play sau 25/12/2026, DP-0008): tạo ứng dụng mới tên gói
> `com.tsumind.qulythuchi`, điền lại theo các bước dưới; sản phẩm GIỮ mã `tsudev_pro` (gói `nam`) + `ung_ho_*` (ADR-0008 bộ quy
> ước: không đổi SKU). Khoá tải lên/keystore giữ nguyên. Không còn máy chủ kiểm giao dịch (ADR-0025) ⇒ không cần
> `PLAY_SERVICE_ACCOUNT_JSON`.
>
> Phiếu toàn hệ `~/projects/logs/handover/20261120-GP1_*` mục 4. Nguồn chữ: [`IDENTITY.md`](IDENTITY.md).
> Điền 20-21/11/2026 (phiên `qulythuchi-dd7b`) bằng `~/projects/logs/tools/browser/tsb.sh` hồ sơ `play`; mỗi trang
> đã đọc lại bằng `fields` và đối chiếu. Chưa có nút gửi/phát hành nào được bấm.

## Đợt Play Console 26/12/2026 - ứng dụng mới `com.tsumind.qulythuchi` (bản NB1b)

> Soạn 06/12/2026 (phiếu DP-0010.qulythuchi, `.standards/docs/STORE_SUBMISSION.md` mục 4.1.1). **KHÔNG thao tác Play Console
> trước 26/12/2026.** Nguồn sự thật: [`IDENTITY.md`](IDENTITY.md) mục 1-3, `network-egress.json`, manifest gộp của bản release.
> Cột "Ngày đối chiếu chính sách" để trống tới phiên gửi: phiên đó đọc trang trợ giúp chính thức của Google cho từng mục rồi điền
> ngày (bước 2 mục 4.1.1). Trước khi điền: `./gradlew :app:processReleaseMainManifest` rồi đối chiếu danh sách quyền với IDENTITY 3
> (`android.permission.INTERNET` chỉ cho đồng bộ mạng nội bộ - ADR-0027; KHÔNG có dịch vụ `com.google.android.datatransport.*`; có `com.android.vending.BILLING` từ thư viện Play Billing).

Trình tự 6 bước (mục 4.1.1): (1) báo trước 👤 một tin: phiên bản/thẻ, danh sách thay đổi dưới đây, thời lượng; chờ 👤 sẵn sàng →
(2) cập nhật bảng này từ mã của đúng bản gửi + đọc trợ giúp Google → (3) mở trình duyệt, 👤 tự đăng nhập → (4) điền, mỗi màn lưu
xong đọc lại và đối chiếu → (5) trước "Gửi để xem xét"/"Phát hành"/đổi giá-sản phẩm/tuyên bố pháp lý: tóm tắt, chờ 👤 đồng ý bằng
một câu rõ ràng → (6) ghi `logs/store/google-play.md` + `logs/STATE.md`.

Gom trong đợt này: tạo ứng dụng mới (B8); khai An toàn dữ liệu "không thu thập, không chia sẻ"; chính sách `/privacy/`; bỏ thông
tin đăng nhập cho người duyệt; IARC lại (hết chia sẻ nội dung người dùng); trang cửa hàng chỉ tiếng Việt (ADR-0021); sản phẩm
`tsudev_pro` tên "TsuMIND Pro" + lợi ích mới; email Liên hệ/IARC `contact@tsumind.com` (TM7b). Ứng dụng cũ
`com.tsudev.qulythuchi` GIỮ nguyên, không gỡ (TSUMIND_MIGRATION 0.5, gỡ sau TM11). <!-- TMNC-EXCEPTION: tên gói Play cũ -->

| Trang / modal | Tên trường (đúng chữ trên trang) | Giá trị | Nguồn (IDENTITY.md / tệp mã / URL) | Giới hạn | Ngày đối chiếu chính sách |
| --- | --- | --- | --- | --- | --- |
| Tạo ứng dụng | Tên ứng dụng | Quly Thu Chi | IDENTITY 1 | 30 | |
| Tạo ứng dụng | Ngôn ngữ mặc định | Tiếng Việt – vi | ADR-0021 | | |
| Tạo ứng dụng | Ứng dụng hay trò chơi / Miễn phí hay có phí | Ứng dụng / Miễn phí | IDENTITY 1 | | |
| Tạo ứng dụng | Cam kết (chính sách nhà phát triển, luật xuất khẩu Hoa Kỳ) | ✓ - tuyên bố pháp lý ⇒ bước 5 | | | |
| Bản phát hành đầu | Tên gói (từ AAB) | `com.tsumind.qulythuchi` | `apps/app/android/app/build.gradle.kts` | không đổi được | |
| Nội dung ứng dụng | Chính sách quyền riêng tư | `https://qulythuchi.tsumind.com/privacy/` | `apps/site/src/pages/privacy.astro` | | |
| Nội dung ứng dụng | Quảng cáo | Không | IDENTITY 3 | | |
| Nội dung ứng dụng | Quyền truy cập vào ứng dụng | Mọi chức năng đều dùng được mà không cần quyền truy cập đặc biệt (không đăng nhập) | IDENTITY 3 "Tài khoản"; ADR-0025 | | |
| Nội dung ứng dụng | Mức phân loại nội dung - email | `contact@tsumind.com` | IDENTITY 1 | | |
| Nội dung ứng dụng | IARC - danh mục | Mọi loại ứng dụng khác | | | |
| Nội dung ứng dụng | IARC - người dùng tương tác / chia sẻ nội dung do người dùng tạo | **Không** (bản NB1b không còn ví chung qua máy chủ; NB1c ghép đôi trong mạng nội bộ ⇒ khai lại khi phát hành NB1c) | ADR-0025 | | |
| Nội dung ứng dụng | IARC - vị trí chính xác / nội dung trực tuyến / trình duyệt | Không / Không / Không | IDENTITY 3 | | |
| Nội dung ứng dụng | IARC - mua hàng kỹ thuật số | Có, không ngẫu nhiên | `apps/app/lib/pro/purchases.dart` | | |
| Nội dung ứng dụng | Đối tượng mục tiêu | 18 tuổi trở lên | IDENTITY 3 | | |
| Nội dung ứng dụng | An toàn dữ liệu - thu thập hoặc chia sẻ loại dữ liệu bắt buộc nào không | **Không** (mọi loại, kể cả Thông tin chẩn đoán, Nhật ký mua hàng): không máy chủ; quyền Internet chỉ cho đồng bộ trực tiếp giữa máy của người dùng trong mạng nội bộ (dữ liệu không tới nhà phát triển hay bên thứ ba - Google định nghĩa "thu thập" là truyền khỏi thiết bị tới nhà phát triển/bên thứ ba), `datatransport` ML Kit bị gỡ; mua hàng xác minh trên thiết bị | IDENTITY 3; `network-egress.json`; manifest gộp | | |
| Nội dung ứng dụng | An toàn dữ liệu - tạo tài khoản / URL xoá tài khoản | Ứng dụng không cho tạo tài khoản ⇒ không URL | IDENTITY 1 "Xoá tài khoản / dữ liệu" | | |
| Nội dung ứng dụng | Mã nhận dạng quảng cáo | Không | manifest không có `AD_ID` | | |
| Nội dung ứng dụng | Ứng dụng chính phủ / Sức khoẻ | Không / Không | | | |
| Nội dung ứng dụng | Tính năng tài chính | Khác: "Sổ ghi chép thu chi và lập ngân sách cá nhân do người dùng tự nhập; ứng dụng không xử lý tiền thật. Không cho vay, không thanh toán, không chuyển tiền, không đầu tư, không ví điện tử." | IDENTITY 3; phiếu GP1 mục 3 | | |
| Nội dung ứng dụng | Tư cách người bán / Điều khoản dịch vụ | Có (bán TsuMIND Pro) / `https://tsumind.com/terms` | | | |
| Cài đặt cửa hàng | Danh mục | Ứng dụng › Tài chính | IDENTITY 1 | | |
| Cài đặt cửa hàng | Email / Trang web / Điện thoại | `contact@tsumind.com` / `https://qulythuchi.tsumind.com` / để trống | IDENTITY 1 | | |
| Trang thông tin chính | Tên / Mô tả ngắn / Mô tả đầy đủ (chỉ vi; không thêm en-US) | Quly Thu Chi / IDENTITY 2 (73/80) / IDENTITY 2 vi (1962/4000) | IDENTITY 2; ADR-0021 | 30 / 80 / 4000 | |
| Trang thông tin chính | Biểu tượng / Ảnh đầu trang / Ảnh điện thoại | `assets/store/play-icon-512.png` / `play-feature-1024x500.png` / `play-phone-vi-*.png` - kiểm ảnh không có màn đăng nhập/đồng bộ; nên thay ảnh chụp máy Android thật bản NB1b | `assets/store/` | 512 / 1024x500 / 1080x1920 | |
| Trang thông tin chính | Khai thành phần do AI tạo | Không gắn nhãn | STORE_SUBMISSION 0.1 | | |
| Kiếm tiền › Gói thuê bao | `tsudev_pro` tên / gói cơ sở | "TsuMIND Pro" / `nam` P1Y **trả trước**, 490.000 ₫ (giữ mã sản phẩm - ADR-0008 bộ quy ước) <!-- TMNC-EXCEPTION: ID sản phẩm Play --> | `apps/app/lib/pro/purchases.dart` | | |
| Kiếm tiền › Gói thuê bao | Lợi ích | "Huy hiệu Pro trên thiết bị (ẩn/hiện được)", "Ủng hộ tác giả duy trì ứng dụng mã nguồn mở", "Mọi tính năng và dữ liệu vẫn miễn phí, không cần tài khoản" | `app_vi.arb` `proFeat*` | 40 / lợi ích | |
| Kiếm tiền › Sản phẩm một lần | `ung_ho_20k/50k/100k/200k` | "Ủng hộ TsuMIND 20.000 ₫"...; mô tả = `donateBody` | `purchases.dart`; `app_vi.arb` | | |
| Kiểm thử › Thử nghiệm kín | Người thử nghiệm | Danh sách sẵn có của tài khoản; ≥ 12 người × 14 ngày trước khi xin quyền phát hành chính thức (tài khoản cá nhân) | chính sách Play cho tài khoản cá nhân | | |
| Bản phát hành | Ghi chú phát hành `<vi>` | Từ CHANGELOG bản gửi, tiếng Việt, nhắc "cài như ứng dụng mới, chuyển dữ liệu bằng Xuất/Nhập .qtbak" | `CHANGELOG.md`; `logs/STATE.md` B8 | 500 | |

Không còn cần: tài khoản người duyệt + mật khẩu, URL xoá tài khoản/dữ liệu, tài khoản dịch vụ `play-billing-b2` (không còn máy chủ
kiểm giao dịch - ADR-0025; 👤 thu hồi khoá tài khoản dịch vụ đó khi đóng máy chủ ở NB1d).

## Hồ sơ cũ `com.tsudev.qulythuchi` (20-24/11/2026 - lịch sử, KHÔNG dùng cho đợt 26/12) <!-- TMNC-EXCEPTION: tên gói Play cũ -->

## Khởi động (phiên sau)

`tsb.sh status` → `tsb.sh run play <bước>.cjs --as qulythuchi-<phiên>` → `fields` → đối chiếu tệp này → lưu nháp →
`tsb.sh release play`. Mã app Play: **4975262284467716976** (tài khoản nhà phát triển `6673606179625007616`).

Bẫy đã gặp: chữ có dấu trong vài danh sách thả xuống là Unicode NFD (so khớp phải `normalize('NFC')`); nhóm trong
An toàn dữ liệu là accordion (chỉ nhóm đang mở có ô); thanh dưới cố định che tiêu đề ở đáy trang (cuộn `block:center`);
tải ảnh qua bảng "Tải lên" bên phải, tệp phải nằm trên ổ C: (`tsudev-browser\tmp\`).

## Bước 1 - Tạo ứng dụng ✅

| Trường | Giá trị |
| --- | --- |
| Tên ứng dụng | Quly Thu Chi (12/30) |
| Tên gói | com.tsudev.qulythuchi ("Tên gói có sẵn") |
| Ngôn ngữ mặc định | Tiếng Việt – vi |
| Ứng dụng / Miễn phí | Ứng dụng, Miễn phí |
| Cam kết | Chính sách chương trình nhà phát triển ✓, Luật xuất khẩu Hoa Kỳ ✓ |
| Tự động bảo vệ (installer check) | để mặc định (bật) - chỉ áp bản tải từ Play; APK ngoài Play ký khoá khác nên không bị ảnh hưởng |

## Bước 2 - Nội dung ứng dụng ✅ (11/11 tờ khai) + Cài đặt cửa hàng ✅

| Tờ khai | Giá trị | Cơ sở |
| --- | --- | --- |
| Chính sách quyền riêng tư | `https://qulythuchi.tsumind.com/bao-mat` | IDENTITY 1 |
| Quảng cáo | Không | không SDK quảng cáo |
| Thông tin đăng nhập | Có hạn chế. Bộ "Google Play review account (TsuMIND Pro)": hướng dẫn tiếng Anh (441 ký tự, dưới đây); ô "truy cập đầy đủ" ✓; cho Google dùng để kiểm thử trước ra mắt: bật. **👤 điền tên đăng nhập + mật khẩu** của tài khoản tsudev MEMBER riêng cho Google, đã cấp Pro, TRƯỚC khi gửi duyệt | GP1 4.2 |
| Mức phân loại nội dung (IARC) | Email `contact@tsumind.com`; "Mọi loại ứng dụng khác"; nội dung tải xuống: Không; chia sẻ nội dung người dùng: **Có** (ví chung: ghi chú/ảnh hóa đơn giữa người được mời) - không phải nguồn chính, không khỏa thân/bạo lực công khai, chặn được (chủ ví thu hồi thành viên), không báo cáo, không kiểm duyệt chat, giới hạn "bạn bè được mời"; nội dung trực tuyến: Không; hàng giới hạn tuổi: Không; vị trí chính xác: Không; mua hàng kỹ thuật số: **Có**, không ngẫu nhiên; phần thưởng tiền/NFT: Không; trình duyệt: Không; giáo dục/tin tức: Không. Kết quả: PEGI 3, ESRB Everyone, ClassInd 14+, "Người dùng tương tác", "Mua hàng trong ứng dụng" | mã app |
| Đối tượng mục tiêu | 18 tuổi trở lên | app tài chính |
| An toàn dữ liệu | Xem mục dưới | mã máy chủ + app |
| Mã nhận dạng quảng cáo | Không | manifest không có `AD_ID` |
| Ứng dụng chính phủ | Không | |
| Tính năng tài chính | Khác: "Sổ ghi chép thu chi và lập ngân sách cá nhân do người dùng tự nhập; ứng dụng không xử lý tiền thật. Không cho vay, không thanh toán, không chuyển tiền, không đầu tư, không ví điện tử." Không cần tài liệu | GP1 mục 3 |
| Sức khoẻ | Không có tính năng sức khoẻ | |
| Tư cách người bán | Có (app bán Pro); Điều khoản dịch vụ `https://tsumind.com/terms` | |
| Danh mục | Ứng dụng › Tài chính; thẻ: chưa chọn (tùy chọn) | IDENTITY 1 |
| Liên hệ | `contact@tsumind.com`, `https://qulythuchi.tsumind.com`, không số điện thoại | IDENTITY 1 |

Hướng dẫn cho người duyệt (nguyên văn, khớp nhãn thật `welcomeGuest`/`signInTsuMind`/`syncTitle` trong `app_en.arb`):

```text
All on-device features work without an account: on the welcome screen tap "Use now without an account" and create any encryption password. TsuMIND Pro features (cloud sync, shared wallets, PDF/XLSX export, advanced reports, bank-notification and email import) need sign-in: on the welcome screen tap "tsudev account (email)" (or later More > Account & sync) and use the username and password above. This review account already has TsuMIND Pro.
```

### An toàn dữ liệu

> **Từ bản NB1b (ADR-0025, NB1b-3 05/12/2026) - 👤 khai lại khi gửi bản đó:** app không tài khoản, không máy chủ, mạng
> chỉ cho đồng bộ mạng nội bộ giữa máy của người dùng (NB1c-2, ADR-0027) ⇒ **Thu thập: Không, Chia sẻ: Không** cho mọi loại
> (kể cả "Thông tin chẩn đoán": `datatransport` của ML Kit bị gỡ khỏi manifest - đo proxy trên máy thật trước khi khai). Không có tạo tài khoản ⇒ bỏ URL xoá tài khoản khỏi app (dữ liệu máy chủ cũ xoá ở NB1d, hướng dẫn
> vẫn ở `https://qulythuchi.tsumind.com/bao-mat/#xoa-tai-khoan`). Chính sách quyền riêng tư:
> `https://qulythuchi.tsumind.com/privacy/`. Bảng dưới đây là khai báo CŨ (bản tới 26.12.0502-beta.1), giữ để đối chiếu.

Quy tắc Google (đọc 20/11/2026, support.google.com/googleplay/android-developer/answer/10787469): dữ liệu mã hóa
đầu-cuối mà nhà phát triển không đọc được KHÔNG tính là thu thập ⇒ giao dịch, ví, ghi chú, ảnh hóa đơn không khai.
Dữ liệu xử lý tạm thời vẫn phải khai (không hiện trên Play). Cloudflare là nhà cung cấp dịch vụ ⇒ không tính "chia sẻ".

- Thu thập/chia sẻ: Có. Mã hóa khi truyền: Có. Tạo tài khoản: Tên người dùng và mật khẩu (tsudev email) + OAuth (Google, GitHub).
- URL xoá tài khoản: `https://qulythuchi.tsumind.com/bao-mat#xoa-tai-khoan`; xoá một phần dữ liệu: Có,
  `https://qulythuchi.tsumind.com/bao-mat#xoa-du-lieu` (mục mới trên trang bảo mật - phải lên production trước khi gửi duyệt).
- Không chia sẻ dữ liệu với bên thứ ba.

| Loại | Thu thập | Tạm thời | Bắt buộc? | Mục đích | Nguồn trong mã |
| --- | --- | --- | --- | --- | --- |
| Tên | ✓ | Không | Tùy chọn | Chức năng, Quản lý tài khoản | `users.display_name` (OIDC) |
| Địa chỉ email | ✓ | Không | Tùy chọn | Chức năng, Quản lý tài khoản | `users.email` |
| Mã nhận dạng người dùng | ✓ | Không | Tùy chọn | Chức năng, Quản lý tài khoản | `users.oidc_sub` |
| Nhật ký mua hàng | ✓ | Không | Tùy chọn | Chức năng | Pro/ủng hộ qua tsudev.com (ADR-0019) |
| Email (thư) | ✓ | **Có** | Tùy chọn | Chức năng | hộp thư chuyển tiếp, niêm phong ngay (ADR-0012) |
| Thông tin chẩn đoán | ✓ | Không | Tùy chọn | Phân tích | Google ML Kit (OCR/QR) |
| Mã thiết bị hoặc mã khác | ✓ | Không | Tùy chọn | Chức năng, Phân tích, Chống lừa đảo/bảo mật, Quản lý tài khoản | `devices`, `X-Tsu-Installation`, ML Kit, băm IP |

## Bước 3 - Trang thông tin cửa hàng ✅ (đã Lưu, chưa gửi)

| Trường | vi (mặc định) | en-US |
| --- | --- | --- |
| Tên | Quly Thu Chi | Quly Thu Chi |
| Mô tả ngắn | IDENTITY 2 (75/80) | IDENTITY 2 (74/80) |
| Mô tả đầy đủ | IDENTITY 2 (2054/4000) | IDENTITY 2 (2166/4000) |
| Biểu tượng | `assets/store/play-icon-512.png` (512, PNG 32-bit) | dùng bản mặc định |
| Ảnh đầu trang | `assets/store/play-feature-1024x500.png` (PNG 24-bit) | dùng bản mặc định |
| Ảnh điện thoại | `assets/store/play-phone-vi-{1-tong-quan,2-giao-dich,3-bao-cao}.png` (1080x1920) | dùng bản mặc định |
| Khai thành phần do AI tạo | Không gắn nhãn | |

Biểu tượng + ảnh đầu trang sinh bằng `npm --prefix apps/site run brand` (dây chuyền thương hiệu, `--check` trên CI).
Ảnh điện thoại: chụp bản web thật `qulythuchi.tsumind.com/app/` ở 360x640 @3x, chế độ khách, dữ liệu HƯ CẤU nhập tay
(9 giao dịch), không tài khoản/email. Khi có bản Android (P10) ⇒ thay bằng ảnh chụp máy thật, thêm ≥ 4 ảnh để đủ điều
kiện quảng bá, bản en.

## Bước 4 - Kiếm tiền ⛔ DỪNG (cần 👤)

Play từ chối tạo sản phẩm khi:

1. **Chưa có hồ sơ thanh toán** (Thiết lập tính năng kiếm tiền: "Để bắt đầu, hãy thiết lập hồ sơ thanh toán") ⇒ 👤.
2. **Chưa có bản tải lên có quyền BILLING** ("Để thêm các sản phẩm tính phí một lần, bạn cần thêm quyền THANH TOÁN vào
   tệp APK") ⇒ cần AAB ký bằng khoá tải lên (👤 khoá ký Android, P10), tải vào kênh Thử nghiệm nội bộ.

Khi xong 1-2, phiên sau tạo đúng: thuê bao `tsudev_pro` - một gói cơ sở **trả trước** `nam` (P1Y, 490.000 ₫), KHÔNG
tạo `thang`; sản phẩm một lần `ung_ho_20k`, `ung_ho_50k`, `ung_ho_100k`, `ung_ho_200k` (20/50/100/200 nghìn ₫) - khớp
`apps/app/lib/pro/purchases.dart`. RTDN: chờ tsudev A6.

## Bước 4a - Thử nghiệm nội bộ (23/11/2026, phiên `qulythuchi-1f`)

- AAB `qulythuchi_26.11.2304-beta.1_android-universal.aab` (artifact `play-aab` của Release `v26.11.2304-beta.1`, khoá
  upload `41:86:5C:BF:...:64:84`) - 👤 tải lên tay vì Playwright qua CDP không chuyển tệp > 50 MB. Play nhận: mã phiên
  bản 26112304, API 24+, SDK mục tiêu 36, 3 ABI; cài mới 24 MB.
- Tên bản `26.11.2304-beta.1`; ghi chú `<vi>`/`<en-US>` (Play dùng mã `vi`, KHÔNG `vi-VN`). ĐÃ LƯU NHÁP, đang ở trang
  "Xem trước và xác nhận": 0 lỗi, 1 cảnh báo "chưa chỉ định người thử nghiệm". CHƯA bấm "Lưu và xuất bản".
- 23/11/2026 21:03: 👤 xác nhận bằng lời trong phiên ⇒ agent chọn danh sách sẵn có **"TsuDev Compass noi bo"** (6 người,
  dùng chung với app-la-ban) và bấm "Lưu và xuất bản" (`tsb --allow "Lưu và xuất bản"`). Kênh **Đang hoạt động**, bản
  `26.11.2304-beta.1` "Đã phát hành cho những người thử nghiệm nội bộ". Link tham gia:
  <https://play.google.com/apps/internaltest/4700541829715107418>. Tên tạm trên Play: `com.tsudev.qulythuchi
  (unreviewed)` cho tới khi app được duyệt.

## Bước 4b - Sản phẩm (23/11/2026, phiên `qulythuchi-1f`) - ĐANG HOẠT ĐỘNG

Hồ sơ thanh toán: ĐÃ CÓ ở cấp tài khoản nhà phát triển (trang Gói thuê bao / Sản phẩm một lần không còn chặn) - không
tạo mới. Đã tạo, tất cả **Bản nháp, chưa kích hoạt**:

| Mã | Loại | Chi tiết | Giá VN (Play tự quy đổi 173-178 khu vực khác) |
| --- | --- | --- | --- |
| `tsudev_pro` "TsuMIND Pro" | Thuê bao | Gói cơ sở `nam`: 1 năm, **trả trước**, cho phép gia hạn trên Play | 490.000 ₫ |
| `ung_ho_20k` / `50k` / `100k` / `200k` | Một lần | Lựa chọn mua `mua` (Mua, tương thích ngược), nội dung kỹ thuật số; tên "Ủng hộ TsuMIND 20.000 ₫"..., mô tả = `donateBody` của app | 20.000 / 50.000 / 100.000 / 200.000 ₫ |

Bẫy: nhãn nút ("Tiếp tục", "Lưu dưới dạng bản nháp") và ô tìm quốc gia là Unicode NFD, ô tìm dùng `aria-label` ⇒ tìm
bằng `normalize('NFC')`; KHÔNG bấm theo toạ độ ở thanh dưới (cùng vị trí với "Kích hoạt").

Lợi ích gói `tsudev_pro` (23/11): "Đồng bộ đám mây mã hoá đầu-cuối", "Ví chung, mời người nhà", "Đồng bộ ảnh hoá
đơn", "Dùng cho mọi ứng dụng TsuMIND" (rút từ `proFeat*` của app).

**Tài khoản dịch vụ B2** (23/11/2026): `play-billing-b2@tsudev-com.iam.gserviceaccount.com` (project Google Cloud
`tsudev-com`, 👤 tạo + đặt khoá vào `PLAY_SERVICE_ACCOUNT_JSON` của Render `tsudev-backend`). Agent mời vào Play
Console (Người dùng và quyền), CHỈ app Quly Thu Chi, quyền: xem thông tin app + chất lượng (chỉ đọc, mặc định), **Xem dữ
liệu tài chính**, **Quản lý đơn đặt hàng và gói đăng ký**. Lúc mời, Play Developer API còn trả 401 (quyền chưa lan
truyền) ⇒ B2 503; **24/11/2026 00:44 (sau ~1 giờ 50 phút) ĐẠT**: `services/sync-api/scripts/thu-b2-play.mjs` với
purchase token giả ⇒ `422 purchase_invalid` cho cả `ung_ho_20k` và `tsudev_pro` (Google đã trả lời).

**23/11/2026 (👤 uỷ quyền bằng lời trong phiên):** Thử nghiệm giấy phép (cấp TÀI KHOẢN, áp cho mọi app - đã báo phiên
app-la-ban) = danh sách "TsuDev Compass noi bo"; gói `nam` **Đang hoạt động**; `ung_ho_20k/50k/100k/200k` mỗi gói 1
lựa chọn mua đang hoạt động. Người thử nghiệm mua = giao dịch thử, không trừ tiền.

### Thử mua đầu-cuối trên điện thoại (👤 - phía máy chủ đã sẵn sàng)

1. Điện thoại Android, tài khoản Google nằm trong danh sách "TsuDev Compass noi bo"; mở link tham gia thử nghiệm nội
   bộ (bước 4a) ⇒ cài Quly Thu Chi từ Play.
2. Trong app: đăng nhập tài khoản tsudev ⇒ Thêm ⇒ TsuMIND Pro và Ủng hộ ⇒ "Mua 1 năm". Hộp thoại Play phải ghi "Đơn đặt
   hàng thử nghiệm" ⇒ chọn thẻ thử "Luôn chấp thuận".
3. Mong đợi: app báo Pro còn hạn tới (hôm nay + 1 năm); tsudev.com/pro hiện cùng hạn; Play Console > Đơn đặt hàng có
   đơn thử. Lặp với "Ủng hộ 20.000 ₫" ⇒ huy hiệu Ủng hộ.
4. Thử thẻ "Luôn từ chối" ⇒ app báo không thành công, không cấp Pro.

Trước khi mở bán cho người dùng thật (bản production): (1) ĐÃ XONG kiểm thử giấy phép; (2) `scripts/thu-b2-play.mjs` ĐẠT (hết 503 - nếu còn 503 thì người mua trả tiền nhưng không nhận Pro; Play tự hoàn
tiền sau 3 ngày vì giao dịch không được xác nhận); (3) điều khoản Pro 7.5 hiện trong app.

## Việc 👤 trước khi gửi duyệt

- [x] ~~Tài khoản tsudev MEMBER riêng cho người duyệt Google~~ - không còn cần (app không đăng nhập từ NB1b-2, ADR-0025).
- [x] Hồ sơ thanh toán Google Payments (đã có ở cấp tài khoản, 23/11/2026).
- [x] Khoá ký Android ⇒ AAB đầu tiên (P10, 23/11/2026).
- [x] Danh sách người thử nghiệm nội bộ + xuất bản (23/11/2026).
- [x] Tạo sản phẩm - bản nháp (bước 4b).
- [ ] Kiểm thử giấy phép + `PLAY_SERVICE_ACCOUNT_JSON` ⇒ kích hoạt ⇒ thử mua đầu-cuối ⇒ thử kín 12 người × 14 ngày.
