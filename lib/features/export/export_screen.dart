import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../../core/format/currency.dart';
import '../../core/theme/theme.dart';
import '../../data/app_scope.dart';
import '../../widgets/animated_rupees.dart';
import '../../widgets/pressable.dart';
import '../../widgets/toast.dart';
import 'export_report.dart';
import 'export_service.dart';

/// Opens the export screen on the current tab's stack.
void openExportScreen(BuildContext context) {
  Navigator.of(context).push(
    CupertinoPageRoute<void>(
      title: 'Export',
      builder: (_) => const ExportScreen(),
    ),
  );
}

/// Pick a period (24 hours to 1 year) and a format (Excel or PDF), see what
/// will be included, then export and share. The file is built on the device
/// from the payments stored there.
class ExportScreen extends StatefulWidget {
  /// Creates the screen.
  const ExportScreen({super.key});

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  ExportRange _range = ExportRange.month;
  ExportFormat _format = ExportFormat.excel;
  bool _busy = false;
  final _buttonKey = GlobalKey();

  Future<void> _export(ExportReport report) async {
    if (_busy || report.isEmpty) return;
    HapticFeedback.mediumImpact();
    setState(() => _busy = true);
    final box = _buttonKey.currentContext?.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    try {
      final file = await writeExport(report, _format);
      if (!mounted) return;
      await shareExport(file, _format, origin: origin);
    } on Object catch (e) {
      if (mounted) {
        showToast(
          context,
          "Couldn't create the report. Please try again.",
          icon: CupertinoIcons.exclamationmark_circle_fill,
        );
      }
      debugPrint('Export failed: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    ExportReport reportFor(ExportRange r) =>
        ExportReport.build(all: store.transactions, range: r, now: store.now);
    final report = reportFor(_range);

    return CupertinoPageScaffold(
      backgroundColor: NazarColors.groupedBackground,
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Export'),
        previousPageTitle: 'Settings',
      ),
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: NazarSpacing.md),
                children: [
                  CupertinoListSection.insetGrouped(
                    header: const Text('Period'),
                    children: [
                      for (final r in ExportRange.values)
                        _RangeTile(
                          range: r,
                          selected: r == _range,
                          report: reportFor(r),
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _range = r);
                          },
                        ),
                    ],
                  ),
                  CupertinoListSection.insetGrouped(
                    header: const Text('Format'),
                    hasLeading: false,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(NazarSpacing.md),
                        child: Row(
                          children: [
                            for (final (i, f)
                                in ExportFormat.values.indexed) ...[
                              if (i > 0) const SizedBox(width: NazarSpacing.sm),
                              Expanded(
                                child: _FormatCard(
                                  format: f,
                                  selected: f == _format,
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    setState(() => _format = f);
                                  },
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      NazarSpacing.lg,
                      NazarSpacing.md,
                      NazarSpacing.lg,
                      0,
                    ),
                    child: _Preview(report: report, format: _format),
                  ),
                ],
              ),
            ),
            // Pinned above the tab bar so the main action is always visible.
            Padding(
              padding: const EdgeInsets.fromLTRB(
                NazarSpacing.lg,
                NazarSpacing.xs,
                NazarSpacing.lg,
                NazarSpacing.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CupertinoButton.filled(
                    key: _buttonKey,
                    borderRadius: BorderRadius.circular(NazarRadius.pill),
                    onPressed: report.isEmpty || _busy
                        ? null
                        : () => _export(report),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: _busy
                          ? const CupertinoActivityIndicator(
                              key: ValueKey('busy'),
                              color: NazarColors.onTile,
                            )
                          : Text(
                              report.isEmpty
                                  ? 'Nothing to export'
                                  : 'Export ${_format.label} & share',
                              key: ValueKey('${_format.name}${report.isEmpty}'),
                            ),
                    ),
                  ),
                  const SizedBox(height: NazarSpacing.xs),
                  Text(
                    'Made on this phone. Nothing is uploaded; you choose '
                    'where to save or send it.',
                    textAlign: TextAlign.center,
                    style: NazarText.caption.resolve(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A period row with a live count of what it would include.
class _RangeTile extends StatelessWidget {
  const _RangeTile({
    required this.range,
    required this.selected,
    required this.report,
    required this.onTap,
  });

  final ExportRange range;
  final bool selected;
  final ExportReport report;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = CupertinoDynamicColor.resolve(NazarColors.deepMint, context);
    final n = report.paymentCount;
    return CupertinoListTile(
      onTap: onTap,
      title: Text(range.label),
      subtitle: Text(
        n == 0
            ? 'No payments'
            : '$n payment${n == 1 ? '' : 's'} · ${formatRupees(report.spentPaise)}',
      ),
      trailing: AnimatedScale(
        scale: selected ? 1 : 0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutBack,
        child: Icon(CupertinoIcons.checkmark_alt, color: accent),
      ),
    );
  }
}

class _FormatCard extends StatelessWidget {
  const _FormatCard({
    required this.format,
    required this.selected,
    required this.onTap,
  });

  final ExportFormat format;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = CupertinoDynamicColor.resolve(NazarColors.deepMint, context);
    final track = CupertinoDynamicColor.resolve(NazarColors.track, context);
    final (icon, blurb, tile) = switch (format) {
      ExportFormat.excel => (
        CupertinoIcons.table,
        'Sheets you can sort, filter and sum',
        NazarColors.mint,
      ),
      ExportFormat.pdf => (
        CupertinoIcons.doc_richtext,
        'A tidy report to read, print or send',
        NazarColors.peach,
      ),
    };

    return Pressable(
      haptic: false,
      onTap: onTap,
      child: Semantics(
        button: true,
        selected: selected,
        label: '${format.label}: $blurb',
        excludeSemantics: true,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.all(NazarSpacing.sm),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(NazarRadius.card),
            border: Border.all(
              color: selected ? accent : track,
              width: selected ? 2.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: tile,
                      borderRadius: BorderRadius.circular(NazarRadius.sm),
                    ),
                    child: Icon(icon, size: 20, color: NazarColors.onTile),
                  ),
                  const Spacer(),
                  AnimatedOpacity(
                    opacity: selected ? 1 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      CupertinoIcons.checkmark_circle_fill,
                      color: accent,
                      size: 22,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: NazarSpacing.xs),
              Text(
                format.label,
                style: NazarText.body
                    .copyWith(fontWeight: FontWeight.w700)
                    .resolve(context),
              ),
              const SizedBox(height: 2),
              Text(blurb, style: NazarText.caption.resolve(context)),
            ],
          ),
        ),
      ),
    );
  }
}

/// What the file will contain, updating as the choices change.
class _Preview extends StatelessWidget {
  const _Preview({required this.report, required this.format});

  final ExportReport report;
  final ExportFormat format;

  @override
  Widget build(BuildContext context) {
    final sheets = format == ExportFormat.excel
        ? 'Summary · Transactions · ${report.range.groupsByMonth ? 'By month' : 'By day'}'
        : 'Summary · Categories · ${report.range.groupsByMonth ? 'Months' : 'Days'} · All payments';
    return Container(
      padding: const EdgeInsets.all(NazarSpacing.md),
      decoration: BoxDecoration(
        color: CupertinoDynamicColor.resolve(NazarColors.card, context),
        borderRadius: BorderRadius.circular(NazarRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Total spent', style: NazarText.caption.resolve(context)),
          AnimatedRupees(
            paise: report.spentPaise,
            duration: const Duration(milliseconds: 450),
            style: NazarText.amountHero.copyWith(fontSize: 34).resolve(context),
          ),
          const SizedBox(height: NazarSpacing.xs),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Column(
              key: ValueKey('${report.range}-$format'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${report.paymentCount} payments · ${report.categories.length} categories',
                  style: NazarText.secondary.resolve(context),
                ),
                const SizedBox(height: NazarSpacing.xxs),
                Text(sheets, style: NazarText.caption.resolve(context)),
                Text(
                  '${report.fileStem}${format.extension}',
                  style: NazarText.caption
                      .copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      )
                      .resolve(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
