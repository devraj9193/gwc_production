import '../../../controller/model/additional_order_models/get_additional_order_model.dart';

class ProductCalculationHelper {
  static double extractWeightInGrams(String? rawWeight) {
    if (rawWeight == null || rawWeight.trim().isEmpty) {
      return 0;
    }

    final clean = rawWeight.split('|').first.trim().toLowerCase();

    final match = RegExp(r'([\d.]+)').firstMatch(clean);

    if (match == null) return 0;

    final value = double.tryParse(match.group(1)!) ?? 0;

    return clean.contains('kg') ? value * 1000 : value;
  }

  static double totalWeightInGrams(List<ProductDetail>? products) {
    if (products == null || products.isEmpty) {
      return 0;
    }

    return products.fold<double>(0, (total, product) {
      final qty = double.tryParse(product.itemQty ?? '0') ?? 0;

      final weight = extractWeightInGrams(product.itemWeight);

      return total + (weight * qty);
    });
  }

  static double totalWeightInKg(List<ProductDetail>? products) {
    final productKg = totalWeightInGrams(products) / 1000;

    // Existing logic: add extra 100g packing weight
    return productKg + 0.1;
  }

  static Map<String, Map<String, dynamic>> mergedItemSummary(
      List<AdditionalOrders> orders) {
    final Map<String, Map<String, dynamic>> map = {};

    for (final order in orders) {
      for (final product in order.productDetails ?? []) {
        final name = product.itemName?.trim().isNotEmpty == true
            ? product.itemName!.trim()
            : 'Unknown';

        final qty = double.tryParse(product.itemQty ?? '0') ?? 0;

        map[name] ??= {
          'qty': 0.0,
          'weight': product.itemWeight?.trim() ?? '-',
          'unit': product.itemUnit?.trim() ?? '',
          'servings': product.itemServings?.trim() ?? '',
        };

        map[name]!['qty'] = (map[name]!['qty'] as double) + qty;
      }
    }

    return map;
  }

  static String formatWeight(double grams) {
    if (grams >= 1000) {
      final kg = grams / 1000;

      return kg % 1 == 0 ? '${kg.toInt()} kg' : '${kg.toStringAsFixed(2)} kg';
    }

    return '${grams.toStringAsFixed(0)} g';
  }
}
