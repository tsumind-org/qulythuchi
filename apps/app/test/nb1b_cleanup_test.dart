import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qulythuchi/data/key_storage.dart';
import 'package:qulythuchi/data/record_store.dart';
import 'package:qulythuchi/domain/default_categories.dart';
import 'package:qulythuchi/state/legacy_cleanup.dart';
import 'package:qulythuchi/state/providers.dart';
import 'package:qulythuchi_core/qulythuchi_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

/// NB1b-2 (ADR-0025): bước dọn lần chạy đầu - phiếu rà soát `docs/security-reviews/20261205-nb1b-go-dong-bo-may-chu.md`
/// mục 4 ca 1-3.

/// Kho bí mật hỏng: mọi thao tác xoá ném lỗi (ca 3).
final class BrokenKeyStorage implements KeyStorage {
  bool broken = true;
  final values = <String, String>{};
  @override
  bool get supported => true;
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String value) async => values[key] = value;
  @override
  Future<void> delete(String key) async {
    if (broken) throw StateError('kho bí mật hỏng');
    values.remove(key);
  }
}

const legacyPrefs = <String, Object>{
  'tsu.entitlements.jws': 'jws-thu',
  'tsu.entitlements.jwks': '{}',
  'tsu.installation_id': 'abcdefghijklmnopqrstuv',
  'lastLoginProvider': 'google',
  'autoImport.email': true,
  'autoImport.emailWallet': 'w1',
  'tsu.pro_notice.last_shown': '1',
  'qt.pro.badge_display': 'both',
  'qt.pro.store_donor': true,
  // Không thuộc danh sách dọn - phải còn.
  'locale': 'vi',
  'tsu.licenses': '[]',
};

void seedMeta(RecordStore store) {
  for (final k in LegacyServerCleanup.metaKeys) {
    store.putMeta(k, Uint8List.fromList(utf8.encode('gia-tri-thu')));
  }
}

Future<SharedPreferences> prefsWith(Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

void main() {
  test('ca 1: ví chung cũ (khoá phiên bản 2) - dọn xong bản ghi vẫn giải mã, khoá còn, ghi thêm được', () async {
    final sodium = await testSodium();
    final services = makeServices(sodium);
    final c = ProviderContainer(overrides: [servicesProvider.overrideWithValue(services)]);
    addTearDown(c.dispose);
    c.read(sessionProvider.notifier).createAccount(testPassword, DefaultCategoryLocale.vi);
    c.read(sessionProvider.notifier).finishOnboarding();
    final ledger = c.read(ledgerProvider.notifier);
    final w = ledger.saveWallet(
      Wallet(id: ledger.newId(), name: 'Chi tiêu nhà', type: WalletType.cash, currency: Currency.vnd),
    );
    // Giả lập ví chung mình là người xem: khoá phiên bản 2 (khác khoá ví riêng), niêm phong bản ghi bằng nó.
    services.vault.installSharedKey(w.id, 2, sodium.crypto.secretBox.keygen());
    services.store.putSharedWallet(SharedWalletRow(walletId: w.id, role: 'viewer', keyVer: 2, localVer: 2));
    services.vault.setLocalKeyVersion(w.id, 2);
    // Như luồng chia sẻ thật: bản ghi ví được niêm phong lại bằng khoá phiên bản mới.
    ledger.saveWallet(Wallet(id: w.id, name: 'Chi tiêu nhà (chung)', type: w.type, currency: w.currency));
    Txn spend(int amount) => ledger.saveTxn(
      Txn(id: ledger.newId(), walletId: w.id, kind: TxnKind.expense, amount: amount, date: CivilDate(2026, 12, 5)),
    );
    final t = spend(45000);
    c.read(sessionProvider.notifier).lock();
    await c.read(sessionProvider.notifier).unlockWithPassword(testPassword);
    expect(c.read(ledgerProvider).skipped, 0);
    expect(c.read(ledgerProvider).txn(t.id)?.amount, 45000);

    seedMeta(services.store);
    await services.keyStorage.write('qt.sync.refresh', 'refresh-thu');
    final prefs = await prefsWith(legacyPrefs);

    expect(await LegacyServerCleanup.run(prefs: prefs, keys: services.keyStorage, store: services.store), isTrue);

    // Khoá ví chung vẫn còn trong CSDL; mở khoá lại từ đầu vẫn đọc được bản ghi.
    expect(services.store.sharedKeys(w.id).keys, contains(2));
    expect(services.store.sharedWallet(w.id), isNotNull);
    c.read(sessionProvider.notifier).lock();
    await c.read(sessionProvider.notifier).unlockWithPassword(testPassword);
    final data = c.read(ledgerProvider);
    expect(data.txn(t.id)?.amount, 45000);
    expect(data.skipped, 0);
    expect(data.wallet(w.id)?.name, 'Chi tiêu nhà (chung)');
    // Không còn máy chủ phân quyền: ví chung cũ là ví của máy này, ghi thêm được.
    final t2 = spend(12000);
    expect(c.read(ledgerProvider).txn(t2.id)?.amount, 12000);
  });

  test('ca 2: xoá refresh token, khoá cục bộ máy chủ, meta đồng bộ; giữ cài đặt khác + giấy phép; đặt cờ', () async {
    final services = makeServices(await testSodium());
    seedMeta(services.store);
    services.store.putMeta('khac', Uint8List.fromList([1]));
    services.store.putBlob(const BlobRow(id: 'anh-da-xoa', walletId: null, sealed: null, state: BlobState.deleting));
    await services.keyStorage.write('qt.sync.refresh', 'refresh-thu');
    await services.keyStorage.write('tsu.dpop.key', 'dpop-thu');
    await services.keyStorage.write('qt.db.key', 'khoa-csdl');
    final prefs = await prefsWith(legacyPrefs);

    expect(await LegacyServerCleanup.run(prefs: prefs, keys: services.keyStorage, store: services.store), isTrue);

    expect(await services.keyStorage.read('qt.sync.refresh'), isNull);
    expect(await services.keyStorage.read('tsu.dpop.key'), isNull);
    expect(await services.keyStorage.read('qt.db.key'), 'khoa-csdl');
    for (final k in [...LegacyServerCleanup.prefsKeys, ...LegacyServerCleanup.proPrefsKeys]) {
      expect(prefs.containsKey(k), isFalse, reason: k);
    }
    expect(prefs.containsKey('tsu.pro_notice.last_shown'), isFalse);
    expect(prefs.getString('locale'), 'vi');
    expect(prefs.getString('tsu.licenses'), '[]');
    for (final k in LegacyServerCleanup.metaKeys) {
      expect(services.store.getMeta(k), isNull, reason: k);
    }
    expect(services.store.getMeta('khac'), isNotNull);
    expect(services.store.blobState('anh-da-xoa'), isNull);
    expect(prefs.getBool(LegacyServerCleanup.doneFlag), isTrue);

    // Gọi lại vô hại (đã có cờ ⇒ không đụng gì).
    await services.keyStorage.write('qt.sync.refresh', 'moi');
    expect(await LegacyServerCleanup.run(prefs: prefs, keys: services.keyStorage, store: services.store), isTrue);
    expect(await services.keyStorage.read('qt.sync.refresh'), 'moi');
  });

  test('ADR-0028: máy đã có cờ NB1b vẫn được xoá khoá Pro cũ, giữ giấy phép', () async {
    final services = makeServices(await testSodium());
    final prefs = await prefsWith({...legacyPrefs, LegacyServerCleanup.doneFlag: true});
    expect(await LegacyServerCleanup.run(prefs: prefs, keys: services.keyStorage, store: services.store), isTrue);
    for (final k in LegacyServerCleanup.proPrefsKeys) {
      expect(prefs.containsKey(k), isFalse, reason: k);
    }
    expect(prefs.getString('tsu.licenses'), '[]');
    expect(prefs.getBool(LegacyServerCleanup.proDoneFlag), isTrue);
    // Phần NB1b không chạy lại.
    expect(prefs.containsKey('tsu.installation_id'), isTrue);
  });

  test('ca 3: kho bí mật ném lỗi ⇒ không ném ra ngoài, chưa đặt cờ, phần khác vẫn dọn; lần mở sau dọn nốt', () async {
    final store = makeServices(await testSodium()).store;
    final keys = BrokenKeyStorage();
    await keys.write('qt.sync.refresh', 'refresh-thu');
    seedMeta(store);
    final prefs = await prefsWith(legacyPrefs);

    expect(await LegacyServerCleanup.run(prefs: prefs, keys: keys, store: store), isFalse);
    expect(prefs.getBool(LegacyServerCleanup.doneFlag), isNull);
    expect(prefs.containsKey('tsu.installation_id'), isFalse);
    expect(store.getMeta('sync.user'), isNull);
    expect(await keys.read('qt.sync.refresh'), 'refresh-thu');

    keys.broken = false;
    expect(await LegacyServerCleanup.run(prefs: prefs, keys: keys, store: store), isTrue);
    expect(await keys.read('qt.sync.refresh'), isNull);
    expect(prefs.getBool(LegacyServerCleanup.doneFlag), isTrue);
  });

  test('ca 3b: kho bí mật hỏng không chặn mở khoá app', () async {
    final sodium = await testSodium();
    final keys = BrokenKeyStorage();
    final services = makeServices(sodium);
    final c = ProviderContainer(overrides: [servicesProvider.overrideWithValue(services)]);
    addTearDown(c.dispose);
    c.read(sessionProvider.notifier).createAccount(testPassword, DefaultCategoryLocale.vi);
    c.read(sessionProvider.notifier).finishOnboarding();
    c.read(sessionProvider.notifier).lock();
    final prefs = await prefsWith(legacyPrefs);
    expect(await LegacyServerCleanup.run(prefs: prefs, keys: keys, store: services.store), isFalse);
    await c.read(sessionProvider.notifier).unlockWithPassword(testPassword);
    expect(c.read(sessionProvider), SessionStatus.unlocked);
  });

  test('web (không có kho bí mật) ⇒ bỏ qua phần kho bí mật, vẫn dọn phần còn lại', () async {
    final services = makeServices(await testSodium(), keyStorageSupported: false);
    final prefs = await prefsWith(legacyPrefs);
    expect(await LegacyServerCleanup.run(prefs: prefs, keys: services.keyStorage, store: services.store), isTrue);
    expect(prefs.containsKey('tsu.entitlements.jws'), isFalse);
  });

  test('chỉ dọn đúng danh sách của phiếu rà soát (không có khoá ví/khoá CSDL)', () {
    final all = [
      ...LegacyServerCleanup.secureKeys,
      ...LegacyServerCleanup.prefsKeys,
      ...LegacyServerCleanup.proPrefsKeys,
      ...LegacyServerCleanup.metaKeys,
    ].join(' ');
    for (final bad in ['wallet_key', 'shared_', 'qt.db', 'bundle', 'master', 'acct', 'tsu.licenses']) {
      expect(all.toLowerCase().contains(bad), isFalse, reason: bad);
    }
  });
}
