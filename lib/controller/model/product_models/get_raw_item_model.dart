class GetRawItemModel {
  bool? status;
  String? message;
  List<RawItem>? data;

  GetRawItemModel({this.status, this.message, this.data});

  GetRawItemModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'].toString();
    if (json['data'] != null) {
      data = <RawItem>[];
      json['data'].forEach((v) {
        data!.add(RawItem.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class RawItem {
  int? id;
  int? mealItemId;
  String? mealItemPackQty;
  String? rawMaterialId;
  String? rawMaterialQty;
  String? orderType;
  RawMaterial? rawMaterial;

  RawItem(
      {this.id,
        this.mealItemId,
        this.mealItemPackQty,
        this.rawMaterialId,this.orderType,
        this.rawMaterialQty,
        this.rawMaterial});

  RawItem.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    mealItemId = json['meal_item_id'];
    mealItemPackQty = json['meal_item_pack_qty'].toString();
    rawMaterialId = json['raw_material_id'].toString();
    rawMaterialQty = json['raw_material_qty'].toString();
    orderType = json['order_type'].toString();
    rawMaterial = json['raw_material'] != null
        ? RawMaterial.fromJson(json['raw_material'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['meal_item_id'] = mealItemId;
    data['meal_item_pack_qty'] = mealItemPackQty;
    data['raw_material_id'] = rawMaterialId;
    data['order_type'] = orderType;
    data['raw_material_qty'] = rawMaterialQty;
    if (rawMaterial != null) {
      data['raw_material'] = rawMaterial!.toJson();
    }
    return data;
  }
}

class RawMaterial {
  int? id;
  String? name;
  String? aliasName;
  String? thumbnail;
  String? currentStock;
  String? weightTypeId;

  RawMaterial(
      {this.id,
        this.name,
        this.aliasName,
        this.thumbnail,
        this.currentStock,
        this.weightTypeId});

  RawMaterial.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'].toString();
    aliasName = json['alias_name'].toString();
    thumbnail = json['thumbnail'].toString();
    currentStock = json['current_stock'].toString();
    weightTypeId = json['weight_type_id'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['alias_name'] = aliasName;
    data['thumbnail'] = thumbnail;
    data['current_stock'] = currentStock;
    data['weight_type_id'] = weightTypeId;
    return data;
  }
}
