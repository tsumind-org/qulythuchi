import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qulythuchi/domain/default_categories.dart';
import 'package:qulythuchi/state/ledger_repository.dart';
import 'package:qulythuchi/state/providers.dart';
import 'package:qulythuchi_core/qulythuchi_core.dart';

import 'helpers.dart';

/// P7b ảnh đính kèm E2EE (ADR-0017) - phần cục bộ (đồng bộ máy chủ đã gỡ ở NB1b-2, ADR-0025).
SanitizedImage photo(String marker) => SanitizedImage(
  bytes: Uint8List.fromList([0xff, 0xd8, ...utf8.encode('hoa-don-$marker'), 0xff, 0xd9]),
  width: 4,
  height: 3,
);

final class Device {
  Device(this.services, this.c);
  final AppServices services;
  final ProviderContainer c;
  LedgerNotifier get ledger => c.read(ledgerProvider.notifier);
  LedgerData get data => c.read(ledgerProvider);
}

Future<Device> device() async {
  final services = makeServices(await testSodium());
  final c = ProviderContainer(overrides: [servicesProvider.overrideWithValue(services)]);
  addTearDown(c.dispose);
  c.read(sessionProvider.notifier).createAccount(testPassword, DefaultCategoryLocale.vi);
  c.read(sessionProvider.notifier).finishOnboarding();
  return Device(services, c);
}

Wallet cash(Device d, [String name = 'Tiền mặt']) =>
    d.ledger.saveWallet(Wallet(id: d.ledger.newId(), name: name, type: WalletType.cash, currency: Currency.vnd));

Txn spend(Device d, String walletId, int amount) => d.ledger.saveTxn(
  Txn(id: d.ledger.newId(), walletId: walletId, kind: TxnKind.expense, amount: amount, date: CivilDate(2026, 11, 19)),
);

void main() {
  test('tối đa 5 ảnh; xóa giao dịch xóa luôn ảnh; đổi ví mã hóa lại ảnh sang ví/giao dịch mới', () async {
    final a = await device();
    final w1 = cash(a);
    final w2 = cash(a, 'Ngân hàng');
    final t = spend(a, w1.id, 1000);
    for (var i = 0; i < Attachment.maxPerTxn; i++) {
      a.ledger.addAttachment(t.id, photo('$i'));
    }
    expect(
      () => a.ledger.addAttachment(t.id, photo('6')),
      throwsA(isA<LedgerException>().having((e) => e.code, 'code', 'tooManyAttachments')),
    );

    final moved = a.ledger.saveTxn(a.data.txn(t.id)!.copyWithWallet(w2.id));
    expect(moved.id, isNot(t.id));
    expect(a.ledger.attachmentsOf(t.id), isEmpty);
    final now = a.ledger.attachmentsOf(moved.id);
    expect(now, hasLength(5));
    expect(now.every((x) => x.walletId == w2.id), isTrue);
    final repo = a.c.read(repositoryProvider);
    expect(now.map((x) => utf8.decode(repo.openAttachment(x)!.sublist(2, 11))).toSet(), hasLength(5));

    a.ledger.deleteTxn(moved.id);
    expect(a.ledger.attachmentsOf(moved.id), isEmpty);
  });
}

extension on Txn {
  Txn copyWithWallet(String walletId) =>
      Txn(id: id, walletId: walletId, kind: kind, amount: amount, date: date, note: note);
}
