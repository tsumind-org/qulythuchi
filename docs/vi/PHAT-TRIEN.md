# Hướng dẫn phát triển - Quly Thu Chi

> Theo mẫu bộ quy ước `.standards/docs/templates/PHAT-TRIEN.md` (`TESTING_QUALITY.md` mục 9, ADR-0009 mục 2.2.1, phiếu KN5R).

## 1. Target phát hành

- Windows **`x64`** (một target). Máy Windows 11 ARM chạy bản x64 qua lớp giả lập Prism. Android: APK và AAB. Web app tại `/app/`.
- Ngoại lệ ARM64: **không có**.

## 2. Vòng lặp nhanh

| Phần | Lệnh |
| --- | --- |
| Lõi Dart | `cd packages/core && dart pub get && dart test` |
| App Flutter | `cd apps/app && flutter run -d windows` (hoặc điện thoại Android); bản Flutter theo `.github/workflows/ci.yml` |
| Máy chủ, website | `cd services/sync-api && npm ci && npm test`; `./scripts/build-web.sh` |

Test: `cd apps/app && flutter test`. Cổng quy ước: `./scripts/check-standards.sh`.

## 3. Chạy tay kiến trúc phụ

Không có job ARM64. Workflow iOS/macOS đã gỡ; khôi phục khi chủ dự án ấn định lịch: `git show 992e9d5^:.github/workflows/apple.yml` (ADR-0025).

## 4. Độ chính xác

Chạy trước khi gộp mọi thay đổi về dựng, đóng gói hay thư viện; kết quả đổi thì không gộp (`TESTING_QUALITY.md` mục 10).

| Đối tượng | Lệnh |
| --- | --- |
| Nhập CSV, XLSX, PDF và tệp mẫu | `flutter test test/data_io_test.dart test/import_template_test.dart test/pdf_import_test.dart` |
| Xuất PDF, báo cáo | `flutter test test/export_pdf_test.dart test/reports_test.dart` |
| Định dạng mã hoá | `conformance/verify_libsodium.py` đối chiếu `conformance/envelope-v1.json` |
