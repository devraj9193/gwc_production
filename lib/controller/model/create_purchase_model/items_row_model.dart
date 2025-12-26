class ItemRow {
  int? id;
  String? selectedItem;
  int? quantity;
  String? unit;
  String? price;

  // Validation fields
  String? itemError;
  String? quantityError;

  ItemRow({
    this.id,
    this.selectedItem,
    this.quantity,
    this.unit,
    this.price,
    this.itemError,
    this.quantityError,
  });

  Map<String, dynamic> toSubmitJson() {
    final parts = selectedItem?.split(' - ');
    final itemName = parts?.last.trim();

    return {
      'id': id,
      'raw_material_id': itemName ?? '',
      'quantity': quantity ?? '',
      'unit': unit ?? '',
      'price': price,
    };
  }
}
