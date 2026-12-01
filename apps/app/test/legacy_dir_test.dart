import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:qulythuchi/data/legacy_dir_native.dart';

void main() {
  late Directory root;
  late Directory oldDir;
  late Directory newDir;

  setUp(() {
    root = Directory.systemTemp.createTempSync('legacy_dir_');
    oldDir = Directory('${root.path}/$legacyWindowsCompany/Quly Thu Chi')..createSync(recursive: true);
    newDir = Directory('${root.path}/TsuMIND/Quly Thu Chi');
  });
  tearDown(() => root.deleteSync(recursive: true));

  void seedOld() {
    File('${oldDir.path}/$secureStoreFile').writeAsBytesSync([1, 2, 3]);
    File('${oldDir.path}/qulythuchi.db').writeAsBytesSync(List.filled(4096, 7));
    File('${oldDir.path}/qulythuchi.db-wal').writeAsBytesSync([9, 9]);
    File('${oldDir.path}/shared_preferences.json').writeAsStringSync('{"flutter.k":1}');
    Directory('${oldDir.path}/sub').createSync();
    File('${oldDir.path}/sub/a.bin').writeAsBytesSync([5]);
  }

  test('chép mọi tệp (kể cả -wal, thư mục con), giữ nguyên thư mục cũ', () {
    seedOld();
    expect(copyLegacyAppDir(from: oldDir, to: newDir), LegacyDirResult.copied);
    for (final f in [secureStoreFile, 'qulythuchi.db', 'qulythuchi.db-wal', 'shared_preferences.json', 'sub/a.bin']) {
      expect(File('${newDir.path}/$f').readAsBytesSync(), File('${oldDir.path}/$f').readAsBytesSync(), reason: f);
    }
    expect(File('${oldDir.path}/qulythuchi.db').existsSync(), isTrue);
    expect(newDir.listSync(recursive: true).where((e) => e.path.endsWith('.tsumind-tmp')), isEmpty);
  });

  test('thư mục mới đã có kho khoá ⇒ không chép đè', () {
    seedOld();
    newDir.createSync(recursive: true);
    File('${newDir.path}/$secureStoreFile').writeAsBytesSync([42]);
    expect(copyLegacyAppDir(from: oldDir, to: newDir), LegacyDirResult.targetInUse);
    expect(File('${newDir.path}/$secureStoreFile').readAsBytesSync(), [42]);
    expect(File('${newDir.path}/qulythuchi.db').existsSync(), isFalse);
  });

  test('chạy lần hai sau khi đã chép ⇒ không làm gì', () {
    seedOld();
    copyLegacyAppDir(from: oldDir, to: newDir);
    expect(copyLegacyAppDir(from: oldDir, to: newDir), LegacyDirResult.targetInUse);
  });

  test('bị ngắt giữa chừng (chưa có kho khoá ở thư mục mới) ⇒ chép lại đè tệp dở', () {
    seedOld();
    newDir.createSync(recursive: true);
    File('${newDir.path}/qulythuchi.db').writeAsBytesSync([0]);
    File('${newDir.path}/shared_preferences.json').writeAsStringSync('{}');
    File('${newDir.path}/qulythuchi.db.tsumind-tmp').writeAsBytesSync([0]);
    expect(copyLegacyAppDir(from: oldDir, to: newDir), LegacyDirResult.copied);
    expect(File('${newDir.path}/qulythuchi.db').lengthSync(), 4096);
    expect(File('${newDir.path}/shared_preferences.json').readAsStringSync(), '{"flutter.k":1}');
  });

  test('không có thư mục cũ, hoặc thư mục cũ không có kho khoá ⇒ không làm gì', () {
    oldDir.deleteSync(recursive: true);
    expect(copyLegacyAppDir(from: oldDir, to: newDir), LegacyDirResult.none);
    oldDir.createSync(recursive: true);
    File('${oldDir.path}/shared_preferences.json').writeAsStringSync('{}');
    expect(copyLegacyAppDir(from: oldDir, to: newDir), LegacyDirResult.none);
    expect(newDir.existsSync(), isFalse);
  });

  test('cùng một thư mục ⇒ không làm gì', () {
    seedOld();
    expect(copyLegacyAppDir(from: oldDir, to: Directory(oldDir.path.toUpperCase())), LegacyDirResult.none);
  });
}
