import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../../core/format/currency.dart';
import '../../core/theme/theme.dart';
import '../../data/app_scope.dart';
import '../../data/models/category.dart';
import '../../widgets/category_picker.dart';
import '../../widgets/category_tile.dart';
import 'quick_add_parser.dart';

/// Opens the Quick add bottom sheet over the current screen.
Future<void> showQuickAddSheet(BuildContext context) {
  return showCupertinoModalPopup<void>(
    context: context,
    builder: (_) => const QuickAddSheet(),
  );
}

/// Bottom sheet with one field: type "200 petrol" and the app fills in the
/// amount, payee and category. The guessed category can be tapped to change.
///
/// Saving adds a manual debit dated now, plays a haptic and closes the sheet.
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

  Category get _category => _pickedCategory ?? _draft.category;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickCategory() async {
    final choice = await showCategoryPicker(context, current: _category);
    if (choice?.category != null) {
      setState(() => _pickedCategory = choice!.category);
    }
  }

  Future<void> _save() async {
    if (!_draft.isValid) return;
    final store = AppScope.read(context);
    final navigator = Navigator.of(context);
    await store.addManual(
      amountPaise: _draft.amountPaise!,
      payee: _draft.payee,
      category: _category,
    );
    navigator.pop();
    HapticFeedback.mediumImpact();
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
            Text('Quick add', style: NazarText.title.resolve(context)),
            const SizedBox(height: NazarSpacing.md),
            CupertinoTextField(
              controller: _controller,
              autofocus: true,
              placeholder: 'e.g. 200 petrol',
              style: NazarText.title.resolve(context),
              padding: const EdgeInsets.all(NazarSpacing.md),
              textInputAction: TextInputAction.done,
              onChanged: (value) =>
                  setState(() => _draft = parseQuickAdd(value)),
              onSubmitted: (_) => _save(),
            ),
            const SizedBox(height: NazarSpacing.md),
            _Preview(
              draft: _draft,
              category: _category,
              onCategoryTap: _pickCategory,
            ),
            const SizedBox(height: NazarSpacing.lg),
            CupertinoButton.filled(
              borderRadius: BorderRadius.circular(NazarRadius.pill),
              onPressed: _draft.isValid ? _save : null,
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Live preview of what will be saved.
class _Preview extends StatelessWidget {
  const _Preview({
    required this.draft,
    required this.category,
    required this.onCategoryTap,
  });

  final QuickAddDraft draft;
  final Category category;
  final VoidCallback onCategoryTap;

  @override
  Widget build(BuildContext context) {
    if (!draft.isValid) {
      return Text(
        'Type an amount and what it was for.',
        style: NazarText.secondary.resolve(context),
      );
    }
    return Row(
      children: [
        CupertinoButton(
          padding: EdgeInsets.zero,
          minimumSize: const Size.square(NazarSpacing.minTapTarget),
          onPressed: onCategoryTap,
          child: CategoryTile(category: category),
        ),
        const SizedBox(width: NazarSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(draft.payee, style: NazarText.body.resolve(context)),
              Text(
                '${category.label} · today · tap icon to change',
                style: NazarText.caption.resolve(context),
              ),
            ],
          ),
        ),
        Text(
          formatRupees(draft.amountPaise!),
          style: NazarText.title.resolve(context),
        ),
      ],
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
