// Tên miền hệ sinh thái - MỘT chỗ cấu hình (TM7 B9). Đổi sang 'tsumind.com' khi https://tsumind.com và
// https://qulythuchi.tsumind.com trả 200 (TM4/TM6); cùng PR đổi `site` trong astro.config.mjs và security.txt.
const ECOSYSTEM_DOMAIN = 'tsumind.com';
export const ECOSYSTEM_HOME = `https://${ECOSYSTEM_DOMAIN}`;
export const SITE = 'https://qulythuchi.tsumind.com';
export const SAN_PHAM = 'Quly Thu Chi';
/** Thư nhận góp ý, báo lỗi, yêu cầu mã nguồn (AGPL). */
export const EMAIL_LIEN_HE = 'contact@tsumind.com';
/** Bản đang cho tải. Tệp cài đi qua /tai/ (public/_redirects); phát hành bản mới thì sửa một dòng này. */
export const PHIEN_BAN = '26.12.0502-beta.1';
export const tepTai = (ten: string) => `/tai/v${PHIEN_BAN}/${ten}`;
