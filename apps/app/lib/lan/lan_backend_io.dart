import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:qulythuchi_core/qulythuchi_core.dart' show TsubakLayout;
import 'package:tsulink/tsulink.dart';
import 'package:tsumind_ui/tsumind_ui.dart' show TsuLinkController;
import 'package:tsumind_ui_link/tsumind_ui_link.dart';

import '../data/key_storage.dart';
import 'lan_backend.dart';
import 'lan_bridge.dart';
import 'tsulink_runtime_io.dart';

const bool supported = true;

/// Lược đồ dữ liệu trao qua `tsulink` (L5): đổi khuôn giá trị trong bảng `r` ⇒ tăng số này.
const int lanSchemaVersion = 1;

const _kIdentity = 'qt.lan.identity';
const _kStorageKey = 'qt.lan.storekey';

Future<Directory> _dataDir() async {
  final base = await getApplicationSupportDirectory();
  return Directory('${base.path}${Platform.pathSeparator}tsulink');
}

/// Bí danh quảng bá qua mDNS khi màn mở: tên chung theo hệ điều hành, KHÔNG dùng tên máy (thường chứa tên thật).
String _alias() {
  if (Platform.isAndroid) return 'Điện thoại Android';
  if (Platform.isIOS) return 'iPhone';
  if (Platform.isWindows) return 'Máy tính Windows';
  if (Platform.isMacOS) return 'Máy Mac';
  if (Platform.isLinux) return 'Máy tính Linux';
  return 'Máy tính';
}

Future<LinkIdentity> _identity(KeyStorage keys) async {
  final raw = await keys.read(_kIdentity);
  if (raw != null) {
    final j = jsonDecode(raw) as Map<String, Object?>;
    return LinkIdentity(certDer: base64.decode(j['c']! as String), keyPkcs8Der: base64.decode(j['k']! as String));
  }
  final id = await generateIdentity();
  // Lưu TRƯỚC khi dùng: mất khoá = phải ghép đôi lại mọi máy.
  await keys.write(_kIdentity, jsonEncode({'c': base64.encode(id.certDer), 'k': base64.encode(id.keyPkcs8Der)}));
  return id;
}

Future<List<int>> _storageKey(KeyStorage keys) async {
  final raw = await keys.read(_kStorageKey);
  if (raw != null) return base64.decode(raw);
  final k = await generateStorageKey();
  await keys.write(_kStorageKey, base64.encode(k));
  return k;
}

Future<LanSession> open(KeyStorage keys, {required bool ledgerHasState}) async {
  if (!keys.supported) throw UnsupportedError('Máy không có kho khoá an toàn');
  await ensureTsulink();
  final dir = await _dataDir();
  // Sổ chưa từng soi gương mà kho đã có ⇒ kho của một sổ trước (đã xoá/tạo lại, hoặc xoá kho lỗi giữa chừng) ⇒ bỏ.
  if (!ledgerHasState && dir.existsSync()) await dir.delete(recursive: true);
  final freshStore = !dir.existsSync();
  await dir.create(recursive: true);
  final alias = _alias();
  final node = await LinkNode.openEncrypted(
    dataDir: dir.path,
    app: TsubakLayout.app,
    alias: alias,
    schemaVersion: lanSchemaVersion,
    identity: await _identity(keys),
    storageKey: await _storageKey(keys),
  );
  return _Session(
    node,
    LinkNodeController(node: node, alias: alias),
    freshStore: freshStore,
  );
}

Future<void> wipe(KeyStorage keys) async {
  try {
    final dir = await _dataDir();
    if (dir.existsSync()) await dir.delete(recursive: true);
  } finally {
    await keys.delete(_kIdentity);
    await keys.delete(_kStorageKey);
  }
}

final class _Session implements LanSession {
  _Session(this._node, this._controller, {required this.freshStore}) : store = _NodeStore(_node);

  @override
  final bool freshStore;

  final LinkNode _node;
  final LinkNodeController _controller;

  @override
  final LanStore store;

  @override
  TsuLinkController get controller => _controller;

  @override
  Future<void> dispose() async {
    await _controller.close();
    _node.dispose();
  }
}

final class _NodeStore implements LanStore {
  _NodeStore(this._node);
  final LinkNode _node;

  @override
  Future<void> write(String table, String key, String valueJson) =>
      _node.write(table: table, key: key, valueJson: valueJson);

  @override
  Future<String?> read(String table, String key) => _node.read(table: table, key: key);

  @override
  Future<List<LanChange>> changesAfter(int after, int limit) async => [
    for (final c in await _node.changesAfter(after: after, limit: limit))
      LanChange(seq: c.seq, table: c.table, key: c.key, valueJson: c.valueJson),
  ];
}
