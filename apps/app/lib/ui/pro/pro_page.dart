import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qulythuchi_core/qulythuchi_core.dart' show Currency, Money, formatMoney;
import 'package:tsumind_ui/tsumind_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../../pro/channel.dart';
import '../../pro/pro_controller.dart';
import '../../pro/purchases.dart';
import '../../theme/tokens.g.dart';
import '../widgets/common.dart';
import 'license_import.dart';

/// Ngày theo PRODUCT_POLICY 7.6: vi ⇒ DD/MM/YYYY theo giờ máy.
String proDate(BuildContext context, DateTime t) => formatProRenewalDate(t.toLocal(), Localizations.localeOf(context));

/// Câu trạng thái Pro.
String proStatusText(AppLocalizations l, BuildContext context, ProState s, DateTime now) {
  final until = s.status.proUntil;
  if (s.isPro(now)) return until == null ? l.proStatusActiveStore : l.proStatusActive(proDate(context, until));
  if (until != null) return l.proStatusExpired(proDate(context, until));
  return l.proStatusFree;
}

String purchaseOutcomeText(AppLocalizations l, PurchaseOutcome o) => switch (o) {
  PurchaseOutcome.completed => l.proOutcomeVerified,
  PurchaseOutcome.pending => l.proOutcomePending,
  PurchaseOutcome.unavailable => l.proStoreUnavailable,
  PurchaseOutcome.cancelled || PurchaseOutcome.error => l.proOutcomeError,
};

/// Màn TsuMIND Pro + Ủng hộ (PRODUCT_POLICY 3.3, 3.7, 4.3, 7.4, 7.5; ADR-0008, ADR-0025 - không tài khoản, không máy chủ).
///
/// - Chỉ MỘT lựa chọn Pro: 1 năm, không tự gia hạn; điều khoản 7.5 nguyên văn đứng TRƯỚC nút mua.
/// - Bản Play: chỉ Play Billing (giá cửa hàng trả về) - không có liên kết thanh toán/ủng hộ ra web.
/// - Bản App Store: chưa có IAP ⇒ không có nút mua, không có liên kết ra web.
/// - Bản ngoài cửa hàng: mở `tsumind.com/pro?app=qulythuchi` (nhận `.tsulic`) / `tsumind.com/ung-ho?app=qulythuchi`.
class ProPage extends ConsumerStatefulWidget {
  const ProPage({super.key});

  @override
  ConsumerState<ProPage> createState() => _ProPageState();
}

class _ProPageState extends ConsumerState<ProPage> {
  Map<String, String>? _prices;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final store = ref.read(storePurchasesProvider);
    // Kênh Play mà không có cửa hàng (thiết bị không có Google Play) ⇒ báo "chưa sẵn sàng", không quay vòng mãi.
    if (store == null) _prices = const {};
    if (store != null) {
      unawaited(
        store.prices().then((p) => p, onError: (_) => const <String, String>{}).then((p) {
          if (mounted) setState(() => _prices = p);
        }),
      );
    }
    unawaited(ref.read(proProvider.notifier).refresh());
  }

  Future<void> _buy(String productId) async {
    setState(() => _busy = true);
    PurchaseOutcome outcome;
    try {
      outcome = await ref.read(proProvider.notifier).buy(productId);
    } on Object {
      outcome = PurchaseOutcome.error;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!mounted || outcome == PurchaseOutcome.cancelled) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(purchaseOutcomeText(context.l10n, outcome))));
  }

  Future<void> _open(Uri url) => launchUrl(url, mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final channel = ref.watch(distChannelProvider);
    final pro = ref.watch(proProvider);
    final now = ref.watch(proClockProvider)();
    final isPro = pro.isPro(now);
    final badge = pro.badge(now);
    final hasEntitlement = isPro || pro.status.donor;
    final price = switch (channel) {
      DistChannel.play => _prices?[PlayIds.pro],
      DistChannel.direct => formatMoney(Money(proWebPriceVnd, Currency.vnd), locale: context.appLocale),
      DistChannel.appStore => null,
    };
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l.proMenu)),
      body: ListView(
        padding: const EdgeInsets.all(QtSpace.s4),
        children: [
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.workspace_premium_outlined),
                  title: Row(
                    children: [
                      const Flexible(child: Text('TsuMIND Pro')),
                      if (badge != TsuBadgeKind.none) ...[
                        const SizedBox(width: 6),
                        TsuBadge(kind: badge, nameStyle: theme.textTheme.titleMedium),
                      ],
                    ],
                  ),
                  subtitle: Text(proStatusText(l, context, pro, now), key: const ValueKey('pro-status')),
                ),
                if (hasEntitlement)
                  SwitchListTile(
                    key: const ValueKey('pro-badge-show'),
                    value: pro.display != TsuBadgeKind.none,
                    onChanged: (v) =>
                        ref.read(proProvider.notifier).setBadgeDisplay(v ? TsuBadgeKind.both : TsuBadgeKind.none),
                    title: Text(l.proBadgeShow),
                    subtitle: Text(l.proBadgeShowSub),
                  ),
              ],
            ),
          ),
          const SizedBox(height: QtSpace.s4),
          Text(l.proFeaturesTitle, style: theme.textTheme.titleMedium),
          for (final f in [l.proFeatBadge, l.proFeatSupport, l.proFeatFree])
            ListTile(dense: true, leading: const Icon(Icons.check_circle_outline), title: Text(f)),
          const SizedBox(height: QtSpace.s2),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(QtSpace.s4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.proPlanYear, style: theme.textTheme.titleMedium),
                  const SizedBox(height: QtSpace.s2),
                  ..._purchase(context, channel, price, isPro),
                ],
              ),
            ),
          ),
          if (channel == DistChannel.direct) ...[const SizedBox(height: QtSpace.s4), const LicenseImportCard()],
          if (channel != DistChannel.appStore) ...[
            const SizedBox(height: QtSpace.s4),
            Text(l.donateTitle, style: theme.textTheme.titleMedium),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: QtSpace.s2),
              child: Text(l.donateBody),
            ),
            ..._donate(context, channel),
          ],
        ],
      ),
    );
  }

  List<Widget> _purchase(BuildContext context, DistChannel channel, String? price, bool isPro) {
    final l = context.l10n;
    switch (channel) {
      case DistChannel.appStore:
        return [Text(l.proAppStoreSoon)];
      case DistChannel.play:
        if (_prices == null) return const [Center(child: CircularProgressIndicator())];
        if (price == null) return [Text(l.proStoreUnavailable)];
        return [
          // Điều khoản đứng TRƯỚC nút mua (PRODUCT_POLICY 3.5, 7.5).
          Text(l.proTerms(price), key: const ValueKey('pro-terms')),
          const SizedBox(height: QtSpace.s4),
          FilledButton(
            key: const ValueKey('pro-buy'),
            onPressed: _busy ? null : () => _buy(PlayIds.pro),
            child: Text(isPro ? l.proRenewStore : l.proBuyStore),
          ),
        ];
      case DistChannel.direct:
        // Mua trên web chỉ có ích khi bản này nhận được `.tsulic` (có khoá công khai thật).
        if (ref.watch(licenseStoreProvider) == null) return [Text(l.proLicenseUnavailable)];
        return [
          Text(l.proTerms(price!), key: const ValueKey('pro-terms')),
          const SizedBox(height: QtSpace.s4),
          FilledButton.icon(
            key: const ValueKey('pro-buy'),
            onPressed: () => _open(proWebUrl(tsuMindClientId)),
            icon: const Icon(Icons.open_in_new),
            label: Text(l.proBuyWeb),
          ),
        ];
    }
  }

  List<Widget> _donate(BuildContext context, DistChannel channel) {
    final l = context.l10n;
    if (channel == DistChannel.direct) {
      return [
        OutlinedButton.icon(
          key: const ValueKey('donate-web'),
          onPressed: () => _open(donateWebUrl(tsuMindClientId)),
          icon: const Icon(Icons.favorite_outline),
          label: Text(l.donateWeb),
        ),
      ];
    }
    final prices = _prices ?? const {};
    final available = [
      for (final id in PlayIds.donations)
        if (prices[id] != null) id,
    ];
    if (_prices != null && available.isEmpty) return [Text(l.proStoreUnavailable)];
    return [
      Wrap(
        spacing: QtSpace.s2,
        runSpacing: QtSpace.s2,
        children: [
          for (final id in available)
            OutlinedButton.icon(
              key: ValueKey('donate-$id'),
              onPressed: _busy ? null : () => _buy(id),
              icon: const Icon(Icons.favorite_outline),
              label: Text(prices[id]!),
            ),
        ],
      ),
    ];
  }
}
