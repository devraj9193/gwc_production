class GetItemsListModel {
  bool? success;
  String? vendorName;
  List<ItemsList>? items;

  GetItemsListModel({this.success, this.vendorName, this.items});

  GetItemsListModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    vendorName = json['vendor_name'].toString();
    if (json['items'] != null) {
      items = <ItemsList>[];
      json['items'].forEach((v) {
        items!.add(ItemsList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['vendor_name'] = vendorName;
    if (items != null) {
      data['items'] = items!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ItemsList {
  String? id;
  String? name;
  String? unit;
  String? qty;
  String? pricePerUnit;
  String? hSNCode;
  String? shelfLife;
  String? tax;
  String? expiryDate;
  String? categoryId;
  String? categoryName;

  ItemsList(
      {this.id,
        this.name,
        this.unit,
        this.qty,
        this.pricePerUnit,
        this.hSNCode,
        this.shelfLife,
        this.tax,
        this.expiryDate,
        this.categoryId,
        this.categoryName});

  ItemsList.fromJson(Map<String, dynamic> json) {
    id = json['id'].toString();
    name = json['name'].toString();
    unit = json['unit'].toString();
    qty = json['qty'].toString();
    pricePerUnit = json['price_per_unit'].toString();
    hSNCode = json['HSN_code'].toString();
    shelfLife = json['shelf_life'].toString();
    tax = json['tax'].toString();
    expiryDate = json['expiry_date'].toString();
    categoryId = json['category_id'].toString();
    categoryName = json['category_name'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['unit'] = unit;
    data['qty'] = qty;
    data['price_per_unit'] = pricePerUnit;
    data['HSN_code'] = hSNCode;
    data['shelf_life'] = shelfLife;
    data['tax'] = tax;
    data['expiry_date'] = expiryDate;
    data['category_id'] = categoryId;
    data['category_name'] = categoryName;
    return data;
  }
}
