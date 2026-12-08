import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:qulythuchi/lan/lan_bridge.dart';
import 'package:qulythuchi/lan/lan_sync_page.dart' show BridgedLinkController;
import 'package:qulythuchi/state/ledger_repository.dart';
import 'package:qulythuchi/state/providers.dart';
import 'package:qulythuchi_core/qulythuchi_core.dart';
import 'package:tsumind_ui/tsumind_ui.dart';

import 'nb1c_tsubak_test.dart' show Device, device;

/// NB1c-2 (ADR-0027): cầu nối sổ ↔ kho `tsulink`. Kho giả mô phỏng hợp đồng của `LinkNode`: bảng LWW theo mốc của kho
/// (ghi sau thắng), nhật ký `seq` tăng dần, bản nhận từ máy khác cũng vào nhật ký. Mật mã/giao thức là việc của `tsulink`
/// (test riêng ở repo đó); ở đây kiểm sổ hội tụ đúng LWW theo TRƯỜNG dù kho chỉ LWW theo khoá.

final class FakeNode implements LanStore {
  static int _clock = 0;
  final Map<String, ({String? value, int hlc})> rows = {};
  final List<({LanChange change, int hlc})> log = [];
  final Map<FakeNode, int> _cursor = {};

  void _apply(String table, String key, String? value, int hlc) {
    final id = '$table/$key';
    final cur = rows[id];
    if (cur != null && cur.hlc >= hlc) return;
    rows[id] = (value: value, hlc: hlc);
    log.add((change: LanChange(seq: log.length + 1, table: table, key: key, valueJson: value), hlc: hlc));
  }

  @override
  Future<void> write(String table, String key, String valueJson) async => _apply(table, key, valueJson, ++_clock);

  @override
  Future<String?> read(String table, String key) async => rows['$table/$key']?.value;

  @override
  Future<List<LanChange>> changesAfter(int after, int limit) async => [
    for (final e in log)
      if (e.change.seq > after) e.change,
  ].take(limit).toList();

  /// Một phiên `tsulink` hai chiều.
  void syncWith(FakeNode other) {
    void pull(FakeNode to, FakeNode from) {
      final c = to._cursor[from] ?? 0;
      final entries = [
        for (final e in from.log)
          if (e.change.seq > c) e,
      ];
      for (final e in entries) {
        to._apply(e.change.table, e.change.key, e.change.valueJson, e.hlc);
      }
      if (entries.isNotEmpty) to._cursor[from] = entries.last.change.seq;
    }

    pull(this, other);
    pull(other, this);
  }
}

final class _Ledger implements LanLedger {
  _Ledger(this.d);
  final Device d;
  LedgerNotifier get n => d.ledger;

  @override
  List<SyncRecord> exportRecords() => n.exportRecords();
  @override
  SyncRecord? currentRecord(String id) => n.currentRecord(id);
  @override
  LanMergeResult mergeFromPeer(List<SyncRecord> records) => n.mergeFromPeer(records);
  @override
  Uint8List? lanState() => n.lanState();
  @override
  void saveLanState(Uint8List state) => n.saveLanState(state);
}

/// Sổ hoãn các id trong [holdIds] như thể HLC của chúng vượt giờ máy (mô phỏng giờ máy đuổi kịp khi gỡ khỏi tập).
final class _HoldingLedger extends _Ledger {
  _HoldingLedger(super.d);
  final Set<String> holdIds = {};

  @override
  LanMergeResult mergeFromPeer(List<SyncRecord> records) {
    final held = {
      for (final r in records)
        if (holdIds.contains(r.id)) r.id,
    };
    final res = n.mergeFromPeer([
      for (final r in records)
        if (!held.contains(r.id)) r,
    ]);
    return LanMergeResult(
      res.merge,
      clockAheadIds: {...res.clockAheadIds, ...held},
      retryIds: res.retryIds,
      rejectedIds: res.rejectedIds,
    );
  }
}

final class Peer {
  Peer(this.d) : node = FakeNode() {
    bridge = LanBridge(node, _Ledger(d));
  }
  final Device d;
  final FakeNode node;
  late final LanBridge bridge;
}

/// Một lượt như `BridgedLinkController.sync`: đẩy hai bên, phiên, kéo hai bên; ghi ngược ⇒ thêm một vòng.
Future<(LanPullResult, LanPullResult)> round(Peer a, Peer b) async {
  await a.bridge.push();
  await b.bridge.push();
  a.node.syncWith(b.node);
  var ra = await a.bridge.pull();
  var rb = await b.bridge.pull();
  if (ra.wroteBack + rb.wroteBack > 0) {
    a.node.syncWith(b.node);
    ra = await a.bridge.pull();
    rb = await b.bridge.pull();
  }
  return (ra, rb);
}

String bytesOf(Device d, String id) => utf8.decode(d.ledger.currentRecord(id)!.toBytes());

void main() {
  late Peer a, b;
  late Wallet w;

  setUp(() async {
    a = Peer(await device());
    b = Peer(await device());
    w = a.d.ledger.saveWallet(
      Wallet(id: a.d.ledger.newId(), name: 'Ví', type: WalletType.cash, currency: Currency.vnd),
    );
  });

  Txn spend(Peer p, int amount) => p.d.ledger.saveTxn(
    Txn(id: p.d.ledger.newId(), walletId: w.id, kind: TxnKind.expense, amount: amount, date: CivilDate(2026, 12, 8)),
  );

  test('máy mới nhận đủ ví + giao dịch; lượt lặp lại không đổi gì', () async {
    final t = spend(a, 45000);
    final (_, rb) = await round(a, b);
    expect(rb.added, greaterThanOrEqualTo(2));
    expect(b.d.data.wallet(w.id)?.name, 'Ví');
    expect(b.d.data.txn(t.id)?.amount, 45000);

    // Máy B ghi tiếp vào ví vừa nhận (khoá ví tạo trên máy B).
    final t2 = spend(b, 7);
    await round(a, b);
    expect(a.d.data.txn(t2.id)?.amount, 7);

    final (ra2, rb2) = await round(a, b);
    expect((ra2.added, ra2.updated, ra2.wroteBack, rb2.added, rb2.updated, rb2.wroteBack), (0, 0, 0, 0, 0, 0));
    expect(await a.bridge.push(), 0, reason: 'không có gì mới để soi gương');
  });

  test('hai máy sửa hai trường khác nhau của cùng giao dịch khi ngoại tuyến ⇒ hội tụ, giữ cả hai', () async {
    final t = spend(a, 100);
    await round(a, b);
    // Ngoại tuyến: A đổi số tiền, B (sau) đổi ghi chú. Kho chỉ LWW theo khoá ⇒ bản B đè bản A trong kho.
    a.d.ledger.saveTxn(a.d.data.txn(t.id)!.copyWith(amount: 250));
    await Future<void>.delayed(const Duration(milliseconds: 2));
    b.d.ledger.saveTxn(b.d.data.txn(t.id)!.copyWith(note: 'cà phê'));
    await round(a, b);
    for (final p in [a, b]) {
      expect(p.d.data.txn(t.id)?.amount, 250);
      expect(p.d.data.txn(t.id)?.note, 'cà phê');
    }
    expect(bytesOf(a.d, t.id), bytesOf(b.d, t.id));
  });

  test('xoá ở máy này + sửa ở máy kia ⇒ hai máy cùng một kết quả', () async {
    final t = spend(a, 100);
    await round(a, b);
    a.d.ledger.deleteTxn(t.id);
    b.d.ledger.saveTxn(b.d.data.txn(t.id)!.copyWith(note: 'sửa'));
    await round(a, b);
    expect(a.d.data.txn(t.id) == null, b.d.data.txn(t.id) == null);
    expect(bytesOf(a.d, t.id), bytesOf(b.d, t.id));
  });

  test('giá trị hỏng / khoá khác id / HLC vượt giờ máy ⇒ bỏ, không ghi, không ném', () async {
    final good = spend(a, 1);
    final rec = a.d.ledger.currentRecord(good.id)!;
    final future = SyncRecord(
      id: b.d.ledger.newId(),
      type: rec.type,
      walletId: rec.walletId,
      fields: {
        for (final e in rec.fields.entries)
          e.key: FieldEntry(e.value.value, Hlc(DateTime.now().millisecondsSinceEpoch + 3600 * 1000, 0, 'x')),
      },
    );
    await b.node.write(LanBridge.table, 'hong', '{"v":1');
    await b.node.write(LanBridge.table, b.d.ledger.newId(), utf8.decode(rec.toBytes()));
    await b.node.write(LanBridge.table, future.id, utf8.decode(future.toBytes()));
    await b.node.write('bang-khac', 'k', '{}');
    final r = await b.bridge.pull();
    expect(r.rejected, 2);
    expect(r.clockAhead, 1);
    expect(r.added, 0);
    expect(b.d.ledger.currentRecord(future.id), isNull);
    expect(b.d.data.txn(good.id), isNull);
  });

  test('bản máy kia bị bỏ vì lệch giờ ⇒ không bị ghi ngược đè trong kho; giá trị > trần tính theo BYTE ⇒ bỏ', () async {
    final t = spend(a, 5);
    await round(a, b);
    final rec = a.d.ledger.currentRecord(t.id)!;
    final ahead = SyncRecord(
      id: rec.id,
      type: rec.type,
      walletId: rec.walletId,
      fields: {
        for (final e in rec.fields.entries)
          e.key: FieldEntry(e.value.value, Hlc(DateTime.now().millisecondsSinceEpoch + 3600 * 1000, 0, 'x')),
      },
    );
    final aheadJson = utf8.decode(ahead.toBytes());
    await b.node.write(LanBridge.table, t.id, aheadJson);
    // 100 000 ký tự 3 byte = 300 000 byte > 256 KiB dù số ký tự < trần.
    await b.node.write(LanBridge.table, 'lon', '"${'đ' * 100000}"');
    final r = await b.bridge.pull();
    expect(r.clockAhead, 1);
    expect(r.rejected, 1);
    expect(r.wroteBack, 0);
    expect(b.node.rows['${LanBridge.table}/${t.id}']?.value, aheadJson);
  });

  test('BridgedLinkController: đóng rồi mở lại (app vào nền) vẫn kéo sau phiên máy kia nối tới', () async {
    final inner = _FakeController();
    final c = BridgedLinkController(inner, b.bridge);
    await c.open();
    await c.close();
    await c.open();
    final t = spend(a, 77);
    await a.bridge.push();
    a.node.syncWith(b.node);
    inner.emitChange();
    await Future<void>.delayed(Duration.zero); // luồng broadcast giao sự kiện ở nhịp sau
    await c.close(); // chờ lượt kéo đang chạy xong
    expect(b.d.data.txn(t.id)?.amount, 77);
  });

  test('bản ghi bị hoãn (lệch giờ) được nhận lại khi giờ đúng dù con trỏ đã vượt qua', () async {
    final t = spend(a, 5);
    await round(a, b);
    final held = _HoldingLedger(b.d);
    final bridge = LanBridge(b.node, held);
    a.d.ledger.saveTxn(a.d.data.txn(t.id)!.copyWith(amount: 6));
    await a.bridge.push();
    a.node.syncWith(b.node);
    held.holdIds.add(t.id);
    final r1 = await bridge.pull();
    expect((r1.clockAhead, r1.wroteBack), (1, 0));
    expect(b.d.data.txn(t.id)?.amount, 5);
    held.holdIds.clear(); // giờ máy đã đúng
    final r2 = await bridge.pull();
    expect(r2.updated, 1);
    expect(b.d.data.txn(t.id)?.amount, 6);
    final r3 = await bridge.pull();
    expect((r3.updated, r3.clockAhead), (0, 0), reason: 'đã gỡ khỏi hàng chờ');
  });

  test('cùng id khác danh tính ⇒ bỏ vĩnh viễn, không ghi ngược, lượt sau không ghi qua ghi lại', () async {
    final t = spend(a, 5);
    await round(a, b);
    final rec = b.d.ledger.currentRecord(t.id)!;
    final other = SyncRecord(id: rec.id, type: 'khac', walletId: rec.walletId, fields: rec.fields);
    await b.node.write(LanBridge.table, t.id, utf8.decode(other.toBytes()));
    final r1 = await b.bridge.pull();
    expect((r1.rejected, r1.wroteBack, r1.updated), (1, 0, 0));
    expect(await b.bridge.push(), 0);
    final (ra, rb) = await round(a, b);
    expect(ra.wroteBack + rb.wroteBack, 0);
    expect(b.d.data.txn(t.id)?.amount, 5);
  });

  test('nhiều lô (> 64 thay đổi) ⇒ nhận đủ', () async {
    final ids = [for (var i = 0; i < 150; i++) spend(a, i + 1).id];
    await round(a, b);
    for (final (i, id) in ids.indexed) {
      expect(b.d.data.txn(id)?.amount, i + 1);
    }
  });

  test(
    'BridgedLinkController.sync: máy đầu nghe ghi ngược ⇒ vòng hai mang về, hai máy hội tụ trong một lần bấm',
    () async {
      final t = spend(a, 100);
      await round(a, b);
      a.d.ledger.saveTxn(a.d.data.txn(t.id)!.copyWith(amount: 250));
      await Future<void>.delayed(const Duration(milliseconds: 2));
      b.d.ledger.saveTxn(b.d.data.txn(t.id)!.copyWith(note: 'cà phê'));
      await b.bridge.push();
      final inner = _FakeController(
        onSync: () async {
          a.node.syncWith(b.node);
          await b.bridge.pull(); // máy B (đầu nghe) kéo sau phiên
        },
      );
      final c = BridgedLinkController(inner, a.bridge);
      await c.open();
      await c.sync('F').drain<void>();
      await c.close();
      expect(inner.syncs, 2);
      for (final p in [a, b]) {
        expect(p.d.data.txn(t.id)?.amount, 250);
        expect(p.d.data.txn(t.id)?.note, 'cà phê');
      }
    },
  );

  test('trạng thái cầu nối hỏng ⇒ soi gương lại từ đầu, kết quả như cũ (lũy đẳng)', () async {
    final t = spend(a, 9);
    await round(a, b);
    b.d.ledger.saveLanState(Uint8List.fromList(utf8.encode('rác')));
    final r = await b.bridge.pull();
    expect((r.added, r.updated), (0, 0));
    expect(b.d.data.txn(t.id)?.amount, 9);
  });

  test('BridgedLinkController: đẩy trước khi mở cổng, kéo sau phiên máy kia nối tới', () async {
    final t = spend(a, 33);
    await a.bridge.push();
    final inner = _FakeController();
    final c = BridgedLinkController(inner, b.bridge);
    await c.open();
    a.node.syncWith(b.node); // máy A chủ động nối tới (serveOne ở máy B)
    inner.emitChange();
    await Future<void>.delayed(Duration.zero);
    await c.close();
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(b.d.data.txn(t.id)?.amount, 33);
  });
}

final class _FakeController implements TsuLinkController {
  _FakeController({this.onSync});
  final Future<void> Function()? onSync;
  int syncs = 0;
  final _changes = StreamController<void>.broadcast();

  /// Như `LinkNodeController.sync`: xong phiên thì phát `changes` TRƯỚC khi đóng luồng tiến độ.
  @override
  Stream<TsuLinkProgress> sync(String fingerprint, {TsuLinkCancel? cancel}) async* {
    syncs++;
    await onSync?.call();
    _changes.add(null);
    await Future<void>.delayed(Duration.zero);
  }

  void emitChange() => _changes.add(null);

  @override
  Stream<void> get changes => _changes.stream;
  @override
  Future<TsuLinkSelf> open() async => const TsuLinkSelf(alias: 'B', fingerprint: 'F');
  @override
  Future<void> close() async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
