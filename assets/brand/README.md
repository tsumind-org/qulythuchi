# Tài sản thương hiệu Quly Thu Chi

Chuẩn: `.standards/docs/BRAND_ASSETS.md` mục 12 và **15** (logo sản phẩm riêng). Phiếu: `logs/handover/20261120-LG1_*`.

## Ảnh gốc (một tệp duy nhất)

| Tệp | Vai trò | Kích thước | SHA-256 |
| --- | --- | --- | --- |
| `source/logo-qulythuchi.png` | Logo sản phẩm, chủ dự án duyệt 20/11/2026 | 1024x1024, nền trắng | `164b08a7e31c41542babaec7fbdba4573b8a6b85a76e08fc09dcf282f819f0d2` |
| `source/logo-tsumind.png` | Logo TsuMIND chính thức - CHỈ cho khối nhà làm (mục 15.5) | | bản gốc ở repo tsumind |

## Sinh lại

```bash
npm --prefix apps/site run brand            # ghi mọi bản
node apps/site/scripts/brand-assets.mjs --check   # CI: bắt tệp đã commit lệch ảnh gốc
```

Cấu hình: `brand.json`. `mode: "no-white"` xoá nền trắng NỐI LIỀN mép (flood fill); `iconTile: true` đặt logo trên ô
nền đặc `solidBg` bo góc cho icon của hệ điều hành (favicon, `.ico`, Linux). Logo trong website và app không có nền
(`logoGiaoDien`): bản mặc định cho nền Tối, bản `-light` giữ màu gốc cho nền Sáng.

`MUST NOT` sửa tay bất kỳ tệp sinh ra nào dưới đây - đổi logo = thay ảnh ở `source/` + chạy lại lệnh.

| Nơi | Tệp sinh ra |
| --- | --- |
| `apps/site/public/` | `favicon.ico` 7 lớp, `favicon-{16,32,96}`, `android-chrome-*` + maskable, `apple-touch-icon`, `og-image`, `brand/logo-*` (`<picture>` AVIF/WebP/PNG) |
| `apps/app/web/` | `favicon.png`, `apple-touch-icon.png`, `icons/Icon-*` + maskable (web app `/app/`) |
| `apps/app/android/.../res/` | `mipmap-*/ic_launcher*.png` (cũ + adaptive + monochrome), `mipmap-anydpi-v26/ic_launcher.xml`, `values/ic_launcher_background.xml` |
| `apps/app/ios/`, `apps/app/macos/` | `AppIcon.appiconset/*.png` (iOS nền đặc không alpha; macOS ô bo góc lưới Big Sur) |
| `apps/app/windows/runner/resources/` | `app_icon.ico` |
| `apps/app/assets/brand/` | `logo-qulythuchi-256.png` (giao diện Tối), `logo-qulythuchi-light-256.png` (giao diện Sáng, PDF xuất), `app-icon-256.png` (icon cửa sổ Linux), `logo-tsumind-128.png` (khối nhà làm) |
| `assets/brand/app/` | Bộ đóng gói desktop: `qulythuchi.ico`, `qulythuchi.icns`, `linux/qulythuchi-<cỡ>.png` |

URL logo công khai cho danh bạ tsumind.com/apps (mục 15.6): nền Tối `https://qulythuchi.tsumind.com/brand/logo-qulythuchi.png`, nền Sáng `https://qulythuchi.tsumind.com/brand/logo-qulythuchi-light.png`.
