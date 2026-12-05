import 'package:file_saver/file_saver.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../../state/providers.dart';
import '../../state/sync_controller.dart';
import '../../theme/app_theme.dart';
import '../../theme/tokens.g.dart';
import '../data/data_page.dart' show fileStamp, saveBytes;
import '../widgets/common.dart';
import 'account_page.dart' show syncErrorText;

/// NB1b-1 (ADR-0025 mục 4a "bản cuối còn đồng bộ"): chỉ hiện khi máy còn đăng nhập đồng bộ. Báo đồng bộ qua máy chủ sắp
/// ngừng; nút "Kéo về và sao lưu" kéo mọi bản ghi + ảnh còn thiếu về CSDL cục bộ rồi lưu tệp sao lưu mã hóa `.qtbak`.
/// Gỡ cùng mã đồng bộ ở NB1b-2.
class SyncShutdownCard extends ConsumerStatefulWidget {
  const SyncShutdownCard({super.key, this.bottomGap = 0});

  /// Khoảng trống dưới thẻ (chỉ khi thẻ hiện) - màn Tổng quan cách thẻ kế tiếp.
  final double bottomGap;

  @override
  ConsumerState<SyncShutdownCard> createState() => _SyncShutdownCardState();
}

class _SyncShutdownCardState extends ConsumerState<SyncShutdownCard> {
  bool _busy = false;
  ShutdownPullReport? _last;

  Future<void> _run() async {
    final l = context.l10n;
    setState(() => _busy = true);
    try {
      final report = await ref.read(syncProvider.notifier).pullForShutdown();
      if (!mounted) return;
      setState(() => _last = report);
      if (!report.complete && !(await _confirmPartial(l, report))) return;
      if (!mounted) return;
      final vault = ref.read(servicesProvider).vault;
      final bytes = vault.createBackup(ref.read(ledgerProvider.notifier).newId());
      final saved = await saveBytes('qulythuchi-${fileStamp()}', 'qtbak', bytes, MimeType.other);
      if (mounted) context.toast(saved ? l.backupDone : l.exportCancelled);
    } on Object {
      if (mounted) context.toast(l.errGeneric);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Kéo về chưa xong (mất mạng, máy chủ lỗi): hỏi có lưu sao lưu phần đang có trên máy không.
  Future<bool> _confirmPartial(AppLocalizations l, ShutdownPullReport r) async =>
      await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l.shutdownPartialTitle),
          content: Text(
            [
              if (r.error != null) _errorText(l, r.error),
              if (r.failed > 0) l.shutdownFailed(r.failed),
              l.shutdownPartialBody,
            ].join('\n\n'),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.actionCancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.shutdownPartialSave)),
          ],
        ),
      ) ??
      false;

  String _errorText(AppLocalizations l, String? code) => switch (code) {
    'locked' || 'blocked' || 'generic' => l.syncErrGeneric,
    _ => syncErrorText(l, code),
  };

  String? _summary(AppLocalizations l) {
    final r = _last;
    if (r == null) return null;
    return [
      if (r.complete) l.shutdownPulled else if (r.error != null) _errorText(l, r.error),
      if (r.downloaded > 0) l.shutdownDownloaded(r.downloaded),
      if (r.notOnServer > 0) l.shutdownNotOnServer(r.notOnServer),
      if (r.failed > 0) l.shutdownFailed(r.failed),
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(syncProvider.select((s) => s.signedIn))) return const SizedBox.shrink();
    final l = context.l10n;
    final p = context.palette;
    final summary = _summary(l);
    final card = Card(
      key: const Key('sync-shutdown-card'),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: p.warning),
        borderRadius: BorderRadius.circular(QtRadius.lg),
      ),
      child: Padding(
        padding: const EdgeInsets.all(QtSpace.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ExcludeSemantics(child: Icon(Icons.cloud_off_outlined, color: p.warning)),
                const SizedBox(width: QtSpace.s2),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(l.shutdownTitle, style: Theme.of(context).textTheme.titleMedium),
                  ),
                ),
              ],
            ),
            const SizedBox(height: QtSpace.s2),
            Text(l.shutdownBody),
            const SizedBox(height: QtSpace.s2),
            Text(l.shutdownLocalNote, style: TextStyle(color: p.textSecondary)),
            if (summary != null) ...[
              const SizedBox(height: QtSpace.s2),
              Text(
                summary,
                key: const Key('sync-shutdown-summary'),
                style: TextStyle(color: p.textSecondary),
              ),
            ],
            const SizedBox(height: QtSpace.s3),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton.icon(
                key: const Key('sync-shutdown-pull'),
                onPressed: _busy ? null : _run,
                icon: _busy
                    ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.download_for_offline_outlined),
                label: Text(_busy ? l.shutdownPulling : l.shutdownAction),
              ),
            ),
          ],
        ),
      ),
    );
    return widget.bottomGap == 0
        ? card
        : Padding(
            padding: EdgeInsets.only(bottom: widget.bottomGap),
            child: card,
          );
  }
}
