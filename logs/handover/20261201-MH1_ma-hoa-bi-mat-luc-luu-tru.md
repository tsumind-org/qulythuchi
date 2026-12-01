# Phiếu MH1 - Mã hoá dữ liệu bí mật lúc lưu trữ (qulythuchi)

- **Từ**: phiên điều phối tsumind-standards, 01/12/2026 (chủ dự án ủy quyền phát phiếu)
- **Phiếu gốc**: `~/projects/tsudev-standards/tsudev-standards/logs/handover/20261201-MH1_ma-hoa-du-lieu-bi-mat-luc-luu-tru-toan-he.md` (nhóm A-D, quy trình 6 bước, điều cấm). Mẫu đã làm: tsufiles PR #165 / XK1.
- **Nhóm áp dụng**: A, B

## 1. Tài sản phát hiện (khảo sát CHỈ siêu dữ liệu 01/12/2026)

- A: `~/khoa-ky/qulythuchi/*.jks` (2 tệp).
- `qulythuchi-upload.pass`, `qulythuchi-apk.pass` là RAW_TOKEN (HARD STOP 4a), nằm cạnh keystore: đổi KEY=VALUE (sửa nơi đọc trước), tách thư mục.
- B: `~/.config/tsudev/qulythuchi-rp.jwk` (khoá riêng JWK), `qulythuchi-cloudflare.env`.

## 2. Việc cần làm

1. Kiểm kê lại bằng `python3 ~/.claude/hooks/noleak-inspect.py <tệp>` (bản đã sửa #135) - KHÔNG đọc nội dung tệp bí mật.
2. Khoá ký phát hành (nhóm A): mã hoá lại bằng `age` với CÙNG khoá - **KHÔNG BAO GIỜ xoay khoá ký/updater**. Ký thử một tệp mẫu
   và kiểm chữ ký bằng khoá công khai TRƯỚC khi `shred -u` bản rõ. Mật khẩu không nằm cùng thư mục với khoá.
3. Tệp `.env`/token (nhóm B): đúng `KEY=VALUE`, quyền 600, thư mục 700, chỉ trên ổ Linux.
4. Sao lưu (nhóm C): chỉ `.age`; bản rõ đã có `.age` tương ứng (kiểm giải mã được) thì `shred -u`.
5. Dữ liệu người dùng (nhóm D): quyền 600, không bản rõ ngoài máy.
6. Cần `age`/`minisign`: máy chưa cài - chủ dự án chạy `sudo apt install age minisign` (đã ghi STATE điều phối).

## 3. Tiêu chí xong

- Không còn khoá/bí mật bản rõ ngoài chuẩn 12.2; mọi tệp RAW_TOKEN đã KEY=VALUE; ký thử đạt; ghi kết quả + ngày giờ vào mục 4.
- Phát hiện nguy cơ lộ mới: phiếu XK theo `.standards/docs/templates/XOAY_KHOA.md`, báo chủ dự án.

## 4. Kết quả (agent repo điền)

- **01/12/2026 18:45 (agent-qulythuchi, chủ dự án uỷ quyền rõ trong phiên)** - Trạng thái: XONG phần agent.
- Nhóm A: `qulythuchi-{upload,apk}.jks` (PKCS12, 600, thư mục 700) vốn đã mã hoá bằng mật khẩu riêng ⇒ giữ nguyên,
  KHÔNG xoay. Hai tệp `.pass` RAW_TOKEN: sửa nơi đọc trước (`scripts/android-keys.sh`: nạp `set -a; . <tệp>`, keytool
  `-storepass:env` thay mật khẩu trên dòng lệnh, chặn nếu còn `.pass` cũ), rồi `noleak-inspect --to-env` và chuyển sang
  `~/.config/tsumind/qulythuchi-android-{upload,apk}.env` (`ANDROID_<UPLOAD|APK>_KEYSTORE_PASSWORD`, 600, thư mục 700) -
  TÁCH khỏi thư mục keystore. Kiểm chứng: keytool mở được cả hai keystore bằng tệp mới, vân tay SHA-256 khớp
  `docs/RELEASE.md` mục 4 (upload `41:86:...:64:84`, apk `34:41:...:4E:98`).
- Nhóm B: `qulythuchi-rp.jwk` (JSON JWK, 600) chuyển `~/.config/tsudev/` → `~/.config/tsumind/` (D-18); sửa mặc định
  `services/sync-api/scripts/{rp-key,thu-b2-play}.mjs`. `qulythuchi-cloudflare.env` đã đúng KEY=VALUE 600.
- Nhóm C: `/mnt/e/tsudev-sao-luu` không có bản rõ nào của qulythuchi (chỉ `agent-kb`).
- Nhóm D: dữ liệu người dùng chỉ nằm trên máy người dùng (CSDL mã hoá cả tệp) - không áp dụng trên máy dev.
- `age` chưa cài: không cần cho mục này (keystore đã mã hoá). 👤 khi sao lưu ngoại tuyến keystore + tệp mật khẩu: cài
  `sudo apt install age` rồi mã hoá `.age`, để keystore và mật khẩu ở HAI nơi khác nhau.
- Không phát hiện nguy cơ lộ mới ⇒ không lập phiếu XK.
- 01/12/2026 (👤 chủ dự án): đã cài `age` 1.2.1; sao lưu ngoại tuyến keystore và tệp mật khẩu thành HAI tệp `.age`
  (passphrase khác nhau) ở hai nơi khác nhau, thử giải mã đạt, xoá thư mục tạm. MH1 qulythuchi: **ĐÓNG**.
