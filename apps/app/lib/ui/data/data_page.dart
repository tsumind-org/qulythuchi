import 'dart:convert';
import 'dart:typed_data';

import 'package:file_saver/file_saver.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qulythuchi_core/qulythuchi_core.dart';

import '../../backup/tsubak_backend.dart';
import '../../backup/tsubak_backup.dart';
import '../../l10n/app_localizations.dart';
import '../../lan/lan_backend.dart';
import '../../lan/lan_sync_page.dart';
import '../../services/auto_import.dart';
import '../../services/export.dart';
import '../../services/import_csv.dart';
import '../../services/import_pdf.dart';
import '../../services/import_template.dart';
import '../../services/xlsx_reader.dart';
import '../../state/ledger_repository.dart';
import '../../state/providers.dart';
import '../../state/settings.dart';
import '../../theme/app_theme.dart';
import '../../theme/tokens.g.dart';
import '../widgets/common.dart';
import '../widgets/form_fields.dart';

/// Lưu tệp: web tải xuống, nền tảng khác mở hộp thoại "Lưu thành". Trả về false khi người dùng hủy.
Future<bool> saveBytes(String name, String ext, Uint8List bytes, MimeType mime) async {
  if (kIsWeb) {
    await FileSaver.instance.saveFile(name: name, bytes: bytes, fileExtension: ext, mimeType: mime);
    return true;
  }
  final path = await FileSaver.instance.saveAs(name: name, bytes: bytes, fileExtension: ext, mimeType: mime);
  return path != null && path.isNotEmpty;
}

/// Dấu thời gian cho tên tệp xuất/sao lưu (giờ máy).
String fileStamp() {
  final n = DateTime.now();
  String two(int v) => v.toString().padLeft(2, '0');
  return '${n.year}${two(n.month)}${two(n.day)}-${two(n.hour)}${two(n.minute)}';
}

String txnKindName(AppLocalizations l, TxnKind k) => switch (k) {
  TxnKind.expense => l.txnExpense,
  TxnKind.income => l.txnIncome,
  TxnKind.transferIn || TxnKind.transferOut => l.txnTransfer,
  TxnKind.adjustment => l.txnAdjustment,
};

class DataPage extends ConsumerWidget {
  const DataPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.dataTitle)),
      body: PageBody(
        child: ListView(
          padding: const EdgeInsets.all(QtSpace.s4),
          children: [
            if (LanBackend.supported) ...const [_LanCard(), SizedBox(height: QtSpace.s4)],
            const _ExportCard(),
            const SizedBox(height: QtSpace.s4),
            const _ImportCard(),
            const SizedBox(height: QtSpace.s4),
            const _BackupCard(),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(QtSpace.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
          const SizedBox(height: QtSpace.s3),
          for (final c in children) ...[c, const SizedBox(height: QtSpace.s3)],
        ],
      ),
    ),
  );
}

// ------------------------------------------------------------------ Đồng bộ thiết bị (NB1c-2, ADR-0027)

class _LanCard extends StatelessWidget {
  const _LanCard();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return _Section(
      title: l.lanTitle,
      children: [
        Text(l.lanCardBody),
        FilledButton.icon(
          key: const Key('lan.open'),
          icon: const Icon(Icons.devices_outlined),
          label: Text(l.lanOpen),
          onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const LanSyncPage())),
        ),
      ],
    );
  }
}

class _Warning extends StatelessWidget {
  const _Warning(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(child: Icon(Icons.warning_amber_rounded, color: p.warning)),
        const SizedBox(width: QtSpace.s2),
        Expanded(
          child: Text(text, style: TextStyle(color: p.textSecondary)),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------------ Xuất

class _ExportCard extends ConsumerStatefulWidget {
  const _ExportCard();

  @override
  ConsumerState<_ExportCard> createState() => _ExportCardState();
}

class _ExportCardState extends ConsumerState<_ExportCard> {
  ExportFormat _format = ExportFormat.csv;
  CivilDate? _from;
  CivilDate? _to;
  bool _busy = false;

  Future<void> _export() async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.exportTitle),
        content: Text(l.exportWarning),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.actionCancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.actionContinue)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    try {
      final data = ref.read(ledgerProvider);
      final txns = data.txns.where((t) {
        if (_from != null && t.date < _from!) return false;
        if (_to != null && t.date > _to!) return false;
        return true;
      }).toList()..sort((a, b) => a.date.compareTo(b.date));
      final table = transactionsTable(data, txns, [
        l.txnDate,
        l.txnWallet,
        _kindHeader(l),
        l.txnCategory,
        l.exportColSubcategory,
        l.txnAmount,
        l.exportColCurrency,
        l.txnNote,
        l.txnPayee,
      ], (k) => txnKindName(l, k));
      final name = 'qulythuchi-${fileStamp()}';
      final saved = switch (_format) {
        ExportFormat.csv => await saveBytes(name, 'csv', toCsv(table), MimeType.csv),
        ExportFormat.xlsx => await saveBytes(name, 'xlsx', toXlsx(table), MimeType.microsoftExcel),
        ExportFormat.pdf => await saveBytes(
          name,
          'pdf',
          await toPdf(
            table,
            title: l.exportTitle,
            subtitle: _from == null && _to == null
                ? l.exportAllTime
                : '${_from == null ? '…' : formatDate(_from!)} - ${_to == null ? '…' : formatDate(_to!)}',
          ),
          MimeType.pdf,
        ),
      };
      if (mounted) context.toast(saved ? l.exportDone(txns.length) : l.exportCancelled);
    } on Object {
      if (mounted) context.toast(l.errGeneric);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _kindHeader(AppLocalizations l) => '${l.txnIncome}/${l.txnExpense}';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return _Section(
      title: l.exportTitle,
      children: [
        _Warning(l.exportWarning),
        Text(l.exportFormat),
        SegmentedButton<ExportFormat>(
          segments: const [
            ButtonSegment(value: ExportFormat.csv, label: Text('CSV')),
            ButtonSegment(value: ExportFormat.xlsx, label: Text('XLSX')),
            ButtonSegment(value: ExportFormat.pdf, label: Text('PDF')),
          ],
          selected: {_format},
          onSelectionChanged: (s) => setState(() => _format = s.first),
        ),
        Text(l.exportRange),
        Row(
          children: [
            Expanded(
              child: DateField(
                label: l.budgetFrom,
                value: _from,
                onChanged: (d) => setState(() => _from = d),
                onCleared: () => setState(() => _from = null),
              ),
            ),
            const SizedBox(width: QtSpace.s2),
            Expanded(
              child: DateField(
                label: l.budgetTo,
                value: _to,
                onChanged: (d) => setState(() => _to = d),
                onCleared: () => setState(() => _to = null),
              ),
            ),
          ],
        ),
        FilledButton.icon(
          onPressed: _busy ? null : _export,
          icon: const Icon(Icons.download_outlined),
          label: Text(l.exportTitle),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------------ Nhập CSV

class _ImportCard extends ConsumerStatefulWidget {
  const _ImportCard();

  @override
  ConsumerState<_ImportCard> createState() => _ImportCardState();
}

class _ImportCardState extends ConsumerState<_ImportCard> {
  List<List<String>>? _rows;
  int? _date;
  int? _amount;
  int? _note;
  int? _category;
  int? _type;
  int? _debit;
  int? _credit;
  int _headerRow = 0;
  bool _pending = false;
  DateOrder _order = DateOrder.dmy;
  bool _negativeIsExpense = true;
  bool _hasHeader = true;
  String? _walletId;
  Map<TemplateField, int>? _template;

  Future<void> _downloadTemplate(bool xlsx) async {
    final vi = context.appLocale == AppLocale.vi;
    final name = vi ? 'quly-thu-chi-mau-nhap' : 'quly-thu-chi-import-template';
    final ok = xlsx
        ? await saveBytes(name, 'xlsx', templateXlsx(vi: vi), MimeType.microsoftExcel)
        : await saveBytes(name, 'csv', templateCsv(vi: vi), MimeType.csv);
    if (ok && mounted) context.toast(context.l10n.importTemplateSaved);
  }

  void _runTemplate(TemplatePlan plan) {
    final l = context.l10n;
    try {
      final n = ref
          .read(ledgerProvider.notifier)
          .importPlan(wallets: plan.newWallets, categories: plan.newCategories, txns: plan.txns);
      setState(() {
        _rows = null;
        _template = null;
      });
      context.toast(l.importTemplateDone(n, plan.newWallets.length, plan.newCategories.length));
    } on Object catch (e) {
      context.toast(errorMessage(context, e));
    }
  }

  Future<void> _pick() async {
    final l = context.l10n;
    final file = await openFile(
      acceptedTypeGroups: const [
        XTypeGroup(
          label: 'CSV, XLSX, PDF',
          extensions: ['csv', 'txt', 'xlsx', 'pdf'],
          mimeTypes: [
            'text/csv',
            'text/plain',
            'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
            'application/pdf',
          ],
          uniformTypeIdentifiers: [
            'public.comma-separated-values-text',
            'public.plain-text',
            'org.openxmlformats.spreadsheetml.sheet',
            'com.adobe.pdf',
          ],
        ),
      ],
    );
    if (file == null || !mounted) return;
    try {
      final pdfName = file.name.toLowerCase().endsWith('.pdf');
      if (await file.length() > (pdfName ? maxPdfBytes : maxImportBytes)) throw const FormatException('too_big');
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      // XLSX là tệp zip (bắt đầu "PK"); PDF bắt đầu "%PDF" (ADR-0020).
      final rows = isPdf(bytes)
          ? await parsePdfStatement(bytes, askPassword: (retry) => _askPdfPassword(retry))
          : bytes.length > 2 && bytes[0] == 0x50 && bytes[1] == 0x4B
          ? parseXlsx(bytes)
          : parseCsv(bytes);
      if (!mounted) return;
      if (rows.isEmpty) throw const FormatException('empty');
      final template = detectTemplate(rows.first);
      if (template != null) {
        setState(() {
          _rows = rows;
          _template = template;
          _headerRow = 0;
        });
        return;
      }
      final headerRow = findHeaderRow(rows);
      final g = guessColumns(rows[headerRow]);
      setState(() {
        _rows = rows;
        _template = null;
        _headerRow = headerRow;
        _date = g.date ?? 0;
        _debit = g.debit;
        _credit = g.credit;
        _amount = g.amount ?? (g.debit != null || g.credit != null ? null : (rows[headerRow].length > 1 ? 1 : 0));
        _note = g.note;
        _category = g.category;
        _type = g.type;
        _hasHeader = g.date != null || g.amount != null || g.debit != null;
        // Sao kê ngân hàng (có dòng thông tin trước bảng hoặc cột ghi nợ/có): mặc định vào hàng chờ xác nhận.
        _pending = headerRow > 0 || g.debit != null || g.credit != null;
      });
    } on FormatException catch (e) {
      if (!mounted || e.message == 'cancelled') return;
      context.toast(switch (e.message) {
        'too_big' => l.importTooBig,
        'password' => l.importPdfPasswordWrong,
        'no_text' => l.importPdfNoText,
        _ => l.importEmpty,
      });
    } on Object {
      if (mounted) context.toast(l.importEmpty);
    }
  }

  Future<String?> _askPdfPassword(bool retry) {
    if (!mounted) return Future.value();
    return showDialog<String>(
      context: context,
      builder: (_) => _PdfPasswordDialog(retry: retry),
    );
  }

  ImportResult? _result(LedgerData data) {
    final rows = _rows;
    final wallet = data.wallet(_walletId);
    if (rows == null || wallet == null || _date == null || (_amount == null && _debit == null && _credit == null)) {
      return null;
    }
    final statement = _headerRow > 0 || _debit != null || _credit != null;
    return buildImportTxns(
      rows,
      ImportMapping(
        date: _date!,
        amount: _amount,
        debit: _debit,
        credit: _credit,
        note: _note,
        category: _category,
        type: _type,
        order: _order,
        negativeIsExpense: _negativeIsExpense,
        hasHeader: _hasHeader,
        headerRow: _headerRow,
        pending: _pending,
      ),
      wallet,
      data.categories,
      ref.read(ledgerProvider.notifier).newId,
      existing: data.txns,
      suggester: LedgerCategorySuggester(data),
      source: statement ? TxnSource.statement : TxnSource.import,
    );
  }

  void _run(ImportResult r) {
    final l = context.l10n;
    try {
      final n = ref.read(ledgerProvider.notifier).importTxns(r.txns);
      setState(() => _rows = null);
      context.toast(r.duplicates == 0 ? l.importDone(n, r.skipped) : l.importDoneDup(n, r.skipped, r.duplicates));
    } on Object {
      context.toast(l.errGeneric);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final data = ref.watch(ledgerProvider);
    final wallets = data.wallets.where((w) => !w.archived).toList();
    if (_walletId == null || data.wallet(_walletId) == null) _walletId = wallets.firstOrNull?.id;
    final rows = _rows;
    final header = rows == null || rows.isEmpty ? const <String>[] : rows[_headerRow.clamp(0, rows.length - 1)];
    final width = rows == null ? 0 : rows.map((r) => r.length).reduce((a, b) => a > b ? a : b);
    String colName(int i) => _hasHeader && i < header.length && header[i].isNotEmpty ? header[i] : '#${i + 1}';

    Widget col(String label, int? value, ValueChanged<int?> onChanged, {bool optional = true}) =>
        DropdownButtonFormField<int?>(
          initialValue: value,
          isExpanded: true,
          decoration: InputDecoration(labelText: label),
          items: [
            if (optional) DropdownMenuItem<int?>(child: Text(l.importNone)),
            for (var i = 0; i < width; i++)
              DropdownMenuItem<int?>(
                value: i,
                child: Text(colName(i), overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (v) => setState(() => onChanged(v)),
        );

    final template = _template;
    final plan = rows == null || template == null
        ? null
        : planTemplateImport(
            rows,
            template,
            wallets: data.wallets,
            categories: data.categories,
            existing: data.txns,
            newId: ref.read(ledgerProvider.notifier).newId,
            defaultCurrency: Currency.of(ref.read(settingsProvider).baseCurrency),
          );
    final result = rows == null || template != null ? null : _result(data);
    return _Section(
      title: l.importTitle,
      children: [
        Text(l.importTemplateHelp, style: TextStyle(color: context.palette.textSecondary)),
        Wrap(
          spacing: QtSpace.s2,
          runSpacing: QtSpace.s2,
          children: [
            OutlinedButton.icon(
              key: const Key('import.templateCsv'),
              onPressed: () => _downloadTemplate(false),
              icon: const Icon(Icons.download_outlined),
              label: Text(l.importTemplateCsv),
            ),
            OutlinedButton.icon(
              key: const Key('import.templateXlsx'),
              onPressed: () => _downloadTemplate(true),
              icon: const Icon(Icons.grid_on_outlined),
              label: Text(l.importTemplateXlsx),
            ),
          ],
        ),
        FilledButton.tonalIcon(
          key: const Key('import.pick'),
          onPressed: _pick,
          icon: const Icon(Icons.upload_file_outlined),
          label: Text(l.importPick),
        ),
        if (plan != null) ...[
          Text(l.importTemplateDetected, style: Theme.of(context).textTheme.titleSmall),
          Text(
            l.importTemplateSummary(plan.rowCount, plan.newWallets.length, plan.newCategories.length),
            key: const Key('import.templateSummary'),
          ),
          if (plan.newWallets.isNotEmpty)
            Text(l.importTemplateNewWallets(plan.newWallets.map((w) => '${w.name} (${w.currency.code})').join(', '))),
          if (plan.duplicates > 0) Text(l.importTemplateDuplicates(plan.duplicates)),
          if (plan.skippedRows.isNotEmpty)
            Text(
              l.importTemplateSkipped(plan.skippedRows.length, plan.skippedRows.take(15).join(', ')),
              style: TextStyle(color: context.palette.warning),
            ),
          FilledButton(
            key: const Key('import.templateRun'),
            onPressed: plan.rowCount == 0 ? null : () => _runTemplate(plan),
            child: Text(l.importTemplateRun(plan.rowCount)),
          ),
        ] else if (wallets.isEmpty) ...[
          if (rows != null) Text(l.importNeedWallet),
        ] else ...[
          if (rows != null) ...[
            Text(l.importMapping, style: Theme.of(context).textTheme.titleSmall),
            DropdownButtonFormField<String>(
              initialValue: _walletId,
              isExpanded: true,
              decoration: InputDecoration(labelText: l.importWallet),
              items: [
                for (final w in wallets) DropdownMenuItem(value: w.id, child: Text('${w.name} (${w.currency.code})')),
              ],
              onChanged: (v) => setState(() => _walletId = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.importHasHeader),
              value: _hasHeader,
              onChanged: (v) => setState(() => _hasHeader = v),
            ),
            col(l.importColDate, _date, (v) => _date = v, optional: false),
            DropdownButtonFormField<DateOrder>(
              initialValue: _order,
              decoration: InputDecoration(labelText: l.importDateFormat),
              items: const [
                DropdownMenuItem(value: DateOrder.dmy, child: Text('DD/MM/YYYY')),
                DropdownMenuItem(value: DateOrder.mdy, child: Text('MM/DD/YYYY')),
                DropdownMenuItem(value: DateOrder.ymd, child: Text('YYYY-MM-DD')),
              ],
              onChanged: (v) => setState(() => _order = v ?? DateOrder.dmy),
            ),
            col(l.importColAmount, _amount, (v) => _amount = v),
            col(l.importColDebit, _debit, (v) => _debit = v),
            col(l.importColCredit, _credit, (v) => _credit = v),
            col(l.importColType, _type, (v) => _type = v),
            col(l.importColCategory, _category, (v) => _category = v),
            col(l.importColNote, _note, (v) => _note = v),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.importSignMode),
              value: _negativeIsExpense,
              onChanged: (v) => setState(() => _negativeIsExpense = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.importAsPending),
              subtitle: Text(l.importAsPendingHint),
              value: _pending,
              onChanged: (v) => setState(() => _pending = v),
            ),
            if (result != null) ...[
              Text(l.importPreview(result.txns.length < 5 ? result.txns.length : 5)),
              for (final t in result.txns.take(5))
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    t.note ?? data.category(t.categoryId)?.name ?? l.uncategorized,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text('${formatDate(t.date)} · ${txnKindName(l, t.kind)}'),
                  trailing: MoneyText(
                    Money(t.kind == TxnKind.expense ? -t.amount : t.amount, data.wallet(t.walletId)!.currency),
                    signed: true,
                    colored: true,
                  ),
                ),
              FilledButton(
                onPressed: result.txns.isEmpty ? null : () => _run(result),
                child: Text(l.importRun(result.txns.length)),
              ),
            ],
          ],
        ],
      ],
    );
  }
}

// ------------------------------------------------------------------ Sao lưu

class _BackupCard extends ConsumerStatefulWidget {
  const _BackupCard();

  @override
  ConsumerState<_BackupCard> createState() => _BackupCardState();
}

class _BackupCardState extends ConsumerState<_BackupCard> {
  bool _busy = false;
  double? _progress;

  /// Web (không có `tsulink`): sao lưu `.qtbak` như trước (ADR-0026).
  Future<void> _backupQtbak() async {
    final l = context.l10n;
    setState(() => _busy = true);
    try {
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

  void _onProgress(double f) {
    if (mounted) setState(() => _progress = f);
  }

  Future<void> _exportTsubak() => exportTsubakFlow(
    context,
    ref,
    onBusy: (busy) {
      if (!mounted) return;
      setState(() {
        _busy = busy;
        _progress = null;
      });
    },
    onProgress: _onProgress,
  );

  Future<void> _importTsubak() async {
    final l = context.l10n;
    final service = ref.read(tsubakServiceProvider);
    final file = await openFile(
      acceptedTypeGroups: const [
        XTypeGroup(label: 'Quly Thu Chi', extensions: ['tsubak'], uniformTypeIdentifiers: ['public.data']),
      ],
    );
    if (file == null || !mounted) return;
    try {
      await service.check(file.path);
    } on TsubakBackendException catch (e) {
      if (mounted) context.toast(tsubakFailureText(l, e.failure));
      return;
    } on Object {
      if (mounted) context.toast(l.tsubakErrNotBackup);
      return;
    }
    if (!mounted) return;
    final opened = await showDialog<TsubakImport>(
      context: context,
      builder: (_) => _TsubakOpenDialog(path: file.path),
    );
    if (opened == null || !mounted) return;
    setState(() => _busy = true);
    try {
      final r = ref.read(ledgerProvider.notifier).importRecords(opened.records, opened.images);
      if (!mounted) return;
      context.toast(
        r.added + r.updated + r.images == 0 ? l.tsubakImportNothing : l.tsubakImportDone(r.added, r.updated, r.images),
      );
    } on Object {
      if (mounted) context.toast(l.errGeneric);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (!ref.watch(tsubakServiceProvider).supported) {
      return _Section(
        title: l.backupTitle,
        children: [
          Text(l.backupBody),
          Text(l.backupPrivacyNote, style: TextStyle(color: context.palette.textSecondary)),
          FilledButton.icon(
            onPressed: _busy ? null : _backupQtbak,
            icon: const Icon(Icons.lock_outline),
            label: Text(l.backupCreate),
          ),
        ],
      );
    }
    return _Section(
      title: l.backupTitle,
      children: [
        Text(l.tsubakBody),
        Text(l.tsubakImportNote, style: TextStyle(color: context.palette.textSecondary)),
        if (_busy) LinearProgressIndicator(value: _progress, semanticsLabel: l.tsubakWorking),
        FilledButton.icon(
          onPressed: _busy ? null : _exportTsubak,
          icon: const Icon(Icons.lock_outline),
          label: Text(l.tsubakCreate),
        ),
        OutlinedButton.icon(
          onPressed: _busy ? null : _importTsubak,
          icon: const Icon(Icons.file_open_outlined),
          label: Text(l.tsubakImport),
        ),
      ],
    );
  }
}

/// Xuất toàn bộ dữ liệu ra tệp `.tsubak`: màn Dữ liệu và hộp thoại bắt buộc cập nhật dùng chung. Chỉ gọi khi đã mở khoá.
Future<void> exportTsubakFlow(
  BuildContext context,
  WidgetRef ref, {
  ValueChanged<bool>? onBusy,
  void Function(double)? onProgress,
}) async {
  final l = context.l10n;
  final service = ref.read(tsubakServiceProvider);
  final min = await service.minPasswordLength().catchError((Object _) => 12);
  if (!context.mounted) return;
  final password = await showDialog<String>(
    context: context,
    builder: (_) => _TsubakPasswordDialog(minLength: min),
  );
  if (password == null || !context.mounted) return;
  onBusy?.call(true);
  try {
    final notifier = ref.read(ledgerProvider.notifier);
    final data = ref.read(ledgerProvider);
    final txns = data.txns.toList()..sort((a, b) => a.date.compareTo(b.date));
    final csv = toCsv(
      transactionsTable(data, txns, [
        l.txnDate,
        l.txnWallet,
        '${l.txnIncome}/${l.txnExpense}',
        l.txnCategory,
        l.exportColSubcategory,
        l.txnAmount,
        l.exportColCurrency,
        l.txnNote,
        l.txnPayee,
      ], (k) => txnKindName(l, k)),
    );
    final records = notifier.exportRecords();
    final (:images, :missing) = notifier.exportImages();
    final bytes = await service.export(
      records: records,
      images: images,
      csv: csv,
      password: password,
      onProgress: onProgress ?? (_) {},
    );
    final saved = await saveBytes('qulythuchi-${fileStamp()}', 'tsubak', bytes, MimeType.other);
    if (!context.mounted) return;
    if (!saved) {
      context.toast(l.exportCancelled);
    } else {
      context.toast(l.tsubakExportDone(records.length, images.length));
      if (missing > 0) context.toast(l.tsubakExportMissing(missing));
    }
  } on TsubakBackendException catch (e) {
    if (context.mounted) context.toast(tsubakFailureText(l, e.failure, minLength: min));
  } on Object {
    if (context.mounted) context.toast(l.errGeneric);
  } finally {
    onBusy?.call(false);
  }
}

/// Câu báo lỗi `.tsubak` theo loại (không hiện thông điệp thô của thư viện).
String tsubakFailureText(AppLocalizations l, TsubakFailure f, {int minLength = 12}) => switch (f) {
  TsubakFailure.wrongPassword => l.tsubakErrWrongPassword,
  TsubakFailure.wrongApp => l.tsubakErrWrongApp,
  TsubakFailure.newerVersion => l.tsubakErrNewer,
  TsubakFailure.corrupt => l.tsubakErrCorrupt,
  TsubakFailure.notBackup => l.tsubakErrNotBackup,
  TsubakFailure.io => l.tsubakErrIo,
  TsubakFailure.cancelled => l.exportCancelled,
  // Hộp thoại đếm ký tự trên chuỗi thô, thư viện đếm sau NFKC ⇒ vẫn có thể tới đây.
  TsubakFailure.passwordTooShort => l.tsubakPasswordShort(minLength),
  TsubakFailure.unsupported || TsubakFailure.other => l.errGeneric,
};

/// Đặt mật khẩu sao lưu (nhập hai lần). Trả về mật khẩu hoặc null khi hủy.
class _TsubakPasswordDialog extends StatefulWidget {
  const _TsubakPasswordDialog({required this.minLength});
  final int minLength;

  @override
  State<_TsubakPasswordDialog> createState() => _TsubakPasswordDialogState();
}

class _TsubakPasswordDialogState extends State<_TsubakPasswordDialog> {
  String? _error;

  void _submit(String a, String b) {
    final l = context.l10n;
    if (a.runes.length < widget.minLength) {
      setState(() => _error = l.tsubakPasswordShort(widget.minLength));
    } else if (a != b) {
      setState(() => _error = l.tsubakPasswordMismatch);
    } else {
      Navigator.pop(context, a);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ControllerScope(
      count: 2,
      builder: (context, c) => AlertDialog(
        title: Text(l.tsubakPasswordTitle),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.tsubakPasswordHint(widget.minLength)),
              const SizedBox(height: QtSpace.s3),
              TextField(
                controller: c[0],
                obscureText: true,
                autofocus: true,
                autocorrect: false,
                enableSuggestions: false,
                decoration: InputDecoration(labelText: l.passwordLabel),
              ),
              const SizedBox(height: QtSpace.s2),
              TextField(
                controller: c[1],
                obscureText: true,
                autocorrect: false,
                enableSuggestions: false,
                decoration: InputDecoration(labelText: l.tsubakPasswordConfirm, errorText: _error),
                onSubmitted: (_) => _submit(c[0].text, c[1].text),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l.actionCancel)),
          FilledButton(onPressed: () => _submit(c[0].text, c[1].text), child: Text(l.actionContinue)),
        ],
      ),
    );
  }
}

/// Hỏi mật khẩu rồi mở tệp; sai mật khẩu thì cho nhập lại ngay trong hộp thoại. Trả về nội dung đã kiểm.
class _TsubakOpenDialog extends ConsumerStatefulWidget {
  const _TsubakOpenDialog({required this.path});
  final String path;

  @override
  ConsumerState<_TsubakOpenDialog> createState() => _TsubakOpenDialogState();
}

class _TsubakOpenDialogState extends ConsumerState<_TsubakOpenDialog> {
  bool _busy = false;
  String? _error;

  Future<void> _submit(String password) async {
    final l = context.l10n;
    if (password.isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final opened = await ref.read(tsubakServiceProvider).open(path: widget.path, password: password);
      if (mounted) Navigator.pop(context, opened);
    } on TsubakBackendException catch (e) {
      if (mounted) setState(() => _error = tsubakFailureText(l, e.failure));
    } on Object {
      if (mounted) setState(() => _error = l.errGeneric);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ControllerScope(
      count: 1,
      builder: (context, c) => AlertDialog(
        title: Text(l.tsubakOpenTitle),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.tsubakOpenBody),
              const SizedBox(height: QtSpace.s3),
              TextField(
                controller: c[0],
                obscureText: true,
                autofocus: true,
                autocorrect: false,
                enableSuggestions: false,
                enabled: !_busy,
                decoration: InputDecoration(labelText: l.passwordLabel, errorText: _error),
                onSubmitted: _busy ? null : _submit,
              ),
              if (_busy) ...[
                const SizedBox(height: QtSpace.s3),
                LinearProgressIndicator(semanticsLabel: l.tsubakWorking),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: _busy ? null : () => Navigator.pop(context), child: Text(l.actionCancel)),
          FilledButton(onPressed: _busy ? null : () => _submit(c[0].text), child: Text(l.actionContinue)),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ Khôi phục (màn chào)

/// Khôi phục từ tệp sao lưu trên thiết bị chưa có tài khoản. Không có dữ liệu nào rời thiết bị.
Future<void> restoreFromBackupFlow(BuildContext context, WidgetRef ref) async {
  final l = context.l10n;
  final tsubak = ref.read(tsubakServiceProvider).supported;
  final file = await openFile(
    acceptedTypeGroups: [
      XTypeGroup(
        label: 'Quly Thu Chi',
        extensions: ['qtbak', if (tsubak) 'tsubak'],
        uniformTypeIdentifiers: const ['public.data'],
      ),
    ],
  );
  if (file == null || !context.mounted) return;
  // `.tsubak` nhập bằng cách gộp vào kho đã mở (ADR-0026) ⇒ tạo kho trước rồi nhập ở màn Dữ liệu.
  if (file.name.toLowerCase().endsWith('.tsubak')) {
    context.toast(l.tsubakOnboardingHint);
    return;
  }
  final Uint8List bytes;
  try {
    bytes = await file.readAsBytes();
    // Kiểm sơ bộ định dạng trước khi hỏi mật khẩu.
    final doc = jsonDecode(utf8.decode(bytes));
    if (doc is! Map || doc['format'] != 'qulythuchi-backup') throw const FormatException('backup');
  } on Object {
    if (context.mounted) context.toast(l.restoreBackupInvalid);
    return;
  }
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (_) => _RestoreDialog(bytes: bytes),
  );
}

class _RestoreDialog extends ConsumerStatefulWidget {
  const _RestoreDialog({required this.bytes});
  final Uint8List bytes;

  @override
  ConsumerState<_RestoreDialog> createState() => _RestoreDialogState();
}

class _RestoreDialogState extends ConsumerState<_RestoreDialog> {
  bool _useWords = false;
  bool _busy = false;
  String? _error;

  Future<void> _submit(String input) async {
    final l = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final String? password = _useWords ? null : input;
      final List<String>? words = _useWords ? _words(input) : null;
      final n = await ref.read(sessionProvider.notifier).restoreBackup(widget.bytes, password: password, words: words);
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context);
      messenger.showSnackBar(SnackBar(content: Text(l.restoreBackupDone(n))));
    } on FormatException {
      if (mounted) setState(() => _error = l.restoreBackupInvalid);
    } on Object {
      if (mounted) setState(() => _error = _useWords ? l.restoreInvalid : l.passwordWrong);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  static List<String> _words(String s) => s.trim().toLowerCase().split(RegExp(r'\s+'));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ControllerScope(
      count: 1,
      builder: (context, c) => AlertDialog(
        title: Text(l.restoreFromBackup),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.restoreBackupBody),
              const SizedBox(height: QtSpace.s3),
              TextField(
                controller: c[0],
                obscureText: !_useWords,
                autofocus: true,
                minLines: _useWords ? 3 : 1,
                maxLines: _useWords ? 4 : 1,
                autocorrect: false,
                enableSuggestions: false,
                decoration: InputDecoration(
                  labelText: _useWords ? l.restoreWordsLabel : l.passwordLabel,
                  errorText: _error,
                ),
                onSubmitted: _busy || _useWords ? null : (v) => _submit(v),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _useWords,
                title: Text(l.restoreUseRecovery),
                onChanged: (v) => setState(() {
                  _useWords = v ?? false;
                  c[0].clear();
                  _error = null;
                }),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: _busy ? null : () => Navigator.pop(context), child: Text(l.actionCancel)),
          FilledButton(onPressed: _busy ? null : () => _submit(c[0].text), child: Text(l.actionContinue)),
        ],
      ),
    );
  }
}

/// Mật khẩu sao kê PDF (ngân hàng thường đặt theo ngày sinh/số CMND). Chỉ giữ trong bộ nhớ để mở tệp, không lưu.
class _PdfPasswordDialog extends StatelessWidget {
  const _PdfPasswordDialog({required this.retry});
  final bool retry;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ControllerScope(
      count: 1,
      builder: (context, c) => AlertDialog(
        title: Text(l.importPdfPasswordTitle),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.importPdfPasswordBody),
              const SizedBox(height: QtSpace.s3),
              TextField(
                controller: c[0],
                obscureText: true,
                autofocus: true,
                autocorrect: false,
                enableSuggestions: false,
                decoration: InputDecoration(
                  labelText: l.passwordLabel,
                  errorText: retry ? l.importPdfPasswordWrong : null,
                ),
                onSubmitted: (v) => Navigator.pop(context, v),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l.actionCancel)),
          FilledButton(onPressed: () => Navigator.pop(context, c[0].text), child: Text(l.actionContinue)),
        ],
      ),
    );
  }
}
