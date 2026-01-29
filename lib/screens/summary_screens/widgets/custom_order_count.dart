/// ===============================
/// MAIN ITEMS (SOURCE OF TRUTH)
/// ===============================
const List<String> mainItems = [
  "Pomegranate Podi",
  "Ash Gourd Drink",
  "Flax Seed Podi",
  "Cumin Podi",
  "Kalonji Mix",
  "Dry Fruit Blend",
  "Constipation Healer Combo",
  "Acid Healer Combo",
  "Gas, Bloat & Indigestion Combo",
];

/// ===============================
/// GENERIC WORDS (IGNORE AS SECOND WORD)
/// ===============================
const Set<String> genericWords = {
  'mix',
  'podi',
  'drink',
  'blend',
  'combo',
};

/// ===============================
/// NORMALIZE API ITEM NAME
/// ===============================
String normalizeItem(String text) {
  return text
  // remove weights like 500g, 1kg, etc
      .replaceAll(
    RegExp(r'\b\d+\s*(g|kg|gm|ml|l)\b', caseSensitive: false),
    '',
  )
  // remove brackets
      .replaceAll('(', '')
      .replaceAll(')', '')
  // replace + with space
      .replaceAll('+', ' ')
  // normalize spaces
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim()
      .toLowerCase();
}

/// ===============================
/// BUILD MATCH KEY FROM MAIN ITEM
/// ===============================
String mainItemKey(String mainItem) {
  final words = mainItem.toLowerCase().split(' ');

  // if second word is generic → use only first word
  if (words.length >= 2 && genericWords.contains(words[1])) {
    return words[0];
  }

  // else use first two words
  if (words.length >= 2) {
    return '${words[0]} ${words[1]}';
  }

  return words.first;
}

/// ===============================
/// BUILD ITEM COUNT (FINAL)
/// ===============================
Map<String, int> buildItemCount(List<String?> itemNames) {
  final Map<String, int> result = {};

  for (final raw in itemNames) {
    if (raw == null || raw.trim().isEmpty) continue;

    final normalized = normalizeItem(raw);

    for (final mainItem in mainItems) {
      final key = mainItemKey(mainItem);

      // 🔥 COUNT HOW MANY TIMES KEY APPEARS
      final matches = RegExp(key).allMatches(normalized).length;

      if (matches > 0) {
        result[mainItem] = (result[mainItem] ?? 0) + matches;
      }
    }
  }

  return result;
}

