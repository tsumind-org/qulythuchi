import 'dart:convert';

import 'package:file_saver/file_saver.dart';
import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../config/dist_channel.dart';
import '../../diagnostics/error_log.dart';
import '../../diagnostics/os_info.dart';
import '../data/data_page.dart' show fileStamp, saveBytes;
import '../widgets/common.dart';
import 'settings_page.dart' show appVersion;

/// Văn bản báo lỗi của lần chạy này (dùng cho hộp thoại và test).
String currentErrorReport({DateTime? now}) => buildErrorReport(
  entries: ErrorLog.instance.entries,
  appVersion: appVersion,
  channel: DistChannel.resolve().name,
  platform: kIsWeb ? 'web' : defaultTargetPlatform.name,
  os: osDescription(),
  now: now ?? DateTime.now(),
);

/// "Xuất báo lỗi ra tệp" (ADR-0025): người dùng xem nội dung, rồi tự lưu tệp/sao chép để tự gửi. App không gửi gì.
Future<void> showErrorReportDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (ctx) {
      final l = ctx.l10n;
      final report = currentErrorReport();
      return AlertDialog(
        key: const Key('diag.dialog'),
        title: Text(l.diagTitle),
        content: SizedBox(
          width: 560,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.diagIntro),
              const SizedBox(height: 12),
              Flexible(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(color: Theme.of(ctx).dividerColor),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(8),
                    child: SelectableText(
                      report,
                      key: const Key('diag.text'),
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            key: const Key('diag.clear'),
            onPressed: () async {
              await ErrorLog.instance.clear();
              if (ctx.mounted) {
                Navigator.pop(ctx);
                ctx.toast(l.diagCleared);
              }
            },
            child: Text(l.diagClear),
          ),
          TextButton(
            key: const Key('diag.copy'),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: report));
              ctx.toast(l.copied);
            },
            child: Text(l.actionCopy),
          ),
          FilledButton(
            key: const Key('diag.save'),
            onPressed: () async {
              final ok = await saveBytes(
                'qulythuchi-bao-loi-${fileStamp()}',
                'txt',
                Uint8List.fromList(utf8.encode(report)),
                MimeType.text,
              );
              if (ok && ctx.mounted) ctx.toast(l.diagSaved);
            },
            child: Text(l.diagSave),
          ),
        ],
      );
    },
  );
}
