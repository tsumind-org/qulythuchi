import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qulythuchi/backup/tsubak_backend.dart';
import 'package:qulythuchi/backup/tsubak_backend_io.dart' show tsulinkLibraryOverride;
import 'package:qulythuchi/backup/tsubak_backup.dart';
import 'package:qulythuchi/domain/default_categories.dart';
import 'package:qulythuchi/state/ledger_repository.dart';
import 'package:qulythuchi/state/providers.dart';
import 'package:qulythuchi_core/qulythuchi_core.dart';
import 'package:sqlite3/sqlite3.dart';

import 'helpers.dart';

/// NB1c-1 (ADR-0026): sao lưu `.tsubak` = bản ghi bản rõ chuẩn tắc + ảnh gốc, nhập = hợp nhất LWW theo trường.
/// Vỏ mã hoá do `tsulink` lo: ở đây dùng bản giả giữ đúng hợp đồng (app, lược đồ, mật khẩu); khứ hồi qua thư viện
/// Rust thật chạy khi có `TSULINK_LIB` (đường dẫn `libtsulink_dart.*` dựng từ đúng bản ghim).

final class FakeBackend implements TsubakBackend {
  int schemaOverride = 0;
  bool encrypted = true;
  String app = TsubakLayout.app;

  @override
  bool get supported => true;

  @override
  Future<int> minPasswordLength() async => 12;

  @override
  Future<Uint8List> write({
    required String app,
    required int schemaVersion,
    required Map<String, Uint8List> files,
    required String password,
    void Function(double fraction)? onProgress,
  }) async {
    if (password.runes.length < 12) throw const TsubakBackendException(TsubakFailure.passwordTooShort);
    onProgress?.call(1);
    return Uint8List.fromList(
      utf8.encode(
        jsonEncode({
          'app': app,
          'schema': schemaOverride == 0 ? schemaVersion : schemaOverride,
          'pw': password,
          'files': {for (final e in files.entries) e.key: base64.encode(e.value)},
        }),
      ),
    );
  }

  final Map<String, Uint8List> disk = {};

  Map<String, Object?> _doc(String path) => (jsonDecode(utf8.decode(disk[path]!)) as Map).cast();

  @override
  Future<TsubakPeek> inspect(String path) async => (app: app, encrypted: encrypted);

  @override
  Future<TsubakContent> read({
    required String path,
    required String app,
    required String password,
    void Function(double fraction)? onProgress,
  }) async {
    final d = _doc(path);
    if (d['app'] != app) throw const TsubakBackendException(TsubakFailure.wrongApp);
    if (d['pw'] != password) throw const TsubakBackendException(TsubakFailure.wrongPassword);
    return (
      schemaVersion: d['schema']! as int,
      files: {for (final e in (d['files']! as Map).entries) e.key as String: base64.decode(e.value as String)},
    );
  }
}

final class Device {
  Device(this.c);
  final ProviderContainer c;
  LedgerNotifier get ledger => c.read(ledgerProvider.notifier);
  LedgerData get data => c.read(ledgerProvider);
}

Future<Device> device({Database? db}) async {
  final services = makeServices(await testSodium(), db: db);
  final c = ProviderContainer(overrides: [servicesProvider.overrideWithValue(services)]);
  addTearDown(c.dispose);
  c.read(sessionProvider.notifier).createAccount(testPassword, DefaultCategoryLocale.vi);
  c.read(sessionProvider.notifier).finishOnboarding();
  return Device(c);
}

SanitizedImage photo(String marker) => SanitizedImage(
  bytes: Uint8List.fromList([0xff, 0xd8, ...utf8.encode('hoa-don-$marker'), 0xff, 0xd9]),
  width: 4,
  height: 3,
);

const pw = 'mat-khau-sao-luu-thu';

/// Mật khẩu sai cố ý (giá trị giả của test).
const wrongPw = 'sai-mat-khau-roi';

Future<Uint8List> backupOf(Device d, TsubakBackupService s) {
  final (:images, missing: _) = d.ledger.exportImages();
  return s.export(
    records: d.ledger.exportRecords(),
    images: images,
    csv: Uint8List.fromList(utf8.encode('csv')),
    password: pw,
  );
}

void main() {
  late FakeBackend backend;
  late TsubakBackupService service;

  setUp(() {
    backend = FakeBackend();
    service = TsubakBackupService(backend);
  });

  Future<TsubakImport> reopen(Uint8List file, {String password = pw}) {
    backend.disk['f'] = file;
    return service.open(path: 'f', password: password);
  }

  test('chuyển máy: máy mới nhận đủ ví, giao dịch, bia mộ, ảnh; nhập lại lũy đẳng', () async {
    final a = await device();
    final w = a.ledger.saveWallet(
      Wallet(id: a.ledger.newId(), name: 'Ví', type: WalletType.cash, currency: Currency.vnd),
    );
    final keep = a.ledger.saveTxn(
      Txn(id: a.ledger.newId(), walletId: w.id, kind: TxnKind.expense, amount: 45000, date: CivilDate(2026, 12, 6)),
    );
    final gone = a.ledger.saveTxn(
      Txn(id: a.ledger.newId(), walletId: w.id, kind: TxnKind.expense, amount: 1, date: CivilDate(2026, 12, 6)),
    );
    final att = a.ledger.addAttachment(keep.id, photo('1'));
    a.ledger.deleteTxn(gone.id);

    final file = await backupOf(a, service);
    final opened = await reopen(file);
    expect(opened.images.keys, [att.id]);

    final b = await device();
    final before = b.data.categories.length;
    final r = b.ledger.importRecords(opened.records, opened.images);
    expect(r.images, 1);
    expect(r.conflicts, 0);
    expect(b.data.wallet(w.id)?.name, 'Ví');
    expect(b.data.txn(keep.id)?.amount, 45000);
    expect(b.data.txn(gone.id), isNull, reason: 'bia mộ đi theo bản sao lưu');
    expect(b.data.categories.length, greaterThanOrEqualTo(before));
    final got = b.ledger.attachmentsOf(keep.id).single;
    expect(b.c.read(repositoryProvider).openAttachment(got), photo('1').bytes);

    // Ghi tiếp trên máy mới dùng được khoá ví vừa tạo.
    b.ledger.saveTxn(
      Txn(id: b.ledger.newId(), walletId: w.id, kind: TxnKind.income, amount: 7, date: CivilDate(2026, 12, 7)),
    );
    b.ledger.reload();
    expect(b.data.txns.where((t) => t.walletId == w.id), hasLength(2));

    final again = b.ledger.importRecords(opened.records, opened.images);
    expect((again.added, again.updated, again.images), (0, 0, 0));
  });

  test('hợp nhất: bản sửa mới hơn trên máy giữ nguyên, dữ liệu riêng của máy không bị xoá', () async {
    final a = await device();
    final w = a.ledger.saveWallet(
      Wallet(id: a.ledger.newId(), name: 'Ví', type: WalletType.cash, currency: Currency.vnd),
    );
    final t = a.ledger.saveTxn(
      Txn(id: a.ledger.newId(), walletId: w.id, kind: TxnKind.expense, amount: 100, date: CivilDate(2026, 12, 1)),
    );
    final old = await reopen(await backupOf(a, service));

    final b = await device();
    b.ledger.importRecords(old.records, old.images);
    final mine = b.ledger.saveWallet(
      Wallet(id: b.ledger.newId(), name: 'Riêng máy B', type: WalletType.bank, currency: Currency.vnd),
    );
    b.ledger.saveTxn(
      Txn(id: t.id, walletId: w.id, kind: TxnKind.expense, amount: 999, date: CivilDate(2026, 12, 1), note: 'sửa ở B'),
    );

    final r = b.ledger.importRecords(old.records, old.images);
    expect(r.updated, 0);
    expect(b.data.txn(t.id)?.amount, 999);
    expect(b.data.txn(t.id)?.note, 'sửa ở B');
    expect(b.data.wallet(mine.id), isNotNull);

    // Ngược lại: A sửa sau ⇒ nhập bản mới của A vào B thì trường A sửa thắng, trường B sửa (note) vẫn giữ.
    a.ledger.saveTxn(Txn(id: t.id, walletId: w.id, kind: TxnKind.expense, amount: 5, date: CivilDate(2026, 12, 2)));
    final newer = await reopen(await backupOf(a, service));
    expect(b.ledger.importRecords(newer.records, newer.images).updated, 1);
    expect(b.data.txn(t.id)?.date, CivilDate(2026, 12, 2));
  });

  test('ảnh đã có: tệp đổi khoá/giao dịch ⇒ bỏ qua; ảnh không phải JPEG ⇒ không ghi', () async {
    final a = await device();
    final w = a.ledger.saveWallet(
      Wallet(id: a.ledger.newId(), name: 'Ví', type: WalletType.cash, currency: Currency.vnd),
    );
    final t = a.ledger.saveTxn(
      Txn(id: a.ledger.newId(), walletId: w.id, kind: TxnKind.expense, amount: 1, date: CivilDate(2026, 12, 6)),
    );
    final att = a.ledger.addAttachment(t.id, photo('goc'));
    final mine = a.ledger.exportRecords().firstWhere((r) => r.id == att.id);
    final forged = mine.set(
      'key',
      base64.encode(List.filled(32, 7)),
      // Mới hơn bản trên máy; mốc cố định sẽ thành quá khứ.
      HlcClock('zz', now: () => DateTime.now().add(const Duration(minutes: 1)).millisecondsSinceEpoch),
    );
    final r = a.ledger.importRecords([forged], const {});
    expect(r.conflicts, 1);
    final still = a.ledger.attachmentsOf(t.id).single;
    expect(a.c.read(repositoryProvider).openAttachment(still), photo('goc').bytes);

    final opened = await reopen(await backupOf(a, service));
    final b = await device();
    final notJpeg = Uint8List.fromList(List.filled(photo('goc').bytes.length, 1));
    expect(b.ledger.importRecords(opened.records, {att.id: notJpeg}).images, 0);
  });

  test('HLC ở tương lai xa trong tệp ⇒ từ chối cả tệp (corrupt)', () async {
    final far = SyncRecord(
      id: '44444444-4444-4444-8444-444444444444',
      type: RecordTypes.goal,
      walletId: null,
    ).setAll({'name': 'x'}, HlcClock('zz', now: () => DateTime.utc(9999).millisecondsSinceEpoch));
    final file = await backend.write(
      app: TsubakLayout.app,
      schemaVersion: 1,
      files: {
        TsubakLayout.recordsPath: TsubakLayout.encodeRecords([far]),
      },
      password: pw,
    );
    await expectLater(
      reopen(file),
      throwsA(isA<TsubakBackendException>().having((e) => e.failure, 'failure', TsubakFailure.corrupt)),
    );
  });

  test('HLC trong tệp vượt giờ máy (5 phút < lệch ≤ 24 giờ) ⇒ nhập được, bản sửa sau trên máy vẫn thắng', () async {
    final a = await device();
    final w = a.ledger.saveWallet(
      Wallet(id: a.ledger.newId(), name: 'Ví', type: WalletType.cash, currency: Currency.vnd),
    );
    final t = a.ledger.saveTxn(
      Txn(id: a.ledger.newId(), walletId: w.id, kind: TxnKind.expense, amount: 100, date: CivilDate(2026, 12, 6)),
    );
    // Máy làm tệp chạy nhanh 1 giờ: trường số tiền mang HLC ở tương lai (trong trần 24 giờ của TsubakLayout).
    final fast = HlcClock('zz', now: () => DateTime.now().millisecondsSinceEpoch + 3600 * 1000);
    final records = [for (final r in a.ledger.exportRecords()) r.id == t.id ? r.set('amount', 200, fast) : r];
    final file = await backend.write(
      app: TsubakLayout.app,
      schemaVersion: 1,
      files: {TsubakLayout.recordsPath: TsubakLayout.encodeRecords(records)},
      password: pw,
    );
    final opened = await reopen(file);

    final b = await device();
    b.ledger.importRecords(opened.records, opened.images);
    expect(b.data.txn(t.id)?.amount, 200);
    // Sửa trên máy ngay sau khi nhập ⇒ phải thắng bản trong tệp, kể cả khi nhập lại cùng tệp.
    b.ledger.saveTxn(b.data.txn(t.id)!.copyWith(amount: 300));
    expect(b.ledger.importRecords(opened.records, opened.images).updated, 0);
    expect(b.data.txn(t.id)?.amount, 300);
    b.ledger.reload();
    expect(b.data.txn(t.id)?.amount, 300, reason: 'đọc lại CSDL vẫn giữ bản sửa');
  });

  test('lỗi giữa giao tác ⇒ CSDL, bộ nhớ và khoá ví về như cũ; nhập lại sau đó vẫn đúng', () async {
    final a = await device();
    final w = a.ledger.saveWallet(
      Wallet(id: a.ledger.newId(), name: 'Ví', type: WalletType.cash, currency: Currency.vnd),
    );
    final t = a.ledger.saveTxn(
      Txn(id: a.ledger.newId(), walletId: w.id, kind: TxnKind.expense, amount: 12000, date: CivilDate(2026, 12, 6)),
    );
    a.ledger.addAttachment(t.id, photo('loi'));
    final opened = await reopen(await backupOf(a, service));

    final db = sqlite3.openInMemory();
    final b = await device(db: db);
    final store = b.c.read(servicesProvider).store;
    final keysBefore = store.walletKeys().keys.toSet();
    final idsBefore = b.ledger.exportRecords().map((r) => r.id).toSet();
    db.execute("CREATE TEMP TRIGGER hong BEFORE INSERT ON blobs BEGIN SELECT RAISE(ABORT, 'hong'); END");
    expect(() => b.ledger.importRecords(opened.records, opened.images), throwsA(anything));
    expect(store.walletKeys().keys.toSet(), keysBefore, reason: 'không còn bản bọc khoá ví mới');
    expect(b.ledger.exportRecords().map((r) => r.id).toSet(), idsBefore, reason: 'bộ nhớ về như cũ');
    expect(store.record(t.id), isNull, reason: 'CSDL không có hàng dở');
    expect(b.c.read(servicesProvider).vault.hasWalletKey(w.id), isFalse, reason: 'khoá ví vừa tạo đã bỏ khỏi bộ nhớ');

    db.execute('DROP TRIGGER hong');
    final r = b.ledger.importRecords(opened.records, opened.images);
    expect((r.images, r.conflicts), (1, 0));
    b.ledger.reload();
    expect(b.data.txn(t.id)?.amount, 12000);
    final got = b.ledger.attachmentsOf(t.id).single;
    expect(b.c.read(repositoryProvider).openAttachment(got), photo('loi').bytes);
  });

  test('ví có khoá bọc trên máy mà chưa mở được / hàng niêm phong không giải được ⇒ conflict, không ghi đè', () async {
    final a = await device();
    final w = a.ledger.saveWallet(
      Wallet(id: a.ledger.newId(), name: 'Ví', type: WalletType.cash, currency: Currency.vnd),
    );
    final t = a.ledger.saveTxn(
      Txn(id: a.ledger.newId(), walletId: w.id, kind: TxnKind.expense, amount: 1, date: CivilDate(2026, 12, 6)),
    );
    final goal = SyncRecord(
      id: '66666666-6666-4666-8666-666666666666',
      type: RecordTypes.goal,
      walletId: null,
    ).setAll({'name': 'x'}, HlcClock('zz', now: () => DateTime.now().millisecondsSinceEpoch));
    final opened = await reopen(await backupOf(a, service));

    final db = sqlite3.openInMemory();
    final b = await device(db: db);
    final wrapped = Uint8List.fromList(List.filled(40, 9));
    final sealed = Uint8List.fromList(List.filled(40, 3));
    db.execute('INSERT INTO wallet_keys(wallet_id, wrapped) VALUES(?, ?)', [w.id, wrapped]);
    db.execute('INSERT INTO records(id, type, wallet_id, sealed) VALUES(?, ?, NULL, ?)', [goal.id, goal.type, sealed]);

    final r = b.ledger.importRecords([...opened.records, goal], opened.images);
    final store = b.c.read(servicesProvider).store;
    expect(r.conflicts, greaterThanOrEqualTo(3), reason: 'ví + giao dịch của ví bị khoá + hàng niêm phong lạ');
    expect(store.walletKeys()[w.id], wrapped, reason: 'bản bọc khoá ví cũ giữ nguyên');
    expect(store.record(goal.id)?.sealed, sealed, reason: 'hàng niêm phong cũ giữ nguyên');
    expect(store.record(t.id), isNull);
  });

  test('cùng id khác danh tính bị bỏ qua (không ghi đè bản trên máy)', () async {
    final a = await device();
    final w = a.ledger.saveWallet(
      Wallet(id: a.ledger.newId(), name: 'Ví', type: WalletType.cash, currency: Currency.vnd),
    );
    final forged = SyncRecord(id: w.id, type: RecordTypes.goal, walletId: null);
    final r = a.ledger.importRecords([forged], const {});
    expect(r.conflicts, 1);
    expect(a.data.wallet(w.id)?.name, 'Ví');
  });

  test('ảnh: sai kích thước hoặc không có bản ghi thì không ghi', () async {
    final a = await device();
    final w = a.ledger.saveWallet(
      Wallet(id: a.ledger.newId(), name: 'Ví', type: WalletType.cash, currency: Currency.vnd),
    );
    final t = a.ledger.saveTxn(
      Txn(id: a.ledger.newId(), walletId: w.id, kind: TxnKind.expense, amount: 1, date: CivilDate(2026, 12, 6)),
    );
    final att = a.ledger.addAttachment(t.id, photo('x'));
    final opened = await reopen(await backupOf(a, service));
    final b = await device();
    final r = b.ledger.importRecords(opened.records, {
      att.id: Uint8List(3),
      '99999999-9999-4999-8999-999999999999': Uint8List(3),
    });
    expect(r.images, 0);
    expect(b.c.read(repositoryProvider).openAttachment(b.ledger.attachmentsOf(t.id).single), isNull);
  });

  group('mở tệp', () {
    test('sai mật khẩu, app khác, lược đồ mới hơn, không mã hoá, hỏng ⇒ lỗi có kiểu', () async {
      final a = await device();
      final file = await backupOf(a, service);
      Future<TsubakFailure> failureOf(Future<void> Function() f) async {
        try {
          await f();
        } on TsubakBackendException catch (e) {
          return e.failure;
        }
        throw StateError('không ném lỗi');
      }

      expect(await failureOf(() => reopen(file, password: wrongPw)), TsubakFailure.wrongPassword);

      backend.app = 'tsufiles';
      expect(await failureOf(() => service.check('f')), TsubakFailure.wrongApp);
      backend
        ..app = TsubakLayout.app
        ..encrypted = false;
      expect(await failureOf(() => service.check('f')), TsubakFailure.notBackup);

      backend.schemaOverride = TsubakLayout.schemaVersion + 1;
      expect(await failureOf(() async => reopen(await backupOf(a, service))), TsubakFailure.newerVersion);
      backend.schemaOverride = 0;

      final noRecords = await backend.write(app: TsubakLayout.app, schemaVersion: 1, files: const {}, password: pw);
      expect(await failureOf(() => reopen(noRecords)), TsubakFailure.corrupt);
      final bad = await backend.write(
        app: TsubakLayout.app,
        schemaVersion: 1,
        files: {TsubakLayout.recordsPath: Uint8List.fromList(utf8.encode('{"v":1'))},
        password: pw,
      );
      expect(await failureOf(() => reopen(bad)), TsubakFailure.corrupt);
    });

    test('tệp lạ bên trong bị bỏ qua; ảnh sai khuôn đường dẫn không được nhận', () async {
      final file = await backend.write(
        app: TsubakLayout.app,
        schemaVersion: 1,
        files: {TsubakLayout.recordsPath: Uint8List(0), 'khac/ghi-chu.txt': Uint8List(1), 'anh/../x.jpg': Uint8List(1)},
        password: pw,
      );
      final opened = await reopen(file);
      expect(opened.records, isEmpty);
      expect(opened.images, isEmpty);
    });
  });

  // Khứ hồi qua thư viện Rust thật (LOCAL_SYNC.md mục 10: xuất rồi nhập lại khớp từng byte; sai mật khẩu ⇒ lỗi rõ).
  final lib = Platform.environment['TSULINK_LIB'];
  test('tsulink thật: khứ hồi khớp từng byte, sai mật khẩu ⇒ wrongPassword, app khác ⇒ wrongApp', () async {
    tsulinkLibraryOverride = lib;
    final real = TsubakBackupService(platformTsubakBackend());
    expect(await real.minPasswordLength(), greaterThan(0));
    final a = await device();
    final w = a.ledger.saveWallet(
      Wallet(id: a.ledger.newId(), name: 'Ví thật', type: WalletType.cash, currency: Currency.vnd),
    );
    final t = a.ledger.saveTxn(
      Txn(id: a.ledger.newId(), walletId: w.id, kind: TxnKind.expense, amount: 12345, date: CivilDate(2026, 12, 6)),
    );
    a.ledger.addAttachment(t.id, photo('that'));
    final records = a.ledger.exportRecords();
    final (:images, missing: _) = a.ledger.exportImages();
    final bytes = await real.export(records: records, images: images, csv: Uint8List(2), password: pw);
    final dir = await Directory.systemTemp.createTemp('qt-nb1c-');
    addTearDown(() => dir.delete(recursive: true));
    final path = '${dir.path}/a.tsubak';
    await File(path).writeAsBytes(bytes);

    await real.check(path);
    final opened = await real.open(path: path, password: pw);
    expect(TsubakLayout.encodeRecords(opened.records), TsubakLayout.encodeRecords(records));
    expect(opened.images, images);
    final b = await device();
    b.ledger.importRecords(opened.records, opened.images);
    expect(b.data.txn(t.id)?.amount, 12345);

    await expectLater(
      real.open(path: path, password: wrongPw),
      throwsA(isA<TsubakBackendException>().having((e) => e.failure, 'failure', TsubakFailure.wrongPassword)),
    );
    final other = await platformTsubakBackend().write(
      app: 'tsufiles',
      schemaVersion: 1,
      files: {'x': Uint8List(1)},
      password: pw,
    );
    await File(path).writeAsBytes(other);
    await expectLater(
      real.check(path),
      throwsA(isA<TsubakBackendException>().having((e) => e.failure, 'failure', TsubakFailure.wrongApp)),
    );
  }, skip: lib == null ? 'Đặt TSULINK_LIB=<libtsulink_dart.so dựng từ bản ghim> để chạy' : false);
}
