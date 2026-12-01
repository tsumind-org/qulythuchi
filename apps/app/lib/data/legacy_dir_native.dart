import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// `CompanyName` trong `windows/runner/Runner.rc` trước TM7 (PR #100 đổi thành `TsuMIND`).
///
/// path_provider Windows đặt thư mục dữ liệu theo `%APPDATA%\<CompanyName>\<ProductName>`, nên bản
/// có tên mới sẽ không thấy CSDL + tệp kho khoá (DPAPI) của bản cũ nếu không chuyển. Rà soát:
/// `docs/security-reviews/20261201-b8-thu-muc-du-lieu-windows.md`.
const legacyWindowsCompany = 'TsuDEV'; // TMNC-EXCEPTION: tên thư mục dữ liệu của bản đã cài

/// Tệp kho khoá của flutter_secure_storage_windows (chứa khoá CSDL). Chép CUỐI CÙNG: có tệp này ở
/// thư mục mới nghĩa là bước chuyển đã xong (hoặc máy đã dùng thư mục mới) ⇒ không chép lại.
const secureStoreFile = 'flutter_secure_storage.dat';

const _tmpSuffix = '.tsumind-tmp';

enum LegacyDirResult { none, targetInUse, copied }

/// Lần chạy đầu sau khi đổi `CompanyName`: chép dữ liệu từ thư mục cũ sang thư mục mới.
///
/// Gọi TRƯỚC mọi truy cập SharedPreferences / kho khoá / CSDL. Lỗi ném ra ngoài: người gọi KHÔNG được
/// chạy tiếp (chạy tiếp sẽ tạo khoá + CSDL trống ở thư mục mới và bỏ rơi dữ liệu cũ).
Future<void> migrateLegacyAppDir() async {
  if (!Platform.isWindows) return;
  final dir = await getApplicationSupportDirectory();
  final sep = Platform.pathSeparator;
  final name = dir.path.split(sep).last;
  final old = Directory('${dir.parent.parent.path}$sep$legacyWindowsCompany$sep$name');
  copyLegacyAppDir(from: old, to: dir);
}

/// Chép toàn bộ [from] sang [to] (giữ nguyên [from] làm bản dự phòng). Chạy lại an toàn nếu bị ngắt
/// giữa chừng: [from] không đổi, [secureStoreFile] chỉ xuất hiện ở [to] sau khi mọi tệp khác đã chép.
LegacyDirResult copyLegacyAppDir({required Directory from, required Directory to}) {
  if (_same(from, to) || !File(_join(from.path, secureStoreFile)).existsSync()) return LegacyDirResult.none;
  if (File(_join(to.path, secureStoreFile)).existsSync()) return LegacyDirResult.targetInUse;
  to.createSync(recursive: true);
  _copyTree(from, to, skipTopLevel: secureStoreFile);
  _copyFile(File(_join(from.path, secureStoreFile)), _join(to.path, secureStoreFile));
  return LegacyDirResult.copied;
}

void _copyTree(Directory from, Directory to, {String? skipTopLevel}) {
  for (final e in from.listSync(followLinks: false)) {
    final name = e.path.split(Platform.pathSeparator).last;
    if (name == skipTopLevel || name.endsWith(_tmpSuffix)) continue;
    final dest = _join(to.path, name);
    if (e is File) {
      _copyFile(e, dest);
    } else if (e is Directory) {
      _copyTree(e, Directory(dest)..createSync(recursive: true));
    }
    // Liên kết tượng trưng: bỏ qua (app không tạo; không đi theo ra ngoài thư mục dữ liệu).
  }
}

/// Chép qua tệp tạm rồi đổi tên đè (Windows: MoveFileEx thay thế) ⇒ không để lại tệp chép dở.
void _copyFile(File src, String dest) {
  final tmp = src.copySync('$dest$_tmpSuffix');
  tmp.renameSync(dest);
}

bool _same(Directory a, Directory b) => a.absolute.path.toLowerCase() == b.absolute.path.toLowerCase();

String _join(String a, String b) => '$a${Platform.pathSeparator}$b';
