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

/// Keyword → category hints. Lowercase; matched against whole words.
/// Hindi/Hinglish words are included because people type how they talk.
const Map<String, Category> _keywords = {
  // food
  'swiggy': Category.food, 'zomato': Category.food, 'lunch': Category.food,
  'dinner': Category.food, 'breakfast': Category.food, 'chai': Category.food,
  'coffee': Category.food, 'tea': Category.food, 'food': Category.food,
  'khana': Category.food, 'restaurant': Category.food,
  // groceries
  'milk': Category.groceries, 'doodh': Category.groceries,
  'sabzi': Category.groceries, 'vegetables': Category.groceries,
  'grocery': Category.groceries, 'groceries': Category.groceries,
  'kirana': Category.groceries, 'blinkit': Category.groceries,
  'zepto': Category.groceries, 'bigbasket': Category.groceries,
  // fuel
  'petrol': Category.fuel, 'diesel': Category.fuel, 'fuel': Category.fuel,
  'cng': Category.fuel,
  // travel
  'uber': Category.travel, 'ola': Category.travel, 'rapido': Category.travel,
  'auto': Category.travel, 'cab': Category.travel, 'metro': Category.travel,
  'train': Category.travel, 'bus': Category.travel, 'flight': Category.travel,
  // shopping
  'amazon': Category.shopping, 'flipkart': Category.shopping,
  'myntra': Category.shopping, 'clothes': Category.shopping,
  'shopping': Category.shopping,
  // bills
  'rent': Category.bills, 'electricity': Category.bills,
  'bijli': Category.bills, 'recharge': Category.bills, 'wifi': Category.bills,
  'internet': Category.bills, 'bill': Category.bills, 'netflix': Category.bills,
  // health
  'medicine': Category.health, 'dawai': Category.health,
  'doctor': Category.health, 'pharmacy': Category.health,
  'hospital': Category.health,
  // entertainment
  'movie': Category.entertainment, 'pvr': Category.entertainment,
  'concert': Category.entertainment,
};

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

  var category = Category.other;
  for (final w in words) {
    final hit = _keywords[w];
    if (hit != null) {
      category = hit;
      break;
    }
  }

  final payee = words.isEmpty
      ? 'Expense'
      : words.map((w) => w[0].toUpperCase() + w.substring(1)).join(' ');

  return QuickAddDraft(
    amountPaise: amountPaise,
    payee: payee,
    category: category,
  );
}
