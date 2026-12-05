import 'dart:async';

import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

import 'purchases.dart';

/// Google Play Billing cho bản `TSU_CHANNEL=play` (ADR-0008 mục 2.4, ADR-0025: không máy chủ quyền lợi).
///
/// - Pro: thuê bao `tsudev_pro`, CHỈ gói cơ sở trả trước `nam` (bỏ qua mọi gói/ưu đãi khác nếu lỡ tạo). TMNC-EXCEPTION: ID sản phẩm Play
/// - Ủng hộ: tiêu hao `ung_ho_*`, tiêu thụ ngay khi Play báo đã thanh toán.
/// - Hoàn tất (acknowledge/consume) ngay trên máy khi Play báo `purchased`/`restored`; quá 3 ngày không acknowledge
///   Play tự hoàn tiền, nên lỗi hoàn tất được thử lại ở lần Play giao lại.
/// - Có Pro hay không: hỏi Play (`queryPurchasesAsync`) mỗi lần làm mới. Gói trả trước hết hạn thì Play không trả nữa.
final class PlayPurchases implements StorePurchases {
  PlayPurchases([InAppPurchase? iap]) : _iap = iap ?? InAppPurchase.instance;

  final InAppPurchase _iap;
  final Map<String, ProductDetails> _details = {};
  final Map<String, Completer<PurchaseOutcome>> _waiting = {};
  StreamSubscription<List<PurchaseDetails>>? _sub;
  void Function(String productId)? _onCompleted;

  @override
  void start(void Function(String productId) onCompleted) {
    _onCompleted = onCompleted;
    _sub ??= _iap.purchaseStream.listen(_onUpdates, onError: (_) {});
  }

  @override
  Future<Map<String, String>> prices() async {
    if (!await _iap.isAvailable()) return const {};
    final res = await _iap.queryProductDetails(PlayIds.all);
    _details.clear();
    for (final d in res.productDetails) {
      if (d is GooglePlayProductDetails && d.id == PlayIds.pro) {
        final i = d.subscriptionIndex;
        final offer = i == null ? null : d.productDetails.subscriptionOfferDetails?[i];
        // Chỉ gói cơ sở `nam` (không phải ưu đãi gắn trên nó).
        if (offer == null || offer.basePlanId != PlayIds.proBasePlan || offer.offerId != null) continue;
      }
      _details[d.id] = d;
    }
    return {for (final e in _details.entries) e.key: e.value.price};
  }

  @override
  Future<bool> ownsPro() async {
    if (!await _iap.isAvailable()) return false;
    final res = await _iap.getPlatformAddition<InAppPurchaseAndroidPlatformAddition>().queryPastPurchases();
    // Chỉ tính giao dịch đã hoàn tất (acknowledged); giao dịch chưa hoàn tất Play giao lại qua purchaseStream.
    return res.pastPurchases.any(
      (p) =>
          p.productID == PlayIds.pro &&
          (p.status == PurchaseStatus.purchased || p.status == PurchaseStatus.restored) &&
          p.billingClientPurchase.isAcknowledged,
    );
  }

  @override
  Future<PurchaseOutcome> buy(String productId) async {
    if (_details[productId] == null) await prices();
    final d = _details[productId];
    if (d == null) return PurchaseOutcome.unavailable;
    final param = GooglePlayPurchaseParam(
      productDetails: d,
      offerToken: d is GooglePlayProductDetails ? d.offerToken : null,
    );
    final done = _waiting[productId] = Completer<PurchaseOutcome>();
    bool started;
    try {
      started = productId == PlayIds.pro
          ? await _iap.buyNonConsumable(purchaseParam: param)
          : await _iap.buyConsumable(purchaseParam: param, autoConsume: false);
    } on Object {
      // Play mất kết nối / đang có giao dịch dở (PlatformException) ⇒ báo lỗi, không treo nút mua.
      started = false;
    }
    if (!started) {
      _waiting.remove(productId);
      return PurchaseOutcome.error;
    }
    return done.future.timeout(const Duration(minutes: 10), onTimeout: () => PurchaseOutcome.pending);
  }

  Future<void> _onUpdates(List<PurchaseDetails> updates) async {
    for (final p in updates) {
      final outcome = await _handle(p);
      _waiting.remove(p.productID)?.complete(outcome);
      if (outcome == PurchaseOutcome.completed) _onCompleted?.call(p.productID);
    }
  }

  Future<PurchaseOutcome> _handle(PurchaseDetails p) async {
    switch (p.status) {
      case PurchaseStatus.pending:
        return PurchaseOutcome.pending;
      case PurchaseStatus.canceled:
        return PurchaseOutcome.cancelled;
      case PurchaseStatus.error:
        return PurchaseOutcome.error;
      case PurchaseStatus.purchased || PurchaseStatus.restored:
        if (!PlayIds.all.contains(p.productID)) return PurchaseOutcome.error;
        try {
          if (PlayIds.donations.contains(p.productID)) {
            await _iap.getPlatformAddition<InAppPurchaseAndroidPlatformAddition>().consumePurchase(p);
          } else if (p.pendingCompletePurchase) {
            await _iap.completePurchase(p);
          }
        } on Object {
          // Play giao lại ở lần mở sau ⇒ hoàn tất lại.
          return PurchaseOutcome.pending;
        }
        return PurchaseOutcome.completed;
    }
  }
}
