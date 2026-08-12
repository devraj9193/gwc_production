class RawMaterialsModel {
  int? status;
  int? errorCode;
  Data? data;

  RawMaterialsModel({this.status, this.errorCode, this.data});

  RawMaterialsModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'];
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
  CategoryWiseRawMaterials? categoryWiseRawMaterials;
  List<CategoryList>? categoryList;
  List<WeightTypeList>? weightTypeList;

  Data({this.categoryWiseRawMaterials, this.categoryList, this.weightTypeList});

  Data.fromJson(Map<String, dynamic> json) {
    categoryWiseRawMaterials = json['category_wise_raw_materials'] != null
        ? CategoryWiseRawMaterials.fromJson(json['category_wise_raw_materials'])
        : null;
    if (json['category_list'] != null) {
      categoryList = <CategoryList>[];
      json['category_list'].forEach((v) {
        categoryList!.add(CategoryList.fromJson(v));
      });
    }
    if (json['weight_type_list'] != null) {
      weightTypeList = <WeightTypeList>[];
      json['weight_type_list'].forEach((v) {
        weightTypeList!.add(WeightTypeList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (categoryWiseRawMaterials != null) {
      data['category_wise_raw_materials'] = categoryWiseRawMaterials!.toJson();
    }
    if (categoryList != null) {
      data['category_list'] = categoryList!.map((v) => v.toJson()).toList();
    }
    if (weightTypeList != null) {
      data['weight_type_list'] =
          weightTypeList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class CategoryWiseRawMaterials {
  Map<String, List<SubItems>>? subItems;

  CategoryWiseRawMaterials({this.subItems});

  CategoryWiseRawMaterials.fromJson(Map<String, dynamic> json) {
    if (json.isNotEmpty) {
      subItems = {};
      json.forEach((key, value) {
        subItems!.putIfAbsent(
            key,
            () => List.from(value)
                .map((element) => SubItems.fromJson(element))
                .toList());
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

class SubItems {
  int? id;
  int? type;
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

  SubItems(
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

  SubItems.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    type = json['type'];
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
    category =
        json['category'] != null ? Category.fromJson(json['category']) : null;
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

class Category {
  int? id;
  String? categoryName;
  String? categoryType;
  String? categoryThumbnail;
  String? isArchived;
  String? addedBy;
  String? createdAt;
  String? updatedAt;

  Category({
    this.id,
    this.categoryName,this.categoryType,
    this.categoryThumbnail,
    this.isArchived,
    this.addedBy,
    this.createdAt,
    this.updatedAt,
  });

  Category.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    categoryName = json['category_name'].toString();
    categoryType = json['category_type'].toString();
    categoryThumbnail = json['category_thumbnail'].toString();
    isArchived = json['is_archived'].toString();
    addedBy = json['added_by'].toString();
    createdAt = json['created_at'].toString();
    updatedAt = json['updated_at'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['category_name'] = categoryName;
    data['category_type'] = categoryType;
    data['category_thumbnail'] = categoryThumbnail;
    data['is_archived'] = isArchived;
    data['added_by'] = addedBy;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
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

  WeightType.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    unit = json['unit'].toString();
    createdAt = json['created_at'].toString();
    updatedAt = json['updated_at'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['unit'] = unit;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}

class CategoryList {
  int? id;
  String? categoryName;
  String? categoryType;
  String? categoryThumbnail;
  String? isArchived;
  String? addedBy;
  String? createdAt;
  String? updatedAt;

  CategoryList({
    this.id,
    this.categoryName,
    this.categoryType,
    this.categoryThumbnail,
    this.isArchived,
    this.addedBy,
    this.createdAt,
    this.updatedAt,
  });

  CategoryList.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    categoryName = json['category_name'].toString();
    categoryType =json['category_type'].toString();
    categoryThumbnail = json['category_thumbnail'].toString();
    isArchived = json['is_archived'].toString();
    addedBy = json['added_by'].toString();
    createdAt = json['created_at'].toString();
    updatedAt = json['updated_at'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['category_name'] = categoryName;
    data['category_type'] = categoryType;
    data['category_thumbnail'] = categoryThumbnail;
    data['is_archived'] = isArchived;
    data['added_by'] = addedBy;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}

class WeightTypeList {
  int? id;
  String? unit;

  WeightTypeList({this.id, this.unit});

  WeightTypeList.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    unit = json['unit'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['unit'] = unit;
    return data;
  }
}
