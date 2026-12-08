#!/usr/bin/env bash
# Kiểm manifest GỘP của bản Android release (ADR-0027): sau khi bật lại INTERNET chỉ cho đồng bộ mạng nội bộ, không thư
# viện nào được mang thành phần gửi mạng vào app. Chạy SAU `flutter build apk --release` (CI job android).
set -euo pipefail
cd "$(dirname "$0")/../apps/app/build/app/intermediates"
mapfile -t files < <(find . -path '*release*' -name AndroidManifest.xml -path '*merged_manifest*' | sort)
if [ "${#files[@]}" -eq 0 ]; then
  echo "LỖI: không tìm thấy manifest gộp của bản release (đã dựng APK release chưa?)" >&2
  exit 1
fi
fail=0
for f in "${files[@]}"; do
  echo "Kiểm $f"
  # Thành phần cấm: datatransport (số liệu ML Kit/Firebase gửi Google), WebView trong tiến trình, Firebase/GMS đo lường,
  # báo lỗi, đẩy tin. (`com.google.firebase.components` - đăng ký thành phần ML Kit trên máy - được phép.)
  for bad in 'com.google.android.datatransport' 'io.flutter.plugins.urllauncher.WebViewActivity' 'backend:com.google' \
    'com.google.firebase.analytics' 'com.google.firebase.crashlytics' 'com.google.firebase.messaging' \
    'com.google.firebase.provider.FirebaseInitProvider' 'com.google.firebase.perf' 'com.google.android.gms.measurement' \
    'com.google.android.gms.ads' 'com.google.android.gms.permission.AD_ID' 'com.google.android.c2dm.permission.RECEIVE' \
    'io.sentry'; do
    if grep -q "$bad" "$f"; then
      echo "LỖI: manifest gộp còn '$bad' - thêm tools:node=\"remove\" hoặc gỡ phụ thuộc" >&2
      fail=1
    fi
  done
  # Quyền mạng: chỉ đúng bộ đã khai (ADR-0027 mục 2.6). Quyền mạng mới ⇒ ADR + sửa danh sách này.
  allowed='android.permission.INTERNET android.permission.ACCESS_NETWORK_STATE android.permission.ACCESS_WIFI_STATE android.permission.CHANGE_WIFI_MULTICAST_STATE'
  while read -r perm; do
    case " $allowed " in *" $perm "*) ;; *)
      echo "LỖI: quyền mạng ngoài danh sách: $perm" >&2
      fail=1 ;;
    esac
  done < <(grep -o 'android:name="android.permission\.[A-Z_]*\(NETWORK\|INTERNET\|WIFI\|NEARBY\|BLUETOOTH\)[A-Z_]*"' "$f" \
    | sed 's/android:name="//; s/"$//' | sort -u)
done
[ "$fail" -eq 0 ] && echo "Manifest gộp đạt."
exit "$fail"
