import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qulythuchi/app.dart';
import 'package:qulythuchi/config/dist_channel.dart';
import 'package:qulythuchi/config/ecosystem.dart';
import 'package:qulythuchi/services/auto_import.dart';
import 'package:qulythuchi/services/notification_bridge.dart';
import 'package:qulythuchi/services/quick_links.dart';
import 'package:qulythuchi/state/auto_import_controller.dart';
import 'package:qulythuchi/state/capture_providers.dart';
import 'package:qulythuchi/state/providers.dart';
import 'package:qulythuchi/state/update_gate.dart';
import 'package:qulythuchi/ui/settings/settings_page.dart' show appVersion;
import 'package:qulythuchi/ui/widgets/release_when_locked.dart';

import 'package:tsumind_ui/tsumind_ui.dart';
import 'package:tsumind_update_gate/tsumind_update_gate.dart';

import 'helpers.dart';

/// APP_INTEGRITY mục 6: bản cũ thấy yêu cầu cập nhật, không có lối bỏ qua (`update_gate` trong app-integrity.json).
/// Hàng chờ thông báo rỗng, chỉ đếm số lượt lấy.
class _CauDem implements NotificationBridge {
  var lan = 0;
  @override
  bool get supported => true;
  @override
  Future<List<RawNotification>> drain() async {
    lan++;
    return const [];
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

/// Cổng TsuLink giả: chỉ ghi nhận đang mở hay đóng.
class _CongLink implements TsuLinkController {
  var mo = false;
  @override
  Stream<void> get changes => const Stream.empty();
  @override
  Future<TsuLinkSelf> open() async {
    mo = true;
    return const TsuLinkSelf(alias: 'A', fingerprint: 'AA');
  }

  @override
  Future<void> close() async => mo = false;
  @override
  Future<List<TsuLinkDevice>> devices() async => const [];
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Nguon implements TsuManifestSource {
  _Nguon(this.tra);
  final Future<TsuSignedManifest> Function() tra;
  @override
  Future<TsuSignedManifest> fetch() => tra();
}

String _b64(List<int> b) => base64Url.encode(b).replaceAll('=', '');

void main() {
  late SimpleKeyPair cap;
  late Map<String, String> khoa;
  setUpAll(() async {
    cap = await DartEd25519().newKeyPair();
    khoa = {'thu': _b64((await cap.extractPublicKey()).bytes)};
  });

  Future<TsuSignedManifest> banKe(Map<String, Object?> kenh) async {
    final t = DateTime.now().millisecondsSinceEpoch ~/ 1000 - 60;
    final p = Uint8List.fromList(
      utf8.encode(
        jsonEncode({
          'v': 1,
          'issued_at': t,
          'expires_at': t + 86400,
          'products': {
            'qulythuchi': {'channels': kenh},
          },
        }),
      ),
    );
    final h = _b64(utf8.encode('{"alg":"EdDSA","kid":"thu"}'));
    final s = await DartEd25519().sign(ascii.encode('$h.${_b64(p)}'), keyPair: cap);
    return (payload: p, signature: '$h..${_b64(s.bytes)}');
  }

  TsuUpdateGate cong(Future<TsuSignedManifest> Function() tra) => TsuUpdateGate(
    product: 'qulythuchi',
    channel: manifestChannel(DistChannel.direct),
    platform: 'windows',
    version: appVersion,
    store: InMemoryKeyValueStore(),
    source: _Nguon(tra),
    keys: khoa,
  );

  Map<String, Object?> kenhMoi([Map<String, Object?> them = const {}]) => {
    'github': {'latest': '99.12.3199', ...them},
  };

  /// Mở app đã có tài khoản, đã mở khoá, chờ cổng kiểm xong.
  Future<AppServices> moApp(
    WidgetTester t,
    TsuUpdateGate g, {
    NotificationBridge bridge = const NoopNotificationBridge(),
    QuickLinksListener? quickLinks,
    Map<String, Object> prefs = const {'locale': 'vi'},
  }) async {
    final s = makeServices((await t.runAsync(testSodium))!);
    s.vault.createAccount(testPassword);
    await pumpApp(t, s, updateGate: g, bridge: bridge, quickLinks: quickLinks, prefs: prefs);
    await t.runAsync(g.check);
    await t.pumpAndSettle();
    return s;
  }

  test('phiên bản của app đúng khuôn nên cổng có hiệu lực', () {
    expect(cong(() async => throw const SocketException('x')).isActive, isTrue);
  });

  test('kênh dựng khớp tên kênh trong bản kê, trang tải qua danh sách trắng', () {
    expect(DistChannel.values.map(manifestChannel), ['play', 'appstore', 'github']);
    expect(const TsuLinkPolicy().check(downloadPage), isNotNull);
  });

  testWidgets('có bản mới, chưa dưới mức tối thiểu: vẫn khoá, đúng hai nút, không có nút bỏ qua', (t) async {
    final m = (await t.runAsync(() => banKe(kenhMoi({'min': '26.1.0101'}))))!;
    await moApp(t, cong(() async => m));
    expect(find.text('Cần cập nhật ứng dụng'), findsOneWidget);
    expect(find.textContaining('Đã có phiên bản 99.12.3199'), findsOneWidget);
    expect(
      t.widgetList<TsuButton>(find.byType(TsuButton)).map((b) => (b.child as Text).data),
      unorderedEquals(['Cập nhật ngay', 'Xuất dữ liệu']),
    );
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.text('Cần cập nhật ứng dụng'), findsOneWidget);
  });

  test('huy hiệu bản cũ: 0 không có, 1 vàng, từ 2 đỏ, thiếu recent thì vàng', () async {
    Future<int> dem(List<String>? recent, String latest) async {
      final m = await banKe({
        'github': {'latest': latest, 'recent': ?recent},
      });
      final g = cong(() async => m);
      await g.check();
      return g.soBanCham;
    }

    expect(await dem(['26.1.0101'], '26.1.0101'), 0);
    expect(await dem(['99.12.3101', '26.1.0101'], '99.12.3101'), 1);
    expect(await dem(['99.12.3199', '99.12.3101'], '99.12.3199'), 2);
    expect(await dem(null, '99.12.3199'), 1);
  });

  testWidgets('gói ký bằng khoá khác, không đọc được chữ ký: khoá; đúng khoá thì không', (t) async {
    final khoaDung = 'ab' * 32;
    final m = (await t.runAsync(() => banKe(const {})))!;
    TsuUpdateGate goi(Future<List<String>> Function() doc) => TsuUpdateGate(
      product: 'qulythuchi',
      channel: 'github',
      platform: 'android',
      version: appVersion,
      store: InMemoryKeyValueStore(),
      source: _Nguon(() async => m),
      keys: khoa,
      officialCerts: khoaDung,
      readSigners: doc,
    );
    final dung = goi(() async => [khoaDung]);
    await t.runAsync(dung.check);
    expect(dung.isLocked, isFalse);
    final hong = goi(() async => throw Exception());
    await t.runAsync(hong.check);
    expect(hong.isUnofficial, isTrue);

    await moApp(t, goi(() async => ['cd' * 32]));
    expect(find.text('Phiên bản không chính thức'), findsOneWidget);
    expect(
      t.widgetList<TsuButton>(find.byType(TsuButton)).map((b) => (b.child as Text).data),
      unorderedEquals(['Tải bản chính thức', 'Xuất dữ liệu']),
    );
  });

  testWidgets('hộp thoại khoá có logo kèm huy hiệu bản cũ', (t) async {
    final m = (await t.runAsync(() => banKe(kenhMoi())))!;
    await moApp(t, cong(() async => m));
    expect(t.widget<TsuUpdateBadge>(find.byType(TsuUpdateBadge)).soBanCham, 1);
  });

  testWidgets('nút Cập nhật ngay hỏi xác nhận rồi mới mở trang tải', (t) async {
    final m = (await t.runAsync(() => banKe(kenhMoi())))!;
    await moApp(t, cong(() async => m));
    await t.tap(find.text('Cập nhật ngay'));
    await t.pumpAndSettle();
    expect(find.textContaining('qulythuchi.tsumind.com'), findsWidgets);
  });

  testWidgets('bản cài từ Google Play: nút Cập nhật ngay mở Google Play, không mở trang tải APK', (t) async {
    final m = (await t.runAsync(
      () => banKe({
        'play': {'latest': '99.12.3199'},
      }),
    ))!;
    await moApp(
      t,
      TsuUpdateGate(
        product: 'qulythuchi',
        channel: manifestChannel(DistChannel.play),
        platform: 'android',
        version: appVersion,
        store: InMemoryKeyValueStore(),
        source: _Nguon(() async => m),
        keys: khoa,
      ),
    );
    await t.tap(find.text('Cập nhật ngay'));
    await t.pumpAndSettle();
    expect(find.textContaining('play.google.com'), findsWidgets);
    expect(find.textContaining('qulythuchi.tsumind.com'), findsNothing);
  });

  test('mã app mở trên Google Play khớp cấu hình Android', () {
    final gradle = File('android/app/build.gradle.kts').readAsStringSync();
    expect(gradle, contains('applicationId = "$androidAppId"'));
  });

  testWidgets('nút Xuất dữ liệu mở được hộp thoại mật khẩu trên lớp khoá', (t) async {
    final m = (await t.runAsync(() => banKe(kenhMoi())))!;
    await moApp(t, cong(() async => m));
    await t.tap(find.text('Xuất dữ liệu'));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await t.pumpAndSettle();
    expect(find.text('Mật khẩu sao lưu').hitTestable(), findsWidgets);
    // Quay lại chỉ đóng hộp thoại mật khẩu, app vẫn khoá.
    expect(await t.binding.handlePopRoute(), isTrue);
    await t.pumpAndSettle();
    expect(find.text('Mật khẩu sao lưu'), findsNothing);
    expect(find.text('Cần cập nhật ứng dụng'), findsOneWidget);
  });

  testWidgets('app đang khoá PIN: hiện màn khoá, không lộ nút Xuất dữ liệu; mở khoá xong thì phủ', (t) async {
    final m = (await t.runAsync(() => banKe(kenhMoi())))!;
    final s = await moApp(t, cong(() async => m));
    ProviderScope.containerOf(t.element(find.byType(QulyApp))).read(sessionProvider.notifier).lock();
    await t.pumpAndSettle();
    expect(s.vault.isUnlocked, isFalse);
    expect(find.text('Xuất dữ liệu'), findsNothing);
    await s.vault.unlockWithPassword(testPassword);
    ProviderScope.containerOf(t.element(find.byType(QulyApp))).invalidate(sessionProvider);
    await t.pumpAndSettle();
    expect(find.text('Xuất dữ liệu').hitTestable(), findsOneWidget);
  });

  testWidgets('đang khoá: liên kết ghi nhanh không mở gì, thông báo ngân hàng nằm yên trong hàng chờ', (t) async {
    var tra = (await t.runAsync(() => banKe(kenhMoi())))!;
    final g = cong(() async => tra);
    final cau = _CauDem();
    late void Function(String) ghiNhanh;
    await moApp(
      t,
      g,
      bridge: cau,
      quickLinks: (f) {
        ghiNhanh = f;
        return null;
      },
      prefs: const {'locale': 'vi', 'autoImport.notifications': true},
    );
    expect(g.isLocked, isTrue);
    final c = ProviderScope.containerOf(t.element(find.byType(QulyApp)));
    final truoc = cau.lan;
    ghiNhanh('scan');
    await c.read(autoImportProvider.notifier).pull();
    await t.pumpAndSettle();
    expect(c.read(pendingQuickEntryProvider), isNull);
    expect(cau.lan, truoc);
    // Yêu cầu đã chờ sẵn từ trước khi khoá cũng không được mở.
    c.read(pendingQuickEntryProvider.notifier).request('scan');
    await t.pumpAndSettle();
    expect(c.read(pendingQuickEntryProvider), 'scan');
    c.read(pendingQuickEntryProvider.notifier).take();

    // Máy chủ hạ bản: mở khoá thì tự lấy hàng chờ.
    tra = (await t.runAsync(() => banKe(const {})))!;
    await t.runAsync(g.check);
    await t.pumpAndSettle();
    expect(g.isLocked, isFalse);
    expect(cau.lan, greaterThan(truoc));
  });

  /// Xuống nền (mở trình duyệt tải bản mới) rồi quay lại.
  Future<void> xuongNenRoiQuayLai(WidgetTester t) async {
    for (final s in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      t.binding.handleAppLifecycleStateChanged(s);
    }
    await t.pump();
    await t.pump(const Duration(milliseconds: 50));
  }

  testWidgets('đang mở Đồng bộ thiết bị thì khoá: đóng cổng, quay lại từ nền cũng không mở; mở khoá thì mở lại', (
    t,
  ) async {
    var tra = (await t.runAsync(() => banKe(const {})))!;
    final g = cong(() async => tra);
    final link = _CongLink();
    await moApp(t, g);
    t
        .state<NavigatorState>(find.byType(Navigator).first)
        .push(
          MaterialPageRoute<void>(
            builder: (_) => ReleaseWhenLocked(builder: (_) => TsuLinkSyncScreen(controller: link)),
          ),
        )
        .ignore();
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(link.mo, isTrue);

    tra = (await t.runAsync(() => banKe(kenhMoi())))!;
    await t.runAsync(g.check);
    await t.pump();
    expect(link.mo, isFalse);
    await xuongNenRoiQuayLai(t);
    expect(link.mo, isFalse);

    tra = (await t.runAsync(() => banKe(const {})))!;
    await t.runAsync(g.check);
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(link.mo, isTrue);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('mất mạng: dùng app bình thường', (t) async {
    await moApp(t, cong(() async => throw const SocketException('x')));
    expect(find.text('Cần cập nhật ứng dụng'), findsNothing);
  });
}
