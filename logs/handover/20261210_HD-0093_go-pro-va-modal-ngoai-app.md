# PHIẾU TRAO ĐỔI LIÊN DỰ ÁN - Gỡ TsuMIND Pro + modal xác nhận trước khi ra ngoài app (bộ quy ước 13.73.0)

- **Mã phiếu**: HD-0093
- **Từ**: `tsumind-org/tsumind-standards` (phiên điều phối, HD-0090 + HD-0091) - **Đến**: `tsumind-org/qulythuchi`
- **Thời điểm**: 02:30 10/12/2026
- **Trạng thái**: ĐÓNG
- **Ưu tiên / hạn**: cao - gộp vào lần phát hành kế tiếp
- **Phiếu liên quan**: HD-0090, HD-0091 (repo website chính gửi bộ quy ước), ADR-0030

## 1. Bối cảnh

Chủ dự án quyết 10/12/2026: chưa có người dùng thực tế nên **gỡ hẳn TsuMIND Pro**. Bộ quy ước 13.73.0
([ADR-0030](https://github.com/tsumind-org/tsumind-standards/blob/main/docs/adr/0030-go-pro-chi-ung-ho-mo-ngoai-app-qua-modal.md),
`PRODUCT_POLICY.md` v7.0.0): không bán gì, không quyền lợi/huy hiệu đổi lấy tiền; chỉ còn nút "Ủng hộ" mở modal "Ủng hộ tính năng mới" dẫn
tới `tsumind.com/ung-ho?app=<slug>` (bản Google Play/App Store KHÔNG có nút). Mục 3.9 MỚI: mọi lối ra ngoài app (trình duyệt, cửa hàng,
app khác) qua modal xác nhận + danh sách trắng URL ghim trong mã. Không cần di trú quyền lợi: chưa ai mua.

**Riêng repo này**:
- Tệp có dấu vết Pro (quét 10/12/2026): `AGENTS.md`, `apps/app/README.md`, `apps/app/lib/app.dart`, `apps/app/lib/l10n/app_en.arb`, `apps/app/lib/l10n/app_localizations.dart`, `apps/app/lib/l10n/app_localizations_en.dart`, `apps/app/lib/l10n/app_localizations_vi.dart`, `apps/app/lib/l10n/app_vi.arb` (+33 tệp).
- Tệp có lời gọi mở URL/trình duyệt cần rà: `NOTICE`, `apps/app/android/app/src/main/AndroidManifest.xml`, `apps/app/lib/ui/pro/pro_page.dart`, `apps/app/lib/ui/pro/pro_prompts.dart`, `apps/app/lib/ui/widgets/brand.dart`, `apps/app/linux/flutter/generated_plugin_registrant.cc`, `apps/app/linux/flutter/generated_plugins.cmake`, `apps/app/macos/Flutter/GeneratedPluginRegistrant.swift` (+16 tệp).

## 2. Việc cụ thể

- [x] Đồng bộ bộ quy ước lên `13.73.0` (`./scripts/sync-standards.sh`); `tokens/pro-themes.*`, `assets/badges/`, `templates/tsulic/` biến
      mất khỏi `.standards/` - gỡ mọi chỗ nạp chúng.
- [x] **A. Gỡ Pro** (`PRODUCT_POLICY.md` mục 3, 7.2-7.6 ghi chú đã bỏ): màn mua, kiểm `.tsulic`/`revoked_lic`, Play Billing/IAP (thư viện +
      quyền `com.android.vending.BILLING`), mã sản phẩm cửa hàng, chủ đề Pro (`data-pro-theme`, `TsuProTheme`), huy hiệu Pro/Ủng hộ
      (`TsuBadge`), nhắc gia hạn, chuỗi "Pro", liên kết `tsumind.com/pro`. Lần chạy đầu bản mới `MAY` xoá khoá cục bộ `tsu.pro_*`.
- [x] **B. Nút Ủng hộ** (mục 3.7): chỉ ở Cài đặt + Giới thiệu, modal "Ủng hộ tính năng mới" nguyên văn
      `.standards/docs/templates/UNG_HO_VA_MO_NGOAI_APP.md` mục 2; bản dựng `play`/`appstore` không có nút (bỏ khi dựng, không chỉ ẩn).
      Repo không có giao diện người dùng (CLI/thư viện) ⇒ ghi `na` kèm lý do.
- [x] **C. Modal ra ngoài app** (mục 3.9): mọi lối ra qua modal xác nhận (focus "Huỷ", Esc/quay lại = Huỷ, không "Đừng hỏi lại") + danh sách
      trắng ghim trong mã; đủ bảng ca test mẫu mục 3 điểm 9 (gồm scheme cửa hàng, mở chuỗi đã tuần tự hoá lại). Flutter: dùng `tsumind_ui` khi có bản mới (phiếu ở `tsumind-ui-flutter`), chưa
      có thì tự viết đúng hành vi rồi chuyển sau. Tauri: lệnh Rust riêng, gỡ quyền `opener` rộng khỏi capability.
- [x] Tờ khai cửa hàng (nếu đã lên Play/Store): "không mua hàng trong ứng dụng"; sản phẩm đã tạo trên Play Console ⇒ chuyển ngừng hoạt
      động, không xoá (`STORE_SUBMISSION.md`). `THREAT_MODEL.md` bỏ mục giả mạo `.tsulic`/biên nhận, thêm "URL ngoài danh sách trắng".
- [x] Website sản phẩm: bỏ trang/khối Pro; nút Ủng hộ chỉ liên kết `tsumind.com/ung-ho?app=<slug>` (không tự nhận tiền).
      Website đổi nội dung ⇒ phiếu `WEB` cho website chính.

## 3. Bằng chứng

- Phiếu gốc ở bộ quy ước: `logs/handover/20261210_HD-0090_go-pro-chi-ung-ho.md`, `20261210_HD-0091_modal-truoc-khi-mo-trinh-duyet.md`.

## 4. Bài học rút ra

- Mô-đun thu tiền tách rời (bảng, route, màn hình riêng) giúp gỡ trọn không chạm phần còn lại; hỏi trước "đã ai trả tiền chưa" để biết có
  cần di trú quyền lợi.
- Yêu cầu toàn hệ chỉ ghi ở phiếu một repo sẽ trôi (ECO1-g nằm 15 ngày) - phải thành phiếu `HD` ở bộ quy ước ngay.

## 6. Tiêu chí xong

- `git grep -iE "tsulic|pro_until|TsuBadge|ProPurchase|billing|tsumind\.com/pro"` (trừ `.standards/`, CHANGELOG) không còn kết quả; test modal
  + danh sách trắng xanh trong CI; bản phát hành kế không còn Pro.

## 7. Kết quả (phiên nhận điền)

- **Đã làm**: đo 25/12/2026: app và website không còn mã Pro, `.tsulic`, Play Billing hay kêu gọi góp tiền (phần B thay bằng ADR-0047); mọi lối ra ngoài app qua `showTsuOpenExternal`. App chưa lên cửa hàng nên không có tờ khai phải sửa.
- **Ngày**: 25/12/2026
- **Ghi chú cho phiên gửi**:
