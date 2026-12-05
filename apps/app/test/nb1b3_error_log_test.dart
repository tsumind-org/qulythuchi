import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qulythuchi/diagnostics/error_log.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// NB1b-3 "Xuất báo lỗi ra tệp" (ADR-0025): chỉ loại lỗi + vết ngăn xếp đã làm sạch, lưu trên máy, không dữ liệu người dùng.
void main() {
  final log = ErrorLog.instance;
  setUp(() {
    log.resetForTest();
    SharedPreferences.setMockInitialValues({});
  });

  test('không ghi thông điệp lỗi (có thể chứa số tiền/ghi chú)', () async {
    log.attach(await SharedPreferences.getInstance());
    log.record(const FormatException('Tiền điện 1.234.567 đ - ghi chú bí mật'), StackTrace.current, source: 'zone');
    final report = buildErrorReport(
      entries: log.entries,
      appVersion: '26.12.0601',
      channel: 'direct',
      platform: 'linux',
      os: 'linux test',
      now: DateTime.utc(2026, 12, 5),
    );
    expect(report, contains('FormatException'));
    expect(report, isNot(contains('1.234.567')));
    expect(report, isNot(contains('bí mật')));
    log.flush();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList(ErrorLog.prefsKey)!.join(), isNot(contains('bí mật')));
  });

  test('che thư mục người dùng trong vết ngăn xếp', () {
    final frames = sanitizeStack(
      StackTrace.fromString(
        '#0 a (file:///home/nguyenvana/app/lib/x.dart:1:1)\n'
        '#1 b (C:\\Users\\Tran Thi B\\app\\y.dart:2:2)\n'
        '#2 c (/data/user/0/com.tsumind.qulythuchi/z.dart:3:3)\n'
        '#3 d (/data/app/~~Zx9QaB1c==/com.tsumind.qulythuchi-Kp2Lm3==/lib/arm64/libapp.so)',
      ),
    );
    expect(frames.join('\n'), isNot(contains('Zx9QaB1c')));
    expect(frames.join('\n'), isNot(contains('Kp2Lm3')));
    expect(frames.join('\n'), isNot(contains('nguyenvana')));
    expect(frames.join('\n'), isNot(contains('Tran')));
    expect(frames.join('\n'), isNot(contains('/data/user/0/com.tsumind.qulythuchi')));
    expect(frames, hasLength(4));
  });

  test('lỗi lặp gộp một dòng, giới hạn số mục và khung', () async {
    log.attach(await SharedPreferences.getInstance());
    final st = StackTrace.fromString(List.generate(60, (i) => '#$i f$i (package:x/y.dart:$i:1)').join('\n'));
    for (var i = 0; i < 3; i++) {
      log.record(StateError('x'), st, source: 'flutter');
    }
    expect(log.entries, hasLength(1));
    expect(log.entries.single.count, 3);
    expect(log.entries.single.frames, hasLength(ErrorLog.maxFrames));
    for (var i = 0; i < ErrorLog.maxEntries + 10; i++) {
      log.record(StateError('x'), StackTrace.fromString('#0 g$i (package:x/y.dart:1:1)'), source: 'platform');
    }
    expect(log.entries, hasLength(ErrorLog.maxEntries));
  });

  test('giữ qua lần chạy sau, xoá được', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    log
      ..record(
        ArgumentError('trước khi gắn kho'),
        StackTrace.fromString('#0 a (package:x/a.dart:1:1)'),
        source: 'startup',
      )
      ..attach(prefs);
    expect(prefs.getStringList(ErrorLog.prefsKey), hasLength(1));
    log.record(StateError('sau'), StackTrace.fromString('#0 b (package:x/b.dart:1:1)'), source: 'flutter');
    log.flush();
    log.resetForTest();
    log.attach(prefs);
    expect(log.entries.first.type, 'ArgumentError');
    expect(log.entries, hasLength(2));
    expect(log.entries.first.source, 'startup');
    await log.clear();
    expect(log.entries, isEmpty);
    expect(prefs.getStringList(ErrorLog.prefsKey), isNull);
  });

  test('tệp hỏng trong kho bị bỏ qua, không làm hỏng khởi động', () async {
    SharedPreferences.setMockInitialValues({
      ErrorLog.prefsKey: ['{hỏng', '{"at":"2026-12-05T00:00:00Z","src":"flutter","type":"E","frames":[],"n":2}'],
    });
    log.attach(await SharedPreferences.getInstance());
    expect(log.entries, hasLength(1));
    expect(log.entries.single.count, 2);
  });

  test('nhãn library lạ (gói bên thứ ba) thành other', () {
    expect(safeLibraryLabel('widgets library'), 'widgets library');
    expect(safeLibraryLabel('Tiền điện 1.234.567'), 'other');
    expect(safeLibraryLabel(null), 'other');
  });

  test('lỗi dồn dập: gom ghi đĩa, tối đa một lần mỗi chu kỳ', () {
    fakeAsync((fa) {
      SharedPreferences.setMockInitialValues({});
      late SharedPreferences prefs;
      SharedPreferences.getInstance().then((p) => prefs = p);
      fa.flushMicrotasks();
      log.attach(prefs);
      for (var i = 0; i < 120; i++) {
        log.record(StateError('khung $i'), StackTrace.fromString('#0 f$i (package:x/y.dart:1:1)'), source: 'flutter');
      }
      fa.flushMicrotasks();
      expect(prefs.getStringList(ErrorLog.prefsKey), isEmpty, reason: 'chưa tới chu kỳ ghi');
      fa.elapse(ErrorLog.persistDelay);
      fa.flushMicrotasks();
      expect(prefs.getStringList(ErrorLog.prefsKey), hasLength(ErrorLog.maxEntries));
    });
  });

  test('báo cáo rỗng vẫn có thông tin phiên bản và lời nhắc tự gửi', () {
    final r = buildErrorReport(
      entries: const [],
      appVersion: '26.12.0601',
      channel: 'play',
      platform: 'android',
      os: 'android 15',
      now: DateTime.utc(2026, 12, 5),
    );
    expect(r, contains('26.12.0601'));
    expect(r, contains('Chưa ghi nhận lỗi nào'));
    expect(r, contains('App không tự gửi'));
  });
}
