import 'dart:io' show Platform;

/// Tên + phiên bản hệ điều hành (không tên máy, không tên người dùng).
String osDescription() => '${Platform.operatingSystem} ${Platform.operatingSystemVersion}';
