class StockOutLogsModel {
  int? status;
  String? message;
  List<StockOutLogs>? data;

  StockOutLogsModel({this.status, this.message, this.data});

  StockOutLogsModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'].toString();
    if (json['data'] != null) {
      data = <StockOutLogs>[];
      json['data'].forEach((v) {
        data!.add(StockOutLogs.fromJson(v));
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

class StockOutLogs {
  int? id;
  int? orderId;
  String? orderType;
  Items? items;
  String? createdAt;

  StockOutLogs({this.id, this.orderId, this.orderType, this.items, this.createdAt});

  StockOutLogs.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    orderId = json['order_id'];
    orderType = json['order_type'].toString();
    items = json['items'] != null ? Items.fromJson(json['items']) : null;
    createdAt = json['created_at'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['order_id'] = orderId;
    data['order_type'] = orderType;
    if (items != null) {
      data['items'] = items!.toJson();
    }
    data['created_at'] = createdAt;
    return data;
  }
}

class Items {
  int? mealItemId;
  String? mealItemName;
  String? orderQuantity;
  String? rawMaterialId;
  String? rawMaterialName;
  String? deductedQty;
  String? remainingStock;
  String? unit;
  String? deductionTimestamp;
  String? mealItemPackQty;
  String? rawMaterialQtyPerPack;

  Items(
      {this.mealItemId,
        this.mealItemName,
        this.orderQuantity,
        this.rawMaterialId,
        this.rawMaterialName,
        this.deductedQty,
        this.remainingStock,
        this.unit,
        this.deductionTimestamp,
        this.mealItemPackQty,
        this.rawMaterialQtyPerPack});

  Items.fromJson(Map<String, dynamic> json) {
    mealItemId = json['meal_item_id'];
    mealItemName = json['meal_item_name'].toString();
    orderQuantity = json['order_quantity'].toString();
    rawMaterialId = json['raw_material_id'].toString();
    rawMaterialName = json['raw_material_name'].toString();
    deductedQty = json['deducted_qty'].toString();
    remainingStock = json['remaining_stock'].toString();
    unit = json['unit'].toString();
    deductionTimestamp = json['deduction_timestamp'].toString();
    mealItemPackQty = json['meal_item_pack_qty'].toString();
    rawMaterialQtyPerPack = json['raw_material_qty_per_pack'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['meal_item_id'] = mealItemId;
    data['meal_item_name'] = mealItemName;
    data['order_quantity'] = orderQuantity;
    data['raw_material_id'] = rawMaterialId;
    data['raw_material_name'] = rawMaterialName;
    data['deducted_qty'] = deductedQty;
    data['remaining_stock'] = remainingStock;
    data['unit'] = unit;
    data['deduction_timestamp'] = deductionTimestamp;
    data['meal_item_pack_qty'] = mealItemPackQty;
    data['raw_material_qty_per_pack'] = rawMaterialQtyPerPack;
    return data;
  }
}
