# Quly Thu Chi - app Flutter

App 6 đích (Android, iOS, Windows, macOS, Linux, web) của Quly Thu Chi. Hướng dẫn chạy: `AGENTS.md` mục B.2 ở gốc repo.
Kiến trúc lưu trữ và khóa: `docs/adr/0008-*`; rà soát bảo mật: `docs/security-reviews/20261117-p2-app.md`.

- `lib/data` - SQLite (sqlite3mc trên máy, WASM trên web), kho bí mật của thiết bị
- `lib/security` - kho khóa: mật khẩu, 24 từ, PIN, sinh trắc
- `lib/pro` - TsuMIND Pro trên thiết bị (ADR-0008, ADR-0025): giấy phép `.tsulic` + Google Play Billing, không tài khoản,
  không máy chủ. Đồng bộ qua máy chủ (P6) đã gỡ ở NB1b-2; đồng bộ mạng nội bộ ở NB1c
- `lib/state` - repository sổ sách (niêm phong/giải mã), Riverpod
- `lib/ui` - màn hình; `lib/theme` - token TsuMIND (`tokens.g.dart` sinh bởi `tool/gen_tokens.dart`)
- `lib/l10n` - chuỗi vi (mặc định) + en
