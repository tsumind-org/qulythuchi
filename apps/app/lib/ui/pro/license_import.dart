import 'dart:convert';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:tsumind_ui/tsumind_ui.dart' show TsuLicenseError, TsuLicenseException;

import '../../l10n/app_localizations.dart';
import '../../pro/license_keys.dart';
import '../../pro/pro_controller.dart';
import '../../theme/app_theme.dart';
import '../../theme/tokens.g.dart';
import '../widgets/common.dart';

/// Quét QR chỉ ở điện thoại (máy tính thường không có camera sau; dùng tệp hoặc dán).
bool get licenseScanSupported =>
    !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

/// Lỗi nhập giấy phép ⇒ câu cho người dùng (không lộ chi tiết kỹ thuật).
String licenseErrorText(AppLocalizations l, Object e) => switch (e) {
  TsuLicenseException(error: TsuLicenseError.revoked) => l.proLicenseRevoked,
  TsuLicenseException() => l.proLicenseBad,
  _ => l.proLicenseUnavailable,
};

/// Nhập `.tsulic` (PRODUCT_POLICY 7.4): chọn tệp, dán chuỗi hoặc quét QR. Không mạng, không tài khoản.
class LicenseImportCard extends ConsumerStatefulWidget {
  const LicenseImportCard({super.key});

  @override
  ConsumerState<LicenseImportCard> createState() => _LicenseImportCardState();
}

class _LicenseImportCardState extends ConsumerState<LicenseImportCard> {
  bool _busy = false;

  Future<void> _import(String? text) async {
    if (text == null || text.trim().isEmpty || !mounted) return;
    final l = context.l10n;
    setState(() => _busy = true);
    try {
      await ref.read(proProvider.notifier).importLicense(text);
      if (mounted) context.toast(l.proLicenseOk);
    } on Object catch (e) {
      if (mounted) context.toast(licenseErrorText(l, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _file() async {
    final file = await openFile(
      acceptedTypeGroups: const [
        XTypeGroup(label: 'TsuMIND (.tsulic)', extensions: ['tsulic', 'txt'], mimeTypes: ['text/plain']),
      ],
    );
    if (file == null) return;
    // Đọc tối đa [licenseMaxInput] byte - tệp lớn hơn không thể là giấy phép.
    if (await file.length() > licenseMaxInput) {
      if (mounted) context.toast(context.l10n.proLicenseBad);
      return;
    }
    String text;
    try {
      text = utf8.decode(await file.readAsBytes());
    } on FormatException {
      if (mounted) context.toast(context.l10n.proLicenseBad);
      return;
    }
    await _import(text);
  }

  Future<void> _paste() async {
    final text = await showDialog<String>(context: context, builder: (_) => const _PasteDialog());
    await _import(text);
  }

  Future<void> _scan() async {
    final text = await Navigator.of(context).push<String>(MaterialPageRoute(builder: (_) => const LicenseScanPage()));
    await _import(text);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final available = ref.watch(licenseStoreProvider) != null;
    final theme = Theme.of(context);
    return Card(
      key: const Key('license-card'),
      child: Padding(
        padding: const EdgeInsets.all(QtSpace.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.proLicenseTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: QtSpace.s2),
            Text(available ? l.proLicenseBody : l.proLicenseUnavailable),
            if (available) ...[
              const SizedBox(height: QtSpace.s3),
              Wrap(
                spacing: QtSpace.s2,
                runSpacing: QtSpace.s2,
                children: [
                  OutlinedButton.icon(
                    key: const Key('license.file'),
                    onPressed: _busy ? null : _file,
                    icon: const Icon(Icons.file_open_outlined),
                    label: Text(l.proLicenseFile),
                  ),
                  OutlinedButton.icon(
                    key: const Key('license.paste'),
                    onPressed: _busy ? null : _paste,
                    icon: const Icon(Icons.content_paste),
                    label: Text(l.proLicensePaste),
                  ),
                  if (licenseScanSupported)
                    OutlinedButton.icon(
                      key: const Key('license.scan'),
                      onPressed: _busy ? null : _scan,
                      icon: const Icon(Icons.qr_code_scanner),
                      label: Text(l.proLicenseScan),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Hộp thoại dán chuỗi `.tsulic` - tự giữ [TextEditingController] (huỷ khi hộp thoại đóng hẳn).
class _PasteDialog extends StatefulWidget {
  const _PasteDialog();

  @override
  State<_PasteDialog> createState() => _PasteDialogState();
}

class _PasteDialogState extends State<_PasteDialog> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(l.proLicensePaste),
      content: TextField(
        key: const Key('license.paste.field'),
        controller: _ctrl,
        autofocus: true,
        minLines: 3,
        maxLines: 6,
        maxLength: licenseMaxInput,
        decoration: InputDecoration(hintText: l.proLicensePasteHint, counterText: ''),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.actionCancel)),
        FilledButton(
          key: const Key('license.paste.ok'),
          onPressed: () => Navigator.pop(context, _ctrl.text),
          child: Text(l.proLicenseImport),
        ),
      ],
    );
  }
}

/// Quét QR chứa chuỗi `.tsulic`; trả chuỗi đầu tiên đọc được (kiểm ở [ProController.importLicense]).
class LicenseScanPage extends StatefulWidget {
  const LicenseScanPage({super.key});

  @override
  State<LicenseScanPage> createState() => _LicenseScanPageState();
}

class _LicenseScanPageState extends State<LicenseScanPage> {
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
      if (raw.length > licenseMaxInput) continue;
      _done = true;
      Navigator.of(context).pop(raw);
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    return Scaffold(
      appBar: AppBar(title: Text(l.proLicenseScan)),
      body: Column(
        children: [
          Expanded(
            child: MobileScanner(
              controller: _controller,
              onDetect: _onDetect,
              errorBuilder: (context, error) => Center(
                child: Padding(padding: const EdgeInsets.all(QtSpace.s6), child: Text(l.qrCameraError)),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            color: p.bgSurface,
            padding: const EdgeInsets.all(QtSpace.s4),
            child: Text(l.proLicenseScanHint),
          ),
        ],
      ),
    );
  }
}
