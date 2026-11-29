import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../../core/theme/theme.dart';
import '../../data/app_scope.dart';
import '../../widgets/toast.dart';
import 'banks_screen.dart';
import 'sms_importer.dart';
import 'sms_sync.dart';

/// Settings section to turn bank SMS reading on/off, scan now, and see the
/// banks detected. Hidden on iPhone (no SMS access there).
class SmsSettingsSection extends StatelessWidget {
  /// Creates the section.
  const SmsSettingsSection({super.key});

  Future<void> _turnOn(BuildContext context) async {
    final sync = SmsScope.read(context);
    final ok = await showCupertinoDialog<bool>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Log payments from bank SMS?'),
        content: const Padding(
          padding: EdgeInsets.only(top: NazarSpacing.xs),
          child: Text(
            'Nazar reads only messages from banks (never personal chats), '
            'right here on your phone. Nothing is uploaded. It will add your '
            'last 6 months of payments now.',
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Not now'),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Allow'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final result = await sync.enable();
    if (!context.mounted) return;
    if (result == null && !sync.isEnabled) {
      showToast(
        context,
        'SMS permission was not given. You can still add payments by hand.',
        icon: CupertinoIcons.info_circle_fill,
      );
      return;
    }
    HapticFeedback.mediumImpact();
    _report(context, result);
  }

  void _report(BuildContext context, SmsImportResult? r) {
    if (r == null) return;
    final banks = r.banks.length;
    showToast(
      context,
      r.added.isEmpty
          ? 'All caught up. No new payments found.'
          : 'Added ${r.added.length} payment${r.added.length == 1 ? '' : 's'}'
                '${banks > 0 ? ' from $banks bank${banks == 1 ? '' : 's'}' : ''}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final sync = SmsScope.of(context);
    if (!sync.isSupported) return const SizedBox.shrink();
    final banks = AppScope.of(context).smsBanks;

    return CupertinoListSection.insetGrouped(
      header: const Text('Bank SMS'),
      footer: const Text(
        'Only messages from banks are read, on this phone. Payments are logged '
        'automatically; anything unclear goes to Needs review.',
      ),
      children: [
        CupertinoListTile(
          leading: const Icon(CupertinoIcons.chat_bubble_text),
          title: const Text('Log payments from SMS'),
          trailing: CupertinoSwitch(
            value: sync.isEnabled,
            activeTrackColor: CupertinoDynamicColor.resolve(
              NazarColors.deepMint,
              context,
            ),
            onChanged: (on) {
              HapticFeedback.selectionClick();
              on ? _turnOn(context) : sync.disable();
            },
          ),
        ),
        if (sync.isEnabled) ...[
          CupertinoListTile(
            leading: const Icon(CupertinoIcons.arrow_2_circlepath),
            title: const Text('Scan now'),
            trailing: sync.isBusy ? const CupertinoActivityIndicator() : null,
            onTap: sync.isBusy
                ? null
                : () async {
                    final r = await sync.syncNow();
                    if (context.mounted) _report(context, r);
                  },
          ),
          CupertinoListTile(
            leading: const Icon(CupertinoIcons.building_2_fill),
            title: const Text('Banks detected'),
            additionalInfo: Text(
              banks.isEmpty ? 'None yet' : '${banks.length}',
            ),
            trailing: const CupertinoListTileChevron(),
            onTap: () => openBanksScreen(context),
          ),
        ],
      ],
    );
  }
}
