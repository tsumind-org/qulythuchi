// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:tsumind_ui/tsumind_ui.dart' show showTsuOpenExternal;

import '../../config/ecosystem.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/brand.dart';

export '../../theme/brand.dart';

final tsuMindHome = ecosystemHome;

/// Dấu hiệu sản phẩm trong giao diện (trang trí: tên sản phẩm luôn có chữ đi kèm nên bỏ khỏi cây ngữ nghĩa).
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 64});
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Image.asset(
      Theme.of(context).brightness == Brightness.dark ? brandLogoDarkAsset : brandLogoLightAsset,
      width: size,
      height: size,
      filterQuality: FilterQuality.medium,
    ),
  );
}

/// Khối nhà làm: logo TsuMIND + chữ, dẫn về trang chủ hệ sinh thái.
class MakerTile extends StatelessWidget {
  const MakerTile({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ListTile(
      leading: ExcludeSemantics(child: Image.asset(tsuMindLogoAsset, width: 24, height: 24)),
      title: Text(l.settingsMadeBy),
      subtitle: const Text(ecosystemDomain),
      trailing: const Icon(Icons.open_in_new, size: 18),
      onTap: () => showTsuOpenExternal(context, '$tsuMindHome', ten: l.appTitle, dich: 'trang chủ TsuMIND'),
    );
  }
}
