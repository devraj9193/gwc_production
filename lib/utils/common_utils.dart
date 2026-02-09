bool hasValue(String? value) =>
    value != null && value != "null" && value.trim().isNotEmpty;

String tabNameFromIndex({
  required String? index,
  required Map<String, int> tabMap,
  required String defaultTab,
}) {
  final idx = int.tryParse(index ?? '0') ?? 0;

  return tabMap.entries
      .firstWhere(
        (e) => e.value == idx,
        orElse: () => MapEntry(defaultTab, 0),
      )
      .key;
}

class ItemNameFormatter {
  static String format(String? name) {
    if (name == null || name.trim().isEmpty) return '-';

    const Map<String, String> replacements = {
      "Acid Healer Combo 1kg":
      "500g Ash gourd Drink Mix + 500g Pomegranate Podi",
      "Gas, Bloat & Indigestion Combo 480g":
      "500g Cumin Podi Drink + 500g Kalonji Mix",
      "Constipation Healer Combo 1kg":
      "500g Dry Fruit blend + 500 g Flax seed podi",
      "Gas, Bloat & Indigestion Combo 1Kg":
      "500g Cumin Podi + 500g Kalonji Mix",
    };

    String result = name;

    replacements.forEach((key, value) {
      if (result.contains(key)) {
        result = result.replaceFirst(key, value);
      }
    });

    return result;
  }
}
