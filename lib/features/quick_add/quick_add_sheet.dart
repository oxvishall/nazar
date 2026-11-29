import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../../core/format/currency.dart';
import '../../core/theme/theme.dart';
import '../../data/app_scope.dart';
import '../../data/models/category.dart';
import '../../data/models/transaction.dart';
import '../../widgets/category_tile.dart';
import '../categories/category_editor.dart';
import '../../widgets/pressable.dart';
import '../../widgets/toast.dart';
import 'quick_add_parser.dart';
import '../../widgets/nazar_button.dart';

/// Opens the Quick add bottom sheet over the current screen.
Future<void> showQuickAddSheet(BuildContext context) {
  return showCupertinoModalPopup<void>(
    context: context,
    builder: (_) => const QuickAddSheet(),
  );
}

/// Bottom sheet with one field: type "200 petrol" and the app fills in the
/// amount, payee and category. Suggestion chips fill the field in one tap,
/// and the category row lets you override the guess.
///
/// Saving adds a manual debit dated now, closes the sheet with a haptic and
/// shows an "Added" toast with Undo.
class QuickAddSheet extends StatefulWidget {
  /// Creates the sheet.
  const QuickAddSheet({super.key});

  @override
  State<QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends State<QuickAddSheet> {
  final _controller = TextEditingController();
  QuickAddDraft _draft = parseQuickAdd('');

  /// Category the user picked by hand; overrides the guess while set.
  Category? _pickedCategory;

  /// Paid (default) or Received.
  Direction _direction = Direction.debit;

  Category get _category =>
      _pickedCategory ??
      (_direction == Direction.credit && _draft.category == Category.other
          ? Category.income
          : _draft.category);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  static const _suggestions = [
    '20 chai',
    '50 auto',
    '200 petrol',
    '600 milk',
    '150 lunch',
  ];

  void _onChanged(String value) {
    setState(() => _draft = parseQuickAdd(value));
  }

  void _useSuggestion(String text) {
    HapticFeedback.selectionClick();
    _controller
      ..text = text
      ..selection = TextSelection.collapsed(offset: text.length);
    setState(() {
      _pickedCategory = null;
      _draft = parseQuickAdd(text);
    });
  }

  Future<void> _save() async {
    if (!_draft.isValid) return;
    final store = AppScope.read(context);
    final navigator = Navigator.of(context);
    final toastContext = navigator.context;
    final saved = await store.addManual(
      amountPaise: _draft.amountPaise!,
      payee: _draft.payee,
      category: _category,
      direction: _direction,
    );
    navigator.pop();
    HapticFeedback.mediumImpact();
    if (toastContext.mounted) {
      showToast(
        toastContext,
        saved.isDebit
            ? 'Added ${formatRupees(saved.amountPaise)} · ${saved.payee}'
            : 'Added +${formatRupees(saved.amountPaise)} received · '
                  '${saved.payee}',
        actionLabel: 'Undo',
        onAction: () => store.delete(saved.id),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final background = CupertinoDynamicColor.resolve(
      NazarColors.background,
      context,
    );

    return Container(
      padding: EdgeInsets.fromLTRB(
        NazarSpacing.lg,
        NazarSpacing.xs,
        NazarSpacing.lg,
        NazarSpacing.lg + bottomInset,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(NazarRadius.sheet),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _Grabber(),
            const SizedBox(height: NazarSpacing.md),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Quick add',
                    style: NazarText.title.resolve(context),
                  ),
                ),
                CupertinoSlidingSegmentedControl<Direction>(
                  groupValue: _direction,
                  onValueChanged: (d) {
                    if (d == null) return;
                    HapticFeedback.selectionClick();
                    setState(() => _direction = d);
                  },
                  children: const {
                    Direction.debit: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: NazarSpacing.xs,
                      ),
                      child: Text('Paid'),
                    ),
                    Direction.credit: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: NazarSpacing.xs,
                      ),
                      child: Text('Received'),
                    ),
                  },
                ),
              ],
            ),
            const SizedBox(height: NazarSpacing.md),
            CupertinoTextField(
              controller: _controller,
              autofocus: true,
              placeholder: _direction == Direction.debit
                  ? 'e.g. 200 petrol'
                  : 'e.g. 30000 salary',
              style: NazarText.title.resolve(context),
              padding: const EdgeInsets.all(NazarSpacing.md),
              textInputAction: TextInputAction.done,
              onChanged: _onChanged,
              onSubmitted: (_) => _save(),
            ),
            const SizedBox(height: NazarSpacing.md),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: _controller.text.isEmpty
                  ? _Suggestions(
                      key: const ValueKey('suggest'),
                      items: _suggestions,
                      onTap: _useSuggestion,
                    )
                  : _Preview(
                      key: const ValueKey('preview'),
                      draft: _draft,
                      category: _category,
                      incoming: _direction == Direction.credit,
                    ),
            ),
            const SizedBox(height: NazarSpacing.md),
            _CategoryRow(
              selected: _category,
              onTap: (c) {
                HapticFeedback.selectionClick();
                setState(() => _pickedCategory = c);
              },
            ),
            const SizedBox(height: NazarSpacing.lg),
            NazarButton(
              label: _draft.isValid ? 'Save' : 'Add an amount to save',
              onPressed: _draft.isValid ? _save : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// Live preview of what will be saved. The amount pops slightly each time
/// it changes.
class _Preview extends StatelessWidget {
  const _Preview({
    super.key,
    required this.draft,
    required this.category,
    required this.incoming,
  });

  /// True when the money was received: the amount shows as "+₹…".
  final bool incoming;

  final QuickAddDraft draft;
  final Category category;

  @override
  Widget build(BuildContext context) {
    if (!draft.isValid) {
      return SizedBox(
        height: 48,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Add an amount, like "250 swiggy".',
            style: NazarText.secondary.resolve(context),
          ),
        ),
      );
    }
    return SizedBox(
      height: 48,
      child: Row(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (child, a) =>
                ScaleTransition(scale: a, child: child),
            child: CategoryTile(key: ValueKey(category), category: category),
          ),
          const SizedBox(width: NazarSpacing.sm),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(draft.payee, style: NazarText.body.resolve(context)),
                Text(
                  '${category.label} · today',
                  style: NazarText.caption.resolve(context),
                ),
              ],
            ),
          ),
          TweenAnimationBuilder<double>(
            key: ValueKey(draft.amountPaise),
            tween: Tween(begin: 1.15, end: 1),
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutBack,
            builder: (context, s, child) =>
                Transform.scale(scale: s, child: child),
            child: Text(
              '${incoming ? '+' : ''}${formatRupees(draft.amountPaise!)}',
              style: NazarText.title.resolve(context),
            ),
          ),
        ],
      ),
    );
  }
}

/// One-tap starters shown while the field is empty.
class _Suggestions extends StatelessWidget {
  const _Suggestions({super.key, required this.items, required this.onTap});

  final List<String> items;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final fill = CupertinoDynamicColor.resolve(NazarColors.track, context);
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(right: NazarSpacing.xs),
              child: Center(
                child: Pressable(
                  haptic: false,
                  onTap: () => onTap(item),
                  child: Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(
                      horizontal: NazarSpacing.sm,
                    ),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: fill,
                      borderRadius: BorderRadius.circular(NazarRadius.pill),
                    ),
                    child: Text(
                      item,
                      style: NazarText.secondary
                          .copyWith(color: NazarColors.ink)
                          .resolve(context),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Horizontal row of category tiles; the chosen one is ringed in Deep Mint
/// and lifts slightly.
class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.selected, required this.onTap});

  final Category selected;
  final ValueChanged<Category> onTap;

  @override
  Widget build(BuildContext context) {
    final accent = CupertinoDynamicColor.resolve(NazarColors.deepMint, context);
    return SizedBox(
      height: 80,
      child: ListView(
        scrollDirection: Axis.horizontal,
        // Room above the selected tile, which lifts 2pt with a 2pt ring;
        // without it the ring was clipped at the top.
        padding: const EdgeInsets.only(top: 6),
        clipBehavior: Clip.none,
        children: [
          for (final c in Category.all)
            Pressable(
              haptic: false,
              onTap: () => onTap(c),
              child: Semantics(
                button: true,
                selected: c == selected,
                label: c.label,
                excludeSemantics: true,
                child: SizedBox(
                  width: 64,
                  child: Column(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOutCubic,
                        padding: const EdgeInsets.all(2),
                        transform: Matrix4.translationValues(
                          0,
                          c == selected ? -2 : 0,
                          0,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                            NazarRadius.sm + 2,
                          ),
                          border: Border.all(
                            color: c == selected
                                ? accent
                                : const Color(0x00000000),
                            width: 2,
                          ),
                        ),
                        child: CategoryTile(category: c),
                      ),
                      const SizedBox(height: NazarSpacing.xxs),
                      Text(
                        c.label,
                        overflow: TextOverflow.ellipsis,
                        style: NazarText.caption
                            .copyWith(
                              fontSize: 11,
                              color: c == selected ? accent : null,
                              fontWeight: c == selected
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                            )
                            .resolve(context),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          _NewCategoryTile(onCreated: onTap),
        ],
      ),
    );
  }
}

/// Last tile in the category row: create a category without leaving.
class _NewCategoryTile extends StatelessWidget {
  const _NewCategoryTile({required this.onCreated});

  final ValueChanged<Category> onCreated;

  @override
  Widget build(BuildContext context) {
    final line = CupertinoDynamicColor.resolve(NazarColors.track, context);
    return Pressable(
      haptic: false,
      onTap: () async {
        final created = await showCategoryEditor(context);
        if (created != null) onCreated(created);
      },
      child: Semantics(
        button: true,
        label: 'New category',
        excludeSemantics: true,
        child: SizedBox(
          width: 64,
          child: Column(
            children: [
              Container(
                width: 40,
                height: 40,
                margin: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(NazarRadius.sm),
                  border: Border.all(color: line, width: 1.5),
                ),
                child: Icon(
                  CupertinoIcons.add,
                  size: 20,
                  color: CupertinoDynamicColor.resolve(
                    NazarColors.deepMint,
                    context,
                  ),
                ),
              ),
              const SizedBox(height: NazarSpacing.xxs),
              Text(
                'New',
                style: NazarText.caption
                    .copyWith(fontSize: 11)
                    .resolve(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Grabber extends StatelessWidget {
  const _Grabber();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 36,
        height: 5,
        decoration: BoxDecoration(
          color: CupertinoDynamicColor.resolve(NazarColors.track, context),
          borderRadius: BorderRadius.circular(NazarRadius.pill),
        ),
      ),
    );
  }
}
