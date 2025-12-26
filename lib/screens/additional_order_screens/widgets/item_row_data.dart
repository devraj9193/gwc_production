import 'package:flutter/cupertino.dart';

class ItemRowData {
  final String itemName;
  String? qcStatus;
  DateTime? expiryDate;
  String? fileName;
  TextEditingController quantityController;
  final String unit;

  ItemRowData({
    required this.itemName,
    this.qcStatus,
    this.expiryDate,
    this.fileName,
    required this.quantityController,
    this.unit = "kg",
  });

  Map<String, dynamic> toJson() => {
    "item_name": itemName,
    "qc_status": qcStatus,
    "expiry_date": expiryDate?.toIso8601String(),
    "file_name": fileName,
    "quantity": quantityController.text,
    "unit": unit,
  };
}
