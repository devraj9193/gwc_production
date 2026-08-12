import 'package:flutter/material.dart';

class ItemRow {
  int? id;
  String? selectedItem;
  String? unit;

  int? quantity = 0;
  double taxPercent = 0;
  double taxAmount = 0;
  double totalPrice = 0;

  bool isVendorPrice = false;

  // ✅ controllers created once
  final TextEditingController quantityController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController unitController = TextEditingController();

  String? itemError;
  String? quantityError;

  ItemRow({
    this.id,
    this.selectedItem,
    this.unit,
    this.quantity,
    this.taxPercent = 0,
  });

  Map<String, dynamic> toSubmitJson() {
    final parts = selectedItem?.split(' - ');
    final itemName = parts?.last.trim();

    return {
      'id': id,
      'raw_material_id': itemName ?? '',
      'quantity': quantity ?? '',
      'unit': unit ?? '',
      'price': totalPrice,
    };
  }
}
