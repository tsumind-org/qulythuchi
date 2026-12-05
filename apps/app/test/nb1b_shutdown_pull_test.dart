import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:qulythuchi/data/record_store.dart';
import 'package:qulythuchi/state/providers.dart';
import 'package:qulythuchi/sync/api_client.dart';
import 'package:qulythuchi_core/qulythuchi_core.dart';

import 'fake_sync_server.dart';
import 'helpers.dart' show testPassword;
import 'p7b_attachments_test.dart' show cash, photo;
import 'p9_shared_test.dart' show Device, device, spend;

/// NB1b-1 (ADR-0025 mục 4a, phiếu rà soát `docs/security-reviews/20261205-nb1b-go-dong-bo-may-chu.md` ca 4): "Kéo về và
/// sao lưu" kéo bản ghi + tải mọi ảnh chỉ còn trên máy chủ vào CSDL cục bộ trước khi bản sau gỡ đồng bộ.
void main() {
  late FakeSyncServer server;
  setUp(() => server = FakeSyncServer());

  /// Máy A gắn [n] ảnh rồi đồng bộ; máy B (cùng tài khoản) nhận bản ghi nhưng CHƯA có ảnh nào.
  Future<(Device, List<Attachment>)> secondDevice(int n) async {
    final a = await device(server, 'an');
    final t = spend(a, cash(a).id, 50000, note: 'Siêu thị');
    for (var i = 0; i < n; i++) {
      a.ledger.addAttachment(t.id, photo('$i'));
    }
    await a.sync.syncNow();
    expect(server.r2, hasLength(n));
    final b = await device(server, 'an', withAccount: false);
    await b.sync.adoptRemote((await b.sync.fetchRemoteAccount())!, password: testPassword);
    await b.sync.syncNow();
    final atts = b.ledger.attachmentsOf(b.data.txns.single.id);
    expect(b.c.read(repositoryProvider).attachmentsMissingLocally(), hasLength(n));
    return (b, atts);
  }

  test('tải mọi ảnh còn thiếu vào CSDL cục bộ, mở được; bấm lần hai không tải lại', () async {
    final (b, atts) = await secondDevice(2);
    final r = await b.sync.pullForShutdown();
    expect(r.complete, isTrue);
    expect((r.downloaded, r.notOnServer, r.failed), (2, 0, 0));
    final repo = b.c.read(repositoryProvider);
    for (final a in atts) {
      expect(b.ledger.attachmentState(a.id), BlobState.synced);
      final plain = repo.openAttachment(a)!;
      expect(utf8.decode(plain.sublist(2, plain.length - 2)), startsWith('hoa-don-'));
    }
    expect(repo.attachmentsMissingLocally(), isEmpty);

    // Máy chủ đóng sau đó: ảnh vẫn mở được từ CSDL cục bộ.
    server.offline = true;
    for (final a in atts) {
      expect(repo.openAttachment(a), isNotNull);
    }
    server.offline = false;
    final again = await b.sync.pullForShutdown();
    expect((again.complete, again.downloaded), (true, 0));
  });

  test('bản ghi mới ở máy khác cũng được kéo về trước khi tải ảnh', () async {
    final (b, _) = await secondDevice(0);
    final a = await device(server, 'an', withAccount: false);
    await a.sync.adoptRemote((await a.sync.fetchRemoteAccount())!, password: testPassword);
    await a.sync.syncNow();
    final t = spend(a, a.data.wallets.single.id, 12000, note: 'Cà phê');
    a.ledger.addAttachment(t.id, photo('ca-phe'));
    await a.sync.syncNow();

    final r = await b.sync.pullForShutdown();
    expect((r.complete, r.downloaded), (true, 1));
    expect(b.data.txns.map((x) => x.note), contains('Cà phê'));
  });

  test('ảnh không còn trên máy chủ ⇒ đếm notOnServer, không lỗi', () async {
    final (b, _) = await secondDevice(2);
    server.r2.remove(server.r2.keys.first);
    final r = await b.sync.pullForShutdown();
    expect(r.complete, isTrue, reason: 'ảnh máy chủ không còn thì không lấy lại được - không chặn sao lưu');
    expect((r.downloaded, r.notOnServer, r.failed), (1, 1, 0));
  });

  test('máy chủ độc tráo bản mã giữa hai ảnh ⇒ không lưu ảnh nào (failed), không ném', () async {
    final (b, atts) = await secondDevice(2);
    final [k1, k2] = server.r2.keys.toList();
    final x = server.r2[k1]!;
    server.r2[k1] = server.r2[k2]!;
    server.r2[k2] = x;
    final r = await b.sync.pullForShutdown();
    expect((r.error, r.complete), (null, false), reason: 'ảnh hỏng ⇒ chưa đủ, giao diện hỏi trước khi lưu sao lưu');
    expect((r.downloaded, r.failed), (0, 2));
    for (final a in atts) {
      expect(b.ledger.attachmentState(a.id), isNull, reason: 'không đệm bản mã không mở được');
    }
  });

  test('mất mạng ⇒ báo mã network, ảnh chưa tải vẫn được liệt kê để bấm lại', () async {
    final (b, _) = await secondDevice(1);
    server.offline = true;
    final r = await b.sync.pullForShutdown();
    expect(r.error, ApiException.network);
    expect(b.c.read(repositoryProvider).attachmentsMissingLocally(), hasLength(1));
    server.offline = false;
    expect((await b.sync.pullForShutdown()).downloaded, 1);
  });

  test('chưa đăng nhập đồng bộ ⇒ signedOut, không gọi máy chủ', () async {
    final a = await device(server, 'an');
    await a.sync.signOut();
    final before = server.requests;
    expect((await a.sync.pullForShutdown()).error, 'signedOut');
    expect(server.requests, before);
  });
}
