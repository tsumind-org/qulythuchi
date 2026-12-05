import 'dart:io';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:qulythuchi/domain/default_categories.dart';
import 'package:qulythuchi/pro/channel.dart';
import 'package:qulythuchi/pro/pro_controller.dart';
import 'package:qulythuchi/state/ledger_repository.dart';
import 'package:qulythuchi_core/qulythuchi_core.dart';

import 'helpers.dart';

/// NB1b-2, phiếu rà soát `docs/security-reviews/20261205-nb1b-go-dong-bo-may-chu.md` mục 4 ca 6: cổng tĩnh không bắt URL
/// ghép chuỗi (AKB LES-20261204-2132-0ef3) ⇒ chạy app với mọi kết nối mạng bị chặn và đếm số lần thử.
final class _NoNetworkHttp extends HttpOverrides {
  int attempts = 0;
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    attempts++;
    throw const SocketException('chế độ máy bay (test)');
  }
}

final class _NoNetworkIo extends IOOverrides {
  int attempts = 0;
  @override
  Future<Socket> socketConnect(dynamic host, int port, {dynamic sourceAddress, int sourcePort = 0, Duration? timeout}) {
    attempts++;
    throw const SocketException('chế độ máy bay (test)');
  }

  @override
  Future<ConnectionTask<Socket>> socketStartConnect(
    dynamic host,
    int port, {
    dynamic sourceAddress,
    int sourcePort = 0,
  }) {
    attempts++;
    throw const SocketException('chế độ máy bay (test)');
  }
}

void main() {
  for (final channel in [DistChannel.direct, DistChannel.play]) {
    testWidgets('chế độ máy bay (${channel.name}): mở khoá, các màn chính, Pro - không một kết nối mạng nào', (
      tester,
    ) async {
      final sodium = await tester.runAsync(testSodium);
      final services = makeServices(sodium!);
      services.vault.createAccount(testPassword);
      // NB1b-3: có dữ liệu thật để các màn báo cáo/ngân sách/thuế chạy đủ nhánh tính toán.
      final repo = LedgerRepository(services.store, services.vault)..seedDefaultCategories(DefaultCategoryLocale.vi);
      final w = repo.saveWallet(
        Wallet(id: repo.newId(), name: 'Ví', type: WalletType.cash, currency: Currency.vnd, openingBalance: 1000000),
      );
      final today = CivilDate.fromDateTime(DateTime.now());
      repo.saveTxn(Txn(id: repo.newId(), walletId: w.id, kind: TxnKind.expense, amount: 50000, date: today));
      repo.saveTxn(Txn(id: repo.newId(), walletId: w.id, kind: TxnKind.income, amount: 300000, date: today));
      final http = _NoNetworkHttp();
      final io = _NoNetworkIo();
      final oldHttp = HttpOverrides.current;
      final oldIo = IOOverrides.current;
      HttpOverrides.global = http;
      IOOverrides.global = io;
      addTearDown(() {
        HttpOverrides.global = oldHttp;
        IOOverrides.global = oldIo;
      });

      await setSurface(tester, const Size(390, 844));
      await pumpApp(
        tester,
        services,
        extra: [
          distChannelProvider.overrideWithValue(channel),
          // Bản Play: thư viện cửa hàng là kênh hệ thống (E3), không phải HttpClient của app - test thay bằng null.
          storePurchasesProvider.overrideWithValue(null),
        ],
      );
      final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
      for (final path in [
        '/overview',
        '/transactions',
        '/plan',
        '/wallets',
        '/more',
        '/more/pro',
        '/more/data',
        '/more/settings',
        '/more/auto-import',
        '/more/rates',
        '/more/reports',
        '/more/tax',
      ]) {
        router.go(path);
        await settle(tester);
        expect(tester.takeException(), isNull, reason: path);
      }
      // QR thanh toán: đọc mã VietQR rồi chỉ sao chép/ghi khoản chi - không còn liên kết dl.vietqr.io (ADR-0025).
      router.go('/more/qr');
      await settle(tester);
      await scrollTo(tester, find.byKey(const Key('qr.paste')));
      await tester.enterText(
        find.byKey(const Key('qr.paste')),
        VietQr.build(bin: '970436', account: '0011001234567', amount: 150000, message: 'Tien dien'),
      );
      await centerOn(tester, find.byKey(const Key('qr.read')));
      await tester.tap(find.byKey(const Key('qr.read')));
      await settle(tester);
      expect(find.byKey(const Key('qr.openBank')), findsNothing);
      // Xuất báo lỗi ra tệp: hộp thoại hiện nội dung cục bộ, không có đường mạng.
      router.go('/more/settings');
      await settle(tester);
      await scrollTo(tester, find.byKey(const Key('settings.diag')));
      await tester.tap(find.byKey(const Key('settings.diag')));
      await settle(tester);
      expect(find.byKey(const Key('diag.text')), findsOneWidget);
      await tester.tap(find.byKey(const Key('diag.copy')));
      await settle(tester);
      expect(tester.takeException(), isNull);
      final c = ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));
      await tester.runAsync(() => c.read(proProvider.notifier).refresh());
      await settle(tester);

      expect(http.attempts, 0, reason: 'có HttpClient được tạo');
      expect(io.attempts, 0, reason: 'có Socket.connect');
    });
  }
}
