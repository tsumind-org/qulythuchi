import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' show sha256;
import 'package:qulythuchi_core/qulythuchi_core.dart';

import '../state/ledger_repository.dart' show LanMergeResult;

/// Một thay đổi trong nhật ký kho đồng bộ LAN của máy này (`LinkChange` của `tsulink`).
final class LanChange {
  const LanChange({required this.seq, required this.table, required this.key, required this.valueJson});

  final int seq;
  final String table;
  final String key;

  /// `null` = bản ghi trong kho đã bị xoá (sổ không xoá bằng đường này - bia mộ là một trường của bản ghi).
  final String? valueJson;
}

/// Phần kho `LinkNode` mà cầu nối cần (tách để test bằng kho giả, không cần thư viện Rust).
abstract interface class LanStore {
  Future<void> write(String table, String key, String valueJson);

  /// Giá trị hiện tại của một khoá (`null` nếu không có) - để nhận lại bản ghi từng bị hoãn.
  Future<String?> read(String table, String key);

  /// Nhật ký máy này sau [after] (tối đa [limit]), theo `seq` tăng dần.
  Future<List<LanChange>> changesAfter(int after, int limit);
}

/// Phần sổ mà cầu nối cần (`LedgerNotifier`).
abstract interface class LanLedger {
  List<SyncRecord> exportRecords();
  SyncRecord? currentRecord(String id);
  LanMergeResult mergeFromPeer(List<SyncRecord> records);
  Uint8List? lanState();
  void saveLanState(Uint8List state);
}

/// Kết quả một lượt [LanBridge.pull].
final class LanPullResult {
  const LanPullResult({
    required this.added,
    required this.updated,
    required this.rejected,
    required this.clockAhead,
    required this.wroteBack,
  });

  final int added, updated;

  /// Giá trị hỏng/sai định dạng/cùng id khác danh tính - bỏ qua, không ghi.
  final int rejected;

  /// Bỏ vì HLC vượt giờ máy này quá trần 5 phút.
  final int clockAhead;

  /// Bản đã hợp nhất khác giá trị trong kho ⇒ ghi lại để phiên sau máy kia nhận phần của máy này.
  final int wroteBack;

  bool get changedLedger => added + updated > 0;
}

/// Cầu nối sổ ↔ kho `LinkNode` (NB1c-2, ADR-0027).
///
/// Mỗi [SyncRecord] là MỘT khoá `id` trong bảng [table]; giá trị = bản rõ chuẩn tắc `SyncRecord.toBytes` (kèm HLC từng
/// trường). `tsulink` chuyển giá trị theo LWW của riêng nó; sổ hợp nhất lại theo từng trường bằng HLC của sổ ⇒ khi bản
/// hợp nhất khác giá trị trong kho, cầu nối ghi lại bản hợp nhất để lượt sau máy kia nhận đủ (hội tụ vì hợp nhất LWW theo
/// trường giao hoán, kết hợp, lũy đẳng). Trạng thái cầu nối (con trỏ nhật ký + băm giá trị đã soi gương) nằm trong CSDL
/// mã hoá của sổ.
final class LanBridge {
  LanBridge(this._store, this._ledger);

  final LanStore _store;
  final LanLedger _ledger;

  static const table = 'r';

  /// Lô nhỏ: mỗi thay đổi được nạp vào bộ nhớ TRƯỚC khi lọc trần cỡ (`tsulink` cho một hàng tới ~1 MiB).
  static const _batch = 64;

  /// Trần độ dài một giá trị nhận về (bản ghi chuẩn tắc lớn nhất của sổ cỡ vài KB).
  static const maxValueBytes = 256 * 1024;

  /// Trần hàng chờ nhận lại (bản ghi hoãn vì lệch giờ/chưa mở được).
  static const maxPending = 10000;

  /// Ghi vào kho mọi bản ghi đã đổi kể từ lần soi gương trước. Trả số bản ghi đã ghi.
  Future<int> push() async {
    final state = _State.load(_ledger.lanState());
    var wrote = 0;
    for (final r in _ledger.exportRecords()) {
      final bytes = r.toBytes();
      final d = _digest(bytes);
      if (state.digests[r.id] == d) continue;
      await _store.write(table, r.id, utf8.decode(bytes));
      state.digests[r.id] = d;
      wrote++;
    }
    if (wrote > 0) _ledger.saveLanState(state.save());
    return wrote;
  }

  /// Đọc nhật ký kho sau con trỏ, hợp nhất vào sổ, ghi lại bản hợp nhất nếu khác.
  ///
  /// Bản ghi bị HOÃN (HLC vượt giờ máy, hoặc bản ghi/ví trên máy chưa mở được) nằm trong hàng chờ của trạng thái; mỗi lượt
  /// đọc lại giá trị hiện tại trong kho của chúng trước (con trỏ nhật ký đã vượt qua, không đọc lại hàng chờ thì mất).
  Future<LanPullResult> pull() async {
    final state = _State.load(_ledger.lanState());
    final t = _Tally();
    if (state.pending.isNotEmpty) {
      final raw = <String, String?>{};
      for (final id in state.pending.toList()) {
        raw[id] = await _store.read(table, id);
      }
      state.pending.clear();
      await _ingest(raw, state, t);
      _ledger.saveLanState(state.save());
    }
    while (true) {
      final changes = await _store.changesAfter(state.cursor, _batch);
      if (changes.isEmpty) break;
      final raw = <String, String?>{};
      for (final c in changes) {
        if (c.seq > state.cursor) state.cursor = c.seq;
        if (c.table != table) continue;
        raw[c.key] = c.valueJson; // lô có nhiều phiên bản cùng khoá ⇒ bản sau trong nhật ký
      }
      await _ingest(raw, state, t);
      // Lưu con trỏ CHỈ sau khi hợp nhất + ghi ngược xong: lỗi giữa chừng ⇒ lượt sau đọc lại lô (lũy đẳng).
      _ledger.saveLanState(state.save());
      if (changes.length < _batch) break;
    }
    return LanPullResult(
      added: t.added,
      updated: t.updated,
      rejected: t.rejected,
      clockAhead: t.clockAhead,
      wroteBack: t.wroteBack,
    );
  }

  Future<void> _ingest(Map<String, String?> values, _State state, _Tally t) async {
    final incoming = <String, SyncRecord>{};
    final raw = <String, String>{};
    values.forEach((key, v) {
      if (v == null) return; // sổ không xoá bằng đường này (bia mộ là một trường của bản ghi)
      // Số ký tự <= số byte UTF-8 ⇒ kiểm rẻ trước, kiểm đúng byte sau khi mã hoá.
      if (v.length > maxValueBytes) {
        t.rejected++;
        return;
      }
      final bytes = utf8.encode(v);
      if (bytes.length > maxValueBytes) {
        t.rejected++;
        return;
      }
      if (state.digests[key] == _digest(bytes)) return; // chính giá trị máy này đã soi gương
      final SyncRecord r;
      try {
        r = SyncRecord.fromBytes(bytes);
      } on FormatException {
        t.rejected++;
        return;
      } on ArgumentError {
        t.rejected++;
        return;
      }
      if (r.id != key) {
        t.rejected++;
        return;
      }
      incoming[key] = r;
      raw[key] = v;
    });
    if (incoming.isEmpty) return;
    final res = _ledger.mergeFromPeer(incoming.values.toList());
    t.added += res.merge.added;
    t.updated += res.merge.updated;
    t.rejected += res.rejectedIds.length;
    t.clockAhead += res.clockAhead;
    state.pending
      ..addAll(res.clockAheadIds)
      ..addAll(res.retryIds);
    // Trần hàng chờ: máy đã ghép đôi gửi vô số id vào ví đang khoá không làm mỗi lượt kéo chậm mãi. Bỏ mục cũ nhất
    // (Set giữ thứ tự thêm) - mục bị bỏ chỉ nhận lại khi máy kia ghi lại khoá đó.
    while (state.pending.length > maxPending) {
      state.pending.remove(state.pending.first);
    }
    for (final id in incoming.keys) {
      // Hoãn: giữ nguyên giá trị máy kia trong kho (không đè bằng bản của máy này) để đọc lại ở lượt sau.
      // Bỏ vĩnh viễn: không ghi ngược (hai máy ghi qua ghi lại mãi), băm của máy này giữ nguyên nên `push` không ghi lại.
      if (state.pending.contains(id) || res.rejectedIds.contains(id)) continue;
      final mine = _ledger.currentRecord(id);
      if (mine == null) continue;
      final bytes = mine.toBytes();
      final s = utf8.decode(bytes);
      if (s != raw[id]) {
        await _store.write(table, id, s);
        t.wroteBack++;
      }
      state.digests[id] = _digest(bytes);
    }
  }

  /// Trạng thái trống - khi kho `tsulink` vừa được tạo (mới hoặc tạo lại) thì soi gương lại từ đầu.
  static Uint8List emptyState() => _State(0, {}, {}).save();

  static String _digest(List<int> bytes) => base64.encode(sha256.convert(bytes).bytes.sublist(0, 16));
}

/// Con trỏ nhật ký kho + băm 128 bit của giá trị đã soi gương cho từng bản ghi + hàng chờ nhận lại.
final class _State {
  _State(this.cursor, this.digests, this.pending);

  int cursor;
  final Map<String, String> digests;
  final Set<String> pending;

  static _State load(Uint8List? raw) {
    if (raw == null) return _State(0, {}, {});
    try {
      final j = jsonDecode(utf8.decode(raw)) as Map<String, Object?>;
      if (j['v'] != 1) return _State(0, {}, {});
      return _State(j['c']! as int, (j['d']! as Map<String, Object?>).cast<String, String>(), {
        ...((j['p'] as List<Object?>?) ?? const []).cast<String>(),
      });
    } on Object {
      return _State(0, {}, {}); // trạng thái hỏng ⇒ soi gương lại từ đầu (lũy đẳng)
    }
  }

  Uint8List save() => utf8.encode(jsonEncode({'v': 1, 'c': cursor, 'd': digests, 'p': pending.toList()}));
}

final class _Tally {
  int added = 0, updated = 0, rejected = 0, clockAhead = 0, wroteBack = 0;
}
