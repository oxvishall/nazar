import 'models/category.dart';

/// Guesses a [Category] from free text: a payee from a bank SMS ("SWIGGY",
/// "zomato@hdfcbank", "Sri Kauvery Medical") or Quick add words ("200
/// petrol", "doodh"). Returns [Category.other] when nothing matches.
///
/// Matching is case-insensitive and checks, in order:
/// 1. known merchants/brands anywhere in the text ([_merchants]),
/// 2. whole words ([_words]), including Hindi/Hinglish words people type.
///
/// This is the rule-based first pass; the AI layer (build step 3) and the
/// user's own corrections will refine it later.
Category guessCategory(String text) {
  final t = text.toLowerCase();
  for (final (pattern, category) in _merchantPatterns) {
    if (pattern.hasMatch(t)) return category;
  }
  for (final w in t.split(RegExp(r'[^a-zऀ-ॿ]+'))) {
    final hit = _words[w];
    if (hit != null) return hit;
  }
  return Category.other;
}

/// [_merchants] as regexes that only match whole words, so "ola" doesn't fire
/// on "Coca Cola" or "lic" on "public", while "swiggy" still matches
/// "swiggy.in@axisbank" (dots, @ and _ count as word breaks).
final _merchantPatterns = [
  for (final e in _merchants.entries)
    (
      RegExp('(?:^|[^a-z0-9])${RegExp.escape(e.key.trim())}(?:\$|[^a-z0-9])'),
      e.value,
    ),
];

/// Brand / merchant names, matched as whole words. More specific keys first
/// where they overlap (Instamart before Swiggy).
const Map<String, Category> _merchants = {
  // groceries / quick commerce (before "swiggy" so Instamart wins)
  'instamart': Category.groceries, 'blinkit': Category.groceries,
  'zepto': Category.groceries, 'bigbasket': Category.groceries,
  'grofers': Category.groceries, 'dmart': Category.groceries,
  'reliance retail': Category.groceries, 'reliance fresh': Category.groceries,
  'more retail': Category.groceries, 'jiomart': Category.groceries,
  'kirana': Category.groceries, 'general store': Category.groceries,
  'dairy': Category.groceries, 'supermarket': Category.groceries,
  // food
  'swiggy': Category.food, 'zomato': Category.food, 'dominos': Category.food,
  "domino's": Category.food, 'mcdonald': Category.food, 'kfc': Category.food,
  'starbucks': Category.food, 'pizza': Category.food, 'cafe': Category.food,
  'restaurant': Category.food,
  'eatclub': Category.food,
  'chaayos': Category.food,
  'haldiram': Category.food, 'bakery': Category.food,
  // fuel
  'indian oil': Category.fuel,
  'iocl': Category.fuel,
  'bharat petroleum': Category.fuel,
  'bpcl': Category.fuel,
  'hpcl': Category.fuel,
  'hindustan petroleum': Category.fuel,
  'shell': Category.fuel, 'nayara': Category.fuel, 'fuel': Category.fuel,
  'petrol': Category.fuel, 'filling station': Category.fuel,
  // travel
  'uber': Category.travel, 'ola': Category.travel, 'rapido': Category.travel,
  'irctc': Category.travel,
  'makemytrip': Category.travel,
  'goibibo': Category.travel,
  'redbus': Category.travel,
  'indigo': Category.travel,
  'air india': Category.travel,
  'metro': Category.travel,
  'fastag': Category.travel,
  'cleartrip': Category.travel,
  'yatra': Category.travel, 'ixigo': Category.travel,
  // shopping
  'amazon': Category.shopping,
  'amzn': Category.shopping,
  'flipkart': Category.shopping,
  'myntra': Category.shopping,
  'ajio': Category.shopping,
  'meesho': Category.shopping,
  'nykaa': Category.shopping,
  'tata cliq': Category.shopping,
  'decathlon': Category.shopping,
  'croma': Category.shopping,
  'reliance digital': Category.shopping,
  'ikea': Category.shopping,
  // bills & subscriptions
  'airtel': Category.bills, 'jio': Category.bills, 'vodafone': Category.bills,
  'bsnl': Category.bills, 'tata play': Category.bills,
  'electricity': Category.bills,
  'bescom': Category.bills,
  'mseb': Category.bills,
  'tneb': Category.bills, 'adani': Category.bills, 'tata power': Category.bills,
  'netflix': Category.bills,
  'spotify': Category.bills,
  'hotstar': Category.bills,
  'youtube': Category.bills,
  'google play': Category.bills,
  'apple.com': Category.bills,
  'prime video': Category.bills,
  'broadband': Category.bills,
  'act fibernet': Category.bills,
  'insurance': Category.bills, 'lic': Category.bills,
  'gas': Category.bills, 'water': Category.bills, 'recharge': Category.bills,
  // home
  'rent': Category.home, 'maintenance': Category.home, 'society': Category.home,
  'urban company': Category.home,
  'furniture': Category.home,
  'pepperfry': Category.home,
  'plumber': Category.home,
  'electrician': Category.home,
  'carpenter': Category.home,
  // investment
  'zerodha': Category.investment,
  'groww': Category.investment,
  'upstox': Category.investment,
  'kuvera': Category.investment,
  'smallcase': Category.investment,
  'angel one': Category.investment,
  'indmoney': Category.investment,
  'mutual fund': Category.investment,
  'sip': Category.investment,
  'nps': Category.investment,
  'ppf': Category.investment,
  'bse star': Category.investment,
  // education
  'school': Category.education,
  'college': Category.education,
  'university': Category.education,
  'tuition': Category.education,
  'udemy': Category.education,
  'coursera': Category.education,
  'unacademy': Category.education,
  'byju': Category.education,
  'physicswallah': Category.education,
  // health
  'pharmacy': Category.health,
  'medical': Category.health,
  'apollo': Category.health,
  'medplus': Category.health,
  'netmeds': Category.health,
  '1mg': Category.health,
  'pharmeasy': Category.health,
  'hospital': Category.health,
  'clinic': Category.health,
  'diagnostic': Category.health, 'chemist': Category.health,
  // entertainment
  'pvr': Category.entertainment, 'inox': Category.entertainment,
  'bookmyshow': Category.entertainment, 'cinema': Category.entertainment,
  'steam': Category.entertainment, 'playstation': Category.entertainment,
};

/// Whole words (as people type them in Quick add).
const Map<String, Category> _words = {
  // food
  'lunch': Category.food, 'dinner': Category.food, 'breakfast': Category.food,
  'chai': Category.food, 'coffee': Category.food, 'tea': Category.food,
  'food': Category.food, 'khana': Category.food, 'snacks': Category.food,
  // groceries
  'milk': Category.groceries,
  'doodh': Category.groceries,
  'sabzi': Category.groceries,
  'vegetables': Category.groceries, 'grocery': Category.groceries,
  'groceries': Category.groceries, 'fruits': Category.groceries,
  // fuel
  'diesel': Category.fuel, 'cng': Category.fuel,
  // travel
  'auto': Category.travel, 'cab': Category.travel, 'train': Category.travel,
  'bus': Category.travel, 'flight': Category.travel, 'taxi': Category.travel,
  'parking': Category.travel, 'toll': Category.travel,
  // shopping
  'clothes': Category.shopping,
  'shopping': Category.shopping,
  'shoes': Category.shopping,
  // bills
  'bijli': Category.bills, 'wifi': Category.bills, 'internet': Category.bills,
  'bill': Category.bills, 'emi': Category.bills, 'maid': Category.bills,
  // education / investment / home
  'fees': Category.education,
  'course': Category.education,
  'books': Category.education,
  'stocks': Category.investment,
  'gold': Category.investment,
  'rent': Category.home,
  // health
  'medicine': Category.health,
  'dawai': Category.health,
  'doctor': Category.health,
  // entertainment
  'movie': Category.entertainment, 'concert': Category.entertainment,
};
