/// Mã sản phẩm Google Play của hợp đồng chung (PRODUCT_POLICY 7.4) - KHÔNG có gói tháng `thang`.
abstract final class PlayIds {
  static const pro = 'tsudev_pro'; // TMNC-EXCEPTION: ID sản phẩm Play không đổi được (ADR-0008 bộ quy ước)

  /// Gói cơ sở TRẢ TRƯỚC 1 năm (P1Y), không tự gia hạn; gia hạn = nạp thêm.
  static const proBasePlan = 'nam';
  static const donations = ['ung_ho_20k', 'ung_ho_50k', 'ung_ho_100k', 'ung_ho_200k'];
  static const all = {pro, ...donations};
}

/// Mức Ủng hộ (đồng, số nguyên) - chỉ để hiển thị ở bản ngoài cửa hàng; bản Play dùng giá cửa hàng trả về.
const donationVnd = {'ung_ho_20k': 20000, 'ung_ho_50k': 50000, 'ung_ho_100k': 100000, 'ung_ho_200k': 200000};

/// Giá Pro trên web (đồng, số nguyên, đã gồm thuế - PRODUCT_POLICY 7.2).
const proWebPriceVnd = 490000;

enum PurchaseOutcome {
  /// Cửa hàng báo đã thanh toán và app đã hoàn tất giao dịch.
  completed,

  /// Chờ thanh toán (tiền mặt/chuyển khoản ở Play) - Play giao lại khi xong.
  pending,
  cancelled,

  /// Cửa hàng không sẵn sàng / sản phẩm chưa có.
  unavailable,
  error,
}

/// Cửa hàng trong app (ADR-0008 mục 2.4: quyền lợi kiểm bằng thư viện cửa hàng TRÊN THIẾT BỊ, không máy chủ).
/// Chỉ có ở bản cửa hàng; bản ngoài cửa hàng mua ở `tsumind.com/pro` rồi nhập `.tsulic`.
abstract interface class StorePurchases {
  /// Giá cửa hàng đã định dạng theo id (Play tự quy đổi tiền tệ). Thiếu id ⇒ sản phẩm chưa có.
  Future<Map<String, String>> prices();

  /// Mở luồng mua.
  Future<PurchaseOutcome> buy(String productId);

  /// Nghe giao dịch (kể cả giao dịch dở Play giao lại khi mở app). [onCompleted] chạy sau khi một giao dịch đã
  /// hoàn tất. Gọi một lần.
  void start(void Function(String productId) onCompleted);

  /// Gói Pro đang hiệu lực theo cửa hàng. Play không trả ngày hết hạn phía app ⇒ chỉ biết có/không.
  Future<bool> ownsPro();
}
