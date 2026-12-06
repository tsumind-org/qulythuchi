import 'dart:convert';
import 'dart:typed_data';

import 'package:qulythuchi_core/qulythuchi_core.dart';
import 'package:test/test.dart';

List<SyncRecord> dec(Uint8List b) =>
    TsubakLayout.decodeRecords(b, nowMillis: DateTime.utc(2026, 12, 6).millisecondsSinceEpoch);

void main() {
  const w = '11111111-1111-4111-8111-111111111111';
  const a = '22222222-2222-4222-8222-222222222222';
  const b = '33333333-3333-4333-8333-333333333333';
  var now = DateTime.utc(2026, 12, 6).millisecondsSinceEpoch;
  final clock = HlcClock('nodea', now: () => now);

  SyncRecord rec(String id, Map<String, Object?> v, {String? wallet = w, String type = 'txn'}) =>
      SyncRecord(id: id, type: type, walletId: wallet).setAll(v, clock);

  group('TsubakLayout', () {
    test('ghi rồi đọc lại khớp từng byte, sắp theo id, giữ bia mộ + HLC', () {
      final r1 = rec(b, {'amount': 5000, 'note': 'Phở'});
      final r2 = rec(a, {'name': 'Ví'}, type: 'wallet').markDeleted(clock);
      final bytes = TsubakLayout.encodeRecords([r1, r2]);
      final lines = utf8.decode(bytes).split('\n');
      expect(lines.last, isEmpty);
      expect(lines.first, contains(a)); // a < b
      final back = dec(bytes);
      expect(back.map((r) => r.id), [a, b]);
      expect(back[0].isDeleted, isTrue);
      expect(back[1].fields['note']!.hlc, r1.fields['note']!.hlc);
      expect(TsubakLayout.encodeRecords(back), bytes);
    });

    test('tệp rỗng ⇒ không bản ghi; dòng trống bỏ qua', () {
      expect(dec(Uint8List(0)), isEmpty);
      final one = TsubakLayout.encodeRecords([
        rec(a, {'x': 1}),
      ]);
      expect(dec(Uint8List.fromList([0x0a, ...one, 0x0a])), hasLength(1));
    });

    test('dòng hỏng, sai phiên bản bản ghi, trùng id ⇒ FormatException cho cả tệp', () {
      final good = TsubakLayout.encodeRecords([
        rec(a, {'x': 1}),
      ]);
      expect(
        () => dec(Uint8List.fromList([...good, ...utf8.encode('{"v":1')])),
        throwsFormatException,
      );
      expect(
        () =>
            dec(Uint8List.fromList(utf8.encode('{"v":9,"id":"$a","t":"txn","w":null,"f":{}}'))),
        throwsFormatException,
      );
      expect(() => dec(Uint8List.fromList([...good, ...good])), throwsFormatException);
      // Số thực bị từ chối (tiền là số nguyên).
      final float = '{"v":1,"id":"$a","t":"txn","w":null,"f":{"amount":[1.5,"${clock.tick()}"]}}';
      expect(() => dec(Uint8List.fromList(utf8.encode(float))), throwsFormatException);
    });

    test('HLC vượt giờ máy quá 24 giờ ⇒ từ chối cả tệp', () {
      final far = SyncRecord(
        id: a,
        type: 'txn',
        walletId: w,
      ).setAll({'amount': 1}, HlcClock('nodea', now: () => DateTime.utc(9999).millisecondsSinceEpoch));
      expect(() => dec(TsubakLayout.encodeRecords([far])), throwsFormatException);
      final soon = SyncRecord(id: a, type: 'txn', walletId: w).setAll({
        'amount': 1,
      }, HlcClock('nodea', now: () => DateTime.utc(2026, 12, 6, 23).millisecondsSinceEpoch));
      expect(dec(TsubakLayout.encodeRecords([soon])), hasLength(1));
    });

    test('đường dẫn ảnh: chỉ uuid chữ thường, không thoát thư mục', () {
      expect(TsubakLayout.imagePath(a), 'anh/$a.jpg');
      expect(TsubakLayout.attachmentIdOf('anh/$a.jpg'), a);
      expect(TsubakLayout.attachmentIdOf('anh/../$a.jpg'), isNull);
      expect(TsubakLayout.attachmentIdOf('anh/ABCDEF12-1111-4111-8111-111111111111.jpg'), isNull);
      expect(TsubakLayout.attachmentIdOf('records.jsonl'), isNull);
      expect(() => TsubakLayout.imagePath('../x'), throwsArgumentError);
    });

    test('hằng số bản kê', () {
      expect(TsubakLayout.app, 'qulythuchi');
      expect(TsubakLayout.schemaVersion, 1);
      now += 1000;
    });
  });
}
