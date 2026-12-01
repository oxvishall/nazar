import 'models/category.dart';
import 'models/transaction.dart';

/// Picks a category for a payment, on the device, with rules.
///
/// Order of checks (first match wins):
/// 1. **What the user taught**: a payee they re-categorised before ([rules]).
/// 2. **Cash and charges**: ATM withdrawals → Cash; bank charges/fees → Fees.
/// 3. **Money received**: refunds, salary, interest, cashback → Income; from
///    a person → Transfers; anything else received → Income.
/// 4. **Custom categories**: the user's own, matched on their description.
/// 5. **Known merchants and brands** (several hundred Indian ones) and
///    generic shop words ("medical", "general store", "petroleum"…).
/// 6. **Auto-debits** (mandate/NACH/ECS) → EMI & loans if a loan, else Bills.
/// 7. **Money to a person** (a name, a phone-number UPI ID, UPI P2A, IMPS/NEFT
///    to a name) → Transfers.
/// 8. Otherwise → Other (and the payment goes to Needs review).
class Categorizer {
  /// Creates a categorizer with the user's [custom] categories and learned
  /// [rules] (normalised payee → category id; see [payeeKey]).
  const Categorizer({this.custom = const [], this.rules = const {}});

  /// The user's own categories.
  final List<Category> custom;

  /// Learned corrections: [payeeKey] → category id.
  final Map<String, String> rules;

  /// Categorises a payment to/from [payee]. [text] is the full bank SMS when
  /// there is one; it carries hints (ATM, mandate, P2A, the raw UPI ID).
  /// [detectPeople] is off for Quick add, where any two words would
  /// otherwise look like a name.
  Category categorize(
    String payee, {
    Direction direction = Direction.debit,
    String? text,
    bool detectPeople = true,
  }) {
    final p = payee.toLowerCase();
    final t = (text ?? '').toLowerCase();

    final learned = rules[payeeKey(payee)];
    if (learned != null) return Category.byId(learned);

    if (isCashWithdrawal('$p $t')) return Category.cash;
    if (_any(_charges, p) || (p.isEmpty && _any(_charges, t))) {
      return Category.charges;
    }

    if (direction == Direction.credit) {
      if (_any(_incomeWords, '$p $t')) return Category.income;
      if (detectPeople && looksLikePerson(payee, text: t)) {
        return Category.transfer;
      }
      return Category.income;
    }

    final own = _matchCustom(p);
    if (own != null) return own;

    for (final (pattern, category) in _merchantPatterns) {
      if (pattern.hasMatch(p)) return category;
    }
    final word = _matchWords(p);
    if (word != null) return word;
    for (final (pattern, category) in _shopWordPatterns) {
      if (pattern.hasMatch(p)) return category;
    }
    if (_squashedFood.hasMatch(p)) return Category.food;

    if (RegExp(
      r'mandate|\bnach\b|\becs\b|autopay|standing instruction',
    ).hasMatch(t)) {
      return RegExp(r'loan|emi|financ|credit').hasMatch('$p $t')
          ? Category.emi
          : Category.bills;
    }
    if (detectPeople && looksLikePerson(payee, text: t)) {
      return Category.transfer;
    }
    return Category.other;
  }

  /// True when lower-case [text] describes taking cash out: an ATM or
  /// micro-ATM withdrawal, "cash wdl", AEPS withdrawal or "cash withdrawal".
  /// "ATM card" / "ATM cum debit card" alone is not a withdrawal.
  static bool isCashWithdrawal(String text) {
    if (RegExp(r'\bdeposit').hasMatch(text)) return false;
    if (RegExp(
      r'cash\s*(withdr|wdl|wd\b)|\bcwdr?\b|\bwdl\b'
      r'|\b(atm|nfs|aeps)\s*[-/*]?\s*(wdl|wd|cw)\b',
    ).hasMatch(text)) {
      return true;
    }
    final atm = RegExp(
      r'\b(atm|micro ?atm|aeps)\b(?!\s*(cum|card|/\s*debit|pin))',
    );
    if (!atm.hasMatch(text)) return false;
    return RegExp(r'withdr|\bcash\b').hasMatch(text) ||
        RegExp(
          r'\b(at|from|via)\s+(an?\s+|the\s+)?([\w.]+\s+){0,3}atm\b',
        ).hasMatch(text);
  }

  Category? _matchCustom(String p) {
    for (final c in custom) {
      for (final phrase in _descriptionPhrases(c)) {
        if (_wordPattern(phrase).hasMatch(p)) return c;
      }
    }
    return null;
  }

  /// Phrases from a custom category's name and description: comma/"and"
  /// separated parts plus single words of 4+ letters (minus filler words).
  static List<String> _descriptionPhrases(Category c) {
    final parts = '${c.label}, ${c.description}'
        .toLowerCase()
        .split(RegExp(r'[,;/\n]|\band\b|\bor\b'))
        .map((s) => s.trim())
        .where((s) => s.length >= 3)
        .toList();
    final words = parts
        .expand((s) => s.split(RegExp(r'\s+')))
        .where((w) => w.length >= 4 && !_filler.contains(w));
    return {...parts, ...words}.toList();
  }

  static const _filler = {
    'with',
    'from',
    'that',
    'this',
    'for',
    'like',
    'them',
    'other',
    'things',
    'payments',
    'payment',
    'money',
    'paid',
    'spend',
    'spent',
    'expenses',
    'stuff',
    'some',
    'also',
    'into',
    'every',
    'monthly',
    'my',
  };
}

/// Normalised payee used as the key for learned rules: lowercase letters and
/// digits only ("SWIGGY  LTD." → "swiggy ltd").
String payeeKey(String payee) =>
    payee.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim();

/// Rough check that a payee is a person rather than a business: a UPI P2A
/// transfer, a phone-number UPI ID, or 2–4 plain words with no business
/// words in them ("MEENA R K", "Sunil Mehta").
bool looksLikePerson(String payee, {String text = ''}) {
  final t = text.toLowerCase();
  if (t.contains('upi/p2a/')) return true;
  if (RegExp(
    r'\b[6-9]\d{9}@(ybl|ibl|axl|okaxis|okicici|oksbi|okhdfcbank|paytm|upi|apl|yapl)\b',
  ).hasMatch(t)) {
    return true;
  }
  final p = payee.toLowerCase().trim();
  if (_businessWords.hasMatch(p)) return false;
  final words = p.split(RegExp(r'\s+'));
  if (words.length < 2 || words.length > 4) return false;
  return words.every((w) => RegExp(r'^[a-z]{1,15}$').hasMatch(w));
}

/// Simple keyword lookup for Quick add phrases ("200 petrol", "doodh").
Category guessCategory(String text, {List<Category> custom = const []}) =>
    Categorizer(custom: custom).categorize(text, detectPeople: false);

// ---- Data ------------------------------------------------------------------

bool _any(RegExp r, String s) => r.hasMatch(s);

RegExp _wordPattern(String phrase) =>
    RegExp('(?:^|[^a-z0-9])${RegExp.escape(phrase.trim())}(?:\$|[^a-z0-9])');

final _charges = RegExp(
  r'\b(service charge|charges|annual fee|late fee|penalty|gst|sms charge|amc|'
  r'processing fee|convenience fee|forex)\b',
);

final _incomeWords = RegExp(
  r'\b(salary|sal |refund|refunded|reversal|reversed|cashback|cash back|'
  r'interest|dividend|bonus|reimburse|stipend|payroll|incentive)',
);

final _businessWords = RegExp(
  r'\b(store|stores|mart|shop|shoppe|enterprises?|traders?|trading|medicals?|'
  r'pharma|ltd|limited|pvt|private|llp|inc|corp|corporation|services?|foods?|'
  r'hotel|restaurant|cafe|agency|agencies|cent(er|re)|bank|india|retail|pay|'
  r'payments|technologies|tech|solutions|industries|motors|automobiles|'
  r'bazaar|super|market|hospital|clinic|school|college|academy|travels?|'
  r'petroleum|fuels?|filling|station|electricals?|hardware|textiles?|'
  r'jewell?ers?|bakery|sweets|dairy|kirana|provision|general|company|co|'
  r'garments|fashion|collection|mobiles?|digital|online|express|logistics|'
  r'pizzas?|pizzeria|burgers?|tacos?|burritos?|biryani|kebabs?|kababs?|'
  r'shawarma|momos?|grills?|bistro|diner|eatery|dhaba|bhojanalaya|rasoi|thali|'
  r'tiffins?|canteen|caterers|bakes?|cakes?|donuts?|waffles?|chicken|'
  r'brewery|pub|mithai|halwai)\b',
);

/// Known merchants and brands → category. Matched as whole words, so "ola"
/// doesn't fire on "Coca Cola". More specific names first where they overlap.
const Map<String, Category> _merchants = {
  // groceries / quick commerce (before food so Instamart wins over Swiggy)
  'instamart': Category.groceries, 'blinkit': Category.groceries,
  'zepto': Category.groceries, 'bigbasket': Category.groceries,
  'bbdaily': Category.groceries, 'grofers': Category.groceries,
  'dmart': Category.groceries, 'avenue supermarts': Category.groceries,
  'jiomart': Category.groceries, 'reliance retail': Category.groceries,
  'reliance fresh': Category.groceries, 'reliance smart': Category.groceries,
  'smart bazaar': Category.groceries, 'more retail': Category.groceries,
  'spencers': Category.groceries, "spencer's": Category.groceries,
  'star bazaar': Category.groceries, 'big bazaar': Category.groceries,
  'vishal mega mart': Category.groceries, 'ratnadeep': Category.groceries,
  'nature basket': Category.groceries, 'country delight': Category.groceries,
  'milkbasket': Category.groceries, 'licious': Category.groceries,
  'freshtohome': Category.groceries, 'amul': Category.groceries,
  'nandini': Category.groceries, 'mother dairy': Category.groceries,
  'kirana': Category.groceries, 'general store': Category.groceries,
  'provision store': Category.groceries, 'supermarket': Category.groceries,
  'vegetables': Category.groceries, 'fruits': Category.groceries,
  // food
  'swiggy': Category.food, 'zomato': Category.food, 'eatsure': Category.food,
  'faasos': Category.food, 'behrouz': Category.food, 'box8': Category.food,
  'dominos': Category.food,
  "domino's": Category.food,
  'pizza hut': Category.food,
  'mcdonald': Category.food, 'mcdonalds': Category.food, 'kfc': Category.food,
  'burger king': Category.food,
  'subway': Category.food,
  'starbucks': Category.food,
  'tata starbucks': Category.food,
  'cafe coffee day': Category.food,
  'ccd': Category.food,
  'third wave': Category.food,
  'blue tokai': Category.food,
  'chaayos': Category.food,
  'chai point': Category.food,
  'haldiram': Category.food,
  'haldirams': Category.food,
  'barbeque nation': Category.food,
  'wow momo': Category.food,
  'eatclub': Category.food,
  'rebel foods': Category.food,
  'theobroma': Category.food,
  'baskin': Category.food,
  'naturals ice cream': Category.food, 'keventers': Category.food,
  'biryani': Category.food, 'dhaba': Category.food, 'canteen': Category.food,
  'tiffin': Category.food, 'mess': Category.food, 'pizza': Category.food,
  'taco bell': Category.food, 'tacobell': Category.food,
  'wendys': Category.food, "wendy's": Category.food, 'popeyes': Category.food,
  'dunkin': Category.food, 'krispy kreme': Category.food,
  'papa johns': Category.food, "papa john's": Category.food,
  'la pinoz': Category.food, "la pino'z": Category.food,
  'oven story': Category.food, 'ovenstory': Category.food,
  'mojo pizza': Category.food, 'burger singh': Category.food,
  'biggies': Category.food, 'good bowl': Category.food,
  'sweet truth': Category.food, 'lunchbox': Category.food,
  'freshmenu': Category.food, 'rolls mania': Category.food,
  'kathi junction': Category.food, 'mad over donuts': Category.food,
  'belgian waffle': Category.food, 'hocco': Category.food,
  'cream stone': Category.food, 'havmor': Category.food,
  'natural ice cream': Category.food,
  'bikanervala': Category.food, 'bikano': Category.food,
  'saravana bhavan': Category.food, 'adyar ananda bhavan': Category.food,
  'a2b': Category.food, 'sagar ratna': Category.food, 'mtr': Category.food,
  'paradise biryani': Category.food, 'meghana foods': Category.food,
  'mainland china': Category.food, 'nandos': Category.food,
  "nando's": Category.food, 'california burrito': Category.food,
  'hard rock cafe': Category.food, 'truffles': Category.food,
  'smoke house deli': Category.food, 'social': Category.food,
  'chili\'s': Category.food, 'tgi fridays': Category.food,
  'beer cafe': Category.food,
  'wow china': Category.food, 'punjab grill': Category.food,
  'barbeque': Category.food, 'absolute barbecues': Category.food,
  'udupi': Category.food,
  // shopping
  'amazon': Category.shopping,
  'amzn': Category.shopping,
  'flipkart': Category.shopping,
  'myntra': Category.shopping,
  'ajio': Category.shopping,
  'meesho': Category.shopping,
  'nykaa': Category.shopping,
  'tata cliq': Category.shopping,
  'snapdeal': Category.shopping,
  'decathlon': Category.shopping,
  'croma': Category.shopping,
  'reliance digital': Category.shopping,
  'vijay sales': Category.shopping,
  'lenskart': Category.shopping,
  'firstcry': Category.shopping,
  'westside': Category.shopping,
  'zudio': Category.shopping,
  'trends': Category.shopping,
  'pantaloons': Category.shopping,
  'lifestyle': Category.shopping,
  'shoppers stop': Category.shopping,
  'max fashion': Category.shopping,
  'h&m': Category.shopping,
  'zara': Category.shopping,
  'uniqlo': Category.shopping,
  'puma': Category.shopping,
  'nike': Category.shopping,
  'adidas': Category.shopping,
  'bata': Category.shopping,
  'boat': Category.shopping,
  'apple store': Category.shopping,
  'samsung': Category.shopping,
  'purplle': Category.shopping,
  'mamaearth': Category.shopping,
  'tanishq': Category.shopping,
  'caratlane': Category.shopping,
  // travel
  'uber': Category.travel, 'ola': Category.travel, 'olacabs': Category.travel,
  'rapido': Category.travel,
  'namma yatri': Category.travel,
  'blusmart': Category.travel,
  'irctc': Category.travel,
  'redbus': Category.travel,
  'abhibus': Category.travel,
  'makemytrip': Category.travel,
  'goibibo': Category.travel,
  'cleartrip': Category.travel,
  'ixigo': Category.travel,
  'yatra': Category.travel,
  'easemytrip': Category.travel,
  'indigo': Category.travel,
  'interglobe': Category.travel,
  'air india': Category.travel,
  'akasa': Category.travel,
  'spicejet': Category.travel,
  'vistara': Category.travel,
  'oyo': Category.travel, 'airbnb': Category.travel, 'agoda': Category.travel,
  'booking com': Category.travel,
  'zoomcar': Category.travel,
  'ksrtc': Category.travel,
  'msrtc': Category.travel, 'tsrtc': Category.travel, 'apsrtc': Category.travel,
  'bmtc': Category.travel, 'dmrc': Category.travel, 'bmrcl': Category.travel,
  'metro': Category.travel, 'fastag': Category.travel, 'nhai': Category.travel,
  'parking': Category.travel, 'toll': Category.travel,
  // fuel
  'indian oil': Category.fuel,
  'iocl': Category.fuel,
  'bharat petroleum': Category.fuel,
  'bpcl': Category.fuel,
  'hpcl': Category.fuel,
  'hindustan petroleum': Category.fuel,
  'hp petrol': Category.fuel, 'jio bp': Category.fuel, 'jio-bp': Category.fuel,
  'reliance bp': Category.fuel, 'shell': Category.fuel, 'nayara': Category.fuel,
  'essar': Category.fuel, 'petrol': Category.fuel, 'diesel': Category.fuel,
  'filling station': Category.fuel, 'fuel station': Category.fuel,
  // bills, utilities, subscriptions, insurance
  'airtel': Category.bills,
  'jio': Category.bills,
  'reliance jio': Category.bills,
  'vodafone': Category.bills,
  'vodafone idea': Category.bills,
  'bsnl': Category.bills,
  'act fibernet': Category.bills,
  'hathway': Category.bills,
  'excitel': Category.bills,
  'tata play': Category.bills,
  'dish tv': Category.bills,
  'sun direct': Category.bills,
  'bescom': Category.bills, 'msedcl': Category.bills, 'mseb': Category.bills,
  'tneb': Category.bills, 'tangedco': Category.bills, 'kseb': Category.bills,
  'bses': Category.bills, 'tpddl': Category.bills, 'cesc': Category.bills,
  'uppcl': Category.bills,
  'jvvnl': Category.bills,
  'tata power': Category.bills,
  'torrent power': Category.bills, 'adani electricity': Category.bills,
  'electricity': Category.bills, 'mahanagar gas': Category.bills,
  'indraprastha gas': Category.bills,
  'igl': Category.bills,
  'indane': Category.bills,
  'hp gas': Category.bills,
  'bharat gas': Category.bills,
  'water board': Category.bills,
  'bbps': Category.bills, 'netflix': Category.bills, 'spotify': Category.bills,
  'hotstar': Category.bills, 'disney': Category.bills, 'zee5': Category.bills,
  'sonyliv': Category.bills,
  'jiocinema': Category.bills,
  'jiohotstar': Category.bills,
  'youtube': Category.bills,
  'google play': Category.bills,
  'google one': Category.bills,
  'apple com': Category.bills,
  'icloud': Category.bills,
  'microsoft': Category.bills,
  'openai': Category.bills,
  'chatgpt': Category.bills,
  'anthropic': Category.bills,
  'linkedin': Category.bills,
  'prime video': Category.bills,
  'amazon prime': Category.bills,
  'recharge': Category.bills,
  'broadband': Category.bills,
  'insurance': Category.bills,
  'lic': Category.bills, 'policybazaar': Category.bills, 'acko': Category.bills,
  'hdfc ergo': Category.bills,
  'icici lombard': Category.bills,
  'star health': Category.bills,
  'max life': Category.bills,
  'tata aia': Category.bills,
  'bajaj allianz': Category.bills,
  // home
  'rent': Category.home, 'house rent': Category.home, 'nobroker': Category.home,
  'nestaway': Category.home,
  'mygate': Category.home,
  'nobrokerhood': Category.home,
  'maintenance': Category.home,
  'society': Category.home,
  'apartment': Category.home,
  'apartments': Category.home,
  'association': Category.home,
  'urban company': Category.home,
  'urbanclap': Category.home,
  'housejoy': Category.home,
  'pepperfry': Category.home,
  'urban ladder': Category.home,
  'wakefit': Category.home,
  'sleepwell': Category.home,
  'ikea': Category.home,
  'asian paints': Category.home,
  'furniture': Category.home,
  'plumber': Category.home,
  'electrician': Category.home,
  'carpenter': Category.home,
  // health
  'apollo': Category.health,
  'pharmeasy': Category.health,
  'netmeds': Category.health,
  'tata 1mg': Category.health,
  '1mg': Category.health,
  'medplus': Category.health,
  'wellness forever': Category.health,
  'practo': Category.health,
  'cult fit': Category.health,
  'cultfit': Category.health,
  'curefit': Category.health,
  'thyrocare': Category.health,
  'lal path': Category.health,
  'dr lal': Category.health,
  'metropolis': Category.health,
  'pharmacy': Category.health,
  'chemist': Category.health,
  'hospital': Category.health,
  'clinic': Category.health,
  'diagnostic': Category.health,
  'diagnostics': Category.health,
  'dental': Category.health, 'gym': Category.health, 'fitness': Category.health,
  // personal care
  'salon': Category.personalCare, 'saloon': Category.personalCare,
  'parlour': Category.personalCare, 'parlor': Category.personalCare,
  'barber': Category.personalCare, 'spa': Category.personalCare,
  'lakme': Category.personalCare, 'naturals': Category.personalCare,
  'jawed habib': Category.personalCare, 'laundry': Category.personalCare,
  'dry clean': Category.personalCare, 'dry cleaners': Category.personalCare,
  // education
  'school': Category.education,
  'college': Category.education,
  'university': Category.education,
  'tuition': Category.education,
  'coaching': Category.education,
  'classes': Category.education,
  'institute': Category.education,
  'academy': Category.education,
  'udemy': Category.education,
  'coursera': Category.education,
  'unacademy': Category.education,
  'byjus': Category.education,
  "byju's": Category.education,
  'vedantu': Category.education,
  'upgrad': Category.education,
  'simplilearn': Category.education,
  'scaler': Category.education,
  'physicswallah': Category.education,
  'stationery': Category.education,
  'book store': Category.education,
  'bookstore': Category.education,
  // investment
  'zerodha': Category.investment,
  'groww': Category.investment,
  'upstox': Category.investment,
  'angel one': Category.investment,
  'angelone': Category.investment,
  'kuvera': Category.investment,
  'paytm money': Category.investment,
  'etmoney': Category.investment,
  'indmoney': Category.investment,
  'smallcase': Category.investment, 'icici direct': Category.investment,
  'icicidirect': Category.investment, 'hdfc securities': Category.investment,
  'motilal': Category.investment,
  'sharekhan': Category.investment,
  'fyers': Category.investment,
  'mutual fund': Category.investment, 'mutual funds': Category.investment,
  'bse star': Category.investment, 'iccl': Category.investment,
  'indian clearing': Category.investment,
  'nsdl': Category.investment,
  'cdsl': Category.investment,
  'nps': Category.investment,
  'ppf': Category.investment,
  'sip': Category.investment,
  'safegold': Category.investment,
  'digital gold': Category.investment,
  'mmtc': Category.investment,
  // emi & loans
  'bajaj finance': Category.emi,
  'bajaj finserv': Category.emi,
  'home credit': Category.emi,
  'tata capital': Category.emi,
  'kreditbee': Category.emi,
  'moneyview': Category.emi,
  'navi': Category.emi, 'lazypay': Category.emi, 'simpl': Category.emi,
  'zestmoney': Category.emi,
  'cred': Category.emi,
  'loan': Category.emi,
  'emi': Category.emi,
  // entertainment
  'bookmyshow': Category.entertainment, 'pvr': Category.entertainment,
  'inox': Category.entertainment, 'cinepolis': Category.entertainment,
  'paytm insider': Category.entertainment, 'steam': Category.entertainment,
  'playstation': Category.entertainment, 'xbox': Category.entertainment,
  'dream11': Category.entertainment, 'cinema': Category.entertainment,
  'wonderla': Category.entertainment, 'smaaash': Category.entertainment,
  // gifts & donations
  'donation': Category.gifts,
  'temple': Category.gifts,
  'mandir': Category.gifts,
  'gurudwara': Category.gifts,
  'church': Category.gifts,
  'charity': Category.gifts,
  'giveindia': Category.gifts,
  'ketto': Category.gifts,
  'milaap': Category.gifts,
  'ferns n petals': Category.gifts,
  'fnp': Category.gifts,
  'igp': Category.gifts,
};

/// Food words inside a one-word payee, as UPI ids squash names together
/// ("tacobell", "thebiryanihouse", "cakezone").
final _squashedFood = RegExp(
  r'^[a-z0-9]*(pizza|burger|biryani|taco|burrito|bakery|bakes|cake|cafe'
  r'|kitchen|restaurant|dhaba|sweets|momos|shawarma|kebab|kabab|donut'
  r'|waffle|icecream|tiffin|canteen|rasoi|bhojan|eatery|foods?'
  r'|coffee|juice|grill)[a-z0-9]*$',
);

final _merchantPatterns = [
  for (final e in _merchants.entries) (_wordPattern(e.key), e.value),
];

/// Generic words in shop names, checked after brands.
final _shopWordPatterns = [
  for (final e in const {
    'medical': Category.health,
    'medicals': Category.health,
    'pharma': Category.health,
    'medicos': Category.health,
    'store': Category.groceries,
    'stores': Category.groceries,
    'mart': Category.groceries,
    'provisions': Category.groceries,
    'dairy': Category.groceries,
    'bakery': Category.food,
    'bakers': Category.food,
    'sweets': Category.food,
    'restaurant': Category.food,
    'hotel': Category.food,
    'cafe': Category.food,
    'kitchen': Category.food,
    'foods': Category.food,
    'juice': Category.food,
    // Anything that sounds like a place to eat or drink.
    'restaurants': Category.food,
    'resto': Category.food,
    'hotels': Category.food,
    'cafes': Category.food,
    'kitchens': Category.food,
    'food': Category.food,
    'food court': Category.food,
    'eatery': Category.food,
    'eats': Category.food,
    'bistro': Category.food,
    'diner': Category.food,
    'dine': Category.food,
    'grill': Category.food,
    'grills': Category.food,
    'bbq': Category.food,
    'tandoor': Category.food,
    'tandoori': Category.food,
    'dhaba': Category.food,
    'bhojanalaya': Category.food,
    'bhojanalay': Category.food,
    'bhojan': Category.food,
    'rasoi': Category.food,
    'thali': Category.food,
    'tiffins': Category.food,
    'canteen': Category.food,
    'mess': Category.food,
    'caterers': Category.food,
    'catering': Category.food,
    'pizza': Category.food,
    'pizzas': Category.food,
    'pizzeria': Category.food,
    'burger': Category.food,
    'burgers': Category.food,
    'taco': Category.food,
    'tacos': Category.food,
    'burrito': Category.food,
    'burritos': Category.food,
    'biryani': Category.food,
    'kebab': Category.food,
    'kebabs': Category.food,
    'kabab': Category.food,
    'kababs': Category.food,
    'shawarma': Category.food,
    'momo': Category.food,
    'momos': Category.food,
    'noodles': Category.food,
    'chinese': Category.food,
    'dosa': Category.food,
    'idli': Category.food,
    'chaat': Category.food,
    'rolls': Category.food,
    'chicken': Category.food,
    'fried chicken': Category.food,
    'bakes': Category.food,
    'bake': Category.food,
    'cake': Category.food,
    'cakes': Category.food,
    'patisserie': Category.food,
    'confectionery': Category.food,
    'donut': Category.food,
    'donuts': Category.food,
    'waffle': Category.food,
    'waffles': Category.food,
    'ice cream': Category.food,
    'icecream': Category.food,
    'gelato': Category.food,
    'creamery': Category.food,
    'shakes': Category.food,
    'juices': Category.food,
    'chai': Category.food,
    'coffee': Category.food,
    'tea stall': Category.food,
    'mithai': Category.food,
    'halwai': Category.food,
    'namkeen': Category.food,
    'snacks': Category.food,
    'pub': Category.food,
    'brewery': Category.food,
    'brewing': Category.food,
    'petroleum': Category.fuel,
    'fuels': Category.fuel,
    'service station': Category.fuel,
    'hardware': Category.home,
    'electricals': Category.home,
    'paints': Category.home,
    'textiles': Category.shopping,
    'garments': Category.shopping,
    'fashion': Category.shopping,
    'footwear': Category.shopping,
    'mobiles': Category.shopping,
    'jewellers': Category.shopping,
    'jewelers': Category.shopping,
    'travels': Category.travel,
    'tours': Category.travel,
    'motors': Category.travel,
    'automobiles': Category.travel,
  }.entries)
    (_wordPattern(e.key), e.value),
];

/// Quick add words people type.
Category? _matchWords(String p) {
  for (final w in p.split(RegExp(r'[^a-zऀ-ॿ]+'))) {
    final hit = _words[w];
    if (hit != null) return hit;
  }
  return null;
}

const Map<String, Category> _words = {
  'lunch': Category.food,
  'dinner': Category.food,
  'breakfast': Category.food,
  'chai': Category.food,
  'coffee': Category.food,
  'tea': Category.food,
  'food': Category.food,
  'khana': Category.food,
  'snacks': Category.food,
  // Small daily spends banks often send no SMS for.
  'samosa': Category.food,
  'vada': Category.food,
  'vadapav': Category.food,
  'pav': Category.food,
  'momos': Category.food,
  'maggi': Category.food,
  'paratha': Category.food,
  'dosa': Category.food,
  'idli': Category.food,
  'poha': Category.food,
  'lassi': Category.food,
  'nimbu': Category.food,
  'golgappa': Category.food,
  'panipuri': Category.food,
  'bhel': Category.food,
  'chaat': Category.food,
  'biscuit': Category.food,
  'nashta': Category.food,
  'milk': Category.groceries,
  'doodh': Category.groceries,
  'sabzi': Category.groceries,
  'grocery': Category.groceries,
  'groceries': Category.groceries,
  'cng': Category.fuel,
  'auto': Category.travel,
  'cab': Category.travel,
  'train': Category.travel,
  'bus': Category.travel,
  'flight': Category.travel,
  'taxi': Category.travel,
  'clothes': Category.shopping,
  'shopping': Category.shopping,
  'shoes': Category.shopping,
  'bijli': Category.bills,
  'wifi': Category.bills,
  'internet': Category.bills,
  'bill': Category.bills,
  'maid': Category.home,
  'kiraya': Category.home,
  'medicine': Category.health,
  'dawai': Category.health,
  'doctor': Category.health,
  'haircut': Category.personalCare,
  'fees': Category.education,
  'course': Category.education,
  'books': Category.education,
  'stocks': Category.investment,
  'gold': Category.investment,
  'movie': Category.entertainment,
  'concert': Category.entertainment,
  'gift': Category.gifts,
  'shagun': Category.gifts,
};
