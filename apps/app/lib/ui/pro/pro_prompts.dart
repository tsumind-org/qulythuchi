import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tsumind_ui/tsumind_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../pro/channel.dart';
import '../../pro/pro_controller.dart';
import '../../pro/purchases.dart';
import '../widgets/common.dart';
import 'pro_page.dart';

/// "Gia hạn" theo kênh (PRODUCT_POLICY 7.6 + 7.3): Play ⇒ IAP gói `nam`; App Store (chưa có IAP) ⇒ màn Pro trong
/// app; ngoài cửa hàng ⇒ `tsumind.com/pro?app=qulythuchi`. Bản cửa hàng KHÔNG BAO GIỜ mở trang thanh toán web.
void renewPro(BuildContext context, WidgetRef ref) {
  switch (ref.read(distChannelProvider)) {
    case DistChannel.play:
      final messenger = ScaffoldMessenger.maybeOf(context);
      final l = context.l10n;
      unawaited(
        ref.read(proProvider.notifier).buy(PlayIds.pro).then((o) {
          if (o == PurchaseOutcome.unavailable) {
            if (context.mounted) unawaited(context.push('/more/pro'));
          } else if (o != PurchaseOutcome.cancelled) {
            messenger?.showSnackBar(SnackBar(content: Text(purchaseOutcomeText(l, o))));
          }
        }),
      );
    case DistChannel.appStore:
      unawaited(context.push('/more/pro'));
    case DistChannel.direct:
      unawaited(launchUrl(proWebUrl(tsuMindClientId), mode: LaunchMode.externalApplication));
  }
}

/// Bọc màn chính: sau mỗi lần làm mới quyền lợi (mở app, mở khoá, quay lại) hỏi nhắc gia hạn / báo hết kỳ (7.6,
/// `tsumind_ui`). Bản Play không có ngày hết hạn ⇒ không nhắc. Tối đa MỘT hộp thoại mỗi lượt; đóng được, không chặn.
class ProPromptHost extends ConsumerStatefulWidget {
  const ProPromptHost({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<ProPromptHost> createState() => _ProPromptHostState();
}

class _ProPromptHostState extends ConsumerState<ProPromptHost> {
  bool _running = false;

  @override
  void initState() {
    super.initState();
    // Lượt làm mới đã xong trước khi màn chính dựng (mở khoá nhanh) ⇒ vẫn hỏi một lần.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ref.read(proProvider).checks > 0) unawaited(_prompt());
    });
  }

  Future<void> _prompt() async {
    if (_running || !mounted || !ref.read(proPromptsEnabledProvider)) return;
    _running = true;
    try {
      final s = ref.read(proProvider);
      await maybeShowProRenewal(
        context,
        controller: ref.read(proRenewalControllerProvider),
        state: s.status,
        onRenew: () => renewPro(context, ref),
      );
    } on Object {
      // Lời nhắc không bao giờ làm hỏng màn chính.
    } finally {
      _running = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(proProvider.select((s) => s.checks), (_, _) => unawaited(_prompt()));
    return widget.child;
  }
}
