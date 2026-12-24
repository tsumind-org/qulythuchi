import 'package:flutter/foundation.dart';

/// Kênh phát hành của bản build, ghi vào báo lỗi người dùng tự xuất. App không bán gì ở kênh nào (ADR-0028).
enum DistChannel {
  play,
  appStore,
  direct;

  /// `--dart-define=TSU_CHANNEL=play|appstore|direct`. Không đặt ⇒ Android = [play], iOS = [appStore], nền khác = [direct].
  static DistChannel resolve({String raw = _raw, bool web = kIsWeb, TargetPlatform? platform}) {
    switch (raw) {
      case 'play':
        return play;
      case 'appstore':
        return appStore;
      case 'direct':
        return direct;
    }
    if (web) return direct;
    return switch (platform ?? defaultTargetPlatform) {
      TargetPlatform.android => play,
      TargetPlatform.iOS => appStore,
      _ => direct,
    };
  }

  static const _raw = String.fromEnvironment('TSU_CHANNEL');
}
