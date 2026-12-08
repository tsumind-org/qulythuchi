# IDENTITY - Quly Thu Chi trên cửa hàng (nguồn sự thật cho mọi kênh)

> Soạn 20/11/2026 (phiên `qulythuchi-dd7b`, phiếu toàn hệ `20261120-GP1`) TỪ MÃ NGUỒN, không bịa. Mỗi dòng ghi nguồn.
> Đổi hành vi app (quyền, dữ liệu, Pro) ⇒ sửa tệp này + `google-play.md` CÙNG PR (`STORE_SUBMISSION.md` mục 1.2).
> Chi tiết từng trường Play Console: [`google-play.md`](google-play.md).

## 1. Định danh

| Trường | Giá trị | Nguồn |
| --- | --- | --- |
| Tên sản phẩm | **Quly Thu Chi** (12 ký tự, giống nhau vi/en) | `AndroidManifest.xml` `android:label`; `apps/site/src/lib/site` |
| Package / mã app | `com.tsumind.qulythuchi` (Android/iOS, từ B8 05/12/2026); Linux/macOS giữ `com.tsudev.qulythuchi` (thư mục dữ liệu + kho khoá D3, TSUMIND_MIGRATION 0.5.1) | `apps/app/android/app/build.gradle.kts` `applicationId`; `docs/PLAN.md` Phase TM7b B8 |
| Nhà phát triển | TsuMIND (tài khoản Play cá nhân `6673606179625007616`) | phiếu GP1 mục 1 |
| Danh mục | Ứng dụng › **Tài chính** (Finance) | bản chất app: sổ thu chi cá nhân |
| Website | `https://qulythuchi.tsumind.com` | ADR-0013 |
| Email liên hệ | `contact@tsumind.com` | chân trang site, `SECURITY.md` |
| Chính sách quyền riêng tư | `https://qulythuchi.tsumind.com/privacy/` (NB1b-3, ADR-0025: chính sách riêng của app, không thu thập dữ liệu; 👤 đổi URL trong Play Console khi phát hành bản NB1b) | `apps/site/src/pages/privacy.astro` |
| Xoá tài khoản / dữ liệu | Bản NB1b trở đi: **không có tài khoản** ⇒ không có URL xoá tài khoản; dữ liệu chỉ ở thiết bị, xoá bằng Cài đặt › "Xóa toàn bộ dữ liệu trên thiết bị" hoặc gỡ app. Tài khoản đồng bộ của bản cũ (trước NB1b-2): hướng dẫn `https://qulythuchi.tsumind.com/bao-mat#xoa-tai-khoan` giữ tới khi đóng máy chủ (NB1d) | ADR-0025; `app_vi.arb` `settingsReset`; `bao-mat.astro` |
| Giấy phép | AGPL-3.0-only, mã nguồn `https://github.com/tsumind-org/qulythuchi` | ADR-0005 |
| Ngôn ngữ app | Tiếng Việt (mặc định); English còn trong app tới lần gỡ EN (ADR-0021 bộ quy ước). Trang cửa hàng: CHỈ tiếng Việt | `apps/app/lib/l10n/*.arb`; ADR-0021 |
| Icon | `assets/store/play-icon-512.png` (sinh từ `assets/brand/source/logo-qulythuchi.png`) | `BRAND_ASSETS.md` mục 15 |

## 2. Câu chữ

**Mô tả ngắn** (≤ 80 ký tự):

- vi: `Sổ thu chi mã hóa, dữ liệu chỉ ở trên máy: ghi nhanh, ngân sách, báo cáo.` (73/80, từ đợt Play 26/12/2026)
- en (CŨ, gỡ ở đợt Play 26/12/2026 - ADR-0021): `End-to-end encrypted money tracker: quick entry, budgets, reports. No ads.`

**Mô tả đầy đủ** (≤ 4000 ký tự) - vi:

```text
Quly Thu Chi ghi lại từng khoản tiền vào ra, lập ngân sách và cho bạn thấy tiền đi đâu. Mọi dữ liệu được mã hóa và chỉ nằm trên thiết bị của bạn: không tài khoản, không máy chủ, ứng dụng không có quyền truy cập Internet.

GHI MỘT CÂU LÀ XONG
• Gõ hoặc nói "ăn trưa 50 nghìn", "hôm qua đổ xăng 80k": app tự tách số tiền, ngày, thu hay chi và gợi ý danh mục.
• Máy tính ngay trong ô số tiền, widget "Ghi nhanh" trên màn hình chính.

TỰ NHẬP TỪ NGÂN HÀNG
• Nhập sao kê CSV/XLSX, quét hóa đơn bằng nhận dạng chữ ngay trên máy.
• Đọc thông báo biến động số dư của các app ngân hàng bạn tự chọn (cần bạn cấp quyền truy cập thông báo).
• Mọi khoản tự nhập vào hàng chờ để bạn xác nhận trước khi ghi.

NGÂN SÁCH VÀ MỤC TIÊU
• Nhiều ví: tiền mặt, ngân hàng, thẻ tín dụng, ví điện tử, tiết kiệm; danh mục 2 tầng.
• Ngân sách theo kỳ và danh mục, phương pháp 6 hũ, mục tiêu tiết kiệm.
• Khoản định kỳ, hóa đơn có nhắc, sổ cho vay - đi vay, sự kiện, nhiều tiền tệ.
• Quét mã VietQR để ghi khoản chi, ước tính thuế thu nhập cá nhân.

BÁO CÁO DỄ ĐỌC
• Thu chi theo kỳ so với kỳ trước, cơ cấu danh mục, lịch chi tiêu, "an toàn để tiêu".
• Biểu đồ nào cũng có bảng số. Xuất CSV, PDF, XLSX; sao lưu tệp .qtbak đã mã hóa do bạn tự giữ.

TIỀN LÀ CHUYỆN RIÊNG
• Dùng ngay không cần tài khoản, dữ liệu nằm trong cơ sở dữ liệu mã hóa trên máy.
• Khóa ứng dụng bằng mật khẩu, mã PIN hoặc sinh trắc; tự khóa khi rời app; che nội dung trong trình chuyển app.
• Không quảng cáo, không công cụ phân tích hành vi, không thu thập dữ liệu.
• Mã nguồn mở AGPL-3.0: ai cũng kiểm được cách mã hóa.

TSUMIND PRO (TÙY CHỌN)
Mọi tính năng đều miễn phí. TsuMIND Pro là cách ủng hộ tác giả duy trì ứng dụng mã nguồn mở, kèm huy hiệu Pro trên thiết bị (ẩn/hiện được): gói 1 năm, KHÔNG tự gia hạn, không cần tài khoản. Hết hạn vẫn giữ mọi tính năng và dữ liệu.

Bạn cũng có thể ủng hộ nhà phát triển bằng một khoản tùy chọn trong app.

Chính sách quyền riêng tư: https://qulythuchi.tsumind.com/privacy/
```

**Mô tả đầy đủ** - en (CŨ, bản tới 26.12.0502-beta.1; đợt Play 26/12/2026 gỡ trang en-US theo ADR-0021, không dịch lại):

```text
Quly Thu Chi records every bit of money in and out, sets budgets and shows you where your money goes. Everything is encrypted on your device: even our sync server cannot read it.

ONE SENTENCE IS ENOUGH
• Type or say "lunch 50k", "fuel 80k yesterday": the app picks out the amount, date, income or expense and suggests a category.
• A calculator right in the amount field, plus a "Quick add" home screen widget.

AUTO-IMPORT FROM YOUR BANK
• Import CSV/XLSX statements, scan receipts with on-device text recognition.
• With Pro: read balance-change notifications from the banking apps you choose (needs notification access you grant) and email forwarding.
• Every imported item waits in a queue for you to confirm.

BUDGETS AND GOALS
• Multiple wallets: cash, bank, credit card, e-wallet, savings; two-level categories.
• Budgets by period and category, the 6-jar method, savings goals.
• Recurring items, bills with reminders, a lending and borrowing ledger, events, multiple currencies.
• Scan VietQR codes to record a payment, estimate Vietnamese personal income tax.

CLEAR REPORTS
• Income and spending per period versus the previous one, category breakdown, spending calendar, "safe to spend".
• Every chart comes with a data table. Free CSV export; encrypted .qtbak backup files.

MONEY IS PRIVATE
• Use it right away without an account; data lives in an encrypted database on your device.
• Lock the app with a password, PIN or biometrics; auto-lock when you leave; content hidden in the app switcher.
• No ads, no behavioural analytics, no selling of data.
• Open source under AGPL-3.0: anyone can audit the encryption.

TSUMIND PRO (OPTIONAL)
Multi-device sync and end-to-end encrypted cloud backup, shared family wallets, PDF/XLSX export, advanced reports (multi-period, net worth), importing from bank notifications and email forwarding are TsuMIND Pro features: a 1-year plan that does NOT renew automatically. When it expires, the app returns to the free version; data on your device stays intact. Requires a TsuMIND account.

You can also support the developer with an optional tip in the app.

Security and privacy: https://qulythuchi.tsumind.com/bao-mat
```

## 3. Hành vi thật (cơ sở cho tờ khai)

| Mục | Sự thật | Nguồn |
| --- | --- | --- |
| Quảng cáo | Không có SDK quảng cáo | `apps/app/pubspec.yaml`; `PRODUCT_POLICY.md` mục 3 |
| Phân tích / báo lỗi | Không có (không Firebase, Sentry, GlitchTip) | `pubspec.yaml` |
| Tài khoản | Không có: app không đăng nhập, không tài khoản (từ NB1b-2, 05/12/2026) | ADR-0025 |
| Dữ liệu tài chính | Chỉ nằm trên thiết bị, CSDL mã hóa (SQLCipher); sao lưu là tệp mã hóa người dùng tự giữ | ADR-0025, ADR-0002, `privacy.astro` |
| Máy chủ giữ ở dạng đọc được | Không: bản mới không gửi dữ liệu nào. Máy chủ đồng bộ cũ chỉ phục vụ bản trước NB1b-2, đóng có nhật ký xoá ở NB1d | ADR-0025, `bao-mat.astro` |
| Email chuyển tiếp | Đã gỡ ở NB1b-2 | ADR-0025 |
| Mua hàng | Google Play Billing: `tsudev_pro` (gói trả trước `nam`), `ung_ho_20k/50k/100k/200k` <!-- TMNC-EXCEPTION: ID sản phẩm Play --> - xác minh trên thiết bị; ngoài cửa hàng: giấy phép `.tsulic` | `apps/app/lib/pro/purchases.dart`, ADR-0008 bộ quy ước |
| Quyền Android | `INTERNET` + `ACCESS_WIFI_STATE` + `CHANGE_WIFI_MULTICAST_STATE` CHỈ cho đồng bộ mạng nội bộ (NB1c-2, ADR-0027; `datatransport` của ML Kit bị gỡ); `USE_BIOMETRIC`, `RECORD_AUDIO` (ghi bằng giọng nói, chỉ xin khi bấm "Nói"), `RECEIVE_BOOT_COMPLETED` (nhắc hóa đơn), dịch vụ `BIND_NOTIFICATION_LISTENER_SERVICE` (người dùng tự bật, chỉ app ngân hàng đã chọn) | `AndroidManifest.xml` |
| Máy ảnh | Không xin quyền CAMERA; quét hóa đơn/QR qua `image_picker` (app máy ảnh hệ thống) + Google ML Kit trên máy | `pubspec.yaml`, `bao-mat.astro` |
| SDK bên thứ ba gửi dữ liệu | Không: Google ML Kit đóng gói sẵn, bản Android không có quyền Internet nên không gửi được số liệu (NB1b-3); nhận dạng giọng nói dùng dịch vụ của hệ điều hành khi máy không có gói ngoại tuyến, app hỏi trước mỗi lần và không nhận âm thanh; nút VietQR.io đã gỡ (NB1b-3) | `privacy.astro` |
| Sao lưu Android | `allowBackup=false` | `AndroidManifest.xml` |
| Đối tượng | Người lớn (18+), quản lý tài chính cá nhân | bản chất app |
| Tính năng tài chính | CHỈ ghi chép/quản lý chi tiêu cá nhân; KHÔNG cho vay, đầu tư, ví tiền, chuyển tiền, ngân hàng (nút VietQR chỉ mở app ngân hàng của người dùng) | phiếu GP1 mục 3 |
