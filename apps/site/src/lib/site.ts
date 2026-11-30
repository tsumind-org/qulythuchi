// Tên miền hệ sinh thái - MỘT chỗ cấu hình (TM7 B9). Đổi sang 'tsumind.com' khi https://tsumind.com và
// https://qulythuchi.tsumind.com trả 200 (TM4/TM6); cùng PR đổi `site` trong astro.config.mjs và security.txt.
export const ECOSYSTEM_DOMAIN = 'tsudev.com'; // TMNC-EXCEPTION: tsumind.com chưa phục vụ (chờ TM4/TM6)
export const ECOSYSTEM_HOME = `https://${ECOSYSTEM_DOMAIN}`;
export const SITE = `https://qulythuchi.${ECOSYSTEM_DOMAIN}`;
export const SAN_PHAM = 'Quly Thu Chi';
export const REPO_URL = 'https://github.com/tsumind-org/qulythuchi';
