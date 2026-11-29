import '../../data/categorize.dart';
import '../../data/models/category.dart';

/// What Quick add understood from a short phrase like "200 petrol".
class QuickAddDraft {
  /// Creates a draft.
  const QuickAddDraft({
    required this.amountPaise,
    required this.payee,
    required this.category,
  });

  /// Parsed amount in paise, or null if no number was found.
  final int? amountPaise;

  /// The words left after removing the amount, title-cased. "Expense" when
  /// nothing is left.
  final String payee;

  /// Category guessed from keywords; [Category.other] if none matched.
  final Category category;

  /// True when there is enough to save.
  bool get isValid => amountPaise != null && amountPaise! > 0;
}

/// Words dropped from the payee because they only describe the payment.
const _fillerWords = {
  'rs',
  'inr',
  'rupees',
  'rupee',
  'on',
  'for',
  'to',
  'at',
  'paid',
  'spent',
  'diye',
  'ko',
  'ke',
  'liye',
  'wale',
  'wala',
  'ka',
  'ki',
};

final _amountPattern = RegExp(
  r'(?:₹|rs\.?\s*)?(\d[\d,]*(?:\.\d{1,2})?)(k)?\b',
  caseSensitive: false,
);

/// Parses a Quick add phrase without AI: the first number is the amount
/// ("1,200", "₹250", "rs 99.50", "2k"), the remaining words are the payee,
/// and known keywords pick the category.
///
/// ```dart
/// parseQuickAdd('200 petrol')               // ₹200, Petrol, fuel
/// parseQuickAdd('doodh wale ko 600 diye')   // ₹600, Doodh, groceries
/// ```
QuickAddDraft parseQuickAdd(String input) {
  final text = input.trim();
  int? amountPaise;
  var rest = text;

  final match = _amountPattern.firstMatch(text);
  if (match != null) {
    final number = double.tryParse(match.group(1)!.replaceAll(',', ''));
    if (number != null) {
      final multiplier = match.group(2) == null ? 1 : 1000;
      amountPaise = (number * multiplier * 100).round();
    }
    rest = text.replaceRange(match.start, match.end, ' ');
  }

  final words = rest
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty && !_fillerWords.contains(w))
      .toList();

  final category = guessCategory(words.join(' '));

  final payee = words.isEmpty
      ? 'Expense'
      : words.map((w) => w[0].toUpperCase() + w.substring(1)).join(' ');

  return QuickAddDraft(
    amountPaise: amountPaise,
    payee: payee,
    category: category,
  );
}
