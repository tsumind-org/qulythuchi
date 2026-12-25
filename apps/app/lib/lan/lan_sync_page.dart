import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qulythuchi_core/qulythuchi_core.dart' show SyncRecord;
import 'package:tsumind_ui/tsumind_ui.dart';

import '../state/ledger_repository.dart' show LanMergeResult;
import '../state/providers.dart';
import '../state/update_gate.dart';
import '../ui/widgets/common.dart';
import 'lan_backend.dart';
import 'lan_bridge.dart';

/// Màn "Đồng bộ thiết bị" (NB1c-2, ADR-0027): màn chung của `tsumind_ui` + cầu nối sổ ↔ kho `tsulink`.
/// L4: kho và cổng chỉ mở trong lúc màn này hiện; rời màn ⇒ đóng.
class LanSyncPage extends ConsumerStatefulWidget {
  const LanSyncPage({super.key});

  @override
  ConsumerState<LanSyncPage> createState() => _LanSyncPageState();
}

class _LanSyncPageState extends ConsumerState<LanSyncPage> {
  static const _multicast = MethodChannel('com.tsumind.qulythuchi/multicast');
  static bool get _android => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  LanSession? _session;
  BridgedLinkController? _controller;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_open());
  }

  Future<void> _open() async {
    try {
      if (_android) await _multicast.invokeMethod<bool>('acquire').catchError((Object _) => false);
      final notifier = ref.read(ledgerProvider.notifier);
      final ledger = _NotifierLedger(notifier, () => ref.read(sessionProvider) == SessionStatus.unlocked);
      final s = await LanBackend.open(ref.read(servicesProvider).keyStorage, ledgerHasState: ledger.lanState() != null);
      if (!mounted) {
        await s.dispose();
        return;
      }
      // Kho mới (lần đầu hoặc tạo lại) ⇒ con trỏ/băm cũ không còn khớp. Lưu ngay trạng thái trống để lần mở sau biết sổ
      // này đã có kho (không xoá nhầm kho kèm danh sách máy đã ghép đôi).
      if (s.freshStore || ledger.lanState() == null) ledger.saveLanState(LanBridge.emptyState());
      setState(() {
        _session = s;
        _controller = BridgedLinkController(s.controller, LanBridge(s.store, ledger), onPulled: _onPulled);
      });
    } on Object {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _onPulled(LanPullResult r) {
    if (!mounted) return;
    final l = context.l10n;
    if (r.clockAhead > 0) {
      context.toast(l.lanClockAhead(r.clockAhead));
    } else if (r.changedLedger) {
      context.toast(l.lanMerged(r.added + r.updated));
    }
  }

  @override
  void dispose() {
    final s = _session;
    final c = _controller;
    _session = null;
    _controller = null;
    // Đóng cầu nối trước (chờ lượt kéo dở xong) rồi mới giải phóng kho `tsulink`.
    if (s != null) {
      unawaited(() async {
        await c?.close().catchError((Object _) {});
        await s.dispose();
      }());
    }
    if (_android) unawaited(_multicast.invokeMethod<bool>('release').catchError((Object _) => false));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Sổ bị khoá (app quay lại sau thời gian chờ) ⇒ đóng cổng ngay, không chờ router huỷ màn.
    ref.listen(sessionProvider, (_, next) {
      if (next != SessionStatus.unlocked) unawaited(_controller?.close().catchError((Object _) {}));
    });
    ref.listen(updateLockedProvider, (_, khoa) {
      if (khoa) unawaited(_controller?.close().catchError((Object _) {}));
    });
    final l = context.l10n;
    final c = _controller;
    if (c == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l.lanTitle)),
        body: Center(
          child: _failed
              ? Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(l.lanOpenFailed, textAlign: TextAlign.center),
                )
              : const CircularProgressIndicator(),
        ),
      );
    }
    return TsuLinkSyncScreen(controller: c, scanQr: _scanQr);
  }

  Future<String?> _scanQr(BuildContext context) =>
      Navigator.of(context).push<String>(MaterialPageRoute(builder: (_) => const _LanScanPage()));
}

/// Bọc controller của `tsumind_ui_link`: đẩy sổ vào kho trước khi mở cổng/đồng bộ, kéo về sau mỗi phiên (cả phiên máy
/// kia chủ động nối tới - qua [TsuLinkController.changes]). Các lượt đẩy/kéo chạy tuần tự.
class BridgedLinkController implements TsuLinkController, TsuLinkAccessControl {
  BridgedLinkController(this._inner, this._bridge, {this.onPulled});

  final TsuLinkController _inner;
  final LanBridge _bridge;
  final void Function(LanPullResult)? onPulled;

  /// Nghe phiên máy kia nối tới - chỉ trong lúc cổng mở (màn đóng/mở lại theo vòng đời app ⇒ đăng ký lại ở [open]).
  StreamSubscription<void>? _sub;
  Future<void> _tail = Future.value();

  Future<T> _serial<T>(Future<T> Function() body) {
    final run = _tail.then((_) => body());
    _tail = run.then((_) {}, onError: (Object _) {});
    return run;
  }

  Future<void> _push() => _serial(_bridge.push);

  Future<LanPullResult> _pull() => _serial(() async {
    final r = await _bridge.pull();
    onPulled?.call(r);
    return r;
  });

  @override
  Future<TsuLinkSelf> open() async {
    await _push();
    final self = await _inner.open();
    _sub ??= _inner.changes.listen((_) => unawaited(_pull().then<void>((_) {}, onError: (Object _) {})));
    return self;
  }

  /// Ngừng nghe, CHỜ lượt đẩy/kéo đang chạy xong (không dùng kho sau khi đóng), rồi đóng cổng. Gọi lại được.
  @override
  Future<void> close() async {
    final s = _sub;
    _sub = null;
    await s?.cancel();
    await _tail;
    await _inner.close();
  }

  @override
  Stream<void> get changes => _inner.changes;

  @override
  Future<List<TsuLinkDevice>> devices() => _inner.devices();

  @override
  Future<bool> removeDevice(String fingerprint) => _inner.removeDevice(fingerprint);

  @override
  Future<TsuLinkHost> startHost() => _inner.startHost();

  @override
  Future<TsuLinkDevice> joinQr(String uri, {TsuLinkCancel? cancel}) => _inner.joinQr(uri, cancel: cancel);

  @override
  Stream<TsuLinkPeer> discover({TsuLinkCancel? cancel}) => _inner.discover(cancel: cancel);

  @override
  Future<TsuLinkSas> joinSas(TsuLinkPeer peer, {TsuLinkCancel? cancel}) => _inner.joinSas(peer, cancel: cancel);

  /// Hai vòng phiên LUÔN chạy: máy đầu nghe hợp nhất phần máy này gửi rồi GHI NGƯỢC vào kho của nó - máy này không thấy
  /// được việc đó, nên vòng hai mang bản hợp nhất về (thường hội tụ trong một lần bấm; máy kia ghi ngược chậm thì lần bấm sau). Vòng hai rẻ: chỉ trao phần nhật ký mới.
  @override
  Stream<TsuLinkProgress> sync(String fingerprint, {TsuLinkCancel? cancel}) async* {
    await _push();
    yield* _inner.sync(fingerprint, cancel: cancel);
    await _pull();
    if (cancel?.isCancelled ?? false) return;
    await _push();
    yield* _inner.sync(fingerprint, cancel: cancel);
    await _pull();
  }

  @override
  Future<bool> setDeviceAccess(String fingerprint, TsuLinkAccess access) {
    final inner = _inner;
    if (inner is TsuLinkAccessControl) return (inner as TsuLinkAccessControl).setDeviceAccess(fingerprint, access);
    return Future.value(false);
  }
}

/// Sổ qua [LedgerNotifier]; sổ bị khoá ⇒ mọi thao tác ném lỗi (lượt kéo dừng, KHÔNG lưu con trỏ - không hợp nhất vào kho
/// rỗng của phiên đã khoá rồi bỏ qua mất thay đổi).
final class _NotifierLedger implements LanLedger {
  _NotifierLedger(this._n, this._unlocked);
  final LedgerNotifier _n;
  final bool Function() _unlocked;

  LedgerNotifier get _ok {
    if (!_unlocked()) throw StateError('Sổ đang khoá');
    return _n;
  }

  @override
  List<SyncRecord> exportRecords() => _ok.exportRecords();
  @override
  SyncRecord? currentRecord(String id) => _ok.currentRecord(id);
  @override
  LanMergeResult mergeFromPeer(List<SyncRecord> records) => _ok.mergeFromPeer(records);
  @override
  Uint8List? lanState() => _ok.lanState();
  @override
  void saveLanState(Uint8List state) => _ok.saveLanState(state);
}

class _LanScanPage extends StatefulWidget {
  const _LanScanPage();

  @override
  State<_LanScanPage> createState() => _LanScanPageState();
}

class _LanScanPageState extends State<_LanScanPage> {
  final _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  bool _done = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_done) return;
    for (final raw in capture.barcodes.map((b) => b.rawValue).whereType<String>()) {
      // URI ghép đôi `tsulink:1?...` ngắn; tsulink tự kiểm nội dung.
      if (!raw.startsWith('tsulink:') || raw.length > 2048) continue;
      _done = true;
      Navigator.of(context).pop(raw);
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.lanScanTitle)),
      body: MobileScanner(
        controller: _controller,
        onDetect: _onDetect,
        errorBuilder: (context, error) => Center(
          child: Padding(padding: const EdgeInsets.all(24), child: Text(l.qrCameraError)),
        ),
      ),
    );
  }
}
