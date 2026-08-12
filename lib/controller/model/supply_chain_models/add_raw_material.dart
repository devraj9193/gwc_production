class AddRawMaterialModel {
  int? status;
  int? errorCode;
  String? message;
  Data? data;

  AddRawMaterialModel({this.status, this.errorCode, this.message, this.data});

  AddRawMaterialModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'];
    message = json['message'].toString();
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['errorCode'] = errorCode;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  String? rawMaterialName;
  String? rawMaterialAliasName;
  String? currentStock;
  String? rawMaterialThumbnail;
  String? prodCategoryId;
  String? weightTypeId;
  String? tax;
  String? isArchived;
  String? addedBy;
  String? updatedAt;
  String? createdAt;
  int? id;

  Data(
      {this.rawMaterialName,
        this.rawMaterialAliasName,
        this.currentStock,
        this.rawMaterialThumbnail,
        this.prodCategoryId,
        this.weightTypeId,
        this.tax,
        this.isArchived,
        this.addedBy,
        this.updatedAt,
        this.createdAt,
        this.id});

  Data.fromJson(Map<String, dynamic> json) {
    rawMaterialName = json['raw_material_name'].toString();
    rawMaterialAliasName = json['raw_material_alias_name'].toString();
    currentStock = json['current_stock'].toString();
    rawMaterialThumbnail = json['raw_material_thumbnail'].toString();
    prodCategoryId = json['prod_category_id'].toString();
    weightTypeId = json['weight_type_id'].toString();
    tax = json['tax'].toString();
    isArchived = json['is_archived'].toString();
    addedBy = json['added_by'].toString();
    updatedAt = json['updated_at'].toString();
    createdAt = json['created_at'].toString();
    id = json['id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['raw_material_name'] = rawMaterialName;
    data['raw_material_alias_name'] = rawMaterialAliasName;
    data['current_stock'] = currentStock;
    data['raw_material_thumbnail'] = rawMaterialThumbnail;
    data['prod_category_id'] = prodCategoryId;
    data['weight_type_id'] = weightTypeId;
    data['tax'] = tax;
    data['is_archived'] = isArchived;
    data['added_by'] = addedBy;
    data['updated_at'] = updatedAt;
    data['created_at'] = createdAt;
    data['id'] = id;
    return data;
  }
}
