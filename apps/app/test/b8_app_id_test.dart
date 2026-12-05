// B8 (Phase TM7b): định danh app com.tsumind.qulythuchi. Canh ba điều mà không cổng nào khác bắt được:
// 1. Kênh MethodChannel / URL scheme ở Dart và mã native phải khớp (lệch ⇒ OCR, thông báo ngân hàng, widget chết im lặng).
// 2. Android/iOS dùng ID mới (app mới, TSUMIND_MIGRATION 0.5, NAMING_CONVENTION 21.1).
// 3. Linux/macOS GIỮ ID cũ: ID quyết định thư mục dữ liệu + khoá trong kho bí mật (CSDL D3) - đổi là mất dữ liệu
//    (TSUMIND_MIGRATION 0.5.1, docs/security-reviews/20261205-b8-dinh-danh-tsumind.md).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const newId = 'com.tsumind.qulythuchi';
const oldId = 'com.tsudev.qulythuchi'; // TMNC-EXCEPTION: ID Linux/macOS giữ có chủ ý (test canh)

String read(String path) => File(path).readAsStringSync();

void main() {
  test('kênh OCR: Dart = Windows = macOS', () {
    const ch = "'$newId/ocr'";
    expect(read('lib/services/desktop_ocr.dart'), contains('MethodChannel($ch)'));
    expect(read('windows/runner/ocr_channel.cpp'), contains('"$newId/ocr"'));
    expect(read('macos/Runner/MainFlutterWindow.swift'), contains('name: "$newId/ocr"'));
  });

  test('kênh thông báo ngân hàng: Dart = Android', () {
    expect(read('lib/services/notification_bridge.dart'), contains("MethodChannel('$newId/notifications')"));
    expect(
      read('android/app/src/main/kotlin/com/tsumind/qulythuchi/MainActivity.kt'),
      contains('"$newId/notifications"'),
    );
  });

  test('URL scheme ghi nhanh: Dart = Android manifest + widget = iOS', () {
    expect(read('lib/services/quick_links.dart'), contains("uri.scheme != '$newId'"));
    expect(read('android/app/src/main/AndroidManifest.xml'), contains('android:scheme="$newId"'));
    expect(
      read('android/app/src/main/kotlin/com/tsumind/qulythuchi/QuickAddWidget.kt'),
      contains('"$newId:/quick?mode='),
    );
    expect(read('ios/Runner/Info.plist'), contains('<string>$newId</string>'));
    expect(read('ios/Runner/SceneDelegate.swift'), contains('"$newId:/quick?mode='));
    expect(read('ios/QuickWidget/QuickWidget.swift'), contains('"$newId:/quick?mode='));
  });

  test('Android: applicationId + namespace + gói Kotlin mới', () {
    final gradle = read('android/app/build.gradle.kts');
    expect(gradle, contains('applicationId = "$newId"'));
    expect(gradle, contains('namespace = "$newId"'));
    final kt = Directory('android/app/src/main/kotlin').listSync(recursive: true).whereType<File>().toList();
    expect(kt, isNotEmpty);
    for (final f in kt) {
      expect(f.path, contains('com/tsumind/qulythuchi/'), reason: f.path);
      expect(f.readAsStringSync(), startsWith('package $newId\n'), reason: f.path);
    }
  });

  test('iOS: bundle ID app + widget + test đều mới', () {
    final ids = RegExp(r'PRODUCT_BUNDLE_IDENTIFIER = ([^;]+);')
        .allMatches(read('ios/Runner.xcodeproj/project.pbxproj'))
        .map((m) => m.group(1)!)
        .toSet();
    expect(ids, {newId, '$newId.RunnerTests', '$newId.QuickWidget'});
  });

  test('Linux/macOS GIỮ ID cũ (thư mục dữ liệu + kho khoá D3)', () {
    expect(read('linux/CMakeLists.txt'), contains('set(APPLICATION_ID "$oldId")'));
    expect(read('macos/Runner/Configs/AppInfo.xcconfig'), contains('PRODUCT_BUNDLE_IDENTIFIER = $oldId\n'));
  });

  test('không còn ID cũ ở mã Dart', () {
    final hits = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart') && f.readAsStringSync().contains(oldId))
        .map((f) => f.path);
    expect(hits, isEmpty);
  });
}
