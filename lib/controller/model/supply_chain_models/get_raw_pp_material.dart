import '../create_purchase_model/get_raw_material_model.dart';

class RawPPMaterialModel {
  int? status;
  String? errorCode;
  Data? data;

  RawPPMaterialModel({this.status, this.errorCode, this.data});

  RawPPMaterialModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'].toString();
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['errorCode'] = errorCode;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  Map<String, List<PPMaterial>>? subItems;

  Data(
      {this.subItems});

  Data.fromJson(Map<String, dynamic> json) {
    if(json.isNotEmpty){
      subItems = {};
      json.forEach((key, value) {
        subItems!.putIfAbsent(key, () => List.from(value).map((element) => PPMaterial.fromJson(element)).toList());
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = {};

    if (subItems != null) {
      subItems!.forEach((key, value) {
        map[key] = value.map((e) => e.toJson()).toList();
      });
    }

    return map;
  }
}

class PPMaterial {
  int? id;
  String? preProcessItemName;
  String? rawMaterialId;
  String? steps;
  String? currentStock;
  String? isArchived;
  String? addedBy;
  String? createdAt;
  String? updatedAt;
  RawItem? rawItem;

  PPMaterial(
      {this.id,
        this.preProcessItemName,
        this.rawMaterialId,
        this.steps,
        this.currentStock,
        this.isArchived,
        this.addedBy,
        this.createdAt,
        this.updatedAt,
        this.rawItem});

  PPMaterial.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    preProcessItemName = json['pre_process_item_name'].toString();
    rawMaterialId = json['raw_material_id'].toString();
    steps = json['steps'].toString();
    currentStock = json['current_stock'].toString();
    isArchived = json['is_archived'].toString();
    addedBy = json['added_by'].toString();
    createdAt = json['created_at'].toString();
    updatedAt = json['updated_at'].toString();
    rawItem = json['raw_item'] != null
        ? RawItem.fromJson(json['raw_item'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['pre_process_item_name'] = preProcessItemName;
    data['raw_material_id'] = rawMaterialId;
    data['steps'] = steps;
    data['current_stock'] = currentStock;
    data['is_archived'] = isArchived;
    data['added_by'] = addedBy;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    if (rawItem != null) {
      data['raw_item'] = rawItem!.toJson();
    }
    return data;
  }
}

class RawItem {
  int? id;
  String? type;
  String? rawMaterialName;
  String? rawMaterialAliasName;
  String? thresholdQty;
  String? currentStock;
  String? rawMaterialThumbnail;
  String? prodCategoryId;
  String? weightTypeId;
  String? tax;
  String? isArchived;
  String? addedBy;
  String? createdAt;
  String? updatedAt;
  Category? category;
  WeightType? weightType;

  RawItem(
      {this.id,
        this.type,
        this.rawMaterialName,
        this.rawMaterialAliasName,
        this.thresholdQty,
        this.currentStock,
        this.rawMaterialThumbnail,
        this.prodCategoryId,
        this.weightTypeId,
        this.tax,
        this.isArchived,
        this.addedBy,
        this.createdAt,
        this.updatedAt,
        this.category,
        this.weightType});

  RawItem.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    type = json['type'].toString();
    rawMaterialName = json['raw_material_name'].toString();
    rawMaterialAliasName = json['raw_material_alias_name'].toString();
    thresholdQty = json['threshold_qty'].toString();
    currentStock = json['current_stock'].toString();
    rawMaterialThumbnail = json['raw_material_thumbnail'].toString();
    prodCategoryId = json['prod_category_id'].toString();
    weightTypeId = json['weight_type_id'].toString();
    tax = json['tax'].toString();
    isArchived = json['is_archived'].toString();
    addedBy = json['added_by'].toString();
    createdAt = json['created_at'].toString();
    updatedAt = json['updated_at'].toString();
    category = json['category'] != null
        ? Category.fromJson(json['category'])
        : null;
    weightType = json['weight_type'] != null
        ? WeightType.fromJson(json['weight_type'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['type'] = type;
    data['raw_material_name'] = rawMaterialName;
    data['raw_material_alias_name'] = rawMaterialAliasName;
    data['threshold_qty'] = thresholdQty;
    data['current_stock'] = currentStock;
    data['raw_material_thumbnail'] = rawMaterialThumbnail;
    data['prod_category_id'] = prodCategoryId;
    data['weight_type_id'] = weightTypeId;
    data['tax'] = tax;
    data['is_archived'] = isArchived;
    data['added_by'] = addedBy;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    if (category != null) {
      data['category'] = category!.toJson();
    }
    if (weightType != null) {
      data['weight_type'] = weightType!.toJson();
    }
    return data;
  }
}
