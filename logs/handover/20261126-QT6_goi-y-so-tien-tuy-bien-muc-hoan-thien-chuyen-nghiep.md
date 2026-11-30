# PHIẾU YÊU CẦU QT6 - Gợi ý số tiền theo tiền tệ/vùng, tuỳ biến biểu tượng + mục + trường, hoàn thiện chuyên nghiệp

- **Mã phiếu**: 20261126-QT6 - **Từ**: điều phối `projects-82`, 26/11/2026 - **Trạng thái**: MỞ
- **Yêu cầu chủ dự án (26/11/2026)**:
  1. Gợi ý số tiền khi nhập vào **mọi** ô số tiền: VNĐ nhập "1" ⇒ 3 gợi ý **10.000 / 100.000 / 1.000.000**; nhập "15" ⇒
     **15.000 / 150.000 / 1.500.000** - chạm để chọn nhanh.
  2. Thiết bị dùng ngôn ngữ/định dạng tiền tệ của quốc gia khác ⇒ gợi ý hiển thị đúng và chuyên nghiệp theo tiền tệ +
     định dạng vùng đó.
  3. Hoàn thiện app ở mức chuyên nghiệp: người dùng đổi được **biểu tượng của mục bất kỳ**, **thêm/sửa/xoá mục và trường
     thông tin bất kỳ**; tham khảo `b4djl1h.tsudev.com/finance` (mã ở `~/projects/b4djl1h-cmdb`) để không thiếu công cụ
     /tính năng/kiến trúc nào.
- **Uỷ quyền**: tự chọn phương án, tự commit/push/mở PR/gộp khi CI xanh, cắt thẻ beta. Dừng hỏi khi gặp việc 👤 hoặc cổng
  Bảo vệ bản quyền. Commit không ghi đồng tác giả AI.
- **Chuẩn**: tsudev-standards **v8.0.0** (đồng bộ `.standards` trước) - `PRODUCT_POLICY.md` 3.8 (không làm phiền) + 7.1
  (dữ liệu chỉ ở thiết bị), `DESIGN_SYSTEM.md`, `ACCESSIBILITY.md`, `DATA_TABLE.md`, `SEARCH_AND_FILTER.md`,
  `TESTING_QUALITY.md`. Phiếu kèm: `20261126-LG4` (bỏ nhắc đăng nhập tự động - mục D), `20261126-SEC3`.

## A. Gợi ý số tiền (mọi ô số tiền)

Hiện trạng: ô số tiền có máy tính (`apps/app/lib/domain/amount_expression.dart`), tiền tệ ISO 4217 có `minorDigits`
(`packages/core/lib/src/money/currency.dart`), định dạng `formatMoney`/`parseMoney` chỉ có `AppLocale { vi, en }`
(`packages/core/lib/src/money/money_format.dart`). Các ô dùng tiền: `txn_form_page`, `quick_entry_sheet`,
`recurring_form_page`, `goal_form_page`, `event_form_page`, `plan_page`, `income_page`, ví (số dư đầu, hạn mức), nợ,
ngân sách, `qr_pay_page`.

1. **Một thành phần dùng chung** `AmountSuggestions` (lõi thuần Dart trong `packages/core` + widget hàng chip trong
   `apps/app/lib/ui/widgets`) gắn vào **mọi** ô ở trên - không mỗi màn tự viết.
2. **Quy tắc sinh** (hàm thuần, test kỹ): đầu vào là chuỗi người dùng gõ (chỉ chữ số, chưa có dấu tách/phép tính) và
   tiền tệ của ô. Gợi ý = số gõ × 10^k với 3 bậc k liên tiếp theo **bảng bậc của từng tiền tệ**:
   - VND: hai ví dụ của chủ dự án dùng bậc khác nhau ("1" → 10.000 là ×10⁴, "15" → 15.000 là ×10³), nên quy tắc thống
     nhất là **chọn bậc sao cho gợi ý đầu ≥ 10.000 ₫**
     rồi lấy 3 bậc liên tiếp (1 → 10.000, 100.000, 1.000.000; 15 → 15.000, 150.000, 1.500.000; 150 → 150.000,
     1.500.000, 15.000.000; 2 → 20.000 ...). Ghi quy tắc + ví dụ vào tài liệu và test đúng hai ví dụ của chủ dự án.
   - Tiền tệ khác: bảng `suggestionFloor` theo mã (vd USD/EUR/GBP 1 → 1 / 10 / 100 hoặc 10 / 100 / 1.000; JPY/KRW
     theo mệnh giá thường gặp; IDR/VND/KRW sàn lớn); mặc định suy từ `minorDigits` + mức giá phổ biến. Bảng ở một tệp
     dữ liệu, có test.
   - Đã gõ dấu thập phân, phép tính (`+ − × ÷`), hoặc số đã ≥ ngưỡng lớn ⇒ ẩn gợi ý (hoặc chỉ hiện chính số đó đã định
     dạng). Không vượt giới hạn `Money` (kiểm tràn như `_checked`).
   - Tuỳ chọn tốt: thêm 1 gợi ý từ **lịch sử cục bộ** (số tiền hay dùng nhất của danh mục đang chọn) - chỉ đọc dữ liệu
     trên máy, không gửi đi.
3. **Hiển thị theo vùng**: định dạng gợi ý theo **tiền tệ của ô** + **định dạng vùng của thiết bị** (dấu tách nghìn,
   dấu thập phân, vị trí ký hiệu): mở rộng `formatMoney` nhận `Locale` đầy đủ (dùng `intl` `NumberFormat.currency` /
   CLDR) thay vì chỉ `vi/en`; giao diện vẫn vi/en nhưng **số** theo vùng (vd `de_DE` 1.500,00 €, `en_US` $1,500.00,
   `ja_JP` ￥1,500, `vi_VN` 1.500.000 ₫, `fr_FR` khoảng trắng hẹp). `parseMoney` chấp nhận đúng dạng đó (round-trip test).
   Tiền tệ mặc định của ví mới = theo vùng thiết bị (vi-VN ⇒ VND), người dùng đổi được.
4. **Tương tác**: chip ngay dưới ô (hoặc trên bàn phím - `KeyboardListener`/thanh phụ), chạm ⇒ điền số đã định dạng,
   con trỏ cuối; Tab/phím mũi tên chọn được trên desktop; `Semantics` đọc đúng số tiền ("mười nghìn đồng"); vùng chạm
   ≥ 48 dp; không che nút Lưu. Có tuỳ chọn tắt trong Cài đặt › Nhập liệu.
5. **Test**: bảng ca VND (1, 15, 150, 2, 0, 00, 9999999...), USD/EUR/JPY, chuỗi có dấu/phép tính ⇒ ẩn, tràn số ⇒ ẩn,
   golden hàng chip vi/en + một vùng `de_DE`, widget test chạm chip điền đúng, round-trip format/parse 10 vùng.

## B. Tuỳ biến: biểu tượng, mục, trường thông tin

Hiện trạng: danh mục đã chọn được icon (`ui/categories/categories_page.dart` `CategoryDialog`, `categoryIcon`). Cần
mở rộng thành tuỳ biến đồng nhất:

1. **Biểu tượng + màu cho mọi thực thể người dùng tạo**: ví, danh mục (cha/con), sự kiện, mục tiêu/kế hoạch, khoản định kỳ,
   nợ/khoản vay, thẻ (tag), nguồn thu. Một `IconColorPicker` dùng chung: lưới icon có **tìm kiếm tiếng Việt không dấu**
   (`SEARCH_AND_FILTER.md`), nhóm theo chủ đề, bảng màu theo token (tương phản AA), xem trước. Lưu tên icon (chuỗi ổn định,
   không `codePoint` - tree-shaking icon), có icon dự phòng khi tên lạ.
2. **Thêm/sửa/xoá/lưu trữ/sắp xếp mục bất kỳ**: danh mục, ví, thẻ, nguồn thu, phương thức thanh toán, đơn vị (người tham
   gia sự kiện...). Xoá mục đang được dùng ⇒ hỏi chuyển giao dịch sang mục khác hoặc lưu trữ (không mất dữ liệu); kéo thả
   sắp xếp; danh mục cha-con; khôi phục danh mục mặc định.
3. **Trường tuỳ chỉnh** (custom fields) cho giao dịch (và tuỳ chọn cho ví/sự kiện): người dùng định nghĩa trường (tên,
   kiểu: văn bản, số, số tiền, ngày, chọn một/nhiều, có/không, liên kết), bật/tắt, thứ tự, bắt buộc hay không; hiện trong
   form, lọc/tìm, báo cáo, xuất CSV/XLSX/JSON và nhập lại. Lược đồ dữ liệu: migration có version, mã hoá cùng cơ chế E2EE
   đang dùng; đồng bộ Tsu Link mang theo định nghĩa trường (SYN1). Ẩn/hiện các trường mặc định (ghi chú, ảnh hoá đơn,
   địa điểm, người nhận...).
4. Bố cục form tuỳ biến được: chọn trường hiện ở **Nhập nhanh**, mẫu giao dịch (template) dùng lại.

## C. Đối chiếu tính năng với `b4djl1h.tsudev.com/finance` (chỉ tham khảo)

`~/projects/b4djl1h-cmdb` **không thuộc hệ TsuDEV** (tài khoản `b4djl1h`, Next.js + Supabase). Chỉ **đọc để học tính
năng/kiến trúc**; `MUST NOT` chép nguyên mã/tài sản sang qulythuchi, không đọc/ghi dữ liệu của nó, không sửa repo đó.
Kiến trúc qulythuchi giữ nguyên: dữ liệu chỉ ở thiết bị + E2EE + Tsu Link (khác Supabase của trang tham khảo).

Tệp nên đọc: `src/components/finance/` (`finance-client.tsx`, `transaction-dialog.tsx`, `quick-add.tsx` - hàng nút số
tiền đặt sẵn, `icon-color-picker.tsx`, `category-icon.tsx`, `finance-settings.tsx`, `finance-charts.tsx`,
`finance-report-sheet.tsx`, `finance-debts.tsx`), `src/lib/finance-{filters,period,report,import,export,optimistic,meta}.ts`,
`supabase/migrations/20260908080*_finance_*.sql` (mô hình ví có `icon_name`/`color`/`credit_limit`/`is_archived`, danh mục
cha-con, ngân sách `auto_renew`, định kỳ `auto_create`, tệp đính kèm mã hoá), `tests/unit/finance-*.test.ts`.

Việc: lập **bảng khoảng trống** (tính năng | trang tham khảo | qulythuchi hiện có | việc) vào `docs/` (vd
`docs/DOI-CHIEU-TINH-NANG.md`), chia thành các PR có thứ tự; ưu tiên những gì người dùng chạm hằng ngày (nhập nhanh, lọc
kỳ, báo cáo, ngân sách tự gia hạn, định kỳ tự tạo, xuất/nhập, cập nhật lạc quan + hoàn tác).

## D. LG4 + không làm phiền (cùng đợt)

Đồng bộ `.standards` v8.0.0; KHÔNG gắn `TsuSignInReminder`; gọi `removeLegacyLocalKeys`; rà mọi hộp thoại tự hiện
(đăng nhập, Pro, Ủng hộ, đánh giá app, "tính năng mới") theo `PRODUCT_POLICY` 3.8 - giữ modal khoá cập nhật và nhắc
gia hạn Pro 7.6.

## E. Thứ tự + phát hành

1. PR 1: A (gợi ý số tiền + định dạng theo vùng) - cắt beta. 2. PR 2: B.1-B.2 (icon/màu + quản lý mục). 3. PR 3: B.3-B.4
   (trường tuỳ chỉnh + migration + xuất/nhập). 4. Các PR theo bảng khoảng trống mục C. Mỗi PR CI xanh, `flutter analyze
   --fatal-infos`, test + golden; số đo phản hồi < 100 ms (N1).
2. Cuối mỗi phiên: điền mục F, cập nhật `logs/STATE.md`, akb close + `akb sync --project qulythuchi`, báo điều phối
   (`SendMessage`).

## F. Kết quả xử lý

| Ngày | Việc | PR / thẻ | Ghi chú |
| --- | --- | --- | --- |
