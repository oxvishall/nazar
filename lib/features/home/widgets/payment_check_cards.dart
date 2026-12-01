import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../../../core/format/date.dart';
import '../../../core/theme/theme.dart';
import '../../../data/app_scope.dart';
import '../../../data/settings_store.dart';
import '../../../widgets/toast.dart';
import '../../app_usage/app_sessions.dart';
import '../../quick_add/quick_add_sheet.dart';
import 'action_pill.dart';

/// "Did you pay someone?" cards on Home: a payment app was open with no
/// payment logged around it (see [findUnloggedSessions]), usually money
/// sent with Google Pay or PhonePe, which notify you about nothing you
/// send. Add opens Quick add at that time; No hides the card (with Undo).
/// Nothing is added without a tap.
///
/// Shows the two newest; hidden when there are none.
class PaymentCheckCards extends StatelessWidget {
  /// Creates the cards for [visits] (newest first).
  const PaymentCheckCards({super.key, required this.visits});

  /// Payment app visits to ask about.
  final List<AppSession> visits;

  @override
  Widget build(BuildContext context) {
    if (visits.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        for (final v in visits.take(2))
          Padding(
            padding: const EdgeInsets.only(top: NazarSpacing.sm),
            child: _VisitCard(key: ValueKey(v.id), visit: v),
          ),
      ],
    );
  }
}

/// "at 2:32 PM", "yesterday at 9:10 PM", "on Mon, 16 Nov at 9:10 PM".
String visitTimeLabel(DateTime at, DateTime now) {
  final time = formatTime(at);
  return switch (formatDayLabel(at, now)) {
    'Today' => 'at $time',
    'Yesterday' => 'yesterday at $time',
    final day => 'on $day at $time',
  };
}

class _VisitCard extends StatelessWidget {
  const _VisitCard({super.key, required this.visit});

  final AppSession visit;

  void _add(BuildContext context) {
    HapticFeedback.lightImpact();
    final now = AppScope.read(context).now;
    showQuickAddSheet(
      context,
      prefill: QuickAddPrefill(
        date: visit.end,
        hint:
            'You used ${visit.appName} ${visitTimeLabel(visit.end, now)}. '
            'How much, and what for?',
        app: visit.appName,
      ),
    );
  }

  void _no(BuildContext context) {
    HapticFeedback.lightImpact();
    final settings = SettingsScope.read(context);
    settings.dismissVisit(visit.id);
    showToast(
      context,
      'Got it, no payment then',
      actionLabel: 'Undo',
      onAction: () => settings.undismissVisit(visit.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = AppScope.of(context).now;
    return Container(
      padding: const EdgeInsets.all(NazarSpacing.md),
      decoration: BoxDecoration(
        color: CupertinoDynamicColor.resolve(NazarColors.glassCard, context),
        borderRadius: BorderRadius.circular(NazarRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: NazarSize.badge,
                height: NazarSize.badge,
                decoration: const BoxDecoration(
                  color: NazarColors.mint,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  CupertinoIcons.arrow_up_right,
                  size: NazarSize.badgeIcon,
                  color: NazarColors.onTile,
                ),
              ),
              const SizedBox(width: NazarSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Did you pay someone?',
                      style: NazarText.title.resolve(context),
                    ),
                    const SizedBox(height: NazarSpacing.xxs),
                    Text(
                      'You used ${visit.appName} '
                      '${visitTimeLabel(visit.end, now)} and nothing was '
                      'logged.',
                      style: NazarText.caption.resolve(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: NazarSpacing.sm),
          Wrap(
            spacing: NazarSpacing.xs,
            runSpacing: NazarSpacing.xs,
            children: [
              ActionPill(
                label: 'Add payment',
                fill: CupertinoDynamicColor.resolve(
                  NazarColors.deepMint,
                  context,
                ),
                ink: CupertinoDynamicColor.resolve(
                  NazarColors.onAccent,
                  context,
                ),
                onTap: () => _add(context),
              ),
              ActionPill(
                label: 'No',
                fill: NazarColors.clear,
                ink: CupertinoDynamicColor.resolve(
                  NazarColors.inkSecondary,
                  context,
                ),
                onTap: () => _no(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
