# ADR-0028: Gỡ gói Pro và mọi lối ủng hộ

- Trạng thái: chấp nhận, 24/12/2026. Thay ADR-0016, ADR-0018, ADR-0019.
- Căn cứ: ADR-0047 của bộ quy ước (chủ dự án quyết 23/12/2026): sản phẩm không bán gì, không nhận góp tiền.

## Quyết định

- App: bỏ màn Pro, huy hiệu, nhắc gia hạn, nhập `.tsulic`, Google Play Billing và mọi chuỗi liên quan. Không tính năng nào bị
  khoá trước đây nên người dùng không mất gì.
- Lần chạy đầu của bản mới xoá mốc nhắc gia hạn và lựa chọn huy hiệu cũ (`legacy_cleanup.dart`); giấy phép
  `.tsulic` đã nhập (nếu có) để yên. Sổ thu chi và khoá mã hoá không bị đụng.
- `TSU_CHANNEL` giữ lại, chỉ để ghi kênh vào tệp báo lỗi người dùng tự xuất.
- Google Play: ứng dụng mới không tạo gói thuê bao hay sản phẩm một lần.
- Máy chủ `services/sync-api` (kể cả `src/pro/`) giữ nguyên, đóng cùng Phase NB1d.

## Hệ quả

- Bản Android không còn quyền `com.android.vending.BILLING`.
- Sản phẩm trong ứng dụng cũ trên Play Console: chủ dự án ngừng bán khi vào Phase PC1.
