# Chính sách bảo mật - Quly Thu Chi

## Báo lỗ hổng

**KHÔNG mở issue công khai.** Dùng [Báo cáo lỗ hổng riêng tư của GitHub](https://github.com/tsumind-org/qulythuchi/security/advisories/new)
hoặc thư `security@tsumind.com`.
Gửi kèm: thành phần (app/web/máy chủ), phiên bản, cách tái hiện, tác động. Phản hồi trong 7 ngày, bản sửa lỗi
nghiêm trọng trong 30 ngày. Quy trình chung: [`.standards/SECURITY.md`](.standards/SECURITY.md).

## Cam kết bảo mật (dữ liệu mức D3)

- **Dữ liệu chỉ ở thiết bị** (từ bản `26.12`, [ADR-0025](docs/adr/0025-du-lieu-tuyet-doi-o-thiet-bi-bo-may-chu.md)): không
  tài khoản, không đăng nhập, không đồng bộ qua máy chủ, không telemetry. Mạng chỉ dùng cho đồng bộ trực tiếp giữa các máy đã ghép đôi trong mạng nội bộ (`tsulink`, mTLS, từ chối
  địa chỉ công cộng - [ADR-0027](docs/adr/0027-dong-bo-mang-noi-bo.md)); thành phần gửi số liệu của ML Kit bị gỡ.
- **Mã hóa**: bản ghi và tệp sao lưu mã hóa bằng khóa sinh từ mật khẩu mã hóa, không bao giờ rời thiết bị
  (libsodium: Argon2id, XChaCha20-Poly1305, X25519) - [ADR-0002](docs/adr/0002-ma-hoa-dau-cuoi-phan-cap-khoa.md).
- **Local-first**: CSDL trên máy mã hóa SQLCipher, khóa nằm trong kho bí mật của hệ điều hành; khóa app bằng sinh trắc/PIN.
- **Web**: HTTPS, HSTS, CSP chặt; CSDL web chỉ chứa bản ghi còn mã hóa.
- Máy chủ đồng bộ cũ (`services/sync-api`) chỉ còn phục vụ bản app cũ tới khi đóng có nhật ký xoá (Phase NB1d).

## Kiểm chứng bản tải về

Mỗi bản phát hành (hiện là bản beta, xem `docs/PLAN.md`) kèm
`SHA256SUMS` và chứng thực nguồn gốc bản build:

```bash
gh attestation verify <tệp> --repo tsumind-org/qulythuchi
```

Bản phát hành trước 30/11/2026 mang danh tính ký của tên repo cũ; cách kiểm: `docs/RELEASE.md` mục 3.

## English summary

**Reporting a vulnerability**: do not open a public issue. Use GitHub's
[private vulnerability reporting](https://github.com/tsumind-org/qulythuchi/security/advisories/new) and include the
component (app / web / legacy sync server), version, steps to reproduce and impact. We reply within 7 days and ship a fix for
serious issues within 30 days. Fixed vulnerabilities are published as GitHub Security Advisories and listed in
`CHANGELOG.md`.

**Security design** (financial data, class D3): since version `26.12` all data stays on the device (ADR-0025) - no
account, no sign-in, no server sync, no telemetry. The network is used only for direct sync between paired devices on the local network (mutual TLS,
public addresses refused - ADR-0027); ML Kit's usage-reporting components are removed. Records and backups
are encrypted with keys derived from your encryption password, which never leave the device (libsodium: Argon2id,
XChaCha20-Poly1305, X25519); the local database is encrypted (SQLite3MultipleCiphers) with the key in the OS secret
store; the web app uses HTTPS, HSTS and a strict CSP. The legacy sync server only serves old app versions until it is
shut down with a deletion log. Every
release ships `SHA256SUMS` and build provenance (`gh attestation verify <file> --repo tsumind-org/qulythuchi`).
