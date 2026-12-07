import 'dart:typed_data';

import '../sync/hlc.dart';
import '../sync/sync_record.dart';

/// Bố cục bên trong tệp `.tsubak` của Quly Thu Chi (NB1c-1, ADR-0026). Vỏ ngoài (zip, bản kê, SHA-256, mã hoá
/// Argon2id + secretstream) do `tsulink` lo theo LOCAL_SYNC.md mục 9 - lõi chỉ định nghĩa tệp bên trong.
///
/// Lược đồ 1:
/// - [recordsPath]: mỗi dòng là bản rõ chuẩn tắc của một [SyncRecord] (kể cả bia mộ và HLC từng trường) ⇒ nhập lại là
///   hợp nhất "ghi sau thắng" theo trường, lặp lại không đổi gì.
/// - [csvPath]: giao dịch dạng CSV để mở bằng bảng tính (chỉ để đọc - nhập KHÔNG dùng tệp này).
/// - `anh/<id>.jpg`: ảnh đính kèm gốc (JPEG đã làm sạch EXIF), khoá tệp nằm trong bản ghi `attachment` cùng id.
abstract final class TsubakLayout {
  /// Mã app trong bản kê `.tsubak` (tệp của app khác bị từ chối).
  static const app = 'qulythuchi';

  /// Phiên bản bố cục bên trong. Đổi bố cục ⇒ tăng số; app cũ gặp số lớn hơn thì báo cập nhật.
  static const schemaVersion = 1;

  static const recordsPath = 'records.jsonl';
  static const csvPath = 'giao-dich.csv';
  static const imageDir = 'anh/';

  /// Trần số bản ghi một tệp (chống tệp dị dạng làm cạn bộ nhớ/treo máy; `tsulink` đã giới hạn 2 GiB / 100 000 tệp).
  static const maxRecords = 500000;

  /// HLC được phép vượt giờ máy tối đa. Xa hơn ⇒ từ chối cả tệp: trường mang HLC ở tương lai xa sẽ "bất tử" (mọi bản
  /// sửa thật về sau đều thua khi hợp nhất, bia mộ không gỡ được).
  static const maxClockAheadMillis = HlcClock.maxAbsorbAheadMillis;

  static final _uuid = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$');
  static final _imagePath = RegExp(r'^anh/([0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12})\.jpg$');

  /// Đường dẫn ảnh của bản ghi đính kèm [attachmentId].
  static String imagePath(String attachmentId) {
    if (!_uuid.hasMatch(attachmentId)) throw ArgumentError.value(attachmentId, 'attachmentId');
    return '$imageDir$attachmentId.jpg';
  }

  /// id đính kèm từ đường dẫn ảnh; null nếu không phải ảnh đúng khuôn.
  static String? attachmentIdOf(String path) => _imagePath.firstMatch(path)?.group(1);

  /// Ghi mọi bản ghi, sắp theo id để cùng dữ liệu cho cùng byte.
  static Uint8List encodeRecords(Iterable<SyncRecord> records) {
    final sorted = records.toList()..sort((a, b) => a.id.compareTo(b.id));
    final out = BytesBuilder(copy: false);
    for (final r in sorted) {
      out
        ..add(r.toBytes())
        ..addByte(0x0a);
    }
    return out.takeBytes();
  }

  /// Đọc [recordsPath]. Dòng hỏng, trùng id, quá [maxRecords] hay HLC vượt [nowMillis] + [maxClockAheadMillis] ⇒
  /// [FormatException] cho cả tệp (không nhập dở).
  static List<SyncRecord> decodeRecords(Uint8List bytes, {required int nowMillis}) {
    final limit = nowMillis + maxClockAheadMillis;
    final out = <SyncRecord>[];
    final seen = <String>{};
    var start = 0;
    while (start < bytes.length) {
      var end = bytes.indexOf(0x0a, start);
      if (end < 0) end = bytes.length;
      if (end > start) {
        if (out.length >= maxRecords) throw const FormatException('Quá nhiều bản ghi');
        final r = SyncRecord.fromBytes(Uint8List.sublistView(bytes, start, end));
        if (!seen.add(r.id)) throw FormatException('Trùng bản ghi', r.id);
        if ((r.maxHlc?.millis ?? 0) > limit) throw FormatException('HLC ở tương lai', r.id);
        out.add(r);
      }
      start = end + 1;
    }
    return out;
  }

  /// Bản dùng được với `compute`/`Isolate.run` (một đối số): giải mã ngoài luồng giao diện.
  static List<SyncRecord> decodeRecordsAt((Uint8List, int) args) => decodeRecords(args.$1, nowMillis: args.$2);
}
