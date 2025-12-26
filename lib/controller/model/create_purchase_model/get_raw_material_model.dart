class GetRawMaterialModel {
  int? status;
  int? errorCode;
  Map<String, List<RawMaterial>>? data;

  GetRawMaterialModel({
    this.status,
    this.errorCode,
    this.data,
  });

  Map<String, dynamic> toMap() {
    final Map<String, dynamic> data1 = <String, dynamic>{};
    data1['status'] = status;
    data1['errorCode'] = errorCode;
    print(data);
    if (data != null) {
      data1['data'] = Map.from(data!).map((k, v) => MapEntry<String, dynamic>(
          k, List<dynamic>.from(v.map((x) => x.toJson()))));
    }
    return data1;
  }

  GetRawMaterialModel.fromMap(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'];
    print(json['data']);
    data = Map.from(json["data"]).map((k, v) =>
        MapEntry<String, List<RawMaterial>>(
            k, List<RawMaterial>.from(v.map((x) => RawMaterial.fromJson(x)))));
    // print("fromMap: $data");
  }
}

class RawMaterial {
  int? id;
  String? rawMaterialName;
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

  RawMaterial({
    this.id,
    this.rawMaterialName,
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
    this.weightType,
  });

  factory RawMaterial.fromJson(Map<String, dynamic> json) => RawMaterial(
        id: json["id"],
        rawMaterialName: json["raw_material_name"].toString(),
        thresholdQty: json["threshold_qty"].toString(),
        currentStock: json["current_stock"].toString(),
        rawMaterialThumbnail: json["raw_material_thumbnail"].toString(),
        prodCategoryId: json["prod_category_id"].toString(),
        weightTypeId: json["weight_type_id"].toString(),
        tax: json["tax"].toString(),
        isArchived: json["is_archived"].toString(),
        addedBy: json["added_by"].toString(),
        createdAt: json["created_at"].toString(),
        updatedAt: json["updated_at"].toString(),
        category: Category.fromJson(json["category"]),
        weightType: WeightType.fromJson(json["weight_type"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "raw_material_name": rawMaterialName,
        "threshold_qty": thresholdQty,
        "current_stock": currentStock,
        "raw_material_thumbnail": rawMaterialThumbnail,
        "prod_category_id": prodCategoryId,
        "weight_type_id": weightTypeId,
        "tax": tax,
        "is_archived": isArchived,
        "added_by": addedBy,
        "created_at": createdAt,
        "updated_at": updatedAt,
        "category": category?.toJson(),
        "weight_type": weightType?.toJson(),
      };
}

class Category {
  int? id;
  String? categoryName;
  String? categoryThumbnail;
  String? isArchived;
  String? addedBy;
  String? createdAt;
  String? updatedAt;

  Category({
    this.id,
    this.categoryName,
    this.categoryThumbnail,
    this.isArchived,
    this.addedBy,
    this.createdAt,
    this.updatedAt,
  });

  factory Category.fromJson(Map<String, dynamic> json) => Category(
        id: json["id"],
        categoryName: json["category_name"].toString(),
        categoryThumbnail: json["category_thumbnail"].toString(),
        isArchived: json["is_archived"].toString(),
        addedBy: json["added_by"].toString(),
        createdAt: json["created_at"].toString(),
        updatedAt: json["updated_at"].toString(),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "category_name": categoryName,
        "category_thumbnail": categoryThumbnail,
        "is_archived": isArchived,
        "added_by": addedBy,
        "created_at": createdAt,
        "updated_at": updatedAt,
      };
}

class WeightType {
  int? id;
  String? unit;
  String? createdAt;
  String? updatedAt;

  WeightType({
    this.id,
    this.unit,
    this.createdAt,
    this.updatedAt,
  });

  factory WeightType.fromJson(Map<String, dynamic> json) => WeightType(
        id: json["id"],
        unit: json["unit"].toString(),
        createdAt: json["created_at"].toString(),
        updatedAt: json["updated_at"].toString(),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "unit": unit,
        "created_at": createdAt,
        "updated_at": updatedAt,
      };
}
