# Nhật ký thay đổi

Theo [Keep a Changelog](https://keepachangelog.com/vi/1.1.0/), phiên bản theo `.standards/docs/VERSIONING.md`.

## Bản triển khai (web app + máy chủ, `deploy-YYYY.MM.DD.N`)

Ghi chú đầy đủ trong nội dung từng thẻ: <https://github.com/tsumind-org/qulythuchi/tags>.

- deploy-2026.11.30.1 - 30/11/2026 - đổi tên hiển thị TsuDEV → TsuMIND (website, web app, thông báo máy chủ), logo
  TsuMIND ở khối nhà làm, liên kết GitHub về `tsumind-org`, điều khoản Pro theo PRODUCT_POLICY 7.5 mới (TM7, #99, #100).
- deploy-2026.11.25.2 - 25/11/2026 - website hết "nhúng" chữ khi Ctrl+F5 (preload font + mặt chữ dự phòng), không
  tràn ngang ở 360 px, hoạ tiết đầu/chân trang + nền thẻ theo thể loại (UI2); web app có màn chờ theo Sáng/Tối, bảng màu
  tsudev-standards v6.0.0 (nền Sáng giấy).
- deploy-2026.11.25.1 - 25/11/2026 - web app dựng bằng Flutter 3.50.1 (sodium 4.1.5+1, pdfrx 3.1.0); trang
  `/security/` bằng chứng tin cậy tự kiểm chứng được, `security.txt` có `security@tsudev.com` (SEC2).
- deploy-2026.11.24.4 - 24/11/2026 - máy chủ: cập nhật jose 6.2.18, postal-mime 4.2.1, wrangler 4.166 (không đổi hành vi).
- deploy-2026.11.24.3 - 24/11/2026 - màn chào web app dùng TsuSignInScreen (ô đồng ý điều khoản không tích sẵn), QR3.
- deploy-2026.11.24.2 - 24/11/2026 - biểu tượng thanh điều hướng đủ tương phản Sáng/Tối (UI1).
- deploy-2026.11.24.1 - 24/11/2026 - web app nhập được sao kê PDF (kể cả có mật khẩu), ADR-0020.
- deploy-2026.11.23.3 - 23/11/2026 - máy chủ: tỉ lệ dọn dẹp nền cấu hình được (không đổi hành vi).
- deploy-2026.11.23.2 - 23/11/2026 - trang Tải về có bản Android (APK ký số trên GitHub Releases).
- deploy-2026.11.23.1 - 23/11/2026 - header Cross-Origin-Embedder-Policy (DAST), trang Tải về có bản thử nghiệm
  Windows/macOS/Linux trên GitHub Releases (P10).
- deploy-2026.11.22.1 - 22/11/2026 - bản sắc riêng Quly Thu Chi (xanh lục bảo, bo góc mềm, tiêu đề Be Vietnam Pro), trang
  chủ bố cục bảng điều khiển + hoạ tiết cột tăng trưởng, og-image mới (STD50).
- deploy-2026.11.21.2 - 21/11/2026 - đăng nhập chịu được tsudev.com chập chờn (thử lại 429/503, đệm discovery/JWKS).
- deploy-2026.11.21.1 - 21/11/2026 - nút đăng nhập theo danh sách IdP (STD43), 409 `purchase_pending` thử lại, trang
  Bảo mật có mục xóa tài khoản/dữ liệu (GP1).
- deploy-2026.11.20.2 - 20/11/2026 - logo riêng Quly Thu Chi trên website và web app `/app/` (LG1).
- deploy-2026.11.20.1 - 20/11/2026 - thẻ đầu tiên: TsuDEV Pro trong app (T7), xoá có xác minh (PRO2), ảnh hóa đơn
  (P7b), Scorecard, hồ sơ OpenSSF Best Practices.

## [Chưa phát hành]

- App khoá chức năng khi có bản mới trên kênh của mình, chỉ còn hai nút "Cập nhật ngay" và "Xuất dữ liệu" (HD-0261). Không có mạng thì dùng bình thường.
- Nâng `tsumind_ui` lên v3.0.0.
- Website: thêm trang Nhật ký phiên bản và mục Câu hỏi thường gặp.
- Hộp thoại, menu, nút nổi và thông báo phẳng hoàn toàn: bỏ bóng đổ, tách khỏi nền bằng đường viền mảnh.

## [26.12.2401-beta.1] - 24/12/2026

- Website: tệp cài tải thẳng từ `qulythuchi.tsumind.com/tai/`, không còn liên kết GitHub.
- Gỡ gói Pro, Google Play Billing, giấy phép `.tsulic` và mọi lối ủng hộ. Mọi tính năng vẫn miễn phí (ADR-0028).

### Thêm
- **Xuất báo lỗi ra tệp** (Cài đặt › Giới thiệu, và màn lỗi khởi động): tệp chẩn đoán trên máy chỉ gồm phiên bản, hệ điều
  hành, loại lỗi và vết ngăn xếp (che thư mục người dùng), không thông điệp lỗi hay dữ liệu thu chi. Bạn xem, lưu hoặc sao
  chép rồi tự gửi; app không gửi gì.
- Website: trang [Chính sách quyền riêng tư](https://qulythuchi.tsumind.com/privacy/) riêng của app (ADR-0008 bộ quy ước).

### Đổi
- **Không còn tài khoản và máy chủ** (ADR-0025): gỡ đăng nhập, đồng bộ qua máy chủ, email chuyển tiếp, lời mời và quản lý
  thành viên ví chung. Mọi dữ liệu đã có trên máy giữ nguyên; ví chung cũ trở thành ví của máy này (giữ khoá, ghi được).
  Lần mở đầu tiên của bản này xoá mã đăng nhập, mã cài đặt và trạng thái đồng bộ cũ khỏi máy. Màn chào chỉ còn "Bắt đầu"
  và "Khôi phục từ tệp sao lưu".

### Gỡ
- Thẻ "Đồng bộ qua máy chủ sắp ngừng" (bản 26.12.0502-beta.1), "Quét để đăng nhập", thông báo xoá bản sao đám mây.
- Bản Android phát hành **không còn quyền Internet** (gỡ cả quyền do thư viện gộp vào): ML Kit không gửi được số liệu sử
  dụng cho Google; mọi tính năng chạy khi tắt mạng.
- Nút "Mở app ngân hàng (điền sẵn)" ở QR thanh toán: nút này gửi số tài khoản, số tiền, nội dung tới `dl.vietqr.io`
  (ADR-0025 cấm mở URL kèm dữ liệu người dùng). Thay bằng sao chép từng trường hoặc quét lại mã bằng app ngân hàng.

## [26.12.0502-beta.1] - 05/12/2026

Thẻ `v26.12.0501-beta.1` không thành bản phát hành: workflow kiểm phiên bản Windows trượt với ngày 01-09 (sửa trong bản này).

### Thêm
- **Đồng bộ qua máy chủ sắp ngừng** (ADR-0025): khi máy còn đăng nhập đồng bộ, trang Tài khoản và màn Tổng quan có thẻ
  thông báo cùng nút "Kéo về và sao lưu" - kéo mọi bản ghi và ảnh đính kèm còn nằm trên máy chủ về máy này (ảnh phải mở
  được mới lưu), rồi lưu tệp sao lưu mã hóa `.qtbak`. Chưa kéo về đủ (mất mạng, ảnh hỏng) thì hỏi trước khi lưu. Bản cập
  nhật kế tiếp gỡ hẳn đăng nhập và đồng bộ qua máy chủ; dữ liệu trên máy giữ nguyên.
- Trang <https://qulythuchi.tsudev.com/security/> "Bảo mật và tin cậy": mỗi bằng chứng (OpenSSF Best Practices,
  Scorecard, SSL Labs, Mozilla Observatory, VirusTotal, chữ ký Sigstore và chứng thực build của bản phát hành) có liên
  kết tới trang kết quả của bên thứ ba và ngày đo; mục "Chưa có" ghi lý do thật. `security.txt` thêm
  `security@tsudev.com` và trỏ chính sách về trang này (SEC2).
- Đăng nhập bằng mã QR trên điện thoại: "Quét để đăng nhập" ở màn chào và trang Tài khoản - quét mã QR trên máy tính
  đã đăng nhập tsudev.com, xác nhận trong trình duyệt rồi bấm Tiếp tục. Mã QR chỉ đăng nhập tài khoản; dữ liệu vẫn mở
  bằng mật khẩu hoặc 24 từ khôi phục (ADR-0023).

### Đổi
- Gói giao diện dùng chung chuyển sang `tsumind_ui` v0.12.0 (thay `tsudev_ui` v0.4.0, phiếu UI2F/UIF2): hộp thoại gia
  hạn Pro ghi "TsuMIND Pro"; bỏ thông báo "Dữ liệu chỉ lưu trên thiết bị này" khi dùng từ hai thiết bị mà chưa có Pro
  (PRODUCT_POLICY v2.0.0 mục 7.3 đã bỏ); lần mở đầu tiên của bản mới xoá khoá cục bộ của thông báo này và của lời nhắc
  đăng nhập cũ (`tsu.pro_notice.*`, `tsu.signin_reminder.*`).
- Giao diện Sáng dùng nền "giấy" xám-xanh dịu mắt theo tsudev-standards v6.0.0 (website, web app, app). Web app `/app/`
  hiện màn chờ (logo + vòng xoay) theo chế độ Sáng/Tối thay cho nền đen trống trong lúc tải.
- Trên Linux thiếu dịch vụ lưu khoá (Secret Service), màn lỗi khởi động hướng dẫn cài GNOME Keyring hoặc bật KeePassXC.
- Nâng nền tảng dựng: Flutter 3.50.1 (Dart 3.14.0), thư viện mật mã `sodium` 4.1.5+1 (libsodium 1.0.22, cùng định
  dạng phong bì - vector đối chiếu không đổi), đọc PDF `pdfrx` 3.1.0 (PDFium chromium/8125 như trước), `sqlite3`
  3.9.2 (SQLite3 Multiple Ciphers 2.7.0 - CSDL đã mã hóa trên máy mở được như cũ, có test CSDL mẫu từ bản trước).
- Màn chào theo màn đăng nhập thống nhất của TsuDEV: ô đồng ý Điều khoản không tích sẵn, "Dùng ngay, không cần tài
  khoản" và "Khôi phục từ tệp sao lưu" giữ nguyên.
- Biểu tượng mục đang chọn trên thanh điều hướng (Tổng quan, Giao dịch, Kế hoạch, Ví, Thêm) rõ ràng ở cả giao diện Sáng
  và Tối - trước đây bị vẽ trắng trên nền nhạt (UI1).
- Bản sắc riêng Quly Thu Chi theo tsudev-standards v5.0.0 (STD50): màu chính xanh lục bảo `#39BA81` (Tối) / `#05794F`
  (Sáng) trên nền đen tuyền/trắng chung của hệ, bo góc mềm 6/10/14px (nút 10px), tiêu đề và số tiền lớn dùng font
  Be Vietnam Pro - cả website, web app `/app/` và app di động/desktop. Màu lấy trực tiếp từ bộ quy ước, không khai lại.
- Trang chủ website theo bố cục "bảng điều khiển": thanh mục bên trái, thẻ số liệu trên cùng; hoạ tiết cột tăng trưởng
  ở đầu trang, ảnh chia sẻ (og-image) và thẻ tổng số dư trong app.
- Logo riêng Quly Thu Chi (LG1) thay logo tsudev chung: favicon, logo đầu trang website, ảnh chia sẻ, icon ứng dụng
  Android/iOS/macOS/Windows/Linux, web app `/app/`, màn chào/khóa, Cài đặt > Giới thiệu (kèm dòng "Một sản phẩm của
  TsuDEV" dẫn tsudev.com). Tệp PDF xuất có logo ở đầu trang và chân trang TsuDEV · tsudev.com. Mọi bản sinh từ một ảnh
  gốc qua `npm --prefix apps/site run brand`.

### Thêm
- **Quét hóa đơn trên máy tính** (Windows, macOS, Linux): chọn ảnh hóa đơn có sẵn, chữ được nhận dạng ngay trên máy
  bằng bộ nhận dạng của hệ điều hành (Windows OCR, Apple Vision) hoặc Tesseract trên Linux (gói `.deb` gợi ý cài
  `tesseract-ocr-vie`). Ảnh không gửi đi đâu, không lưu tạm (ADR-0021).
- **iPhone/iPad**: widget "Ghi nhanh" (màn hình chính, cỡ nhỏ/vừa, và màn hình khoá iOS 16+) và lối tắt khi nhấn giữ
  biểu tượng app: Gõ, Nói, Quét. Widget không hiển thị số dư hay dữ liệu nào (ADR-0022).
- Nhập sao kê ngân hàng dạng **PDF**, kể cả PDF có mật khẩu: app tự dựng bảng giao dịch (cột căn phải, diễn giải
  xuống dòng, nhiều trang), rồi ghép cột, bỏ dòng đã có và đưa vào hàng chờ xác nhận như CSV/XLSX. Đọc hoàn toàn trên
  máy (PDFium), mật khẩu không được lưu (ADR-0020).
- Phát hành app cài đặt (P10): thẻ `vYY.M.DDNN` dựng Windows (zip portable), macOS (zip universal, sandbox), Linux
  (`.deb` + `.tar.gz`) và Android (APK/AAB khi đã có khoá ký) trên runner sạch; mỗi Release kèm `SHA256SUMS.txt` ký
  Sigstore, chứng thực nguồn gốc SLSA và SBOM SPDX. Hướng dẫn kiểm tệp: `docs/RELEASE.md`.
- Quét DAST hằng tuần (OWASP ZAP baseline) với website và web app `/app/`.
- Nút "Tiếp tục với ..." dựng từ danh sách nhà cung cấp IdP tsudev.com đang bật (`GET /api/v1/auth/providers`) thay vì
  gõ cứng; có "Tiếp tục với Apple" ngay khi tsudev.com bật Apple, chưa bật thì không hiện nút (quy ước v4.3.0,
  AUTH_AND_ACCOUNT mục 3.2).
- Hồ sơ Google Play (GP1): `docs/store/IDENTITY.md` + `docs/store/google-play.md`; biểu tượng 512 và ảnh nổi bật
  1024x500 sinh từ dây chuyền thương hiệu, ảnh chụp điện thoại ở `assets/store/`.
- Trang Bảo mật và quyền riêng tư: mục "Xóa tài khoản và dữ liệu" (`#xoa-tai-khoan`, `#xoa-du-lieu`).

### Sửa
- Máy chủ: đăng nhập không còn hỏng khi tsudev.com chập chờn (429/503) - thử lại có giãn cách, dùng cấu hình/khoá ký đã
  đệm (≤ 24 giờ) khi IdP lỗi.
- Máy chủ: tsudev.com trả 409 `purchase_pending` (giao dịch Google Play đang chờ thanh toán) giờ được coi là "thử lại
  sau" thay vì "giao dịch không hợp lệ" - app giữ giao dịch, không báo lỗi nhầm (ADR-0019 bổ sung 21/11/2026).
- Trang Bảo mật và quyền riêng tư nêu đủ thông tin tài khoản máy chủ đồng bộ lưu (email, tên hiển thị, ảnh đại diện,
  mã cài đặt) và lịch sử mua Pro ở tsudev.com - trước đây chỉ ghi "mã tài khoản".
- Máy chủ (PRO2, ADR-0018): trước khi xoá bản sao đám mây vì TsuDEV Pro hết hạn quá 90 ngày, máy chủ luôn hỏi lại
  tsudev.com qua kênh trạng thái. Người đã gia hạn trên web mà chưa mở app sẽ không bị xoá; tsudev.com không trả lời
  được thì hoãn, không xoá. Dữ liệu trên thiết bị không bao giờ bị xoá.
- Máy chủ: giải mã thực thể HTML của email một lượt (không giải mã kép, CodeQL).
- Test app: cầu thông báo Android và bộ nghe lối tắt ghi nhanh ghi đè được (flutter test giả lập Android, không có plugin).
- Phần trăm hiển thị theo ngôn ngữ: tiếng Việt dùng dấu phẩy thập phân ("97,9%"), tính bằng số nguyên.

### Thêm
- Hồ sơ OpenSSF Best Practices đạt mức passing (dự án 16946), workflow OpenSSF Scorecard; `CONTRIBUTING.md`, form
  báo lỗi/đề xuất, phần tiếng Anh trong README và SECURITY.md; mỗi lần triển khai production gắn thẻ
  `deploy-YYYY.MM.DD.N` kèm ghi chú thay đổi.
- TsuDEV Pro trong app (T7 + PRO2, ADR-0019): màn "TsuDEV Pro và Ủng hộ" (Thêm → TsuDEV Pro) chỉ có gói 1 năm,
  KHÔNG tự gia hạn, điều khoản hiện trước nút mua; bản Google Play mua và ủng hộ qua Play Billing, bản web/desktop mở
  tsudev.com. Nhắc gia hạn mỗi lần mở app trong 7 ngày cuối, báo một lần khi hết kỳ kèm ngày xoá bản sao đám mây, báo
  trước 30 và 7 ngày khi bản sao sắp bị xoá; thông báo khi dùng trên nhiều thiết bị mà chưa có Pro. Huy hiệu Pro/Ủng
  hộ cạnh tên ở màn Tài khoản và danh sách thành viên ví chung. Khi máy chủ cần Pro, app báo đúng lý do (cần Pro, cần
  đăng nhập lại, chủ ví chung chưa có Pro) và giữ dữ liệu chờ trên máy. Mua qua Google Play cần tsudev.com hoàn thiện
  bước xác minh biên nhận (chưa có).
- Ảnh hóa đơn đính kèm giao dịch (P7b, ADR-0017): chụp hoặc chọn ảnh trong màn giao dịch (tối đa 5 ảnh), xem phóng to,
  xóa. Ảnh được thu nhỏ, xóa vị trí GPS và thông tin máy chụp, rồi mã hóa trên máy bằng khóa riêng từng ảnh trước khi
  đồng bộ - máy chủ chỉ giữ bản mã. Người cùng ví chung xem được ảnh (người xem không thêm/xóa được). Khi đồng bộ bị
  chặn vì chưa có TsuDEV Pro, ảnh vẫn lưu đầy đủ trên máy và tự tải lên khi có Pro.
- Dựng thử iOS + macOS trên CI (AP1, `apple.yml`): bản iOS không ký (`.ipa` chỉ để chủ dự án tự ký cho máy mình),
  chạy thử trên iPhone + iPad 13" giả lập tiếng Việt kèm ảnh chụp, bản macOS sandbox thật chạy thử; kê khai quyền
  riêng tư iOS `PrivacyInfo.xcprivacy`. Chưa phát hành lên App Store (cần tài khoản Apple Developer).
- TsuDEV Pro - phần máy chủ (T7, ADR-0016): máy chủ đọc quyền lợi Pro do tsudev.com ký (kênh RP, đệm ≤ 24 giờ) và
  chặn đẩy dữ liệu, tải tệp, tạo/mời ví chung, bật email chuyển tiếp khi không có Pro (`402 pro_required`); kéo và xuất
  dữ liệu luôn mở; ví chung chạy bằng Pro của chủ ví; dọn bản mã trên máy chủ khi Pro hết quá 90 ngày; hạn mức 200 MiB
  + 1 GiB. Mới có ở máy chủ và đang TẮT (`PRO_ENFORCE=off`) - đồng bộ vẫn miễn phí như cũ tới khi bật.
- Ví chung gia đình (P9, ADR-0015):
  - "Chia sẻ và thành viên" trong mỗi ví: chia sẻ ví, mời theo quyền Người ghi hoặc Người xem bằng mã/liên kết/QR (dùng
    một lần trong 7 ngày), đổi quyền, thu hồi, hủy lời mời, mã an toàn 12 chữ số để so với người cùng ví.
  - "Tham gia ví chung" (nút trên màn Ví, liên kết web `#/moi/<mã>`): dán mã, xem lời mời, tham gia; ví xuất hiện khi chủ
    ví mở app. Thành viên rời ví được, dữ liệu ví bị xóa khỏi máy.
  - Mã hóa đầu-cuối giữ nguyên: khóa ví trao bằng X-Wing kèm bí mật của mã mời (máy chủ không giả được thành viên hay
    khóa ví); thu hồi thành viên = đổi khóa ví và mã hóa lại toàn ví; danh mục người khác dùng trong ví hiện đúng tên.
  - Máy chủ: migration 0003, không gian bản ghi theo ví, phân quyền chủ/ghi/xem, xoay khóa trong một giao tác; xuất dữ
    liệu và xóa tài khoản xử lý ví chung.
- Tiện ích tài chính cá nhân (P9a, ADR-0014):
  - Thẻ "Số dư theo tháng" ở Tổng quan: số dư đầu tháng chuyển từ tháng trước + thu - chi = số dư cuối tháng chuyển
    sang tháng sau, xem lùi/tới từng tháng, tỉ lệ để dành; tắt "Chuyển số dư sang tháng sau" để chỉ xem thu/chi.
  - Màn "Khoản thu": cộng thu theo tháng/năm, gộp theo người trả, danh mục hoặc khoản thu; khoản thu nhiều đợt cho job
    freelance/hợp đồng (tổng thỏa thuận, các đợt dự kiến, đã nhận, còn lại, đợt kế tiếp, quá hạn); ghi lần nhận tiền tự
    tính thuế 10% bên trả khấu trừ. Giao dịch thu có trường "Thuế TNCN bị khấu trừ" và "Thuộc khoản thu".
  - Màn "Thuế thu nhập cá nhân": ước tính quyết toán năm từ sổ (biểu 5 bậc, giảm trừ 15,5 triệu/6,2 triệu từ 2026;
    biểu cũ cho năm trước), tính lương gross/net, hạn quyết toán và khai quý, phân loại thuế cho danh mục thu, bộ danh
    mục thu chuẩn; nhắc hạn bằng thông báo (tự bật).
  - "QR thanh toán": quét mã VietQR/EMVCo (camera trên Android/iOS/macOS, dán nội dung ở web/máy tính), kiểm CRC chống
    mã bị sửa, xem ngân hàng/số tài khoản/số tiền/nội dung, mở app ngân hàng điền sẵn (qua VietQR.io, hỏi đồng ý một
    lần), ghi khoản chi; tạo mã VietQR nhận tiền. Đọc được PromptPay, PayNow, DuitNow, QRIS, QR Ph, KHQR, UPI.
  - Chọn được mọi tiền tệ ISO 4217 (157 mã) bằng ô tìm kiếm có tên tiếng Việt.
  - Nhập dữ liệu từ app khác: tải tệp mẫu CSV/Excel, điền rồi nhập - tự tạo ví, danh mục, nhận chuyển ví, điều chỉnh,
    thuế khấu trừ, bỏ dòng trùng.
  - Đăng nhập: ba lối đúng chuẩn (Tiếp tục với Google, Tiếp tục với GitHub, Tài khoản tsudev) có nhãn "Lần trước bạn dùng
    cách này"; lối "Dùng ngay, không cần tài khoản" (chế độ khách). Máy chủ chuyển gợi ý lối tới tsudev.com
    (`idp_hint`). Apple ID chờ đề xuất chuẩn.
- Web + site (P8, ADR-0013): `qulythuchi.tsudev.com` có trang giới thiệu, Tính năng, Bảo mật và quyền riêng tư (máy
  chủ thấy gì, ngoại lệ email, quyền thông báo/máy ảnh/micro, ML Kit), Tải về; bản web của app ở `/app/` (PWA, cài
  lên màn hình chính, cũng là cách dùng trên iPhone). Một Worker phục vụ cả tệp tĩnh lẫn API; web app tự phục vụ mọi
  tài nguyên (không CDN), không service worker, CSP riêng. Favicon, icon PWA, ảnh chia sẻ sinh từ logo tsudev bằng
  dây chuyền thương hiệu (`apps/site/scripts/brand-assets.mjs`).
- Tự nhập + thông minh (P7, ADR-0012): màn "Tự nhập" và nút "Ghi nhanh" ở Tổng quan - gõ hoặc nói một câu ("ăn trưa
  50 nghìn", "hôm qua đổ xăng 80k", "nhận lương 15 triệu", "hai trăm rưỡi"), app tách số tiền/ngày/thu-chi và gợi ý
  danh mục; quét hóa đơn bằng OCR trên máy (Android/iOS, ảnh không rời máy); giọng nói nhận dạng trên máy, chỉ dùng
  dịch vụ hệ điều hành khi người dùng đồng ý. Đọc thông báo biến động số dư của app ngân hàng người dùng chọn
  (Android; hàng đợi mã hóa Keystore) thành giao dịch chờ xác nhận. Nhập sao kê CSV/XLSX: tự tìm bảng giao dịch, cột
  ghi nợ/ghi có, bỏ dòng đã có, gợi ý danh mục, tùy chọn vào hàng chờ. Email chuyển tiếp niêm phong (tắt mặc định,
  ngoại lệ E2EE có công bố): địa chỉ riêng 128 bit, máy chủ niêm phong ngay bằng khóa của người dùng, app mở trên máy.
  Gợi ý danh mục học từ lịch sử trên máy, cảnh báo ghi trùng. Widget "Ghi nhanh" trên màn hình chính Android (không
  hiển thị dữ liệu). Máy chủ: migration `0002_email_inbox`, API `/api/v1/inbox`, Email Worker.
- Đồng bộ trong app (P6): màn "Tài khoản & đồng bộ" - đăng nhập tsudev.com bằng trình duyệt hệ thống (PKCE; di động
  qua `com.tsudev.qulythuchi:/auth/callback`, máy tính qua vòng lặp 127.0.0.1), refresh token trong kho bí mật của
  thiết bị, đồng bộ nền (khi mở khóa, sau khi sửa, mỗi 10 phút, khi quay lại app) kéo trước - hợp nhất theo trường -
  đẩy sau, trạng thái và số thay đổi chờ gửi, danh sách/thu hồi thiết bị, dung lượng máy chủ, xuất dữ liệu máy chủ,
  xóa tài khoản (30 ngày, hủy được), đăng xuất giữ dữ liệu trên máy. Thiết bị mới "Đăng nhập để lấy dữ liệu đã đồng
  bộ" mở bằng mật khẩu mã hóa hoặc 24 từ. Bảo vệ: chỉ tin tập CA gốc ghim, không trộn hai khóa chủ, ghim vân tay danh
  tính, phát hiện máy chủ quay lui, bỏ bản ghi bị tráo, phát hiện đổi tài khoản TsuDEV (ADR-0011).
- Máy chủ đồng bộ zero-knowledge `services/sync-api` (P5) trên Cloudflare Workers + D1 + R2, chạy tại
  `https://qulythuchi.tsudev.com`: đăng nhập qua tsudev.com (OIDC + PKCE, mã một lần cho app, token truy cập 15 phút
  + làm mới xoay vòng phát hiện dùng lại, phiên web cookie `__Host-`), đẩy/kéo bản ghi đã mã hóa theo con trỏ `rev`
  (lũy đẳng, cô lập tài khoản), gói khóa tài khoản và khóa ví đã bọc, tệp đính kèm mã hóa trên R2, quản lý/thu hồi
  thiết bị, xuất dữ liệu máy chủ, xóa tài khoản có ân hạn 30 ngày, giới hạn tần suất và hạn mức, header bảo mật,
  CORS đúng gốc (ADR-0010).
- Báo cáo + dữ liệu (P4): báo cáo theo kỳ (thu, chi, chênh lệch, tỉ lệ tiết kiệm, so với kỳ trước), thu chi 6
  tháng, cơ cấu chi theo danh mục, tài sản ròng, lịch chi tiêu; mọi biểu đồ có bảng dữ liệu thay thế và màu từ token;
  thẻ "An toàn để tiêu" ở Tổng quan; lọc giao dịch nhiều điều kiện (loại, ví, danh mục, khoảng ngày, khoảng tiền) và
  lưu bộ lọc; xuất CSV/XLSX/PDF (cảnh báo tệp không mã hóa, chống tiêm công thức), nhập CSV từ app khác (ghép cột,
  xem trước), sao lưu/khôi phục tệp mã hóa `.qtbak` (ADR-0009).
- Nghiệp vụ nâng cao (P3): ngân sách theo danh mục/ví/kỳ (tuần, tháng, năm, tùy chọn) có chuyển dư và cảnh báo,
  phương pháp 6 hũ (sửa tỉ lệ, chia thu nhập khớp từng đồng), mục tiêu tiết kiệm (tiến độ, mức góp mỗi tháng, góp qua
  chuyển ví), giao dịch định kỳ (tự ghi hoặc chờ xác nhận), hóa đơn (sắp đến hạn, đánh dấu đã trả, nhắc bằng thông báo
  không lộ nội dung), sổ nợ/cho vay (giải ngân, trả dần, quá hạn, nhắc hạn), sự kiện/chuyến đi, tỉ giá nhập tay + tổng
  quy đổi; điều hướng Tổng quan · Giao dịch · Kế hoạch · Ví · Thêm.
- App Flutter `apps/app` (6 đích): khởi tạo tài khoản cục bộ mã hóa (mật khẩu Argon2id, 24 từ + xác nhận 3 từ), màn
  khóa (mật khẩu, PIN có chờ tăng dần, sinh trắc, 24 từ), tự khóa sau 60 giây ở nền, ẩn số dư, chặn chụp màn hình
  Android; ví (7 loại, 17 tiền tệ, số dư đầu, lưu trữ), danh mục 2 tầng (bộ mặc định 28 mục vi/en), giao dịch
  thu/chi/chuyển ví (2 bản ghi, phí, tiền nhận khi khác tiền tệ), máy tính trong ô số tiền, tìm kiếm không dấu;
  giao diện token tsudev Sáng/Tối/Hệ thống, tiếng Việt + English; CSDL SQLite3MultipleCiphers (ADR-0008).
- Lõi `packages/core`: tiền tệ số nguyên, nghiệp vụ thu chi, mã hóa đầu-cuối libsodium (phong bì v1, phân cấp khóa,
  24 từ khôi phục, chia sẻ X-Wing hậu lượng tử), đồng bộ HLC; vector đối chiếu `conformance/`; mô hình đe dọa.
- Nền móng dự án: bộ quy ước tsudev v3.6.0, kế hoạch 11 phase, kiến trúc, ma trận tính năng, ADR 0001-0006, CI khung.
