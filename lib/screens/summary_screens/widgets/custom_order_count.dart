const Map<String, List<String>> comboItemMap = {
  "Acid Healer Combo 1kg": [
    "500g Ash Gourd Drink",
    "500g Pomegranate Podi",
  ],
  "Gas, Bloat & Indigestion Combo 480g": [
    "500g Cumin Podi Drink",
    "500g Kalonji Mix",
  ],
  "Constipation Healer Combo 1kg": [
    "500g Dry Fruit Blend",
    "500g Flax Seed Podi",
  ],
};

Map<String, int> buildItemCount(List<String?> itemNames) {
  final Map<String, int> result = {};

  for (final raw in itemNames) {
    if (raw == null || raw.trim().isEmpty) continue;

    String working = raw;

    /// 🔥 STEP 1: Detect & expand combo even if embedded
    for (final combo in comboItemMap.keys) {
      if (working.contains(combo)) {
        for (final item in comboItemMap[combo]!) {
          result[item] = (result[item] ?? 0) + 1;
        }

        // Remove combo text to avoid double counting
        working = working.replaceAll(combo, '');
      }
    }

    /// 🧹 STEP 2: Clean brackets
    working = working
        .replaceAll('(', '')
        .replaceAll(')', '');

    /// 🧹 STEP 3: Split remaining items
    final parts = working.split(RegExp(r'\+|,'));

    for (final part in parts) {
      final item = part.trim();
      if (item.isEmpty) continue;

      result[item] = (result[item] ?? 0) + 1;
    }
  }

  return result;
}
