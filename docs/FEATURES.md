# MA TRẬN TÍNH NĂNG - chọn lọc từ 12 app tham khảo

> Nguồn: hiểu biết chung về các app + tra cứu 17/11/2026 (MoneyOi: App Store id1439426436; "Money Mate" là tên
> chung của nhiều app nhỏ, lấy điểm chung là sổ vay/cho vay + nhắc hạn). Mint đã đóng cửa 2024, chỉ lấy ý tưởng.
> TNEX là ngân hàng số: chỉ lấy ý tưởng phân tích chi tiêu. Không sao chép giao diện, tên, tài sản của app nào.

| Nhóm | Tính năng Quly Thu Chi | Cảm hứng từ | Phase |
| --- | --- | --- | --- |
| Ví | Nhiều ví: tiền mặt, ngân hàng, thẻ tín dụng (hạn mức, ngày sao kê/đến hạn), ví điện tử, tiết kiệm; ẩn/lưu trữ ví; số dư đầu kỳ | Money Lover, MISA, Money Manager | P2 |
| Giao dịch | Thu, chi, chuyển ví (kèm phí), điều chỉnh số dư; ghi chú, thẻ, ảnh hóa đơn, địa điểm (tùy chọn), người liên quan | Money Lover, Spendee | P2 |
| Danh mục | Phân cấp 2 tầng, biểu tượng/màu, bộ mặc định tiếng Việt, gộp/di chuyển | MISA, Money Manager | P2 |
| Tiền tệ | Đa tiền tệ (đủ 157 mã ISO 4217 - P9a), tỉ giá nhập tay (P3) + tự cập nhật qua máy chủ Quly Thu Chi lấy từ nguồn miễn phí (P6 - app không gọi thẳng bên thứ ba); VND mặc định; tiền lưu số nguyên đơn vị nhỏ nhất | Money Lover, Spendee | P3, P6 |
| Ngân sách | Theo danh mục/ví/chu kỳ (tuần, tháng, tùy chọn), chuyển dư sang kỳ sau, cảnh báo 80%/100% | Money Lover, Home Budget | P3 |
| Phong bì | Ngân sách phong bì (envelope) + phương pháp **6 hũ** với tỉ lệ tự phân bổ thu nhập | Fast Budget, MoneyOi | P3 |
| An toàn để tiêu | Số tiền còn tiêu được hôm nay = thu nhập - hóa đơn sắp tới - mục tiêu - đã chi | PocketGuard | P4 |
| Định kỳ | Giao dịch lặp (RRULE), tự tạo hoặc chờ xác nhận | Money Manager, Fast Budget | P3 |
| Hóa đơn | Lịch hóa đơn, nhắc trước N ngày, đánh dấu đã trả | Money&Bill, Home Budget | P3 |
| Nợ/vay | Sổ cho vay/đi vay, trả góp một phần, lãi suất, nhắc hạn | Money Lover, Money Note, Money Mate | P3 |
| Mục tiêu | Mục tiêu tiết kiệm có hạn, tiến độ, gợi ý mức góp mỗi tháng | Spendee, Money Lover | P3 |
| Sự kiện | Gắn giao dịch vào sự kiện/chuyến đi, tổng kết riêng | Money Lover, Spendee | P3 |
| Báo cáo | Thu-chi theo kỳ, cơ cấu danh mục, xu hướng, dòng tiền, so sánh kỳ, tài sản ròng, lịch chi tiêu | Money Manager, MISA, TNEX | P4 |
| Tìm kiếm | Tìm không dấu tiếng Việt, lọc nhiều điều kiện, lưu bộ lọc | (chuẩn TsuMIND SEARCH_AND_FILTER) | P4 |
| Xuất/nhập | CSV, XLSX, PDF; nhập từ file CSV của app khác; sao lưu `.tsubak` mã hóa (sổ + ảnh + CSV, nhập = gộp; web giữ `.qtbak`) | Money Manager, MISA | P4, NB1c-1 |
| Tự nhập | Thông báo biến động số dư (Android), sao kê ngân hàng CSV/XLSX/PDF (kể cả PDF có mật khẩu), OCR hóa đơn, giọng nói "ăn trưa 50 nghìn", email chuyển tiếp | MISA (giọng nói), Money Lover (liên kết NH) | P7 |
| Thông minh | Tự xếp danh mục theo lịch sử (trên máy), phát hiện khoản bất thường/trùng lặp | Mint, PocketGuard | P7 |
| Tiện ích | Widget màn hình chính, lối tắt ghi nhanh, máy tính tích hợp ở ô số tiền | Fast Budget, Money Manager | P7 |
| Đồng bộ | Mọi thiết bị cùng tài khoản TsuMIND, ngoại tuyến vẫn dùng được, E2EE | Home Budget with Sync, Spendee | P5-P6 |
| Số dư theo kỳ | Số dư đầu tháng chuyển từ tháng trước, thu, chi, cuối tháng chuyển sang tháng sau (bật/tắt) | MISA, Money Lover | P9a |
| Khoản thu | Cộng thu theo người trả/danh mục/khoản thu; job freelance nhận nhiều đợt (đợt dự kiến, đã nhận, quá hạn); thuế khấu trừ tại nguồn | (yêu cầu chủ dự án) | P9a |
| Thuế TNCN | Ước tính quyết toán năm, lương gross/net, phân loại thuế danh mục thu, hạn + nhắc (Việt Nam) | (yêu cầu chủ dự án) | P9a |
| QR thanh toán | Quét VietQR/EMVCo kiểm CRC, mở app ngân hàng điền sẵn, ghi khoản chi; tạo mã nhận tiền | MoMo, app ngân hàng VN | P9a |
| Nhập tệp mẫu | Tệp mẫu CSV/XLSX theo cấu trúc app, tự tạo ví/danh mục, chuyển dữ liệu từ app khác | MISA | P9a |
| Đăng nhập | Đã gỡ ở NB1b-2: không tài khoản, mọi chức năng dùng trên máy (ADR-0025) | (ADR-0008 bộ quy ước) | P6, P9a, NB1b |
| Ví chung | Gia đình/nhóm cùng ghi một ví, phân quyền, E2EE theo ví | Spendee, Home Budget | P9 |
| Bảo mật | Khóa app sinh trắc/PIN, tự khóa khi nền, chặn chụp màn hình, chế độ ẩn số dư, xóa từ xa thiết bị mất | Money Lover, MISA | P2, P6 |
| Giao diện | Sáng/tối theo token TsuMIND, tiếng Việt/Anh, định dạng số VN, truy cập được (WCAG 2.2 AA) | - | P2 |
