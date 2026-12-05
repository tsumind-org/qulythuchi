/// Tên miền hệ sinh thái TsuMIND - MỘT chỗ cấu hình cho mọi URL của app (TM7 B9, TSUMIND_MIGRATION P4-T01).
///
/// App không còn máy chủ sản phẩm (NB1b-2, ADR-0025): chỉ mở trang Pro/Ủng hộ/trang chủ bằng trình duyệt ngoài.
library;

/// Tên miền gốc của hệ sinh thái (trang Pro/Ủng hộ, trang chủ). Tên miền cũ của hệ chuyển 301 về đây.
const ecosystemDomain = 'tsumind.com';

/// Trang chủ hệ sinh thái.
final ecosystemHome = Uri.https(ecosystemDomain, '/');
