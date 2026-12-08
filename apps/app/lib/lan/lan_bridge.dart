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
  static const _batch = 500;

  /// Trần độ dài một giá trị nhận về (bản ghi chuẩn tắc lớn nhất của sổ cỡ vài KB).
  static const maxValueBytes = 256 * 1024;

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
  Future<LanPullResult> pull() async {
    final state = _State.load(_ledger.lanState());
    var added = 0, updated = 0, rejected = 0, clockAhead = 0, wroteBack = 0;
    while (true) {
      final changes = await _store.changesAfter(state.cursor, _batch);
      if (changes.isEmpty) break;
      final incoming = <String, SyncRecord>{};
      final raw = <String, String>{};
      for (final c in changes) {
        if (c.seq > state.cursor) state.cursor = c.seq;
        final v = c.valueJson;
        if (c.table != table || v == null) continue;
        // Số ký tự <= số byte UTF-8 ⇒ kiểm rẻ trước, kiểm đúng byte sau khi mã hoá.
        if (v.length > maxValueBytes) {
          rejected++;
          continue;
        }
        final bytes = utf8.encode(v);
        if (bytes.length > maxValueBytes) {
          rejected++;
          continue;
        }
        if (state.digests[c.key] == _digest(bytes)) continue; // chính giá trị máy này đã soi gương
        final SyncRecord r;
        try {
          r = SyncRecord.fromBytes(bytes);
        } on FormatException {
          rejected++;
          continue;
        } on ArgumentError {
          rejected++;
          continue;
        }
        if (r.id != c.key) {
          rejected++;
          continue;
        }
        incoming[r.id] = r; // lô có nhiều phiên bản cùng khoá ⇒ bản sau trong nhật ký
        raw[r.id] = v;
      }
      if (incoming.isNotEmpty) {
        final res = _ledger.mergeFromPeer(incoming.values.toList());
        added += res.merge.added;
        updated += res.merge.updated;
        rejected += res.merge.conflicts;
        clockAhead += res.clockAhead;
        for (final id in incoming.keys) {
          // Bị bỏ vì lệch giờ: giữ nguyên giá trị máy kia trong kho (không đè bằng bản của máy này) để nhận lại khi giờ đúng.
          if (res.clockAheadIds.contains(id)) continue;
          final mine = _ledger.currentRecord(id);
          if (mine == null) continue;
          final bytes = mine.toBytes();
          final s = utf8.decode(bytes);
          if (s != raw[id]) {
            await _store.write(table, id, s);
            wroteBack++;
          }
          state.digests[id] = _digest(bytes);
        }
      }
      _ledger.saveLanState(state.save());
      if (changes.length < _batch) break;
    }
    return LanPullResult(
      added: added,
      updated: updated,
      rejected: rejected,
      clockAhead: clockAhead,
      wroteBack: wroteBack,
    );
  }

  static String _digest(List<int> bytes) => base64.encode(sha256.convert(bytes).bytes.sublist(0, 16));
}

/// Con trỏ nhật ký kho + băm 128 bit của giá trị đã soi gương cho từng bản ghi.
final class _State {
  _State(this.cursor, this.digests);

  int cursor;
  final Map<String, String> digests;

  static _State load(Uint8List? raw) {
    if (raw == null) return _State(0, {});
    try {
      final j = jsonDecode(utf8.decode(raw)) as Map<String, Object?>;
      if (j['v'] != 1) return _State(0, {});
      return _State(j['c']! as int, (j['d']! as Map<String, Object?>).cast<String, String>());
    } on Object {
      return _State(0, {}); // trạng thái hỏng ⇒ soi gương lại từ đầu (lũy đẳng)
    }
  }

  Uint8List save() => utf8.encode(jsonEncode({'v': 1, 'c': cursor, 'd': digests}));
}
