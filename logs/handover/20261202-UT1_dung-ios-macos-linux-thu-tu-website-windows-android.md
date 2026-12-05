# PHIẾU - UT1: thứ tự nền tảng TUYỆT ĐỐI Website → Windows → Android; DỪNG ngay iOS/macOS/Linux

- **Mã phiếu**: 20261202-UT1 - **Từ**: phiên điều phối `tsudev-standards` - **Đến**: phiên của repo `qulythuchi`
- **Trạng thái**: ĐÓNG (04/12/2026) - **Mức**: CAO (chủ dự án yêu cầu trực tiếp 02/12/2026, áp NGAY) - **Chuẩn**: bộ quy ước `v12.0.0`,
  `docs/adr/0009-thu-tu-nen-tang-website-windows-android.md`, `LANGUAGE_SELECTION.md` v4.0.0 mục 5.3, `PRODUCT_POLICY.md` v5.0.0 mục 2

## 1. Yêu cầu chủ dự án (nguyên ý)

Mọi dự án `MUST` có website giới thiệu riêng (chuyên nghiệp, hiện đại, gọn gàng/tối giản, không trùng giao diện/tính năng với dự án khác).
Chỉ Windows ⇒ website + phần mềm Windows hoàn thiện (tệp cài `.exe` + lệnh cài qua terminal). Windows + Android ⇒ website + Windows TRƯỚC,
rồi Android. Có cả iOS/macOS/Linux ⇒ website + Windows → Android; **iOS/macOS/Linux tạm dừng, hỏi chủ dự án để ấn định thời gian**, rồi
ghi vào kế hoạch để nhắc. **Mọi dự án đang có định hướng/kế hoạch macOS/iOS phải dừng NGAY** (tiết kiệm thời gian, tốc độ build).
Riêng **Lotus Share** làm song song Linux.

## 2. Đo trên máy (02/12/2026, chỉ đọc)

| Mục | Kết quả |
| --- | --- |
| Workflow dựng macOS/iOS | `apple.yml release.yml` |
| Workflow đóng gói Linux | `ci.yml release.yml` |
| Workflow phát hành | `release.yml` |
| Thư mục nền tảng | không thấy |

## 3. Việc phải làm

- [ ] **NGAY**: gỡ hoặc tắt mọi job macOS/iOS (`runs-on: macos-*`, `xcodebuild`, `flutter build ios|ipa|macos`, notarize) - đo được: `apple.yml release.yml`.
  Workflow là tệp nhạy cảm ⇒ PR riêng, chủ dự án duyệt. KHÔNG xoá Release/gói đã phát hành.
- [ ] Linux: tắt job đóng gói (`.deb`/`.rpm`/AppImage/Flatpak) - đo được: `ci.yml release.yml`; job test/lint chạy trên runner Linux mặc định GIỮ (không phải nền tảng).
- [ ] Bản kê phiên bản (nếu sản phẩm đã có bản ở nền tảng dừng): đặt `paused: true` cho nền tảng đó (`APP_INTEGRITY.md` 2.1.1) để người
  dùng hiện có không bị khoá. Lỗi bảo mật mức cao ở bản đã phát hành ⇒ báo chủ dự án, không tự dựng lại pipeline.
- [ ] Website: khối nền tảng ghi đúng "Có trên Windows" / "Android: sắp có" / "Linux, macOS, iOS: tạm dừng phát triển";
  tệp `.exe` + lệnh `winget install --id <id> -e` / `scoop install tsumind/<app>` có nút sao chép; bố cục tối giản, không trùng sản phẩm khác.
- [ ] `docs/ARCHITECTURE.md` mục "Nền tảng": Website → Windows → Android + ngày đạt cổng Windows (ADR-0009 2.3); nền tảng dừng ghi
  "chờ chủ dự án ấn định". `docs/PLAN.md`: Phase Windows trước Android; bỏ/hoãn Phase iOS/macOS/Linux.
- [ ] KHÔNG tự chọn ngày cho iOS/macOS/Linux. Khi Windows + Android đạt cổng (hoặc có lý do người dùng thật) ⇒ hỏi chủ dự án
  (`AskUserQuestion`), có ngày ⇒ thêm Phase `⏰ <ngày>` vào PLAN + dòng `Lịch nền tảng (ADR-0009): <nền tảng> từ DD/MM/YYYY` vào
  ARCHITECTURE + nhắn phiên điều phối để ghi ADR-0009 mục 4.
- [ ] Đồng bộ bộ quy ước `v12.0.0` (`./scripts/sync-standards.sh --ref v12.0.0`); cổng `check-standards.sh` 5g đạt.
- [ ] Điền mục Kết quả, nhắn phiên điều phối (`ListAgents` → `SendMessage`).

## Kết quả (phiên repo điền)

-

### Kết quả phiên `qulythuchi-d2` (04/12/2026)

- Gỡ `.github/workflows/apple.yml`; `release.yml` và job `desktop-ocr` của `ci.yml` chỉ còn Windows (bỏ dựng/đóng gói Linux, macOS,
  bước notarize). Job test/lint trên runner Linux giữ. `check-standards.sh` 5g ĐẠT, hết LƯU Ý đóng gói Linux.
- Website: trang Tải về còn Web/Windows/Android + thẻ "Linux, macOS, iOS - Tạm dừng"; trang chủ "3 nền tảng"; trang tính năng sửa.
- `docs/ARCHITECTURE.md` mục 6 "Nền tảng"; cổng Windows ADR-0009 2.3 CHƯA đạt (thiếu `.exe` cài theo người dùng + winget/scoop).
- Bản kê phiên bản: repo chưa có `app-integrity.json` ⇒ `paused: true` đặt khi lập bản kê (phiếu HD9R/DP-0003).
- Đồng bộ bộ quy ước v13.36.0 (vượt v12.0.0).
