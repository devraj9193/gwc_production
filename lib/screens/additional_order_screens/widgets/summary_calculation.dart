
import '../../../controller/model/additional_order_models/get_additional_order_model.dart';

class ProductCalculationHelper {
  /// Extract only numeric weight in GRAMS
  /// Examples:
  /// "60 g | 10 Servings" -> 60
  /// "1 kg" -> 1000
  static double extractWeightInGrams(String? rawWeight) {
    if (rawWeight == null || rawWeight.isEmpty) return 0.0;

    final clean = rawWeight.split('|').first.trim();
    final match = RegExp(r'([\d.]+)').firstMatch(clean);

    if (match == null) return 0.0;

    final value = double.tryParse(match.group(1)!) ?? 0.0;

    if (clean.toLowerCase().contains('kg')) {
      return value * 1000;
    }
    return value; // grams
  }

  /// Merge SAME items & calculate qty + (weight × qty)
  static Map<String, Map<String, double>> mergedItemSummary(
      List<AdditionalOrders> orders) {
    final Map<String, Map<String, double>> map = {};

    for (final order in orders) {
      for (final product in order.productDetails ?? []) {
        final name = product.itemName ?? 'Unknown';

        final qty = double.tryParse(product.itemQty ?? '0') ?? 0;
        final weightPerUnit =
        extractWeightInGrams(product.itemWeight);

        map[name] ??= {'qty': 0, 'weight': 0};

        map[name]!['qty'] =
            map[name]!['qty']! + qty;

        map[name]!['weight'] =
            map[name]!['weight']! + (weightPerUnit * qty);
      }
    }
    return map;
  }

  /// Format weight:
  /// < 1000 g → "240 g"
  /// ≥ 1000 g → "1 kg"
  static String formatWeight(double grams) {
    if (grams >= 1000) {
      final kg = grams / 1000;
      return "${kg.toStringAsFixed(kg % 1 == 0 ? 0 : 2)} kg";
    }
    return "${grams.toStringAsFixed(0)} g";
  }
}
