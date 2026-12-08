import '../data/key_storage.dart';
import 'lan_backend.dart';

const bool supported = false;

Future<LanSession> open(KeyStorage keys, {required bool ledgerHasState}) =>
    throw UnsupportedError('Đồng bộ mạng nội bộ không có trên web');

Future<void> wipe(KeyStorage keys) async {}
