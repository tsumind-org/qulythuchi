/// Tên miền hệ sinh thái TsuMIND - MỘT chỗ cấu hình cho mọi URL của app (TM7 B9, TSUMIND_MIGRATION P4-T01).
///
/// Đổi sang `tsumind.com` bằng một dòng [ecosystemDomain] khi `https://tsumind.com` và
/// `https://qulythuchi.tsumind.com` trả 200 (TM4 + TM6) VÀ IdP/JWS đã chuyển (TM5); cập nhật ghim CA
/// (`tool/gen_pinned_roots.sh`) và CORS/CSP máy chủ cùng PR. Mã QR đăng nhập (`TsuXdLink`) do `tsumind_ui` kiểm.
library;

/// Tên miền gốc của hệ sinh thái (IdP, trang Pro/Ủng hộ, trang chủ).
const ecosystemDomain = 'tsudev.com'; // TMNC-EXCEPTION: tsumind.com chưa phục vụ (chờ TM4/TM5/TM6)

/// Máy chủ sản phẩm (web app `/app/`, API đồng bộ, lời mời ví chung).
const productHost = 'qulythuchi.$ecosystemDomain';

/// Trang chủ hệ sinh thái.
final ecosystemHome = Uri.https(ecosystemDomain, '/');

/// Gốc máy chủ sản phẩm.
const productOrigin = 'https://$productHost';
