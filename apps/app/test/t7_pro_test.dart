import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:qulythuchi/l10n/app_localizations.dart';
import 'package:qulythuchi/pro/channel.dart';
import 'package:qulythuchi/pro/license_keys.dart';
import 'package:qulythuchi/pro/pro_controller.dart';
import 'package:qulythuchi/pro/purchases.dart';
import 'package:qulythuchi/state/providers.dart';
import 'package:qulythuchi/state/settings.dart';
import 'package:qulythuchi/ui/pro/pro_page.dart';
import 'package:qulythuchi/ui/pro/pro_prompts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tsumind_ui/tsumind_ui.dart';

import 'helpers.dart';

/// T7 app (ADR-0008, ADR-0025 - Pro trên thiết bị, không tài khoản): PRODUCT_POLICY 7.5 (nguyên văn), 7.6 (6 test bắt
/// buộc), `.tsulic` ký thật bằng khoá thử, Play Billing ⇒ `activeNow`, kênh phát hành (bản Play không dẫn ra web).

// ------------------------------------------------------------------ Khung test

/// Quyền lợi giả cho test lời nhắc: đặt thẳng [TsuProStatus] rồi "làm mới xong".
class FakePro extends ProController {
  @override
  ProState build() => const ProState();

  void emit(TsuProStatus s) => state = ProState(status: s, checks: state.checks + 1);
}

/// Cửa hàng giả: ghi lại mọi lượt mua (để chứng minh bản Play đi IAP, không ra web).
class FakeStore implements StorePurchases {
  FakeStore({this.owns = false});
  bool owns;
  final bought = <String>[];
  void Function(String productId)? onCompleted;
  Map<String, String> price = {
    PlayIds.pro: '499.000 ₫',
    'ung_ho_20k': '20.000 ₫',
    'ung_ho_50k': '50.000 ₫',
    'ung_ho_100k': '100.000 ₫',
    'ung_ho_200k': '200.000 ₫',
  };
  @override
  Future<Map<String, String>> prices() async => price;
  @override
  Future<PurchaseOutcome> buy(String productId) async {
    bought.add(productId);
    return PurchaseOutcome.pending;
  }

  @override
  void start(void Function(String productId) onCompleted) => this.onCompleted = onCompleted;

  @override
  Future<bool> ownsPro() async => owns;
}

final class Clock {
  Clock(this.now);
  DateTime now;
  DateTime call() => now;
}

typedef Host = ({FakePro pro, InMemoryKeyValueStore store, FakeStore shop});

Future<Host> pumpHost(
  WidgetTester tester,
  Clock clock, {
  DistChannel channel = DistChannel.direct,
  Locale? locale,
}) async {
  final store = InMemoryKeyValueStore();
  final shop = FakeStore();
  late FakePro pro;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        tsuStoreProvider.overrideWithValue(store),
        proClockProvider.overrideWithValue(clock.call),
        proPromptsEnabledProvider.overrideWithValue(true),
        distChannelProvider.overrideWithValue(channel),
        storePurchasesProvider.overrideWithValue(shop),
        proProvider.overrideWith(() => pro = FakePro()),
      ],
      child: MaterialApp(
        locale: locale ?? const Locale('vi'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          // ignore: deprecated_member_use
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          // ignore: deprecated_member_use
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ProPromptHost(child: Scaffold(body: Text('màn chính'))),
      ),
    ),
  );
  await tester.pump();
  return (pro: pro, store: store, shop: shop);
}

const reminderTitle = 'Gia hạn TsuMIND Pro'; // chuỗi của gói tsumind_ui
const expiredTitle = 'TsuMIND Pro đã hết hạn'; // chuỗi của gói tsumind_ui

Future<void> emit(WidgetTester tester, Host h, TsuProStatus s) async {
  h.pro.emit(s);
  await tester.pumpAndSettle();
}

Future<void> close(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

// ------------------------------------------------------------------ `.tsulic` thử (KHÔNG phải khoá thật)

const testKid = 'tsu-lic-2026';
final _ed = Ed25519();
// Hạt giống cố định chỉ cho test - khoá này không bao giờ ghim vào app (license_keys.dart).
final _seed = List<int>.generate(32, (i) => i + 1);
final _otherSeed = List<int>.generate(32, (i) => 200 - i);

Future<List<int>> testPublicKey([List<int>? seed]) async {
  final kp = await _ed.newKeyPairFromSeed(seed ?? _seed);
  return (await kp.extractPublicKey()).bytes;
}

String _b64(List<int> b) => base64Url.encode(b).replaceAll('=', '');

/// Ký `.tsulic` theo PRODUCT_POLICY 7.4: JSON chuẩn hoá (khoá sắp xếp, không khoảng trắng), chữ ký trên byte payload.
Future<String> signLicense({
  String product = 'qulythuchi',
  String kind = 'pro',
  DateTime? proUntil,
  required DateTime issuedAt,
  String licId = 'AAAAAAAAAAAAAAAAAAAAAA',
  List<int>? seed,
  String kid = testKid,
}) async {
  int secs(DateTime t) => t.millisecondsSinceEpoch ~/ 1000;
  final payload = SplayTreeMap<String, Object>.from({
    'v': 1,
    'product': product,
    'kind': kind,
    'pro_until': proUntil == null ? 0 : secs(proUntil),
    'issued_at': secs(issuedAt),
    'lic_id': licId,
  });
  final bytes = Uint8List.fromList(utf8.encode(jsonEncode(payload)));
  final kp = await _ed.newKeyPairFromSeed(seed ?? _seed);
  final sig = await _ed.sign(bytes, keyPair: kp);
  return '${_b64(bytes)}.${_b64(sig.bytes)}.$kid';
}

/// Bộ điều khiển Pro THẬT trong ProviderContainer (khoá thử, cửa hàng giả tuỳ chọn).
Future<ProviderContainer> proContainer({
  Map<String, List<int>>? keys,
  StorePurchases? store,
  Map<String, Object> prefs = const {},
  DateTime? now,
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final sp = await SharedPreferences.getInstance();
  final services = makeServices(await testSodium());
  final c = ProviderContainer(
    overrides: [
      servicesProvider.overrideWithValue(services),
      sharedPreferencesProvider.overrideWithValue(sp),
      licensePublicKeysProvider.overrideWithValue(keys ?? {testKid: await testPublicKey()}),
      storePurchasesProvider.overrideWithValue(store),
      if (now != null) proClockProvider.overrideWithValue(() => now),
    ],
  );
  addTearDown(c.dispose);
  c.read(proProvider);
  await c.read(proProvider.notifier).refresh();
  return c;
}

/// Lấy đoạn nguyên văn trong PRODUCT_POLICY.md (gộp xuống dòng + thụt lề thành một dấu cách).
String policyQuote(String after) {
  final md = File('../../.standards/docs/PRODUCT_POLICY.md').readAsStringSync();
  final start = md.indexOf(after);
  expect(start, greaterThanOrEqualTo(0), reason: 'không thấy "$after" trong PRODUCT_POLICY.md');
  final from = start + after.length;
  final end = md.indexOf('"', from);
  const policyBrand =
      'TsuDEV'; // TMNC-EXCEPTION: nguyên văn bộ quy ước v10.7.0 chưa đổi tên; app hiển thị TsuMIND (TM7)
  return md.substring(from, end).replaceAll(RegExp(r'\s*\n\s*(- )?'), ' ').trim().replaceAll(policyBrand, 'TsuMIND');
}

void main() {
  // ---------------------------------------------------------------- 7.5 nguyên văn

  group('PRODUCT_POLICY 7.5 - điều khoản nguyên văn', () {
    test('vi và en khớp từng chữ với .standards (thay {giá}/{price})', () {
      final vi = lookupAppLocalizations(const Locale('vi'));
      final en = lookupAppLocalizations(const Locale('en'));
      expect(vi.proTerms('{giá}'), policyQuote('nguyên văn (vi): "'));
      expect(en.proTerms('{price}'), policyQuote('(en): "'));
    });

    test('không còn gói tháng / "tự gia hạn" / "huỷ bất cứ lúc nào" trong chuỗi và mã', () {
      for (final f in ['lib/l10n/app_vi.arb', 'lib/l10n/app_en.arb']) {
        final arb = (jsonDecode(File(f).readAsStringSync()) as Map).cast<String, Object?>();
        final t = [
          for (final e in arb.entries)
            if (e.key.startsWith('pro') || e.key.startsWith('donate')) e.value,
        ].join('\n').toLowerCase();
        for (final bad in [
          '49.000',
          '/tháng',
          'thang',
          'per month',
          'monthly',
          'cancel anytime',
          'huỷ bất cứ',
          'hủy bất cứ',
        ]) {
          expect(t.contains(bad), isFalse, reason: '$f chứa "$bad"');
        }
        expect(RegExp(r'(?<!không )tự gia hạn').hasMatch(t), isFalse, reason: f);
        expect(RegExp(r'(?<!not )renews? automatically').hasMatch(t), isFalse, reason: f);
      }
      expect(PlayIds.all, {
        'tsudev_pro', // TMNC-EXCEPTION: ID sản phẩm Play
        'ung_ho_20k',
        'ung_ho_50k',
        'ung_ho_100k',
        'ung_ho_200k',
      });
      expect(PlayIds.proBasePlan, 'nam');
    });
  });

  // ---------------------------------------------------------------- 7.6 - 6 test bắt buộc

  group('PRODUCT_POLICY 7.6 - nhắc gia hạn + báo hết kỳ (tsumind_ui ProRenewal*)', () {
    final t0 = DateTime.utc(2026, 11, 20, 3);

    testWidgets('1. còn 8 ngày ⇒ không nhắc', (tester) async {
      final clock = Clock(t0);
      final h = await pumpHost(tester, clock);
      await emit(tester, h, TsuProStatus(proUntil: t0.add(const Duration(days: 8))));
      expect(find.text(reminderTitle), findsNothing);
    });

    testWidgets('2. còn 7 ngày ⇒ nhắc, nội dung nguyên văn, ngày DD/MM/YYYY', (tester) async {
      final clock = Clock(t0);
      final h = await pumpHost(tester, clock);
      final until = t0.add(const Duration(days: 7));
      await emit(tester, h, TsuProStatus(proUntil: until));
      expect(find.text(reminderTitle), findsOneWidget);
      expect(
        find.text(
          ProRenewalStrings.reminderVi.body(days: 7, date: formatProRenewalDate(until.toLocal(), const Locale('vi'))),
        ),
        findsOneWidget,
      );
      expect(find.text('Gia hạn'), findsOneWidget);
      await close(tester, 'Để sau');
      expect(find.text(reminderTitle), findsNothing);
    });

    testWidgets('3. mở app 2 lần trong 7 ngày cuối ⇒ nhắc 2 lần; quay lại sau < 30 phút ⇒ không nhắc lại', (
      tester,
    ) async {
      final clock = Clock(t0);
      final h = await pumpHost(tester, clock);
      final until = t0.add(const Duration(days: 5));
      final renewal = ProviderScope.containerOf(tester.element(find.text('màn chính')))
          .read(proRenewalControllerProvider);
      await emit(tester, h, TsuProStatus(proUntil: until));
      expect(find.text(reminderTitle), findsOneWidget);
      await close(tester, 'Để sau');

      // Quay lại sau 10 phút ở nền: cùng lần mở ⇒ không nhắc.
      renewal.handleAppLifecycleState(AppLifecycleState.paused);
      clock.now = clock.now.add(const Duration(minutes: 10));
      renewal.handleAppLifecycleState(AppLifecycleState.resumed);
      await emit(tester, h, TsuProStatus(proUntil: until));
      expect(find.text(reminderTitle), findsNothing);

      // Quay lại sau 31 phút ⇒ lần mở mới ⇒ nhắc lần 2.
      renewal.handleAppLifecycleState(AppLifecycleState.paused);
      clock.now = clock.now.add(const Duration(minutes: 31));
      renewal.handleAppLifecycleState(AppLifecycleState.resumed);
      await emit(tester, h, TsuProStatus(proUntil: until));
      expect(find.text(reminderTitle), findsOneWidget);
    });

    testWidgets('4. hết hạn ⇒ báo hết kỳ đúng một lần (kèm ngày xoá = pro_until + 90 ngày); mở lại ⇒ không báo', (
      tester,
    ) async {
      final clock = Clock(t0);
      final h = await pumpHost(tester, clock);
      final until = t0.add(const Duration(days: 20));
      await emit(tester, h, TsuProStatus(proUntil: until)); // thiết bị thấy Pro còn hạn
      expect(find.byType(AlertDialog), findsNothing);

      clock.now = until.add(const Duration(hours: 1));
      await emit(tester, h, TsuProStatus(proUntil: until));
      expect(find.text(expiredTitle), findsOneWidget);
      final del = formatProRenewalDate(until.add(const Duration(days: 90)).toLocal(), const Locale('vi'));
      expect(find.text(ProRenewalStrings.expiredVi.body(date: del)), findsOneWidget);
      expect(h.store.snapshot[ProRenewalPolicy.notifiedUntilKey], '${until.millisecondsSinceEpoch ~/ 1000}');
      await close(tester, 'Đóng');

      await emit(tester, h, TsuProStatus(proUntil: until));
      expect(find.text(expiredTitle), findsNothing);
    });

    testWidgets('5. gia hạn (.tsulic mới, pro_until xa hơn) ⇒ thôi nhắc; lần hết kỳ sau báo lại', (tester) async {
      final clock = Clock(t0);
      final h = await pumpHost(tester, clock);
      final renewal = ProviderScope.containerOf(tester.element(find.text('màn chính')))
          .read(proRenewalControllerProvider);
      final first = t0.add(const Duration(days: 3));
      await emit(tester, h, TsuProStatus(proUntil: first));
      expect(find.text(reminderTitle), findsOneWidget);
      await close(tester, 'Để sau');

      // Gia hạn trên web: .tsulic mới cộng 1 năm ⇒ lần mở sau không nhắc.
      final second = first.add(const Duration(days: 365));
      renewal.handleAppLifecycleState(AppLifecycleState.paused);
      clock.now = clock.now.add(const Duration(hours: 2));
      renewal.handleAppLifecycleState(AppLifecycleState.resumed);
      await emit(tester, h, TsuProStatus(proUntil: second));
      expect(find.byType(AlertDialog), findsNothing);

      // Kỳ mới cũng hết ⇒ báo hết kỳ lại (khoá theo từng giá trị pro_until).
      clock.now = second.add(const Duration(days: 1));
      await emit(tester, h, TsuProStatus(proUntil: second));
      expect(find.text(expiredTitle), findsOneWidget);
    });

    testWidgets('6. Pro từ cửa hàng không có ngày hết hạn (Play) ⇒ không nhắc, không lỗi', (tester) async {
      final clock = Clock(t0);
      final h = await pumpHost(tester, clock, channel: DistChannel.play);
      await emit(tester, h, const TsuProStatus.activeNow());
      expect(find.byType(AlertDialog), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('bản Play: "Gia hạn" mở Play Billing gói PlayIds.pro - không ra web', (tester) async {
      final clock = Clock(t0);
      final h = await pumpHost(tester, clock, channel: DistChannel.play);
      await emit(tester, h, TsuProStatus(proUntil: t0.add(const Duration(days: 2))));
      await close(tester, 'Gia hạn');
      expect(h.shop.bought, [PlayIds.pro]);
    });

    testWidgets('tiếng Anh: nội dung nguyên văn en', (tester) async {
      final clock = Clock(t0);
      final h = await pumpHost(tester, clock, locale: const Locale('en'));
      await emit(tester, h, TsuProStatus(proUntil: t0.add(const Duration(days: 1))));
      expect(find.text('Renew TsuMIND Pro'), findsOneWidget);
      expect(find.text('Later'), findsOneWidget);
    });
  });

  // ---------------------------------------------------------------- Pro trên thiết bị (ADR-0008, HD-0012)

  group('.tsulic (PRODUCT_POLICY 7.4) qua ProController thật', () {
    final now = DateTime.utc(2026, 12, 5, 3);

    test(
      'giấy phép hợp lệ ⇒ Pro tới pro_until, lưu ở tsu.licenses, huy hiệu Pro; mở lại vẫn còn (kiểm lại chữ ký)',
      () async {
        final c = await proContainer(now: now);
        expect(c.read(proProvider).isPro(now), isFalse);
        final until = now.add(const Duration(days: 365));
        final lic = await c.read(proProvider.notifier).importLicense(await signLicense(proUntil: until, issuedAt: now));
        expect(lic.product, 'qulythuchi');
        final s = c.read(proProvider);
        expect(s.isPro(now), isTrue);
        expect(s.status.proUntil, until.subtract(Duration(microseconds: until.microsecond)));
        expect(s.badge(now), TsuBadgeKind.pro);
        final saved = c.read(sharedPreferencesProvider).getString(TsuLicenseStore.storageKey);
        expect(saved, isNotNull);

        // "Mở app" lần sau: container mới cùng kho cài đặt.
        final c2 = await proContainer(now: now, prefs: {TsuLicenseStore.storageKey: saved!});
        expect(c2.read(proProvider).isPro(now), isTrue);
      },
    );

    for (final (name, make) in <(String, Future<String> Function(DateTime))>[
      ('ký bằng khoá khác', (t) => signLicense(proUntil: t, issuedAt: t, seed: _otherSeed)),
      ('sản phẩm khác', (t) => signLicense(proUntil: t, issuedAt: t, product: 'tsufiles')),
      ('kid lạ', (t) => signLicense(proUntil: t, issuedAt: t, kid: 'tsu-lic-2099')),
    ]) {
      test('từ chối: $name ⇒ TsuLicenseException, không Pro, không lưu gì', () async {
        final c = await proContainer(now: now);
        final text = await make(now.add(const Duration(days: 30)));
        await expectLater(c.read(proProvider.notifier).importLicense(text), throwsA(isA<TsuLicenseException>()));
        expect(c.read(proProvider).isPro(now), isFalse);
        expect(c.read(sharedPreferencesProvider).getString(TsuLicenseStore.storageKey), isNull);
      });
    }

    test('chuỗi dán quá 8 KiB ⇒ từ chối trước khi kiểm', () async {
      final c = await proContainer(now: now);
      await expectLater(
        c.read(proProvider.notifier).importLicense('a' * (licenseMaxInput + 1)),
        throwsA(isA<TsuLicenseException>()),
      );
    });

    test('bản dựng chưa có khoá công khai thật ⇒ không nhận .tsulic (StateError), app vẫn chạy miễn phí', () async {
      final c = await proContainer(keys: const {}, now: now);
      expect(c.read(licenseStoreProvider), isNull);
      await expectLater(
        c.read(proProvider.notifier).importLicense(await signLicense(proUntil: now, issuedAt: now)),
        throwsA(isA<StateError>()),
      );
      expect(c.read(proProvider).isPro(now), isFalse);
    });

    test('khoá công khai ghim trong mã KHÔNG phải khoá mẫu của bộ quy ước (vectors.json)', () {
      final vectors = File('../../.standards/templates/tsulic/vectors.json');
      if (!vectors.existsSync()) return;
      final text = vectors.readAsStringSync();
      for (final k in licensePublicKeysB64.values) {
        expect(text.contains(k), isFalse, reason: 'khoá mẫu bị ghim vào app');
      }
    });
  });

  group('Cửa hàng trên thiết bị (Play Billing, không máy chủ)', () {
    final now = DateTime.utc(2026, 12, 5, 3);

    test('Play còn gói PlayIds.pro ⇒ Pro activeNow (không ngày hết hạn ⇒ không nhắc gia hạn)', () async {
      final c = await proContainer(store: FakeStore(owns: true), now: now);
      final s = c.read(proProvider);
      expect(s.isPro(now), isTrue);
      expect(s.status.proUntil, isNull);
    });

    test('Play không còn gói ⇒ miễn phí; đã ủng hộ qua Play ⇒ huy hiệu Ủng hộ (nhớ cục bộ)', () async {
      final shop = FakeStore();
      final c = await proContainer(store: shop, now: now);
      expect(c.read(proProvider).badge(now), TsuBadgeKind.none);
      shop.onCompleted!('ung_ho_50k');
      await pumpEventQueue();
      expect(c.read(sharedPreferencesProvider).getBool(storeDonorKey), isTrue);
      expect(c.read(proProvider).badge(now), TsuBadgeKind.donor);
      expect(c.read(proProvider).isPro(now), isFalse);
    });

    test('ẩn huy hiệu (PRODUCT_POLICY 4.1) ⇒ badge none, vẫn Pro; lựa chọn lưu cục bộ', () async {
      final c = await proContainer(store: FakeStore(owns: true), now: now);
      await c.read(proProvider.notifier).setBadgeDisplay(TsuBadgeKind.none);
      expect(c.read(proProvider).badge(now), TsuBadgeKind.none);
      expect(c.read(proProvider).isPro(now), isTrue);
      expect(c.read(sharedPreferencesProvider).getString(proBadgeDisplayKey), 'none');
    });

    test('mua qua cửa hàng: đi Play Billing, không cần tài khoản', () async {
      final shop = FakeStore();
      final c = await proContainer(store: shop, now: now);
      expect(await c.read(proProvider.notifier).buy(PlayIds.pro), PurchaseOutcome.pending);
      expect(shop.bought, [PlayIds.pro]);
    });
  });

  group('Kênh phát hành', () {
    test('mặc định an toàn: Android ⇒ Play, iOS ⇒ App Store, web/desktop ⇒ ngoài cửa hàng; cờ thắng mặc định', () {
      expect(DistChannel.resolve(raw: '', web: false, platform: TargetPlatform.android), DistChannel.play);
      expect(DistChannel.resolve(raw: '', web: false, platform: TargetPlatform.iOS), DistChannel.appStore);
      expect(DistChannel.resolve(raw: '', web: true, platform: TargetPlatform.android), DistChannel.direct);
      expect(DistChannel.resolve(raw: '', web: false, platform: TargetPlatform.linux), DistChannel.direct);
      expect(DistChannel.resolve(raw: 'direct', web: false, platform: TargetPlatform.android), DistChannel.direct);
      expect(DistChannel.resolve(raw: 'play', web: false, platform: TargetPlatform.windows), DistChannel.play);
    });
  });

  group('Màn Pro / Ủng hộ (PRODUCT_POLICY 3.3, 4.3, 7.5)', () {
    Future<FakeStore> openPro(
      WidgetTester tester,
      DistChannel channel,
      Size size, {
      Map<String, List<int>> keys = const {
        testKid: [1],
      },
    }) async {
      await setSurface(tester, size);
      final sodium = await tester.runAsync(testSodium);
      final pub = await tester.runAsync(testPublicKey);
      final services = makeServices(sodium!);
      services.vault.createAccount(testPassword);
      final shop = FakeStore();
      await pumpApp(
        tester,
        services,
        extra: [
          distChannelProvider.overrideWithValue(channel),
          storePurchasesProvider.overrideWithValue(channel == DistChannel.play ? shop : null),
          licensePublicKeysProvider.overrideWithValue(keys.isEmpty ? const {} : {testKid: pub!}),
        ],
      );
      GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/more/pro');
      await settle(tester);
      expect(find.byType(ProPage), findsOneWidget);
      expect(tester.takeException(), isNull);
      return shop;
    }

    for (final (name, size) in [('điện thoại', Size(390, 844)), ('máy tính', Size(1280, 800))]) {
      testWidgets('ngoài cửa hàng: 490.000 ₫, điều khoản TRƯỚC nút mua, nhập .tsulic, Ủng hộ web ($name)', (
        tester,
      ) async {
        await openPro(tester, DistChannel.direct, size);
        final terms = find.byKey(const ValueKey('pro-terms'));
        final buy = find.byKey(const ValueKey('pro-buy'));
        expect(terms, findsOneWidget);
        // Bộ định dạng tiền dùng dấu cách không ngắt trước "₫".
        expect(
          (tester.widget(terms) as Text).data!.replaceAll(' ', ' '),
          startsWith('TsuMIND Pro 490.000 ₫ cho 1 năm, KHÔNG tự gia hạn.'),
        );
        expect(tester.getTopLeft(terms).dy, lessThan(tester.getTopLeft(buy).dy));
        await scrollTo(tester, find.byKey(const Key('license.paste')));
        expect(find.byKey(const Key('license.file')), findsOneWidget);
        await scrollTo(tester, find.byKey(const ValueKey('donate-web')));
        expect(find.byKey(const ValueKey('donate-web')), findsOneWidget);
      });
    }

    testWidgets('ngoài cửa hàng, chưa có khoá công khai thật: KHÔNG bán Pro trên web, báo chưa nhận .tsulic', (
      tester,
    ) async {
      await openPro(tester, DistChannel.direct, const Size(390, 844), keys: const {});
      expect(find.byKey(const ValueKey('pro-buy')), findsNothing);
      expect(find.byKey(const Key('license.paste')), findsNothing);
      expect(find.textContaining('chưa nhận giấy phép .tsulic'), findsWidgets);
    });

    testWidgets('dán .tsulic hợp lệ ⇒ trạng thái Pro còn hạn', (tester) async {
      await openPro(tester, DistChannel.direct, const Size(390, 844));
      final text = await tester.runAsync(
        () => signLicense(proUntil: DateTime.now().add(const Duration(days: 300)), issuedAt: DateTime.now()),
      );
      await scrollTo(tester, find.byKey(const Key('license.paste')));
      await tester.tap(find.byKey(const Key('license.paste')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('license.paste.field')), text!);
      await tester.tap(find.byKey(const Key('license.paste.ok')));
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump();
      }
      // Huy hiệu Pro có hoạt ảnh lặp ⇒ không pumpAndSettle sau khi Pro bật.
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('Đã nhập giấy phép. Cảm ơn bạn!'), findsOneWidget);
      final c = ProviderScope.containerOf(tester.element(find.byType(ProPage)));
      expect(c.read(proProvider).isPro(DateTime.now()), isTrue);
      expect(c.read(proProvider).status.proUntil, isNotNull);
    });

    testWidgets('bản Play: giá cửa hàng, KHÔNG có liên kết web, KHÔNG nhập .tsulic; mua được ngay (không đăng nhập)', (
      tester,
    ) async {
      final shop = await openPro(tester, DistChannel.play, const Size(390, 844));
      final terms = find.byKey(const ValueKey('pro-terms'));
      expect((tester.widget(terms) as Text).data, startsWith('TsuMIND Pro 499.000 ₫ cho 1 năm'));
      expect(find.byKey(const ValueKey('donate-web')), findsNothing);
      expect(find.byKey(const Key('license-card')), findsNothing);
      await scrollTo(tester, find.byKey(const ValueKey('pro-buy')));
      await tester.tap(find.byKey(const ValueKey('pro-buy')));
      await tester.pump();
      expect(shop.bought, [PlayIds.pro]);
      await scrollTo(tester, find.byKey(const ValueKey('donate-ung_ho_200k')));
      expect(find.byKey(const ValueKey('donate-ung_ho_200k')), findsOneWidget);
    });

    testWidgets('bản App Store: không nút mua, không liên kết web, không mục Ủng hộ', (tester) async {
      await openPro(tester, DistChannel.appStore, const Size(390, 844));
      expect(find.byKey(const ValueKey('pro-buy')), findsNothing);
      expect(find.byKey(const ValueKey('pro-terms')), findsNothing);
      expect(find.byKey(const ValueKey('donate-web')), findsNothing);
      expect(find.text('Ủng hộ TsuMIND'), findsNothing);
    });
  });
}
