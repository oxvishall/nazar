import 'package:flutter/cupertino.dart';

import '../core/theme/theme.dart';
import '../data/models/category.dart';
import '../features/categories/category_editor.dart';
import 'category_tile.dart';

/// Shows an action sheet listing every category and returns the one picked,
/// or null if the user cancelled.
///
/// [current] is marked with a checkmark. When [allowAll] is true an extra
/// "All categories" option is shown first; picking it returns
/// [CategoryChoice.all].
Future<CategoryChoice?> showCategoryPicker(
  BuildContext context, {
  Category? current,
  bool allowAll = false,
  String title = 'Category',
}) async {
  final choice = await showCupertinoModalPopup<CategoryChoice>(
    context: context,
    builder: (context) => CupertinoActionSheet(
      title: Text(title),
      actions: [
        if (allowAll)
          CupertinoActionSheetAction(
            onPressed: () => Navigator.pop(context, CategoryChoice.all),
            child: Text(
              current == null ? 'All categories  ✓' : 'All categories',
            ),
          ),
        if (!allowAll)
          CupertinoActionSheetAction(
            onPressed: () => Navigator.pop(context, CategoryChoice._create),
            child: const Text('+ New category'),
          ),
        for (final c in Category.all)
          CupertinoActionSheetAction(
            onPressed: () => Navigator.pop(context, CategoryChoice(c)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CategoryTile(category: c, size: 24),
                const SizedBox(width: NazarSpacing.sm),
                Text(c == current ? '${c.label}  ✓' : c.label),
              ],
            ),
          ),
      ],
      cancelButton: CupertinoActionSheetAction(
        isDefaultAction: true,
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
    ),
  );
  if ((choice?._isCreate ?? false) && context.mounted) {
    final created = await showCategoryEditor(context);
    return created == null ? null : CategoryChoice(created);
  }
  return choice;
}

/// Result of [showCategoryPicker]: a specific category, or "all" when the
/// picker was used as a filter.
class CategoryChoice {
  /// A specific category.
  const CategoryChoice(Category this.category) : _isCreate = false;

  const CategoryChoice._all() : category = null, _isCreate = false;

  const CategoryChoice._newOne() : category = null, _isCreate = true;

  /// The "All categories" option.
  static const all = CategoryChoice._all();

  static const _create = CategoryChoice._newOne();

  final bool _isCreate;

  /// The picked category, or null for "all".
  final Category? category;
}
