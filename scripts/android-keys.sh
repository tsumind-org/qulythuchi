#!/usr/bin/env bash
# 👤 CHỦ DỰ ÁN chạy (không phải agent): tạo HAI khoá ký Android cho qulythuchi và nạp vào Environment `release` của
# GitHub (DISTRIBUTION_TRUST.md mục 1.3):
#   - upload: ký AAB nộp Google Play (Play App Signing giữ khoá ký app thật; mất khoá upload thì xin Google đặt lại).
#   - apk:    ký APK tải trực tiếp trên GitHub Release - khoá RIÊNG, phải đăng ký trong Play Console (mục 1.3.2).
#             MẤT khoá này = người dùng APK không cập nhật được nữa ⇒ sao lưu NGOẠI TUYẾN ngay.
#
#   scripts/android-keys.sh [thư mục giữ khoá, mặc định ~/khoa-ky/qulythuchi]
#
# Tệp .jks ở thư mục khoá (chmod 700). Mật khẩu ở thư mục KHÁC (SECURITY_BASELINE 12.2, phiếu MH1):
#   ~/.config/tsumind/qulythuchi-android-<upload|apk>.env  (KEY=VALUE, 600; biến ANDROID_<UPLOAD|APK>_KEYSTORE_PASSWORD)
# và trong secret GitHub; KHÔNG commit, KHÔNG gửi qua chat, KHÔNG in.
set -euo pipefail

dir=${1:-$HOME/khoa-ky/qulythuchi}
passdir=${ANDROID_PASS_DIR:-$HOME/.config/tsumind}
repo=tsumind-org/qulythuchi
command -v keytool >/dev/null || { echo "Cần keytool (JDK 17+)" >&2; exit 1; }
[ "$(gh api user -q .login)" = tsudev-tsudev ] || { echo "gh phải đăng nhập tsudev-tsudev" >&2; exit 1; }  # TMNC-EXCEPTION: tên tài khoản GitHub thật
mkdir -p "$dir" "$passdir" && chmod 700 "$dir" "$passdir"

for kind in upload apk; do
  ks="$dir/qulythuchi-$kind.jks"
  up=$(echo "$kind" | tr a-z A-Z)
  var="ANDROID_${up}_KEYSTORE_PASSWORD"
  envf="$passdir/qulythuchi-android-$kind.env"
  [ -e "$dir/qulythuchi-$kind.pass" ] && { echo "Còn tệp mật khẩu kiểu cũ cạnh keystore: $dir/qulythuchi-$kind.pass - chuyển sang $envf (phiếu MH1)" >&2; exit 1; }
  if [ -e "$ks" ]; then echo "Đã có $ks - giữ nguyên (không tạo đè)"; else
    [ -e "$envf" ] && { echo "Có $envf nhưng thiếu $ks - không tạo đè mật khẩu" >&2; exit 1; }
    pass=$(openssl rand -base64 24 | tr -d '/+=' | cut -c1-24)
    (umask 077 && printf '%s=%s\n' "$var" "$pass" > "$envf")
    unset pass
    set -a; . "$envf"; set +a
    keytool -genkeypair -keystore "$ks" -storetype PKCS12 -storepass:env "$var" -keypass:env "$var" \
      -alias "qulythuchi-$kind" -keyalg RSA -keysize 4096 -validity 10000 \
      -dname "CN=TsuDEV, O=TsuDEV, C=VN" >/dev/null  # TMNC-EXCEPTION: dname khoá ký đã tạo, không đổi (TSUMIND_MIGRATION 0.5)
    chmod 600 "$ks"
  fi
  [ -e "$envf" ] || { echo "Thiếu $envf (KEY=VALUE, biến $var)" >&2; exit 1; }
  set -a; . "$envf"; set +a
  [ -n "${!var:-}" ] || { echo "$envf không có biến $var" >&2; exit 1; }
  base64 -w0 "$ks" | gh secret set "ANDROID_${up}_KEYSTORE_BASE64" --repo "$repo" --env release
  printf '%s' "${!var}" | gh secret set "ANDROID_${up}_KEYSTORE_PASSWORD" --repo "$repo" --env release
  printf '%s' "${!var}" | gh secret set "ANDROID_${up}_KEY_PASSWORD" --repo "$repo" --env release
  printf '%s' "qulythuchi-$kind" | gh secret set "ANDROID_${up}_KEY_ALIAS" --repo "$repo" --env release
  echo "== $kind: SHA-256 chứng chỉ (ghi vào docs/RELEASE.md + Play Console):"
  keytool -list -v -keystore "$ks" -storepass:env "$var" -alias "qulythuchi-$kind" | grep -E 'SHA256:'
  unset "$var"
done
echo "Xong. Sao lưu $dir và $passdir/qulythuchi-android-*.env ra nơi ngoại tuyến (USB mã hoá, tách nhau) rồi báo agent chạy lại Release."
