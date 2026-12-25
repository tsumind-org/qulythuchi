import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tsumind_update_gate/tsumind_update_gate.dart';

import '../config/dist_channel.dart';
import '../ui/settings/settings_page.dart' show appVersion;
import 'prefs_store.dart';
import 'settings.dart';

/// Tên kênh trong bản kê phiên bản chung (APP_INTEGRITY 2.1).
String manifestChannel(DistChannel c) => switch (c) {
  DistChannel.play => 'play',
  DistChannel.appStore => 'appstore',
  DistChannel.direct => 'github',
};

/// Cổng bắt buộc cập nhật; `null` trên web vì web luôn phục vụ bản mới nhất.
final updateGateProvider = Provider<TsuUpdateGate?>((ref) {
  if (kIsWeb) return null;
  final gate = TsuUpdateGate(
    product: 'qulythuchi',
    channel: manifestChannel(DistChannel.resolve()),
    platform: defaultTargetPlatform.name.toLowerCase(),
    version: appVersion,
    store: PrefsKeyValueStore(ref.read(sharedPreferencesProvider)),
  );
  ref.onDispose(gate.dispose);
  return gate;
});

/// Nút Quay lại của Android đi vào lớp khoá khi app đang bị khoá.
final gateBackButtonProvider = Provider<TsuGateBackButtonDispatcher?>((ref) {
  final gate = ref.watch(updateGateProvider);
  return gate == null ? null : TsuGateBackButtonDispatcher(gate);
});
