import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated_io.dart' show ExternalLibrary;
import 'package:tsulink/tsulink.dart';

/// Test trên máy dựng: đường dẫn `libtsulink_dart.*` dựng từ đúng bản ghim (app thật nạp thư viện đi kèm plugin).
@visibleForTesting
String? tsulinkLibraryOverride;

Future<void>? _init;

/// Nạp thư viện Rust của `tsulink` một lần, chỉ khi người dùng thật sự sao lưu/đồng bộ (không làm chậm khởi động).
Future<void> ensureTsulink() => _init ??=
    RustLib.init(externalLibrary: tsulinkLibraryOverride == null ? null : ExternalLibrary.open(tsulinkLibraryOverride!))
        .catchError((Object e) {
          _init = null;
          throw e;
        });
