import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tsumind_ui/tsumind_ui.dart';

import '../state/providers.dart';
import '../state/settings.dart';
import 'channel.dart';
import 'license_keys.dart';
import 'play_purchases.dart';
import 'prefs_store.dart';
import 'purchases.dart';

/// Kho khoá-giá trị của `tsumind_ui` (`.tsulic` đã nhập, mốc nhắc gia hạn) - nằm trong cài đặt của app.
final tsuStoreProvider = Provider<TsuKeyValueStore>((ref) => PrefsKeyValueStore(ref.watch(sharedPreferencesProvider)));

/// Đồng hồ của phần Pro (test ghi đè để kiểm 7.6 theo ngày).
final proClockProvider = Provider<DateTime Function()>((_) => DateTime.now);

/// Kênh phát hành của bản build (ADR-0019 mục 3).
final distChannelProvider = Provider<DistChannel>((_) => DistChannel.resolve());

/// Cửa hàng trong app: chỉ bản Play (App Store chưa làm - 2027); bản ngoài cửa hàng ⇒ null (trang tsumind.com + `.tsulic`).
final storePurchasesProvider = Provider<StorePurchases?>(
  (ref) => ref.watch(distChannelProvider) == DistChannel.play ? PlayPurchases() : null,
);

/// Khoá công khai `.tsulic` ghim lúc dựng (test ghi đè bằng khoá thử).
final licensePublicKeysProvider = Provider<Map<String, List<int>>>((_) => decodeLicenseKeys(licensePublicKeysB64));

/// Kho `.tsulic` (`tsu.licenses`), kiểm lại chữ ký mỗi lần đọc. null ⇒ bản dựng chưa có khoá công khai thật.
final licenseStoreProvider = Provider<TsuLicenseStore?>((ref) {
  final keys = ref.watch(licensePublicKeysProvider);
  if (keys.isEmpty) return null;
  return TsuLicenseStore(
    verifier: TsuLicenseVerifier(product: tsuMindClientId, publicKeys: keys),
    store: ref.watch(tsuStoreProvider),
  );
});

/// `revoked_lic` của bản kê phiên bản ĐÃ kiểm chữ ký, lưu gần nhất. App chưa có bản kê phiên bản ký (phiếu HD9R)
/// ⇒ rỗng; nối vào đây khi có.
final revokedLicensesProvider = Provider<Set<String>>((_) => const {});

/// MỘT bộ điều khiển nhắc gia hạn cho cả tiến trình, nối vòng đời app (PRODUCT_POLICY 7.6, README `tsumind_ui`).
final proRenewalControllerProvider = Provider<ProRenewalController>((ref) {
  final c = ProRenewalController(store: ref.watch(tsuStoreProvider), clock: ref.watch(proClockProvider));
  final lifecycle = AppLifecycleListener(onStateChange: c.handleAppLifecycleState);
  ref.onDispose(lifecycle.dispose);
  return c;
});

/// Lựa chọn hiện/ẩn huy hiệu (PRODUCT_POLICY 4.1), lưu cục bộ.
const proBadgeDisplayKey = 'qt.pro.badge_display';

/// Đã ủng hộ qua Play (tiêu hao, Play không trả lại sau khi tiêu thụ) ⇒ nhớ cục bộ để hiện huy hiệu Ủng hộ.
const storeDonorKey = 'qt.pro.store_donor';

@immutable
final class ProState {
  const ProState({this.status = TsuProStatus.free, this.display = TsuBadgeKind.both, this.checks = 0});

  /// Quyền lợi trên thiết bị: `.tsulic` hợp lệ gộp với cửa hàng.
  final TsuProStatus status;

  /// Huy hiệu người dùng chọn hiện ([TsuBadgeKind.none] = ẩn).
  final TsuBadgeKind display;

  /// Tăng mỗi lần làm mới xong - mốc để màn chính hỏi nhắc gia hạn (một lần mỗi lần mở app).
  final int checks;

  bool isPro(DateTime now) => status.isPro(now);
  TsuBadgeKind badge(DateTime now) => status.badge(now, display: display);
}

/// Màn chính đang mở khoá ⇒ được hiện lời nhắc Pro.
final proPromptsEnabledProvider = Provider<bool>((ref) => ref.watch(sessionProvider) == SessionStatus.unlocked);

final proProvider = NotifierProvider<ProController, ProState>(ProController.new);

/// Quyền lợi TsuMIND Pro trên thiết bị (ADR-0008, ADR-0025): `.tsulic` + Play Billing, KHÔNG gọi mạng nào ngoài
/// thư viện cửa hàng.
class ProController extends Notifier<ProState> {
  Future<void>? _running;
  bool _storeStarted = false;

  @override
  ProState build() {
    Future.microtask(refresh);
    ref.listen(sessionProvider, (prev, s) {
      if (s == SessionStatus.unlocked && prev != SessionStatus.unlocked) unawaited(refresh());
    });
    return ProState(display: _display());
  }

  TsuBadgeKind _display() {
    final raw = ref.read(sharedPreferencesProvider).getString(proBadgeDisplayKey);
    return raw == null ? TsuBadgeKind.both : TsuBadgeKind.parse(raw);
  }

  /// Làm mới quyền lợi (mở app, mở khoá, quay lại app, sau khi mua/nhập giấy phép). Không bao giờ ném lỗi.
  Future<void> refresh() => _running ??= _refresh().whenComplete(() => _running = null);

  Future<void> _refresh() async {
    // Không đổi trạng thái đồng bộ ngay trong lượt gọi (gọi từ initState/build).
    await Future<void>.microtask(() {});
    var status = TsuProStatus.free;
    try {
      final licenses = ref.read(licenseStoreProvider);
      if (licenses != null) status = await licenses.status(revokedIds: ref.read(revokedLicensesProvider));
    } on Object {
      // Kho cài đặt lỗi ⇒ coi như chưa có giấy phép.
    }
    final store = ref.read(storePurchasesProvider);
    if (store != null) {
      _startStore(store);
      final donor = ref.read(sharedPreferencesProvider).getBool(storeDonorKey) ?? false;
      var owns = false;
      try {
        owns = await store.ownsPro();
      } on Object {
        // Play không sẵn sàng (ngoại tuyến...) ⇒ lần mở sau hỏi lại.
      }
      if (owns) {
        status = status.merge(TsuProStatus.activeNow(donor: donor));
      } else if (donor) {
        status = status.merge(const TsuProStatus(donor: true));
      }
    }
    state = ProState(status: status, display: _display(), checks: state.checks + 1);
  }

  void _startStore(StorePurchases store) {
    if (_storeStarted) return;
    _storeStarted = true;
    store.start((productId) async {
      if (PlayIds.donations.contains(productId)) {
        await ref.read(sharedPreferencesProvider).setBool(storeDonorKey, true);
      }
      await refresh();
    });
  }

  /// Mua trong app (bản Play).
  Future<PurchaseOutcome> buy(String productId) async {
    final store = ref.read(storePurchasesProvider);
    if (store == null) return PurchaseOutcome.unavailable;
    _startStore(store);
    return store.buy(productId);
  }

  /// Nhập `.tsulic` (tệp/dán/QR). Lỗi ⇒ [TsuLicenseException], không lưu gì. Không có khoá ⇒ [StateError].
  Future<TsuLicense> importLicense(String text) async {
    final licenses = ref.read(licenseStoreProvider);
    if (licenses == null) throw StateError('no_license_keys');
    if (text.length > licenseMaxInput) throw const TsuLicenseException(TsuLicenseError.malformed);
    final lic = await licenses.add(text, revokedIds: ref.read(revokedLicensesProvider));
    await refresh();
    return lic;
  }

  Future<void> setBadgeDisplay(TsuBadgeKind display) async {
    await ref.read(sharedPreferencesProvider).setString(proBadgeDisplayKey, display.name);
    state = ProState(status: state.status, display: display, checks: state.checks);
  }
}
