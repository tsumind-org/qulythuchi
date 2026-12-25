import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/update_gate.dart';

/// Phần giữ camera hay cổng mạng: app bị khoá chờ cập nhật thì gỡ khỏi cây để tự nhả, hết khoá thì dựng lại. Chỉ gọi
/// `close()` từ ngoài là chưa đủ, vì màn đồng bộ tự mở lại cổng khi app quay lại từ nền.
class ReleaseWhenLocked extends ConsumerWidget {
  const ReleaseWhenLocked({super.key, required this.builder});
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ref.watch(updateLockedProvider) ? const SizedBox.shrink() : builder(context);
}
