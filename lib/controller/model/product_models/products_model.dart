import 'dart:convert';

class ProductsModel {
  int? status;
  int? errorCode;
  List<ProductsList>? data;

  ProductsModel({this.status, this.errorCode, this.data});

  ProductsModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'];
    if (json['data'] != null) {
      data = <ProductsList>[];
      json['data'].forEach((v) {
        data!.add(ProductsList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['errorCode'] = errorCode;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ProductsList {
  int? id;
  String? name;
  String? mealTypeName;
  String? categoryId;
  String? currentStock;
  String? weightTypeId;
  String? mealCategoryId;
  String? price;
  String? howToStore;
  String? howToPrepare;
  String? cookingTime;
  String? subtitle;
  String? isArchived;
  String? itemPhoto;
  String? categoryName;
  String? weightTypeName;
  String? currentStockUnitName;
  String? thresholdQty;
  String? status;
  ExistingRequirement? existingRequirement;
  List<FlavoursDetails>? flavoursDetails;
  Category? category;
  WeightType? weightType;
  WeightType? currentStockUnit;
  List<Ingredient>? ingredient;
  List<Variation>? variation;
  List<Faq>? faq;
  String? benefits;

  String? inputKg;
  String? outputKg;
  String? ratio;
  String? yieldPercent;

  ProductsList({
    this.id,
    this.name,
    this.mealTypeName,
    this.categoryId,
    this.currentStock,
    this.weightTypeId,
    this.mealCategoryId,
    this.price,
    this.faq,
    this.howToStore,
    this.howToPrepare,
    this.cookingTime,
    this.subtitle,
    this.itemPhoto,
    this.isArchived,
    this.flavoursDetails,
    this.category,
    this.weightType,
    this.currentStockUnit,
    this.variation,
    this.ingredient,
    this.benefits,
    this.categoryName,
    this.weightTypeName,this.currentStockUnitName,
    this.thresholdQty,
    this.status,
    this.existingRequirement,

    this.inputKg,
    this.outputKg,
    this.ratio,
    this.yieldPercent,
  });

  ProductsList.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'].toString();
    mealTypeName = json['meal_type_name'].toString();
    categoryId = json['category_id'].toString();
    currentStock = json['current_stock'].toString();
    weightTypeId = json['weight_type_id'].toString();
    mealCategoryId = json['meal_category_id'].toString();
    price = json['price'].toString();
    howToStore = json['how_to_store'].toString();
    howToPrepare = json['how_to_prepare'].toString();
    cookingTime = json['cooking_time'].toString();
    subtitle = json['subtitle'].toString();
    itemPhoto = json['item_photo'].toString();
    isArchived = json['is_archieved'].toString();
    if (json['flavours_details'] != null) {
      flavoursDetails = <FlavoursDetails>[];
      json['flavours_details'].forEach((v) {
        flavoursDetails!.add(FlavoursDetails.fromJson(v));
      });
    }
    // category =
    // json['category'] != null ? Category.fromJson(json['category']) : null;
    // weightType = json['weight_type'] != null
    //     ? WeightType.fromJson(json['weight_type'])
    //     : null;
    ingredient = json["ingredient"] != null
        ? (jsonDecode(json["ingredient"]) as List)
            .map((item) => Ingredient.fromJson(item))
            .toList()
        : [];
    ingredient = json["ingredient"] != null
        ? (jsonDecode(json["ingredient"]) as List)
            .map((item) => Ingredient.fromJson(item))
            .toList()
        : [];
    faq = json["faq"] != null
        ? (jsonDecode(json["faq"]) as List)
            .map((item) => Faq.fromJson(item))
            .toList()
        : [];
    benefits = json['benefits'].toString();

    category = json['category'] is Map<String, dynamic>
        ? Category.fromJson(json['category'])
        : null;

    weightType = json['weight_type'] is Map<String, dynamic>
        ? WeightType.fromJson(json['weight_type'])
        : null;

    currentStockUnit = json['current_stock_unit'] is Map<String, dynamic>
        ? WeightType.fromJson(json['current_stock_unit'])
        : null;
    categoryName = json['category'] is String
        ? json['category']
        : json['category_name']?.toString();

    weightTypeName = json['weight_unit'] is String
        ? json['weight_unit']
        : json['weight_type_name']?.toString();

    currentStockUnitName = json['current_stock_unit'] is String
    ? json['current_stock_unit'] : json['current_stock_unit']?.toString();

    thresholdQty = json['threshold_qty'].toString();
    status = json['status'].toString();
    existingRequirement = json['existing_requirement'] != null
        ? ExistingRequirement.fromJson(json['existing_requirement'])
        : null;

    inputKg = json['input_kg']?.toString();
    outputKg = json['output_kg']?.toString();
    ratio = json['ratio']?.toString();
    yieldPercent = json['yield_percent']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['meal_type_name'] = mealTypeName;
    data['category_id'] = categoryId;
    data['current_stock'] = currentStock;
    data['weight_type_id'] = weightTypeId;
    data['meal_category_id'] = mealCategoryId;
    data['price'] = price;
    data['how_to_store'] = howToStore;
    data['how_to_prepare'] = howToPrepare;
    data['cooking_time'] = cookingTime;
    data['subtitle'] = subtitle;
    data['item_photo'] = itemPhoto;
    data['is_archieved'] = isArchived;
    if (flavoursDetails != null) {
      data['flavours_details'] =
          flavoursDetails!.map((v) => v.toJson()).toList();
    }
    if (category != null) {
      data['category'] = category!.toJson();
    }
    if (weightType != null) {
      data['weight_type'] = weightType!.toJson();
    }

    if(currentStockUnit != null){
      data['current_stock_unit'] = currentStockUnit!.toJson();
    }
    data["ingredient"] =
        jsonEncode(ingredient?.map((e) => e.toJson()).toList());
    data["variation"] = jsonEncode(variation?.map((e) => e.toJson()).toList());
    data["faq"] = jsonEncode(faq?.map((e) => e.toJson()).toList());
    data['benefits'] = benefits;

    data['category'] = categoryName;
    data['weight_unit'] = weightTypeName;
    data['current_stock_unit'] = currentStockUnitName;
    data['threshold_qty'] = thresholdQty;
    data['status'] = status;
    if (existingRequirement != null) {
      data['existing_requirement'] = existingRequirement!.toJson();
    }

    data['input_kg'] = inputKg;
    data['output_kg'] = outputKg;
    data['ratio'] = ratio;
    data['yield_percent'] = yieldPercent;

    return data;
  }

  String? get displayCategoryName {
    if (categoryName != null &&
        categoryName!.trim().isNotEmpty &&
        categoryName!.toLowerCase() != 'null') {
      return categoryName;
    }

    return category?.name;
  }

  String? get displayWeightTypeName {
    if (weightTypeName != null &&
        weightTypeName!.trim().isNotEmpty &&
        weightTypeName!.toLowerCase() != 'null') {
      return weightTypeName;
    }

    return weightType?.unit;
  }

  String? get displayCurrentStockUnitName {
    if (currentStockUnitName != null &&
        currentStockUnitName!.trim().isNotEmpty &&
        currentStockUnitName!.toLowerCase() != 'null') {
      return currentStockUnitName;
    }

    return currentStockUnit?.unit;
  }
}

class FlavoursDetails {
  int? id;
  String? flavourName;
  String? finalProductName;
  String? thumbnail;
  String? recipeVideo;
  String? howToPrepare;
  String? finalMealName;
  String? isJain;
  String? isActive;
  String? createdAt;
  String? updatedAt;

  FlavoursDetails(
      {this.id,
      this.flavourName,
      this.finalProductName,
      this.thumbnail,
      this.recipeVideo,
      this.howToPrepare,
      this.finalMealName,
      this.isJain,
      this.isActive,
      this.createdAt,
      this.updatedAt});

  FlavoursDetails.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    flavourName = json['flavour_name'].toString();
    finalProductName = json['final_product_name'].toString();
    thumbnail = json['thumbnail'].toString();
    recipeVideo = json['recipe_video'].toString();
    howToPrepare = json['how_to_prepare'].toString();
    finalMealName = json['final_meal_name'].toString();
    isJain = json['is_jain'].toString();
    isActive = json['is_active'].toString();
    createdAt = json['created_at'].toString();
    updatedAt = json['updated_at'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['flavour_name'] = flavourName;
    data['final_product_name'] = finalProductName;
    data['thumbnail'] = thumbnail;
    data['recipe_video'] = recipeVideo;
    data['how_to_prepare'] = howToPrepare;
    data['final_meal_name'] = finalMealName;
    data['is_jain'] = isJain;
    data['is_active'] = isActive;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}

class Category {
  int? id;
  String? name;

  Category({this.id, this.name});

  Category.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    return data;
  }
}

class WeightType {
  int? id;
  String? unit;

  WeightType({this.id, this.unit});

  WeightType.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    unit = json['unit'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['unit'] = unit;
    return data;
  }
}

class Ingredient {
  String? ingredientName;
  String? ingredientThumbnail;
  String? unit;
  String? qty;
  String? ingredientId;
  String? weightTypeId;

  Ingredient(
      {this.ingredientName,
      this.ingredientThumbnail,
      this.unit,
      this.qty,
      this.ingredientId,
      this.weightTypeId});

  Ingredient.fromJson(Map<String, dynamic> json) {
    ingredientName = json['ingredient_name'].toString();
    ingredientThumbnail = json['ingredient_thumbnail'].toString();
    unit = json['unit'].toString();
    qty = json['qty'].toString();
    ingredientId = json['ingredient_id'].toString();
    weightTypeId = json['weight_type_id'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['ingredient_name'] = ingredientName;
    data['ingredient_thumbnail'] = ingredientThumbnail;
    data['unit'] = unit;
    data['qty'] = qty;
    data['ingredient_id'] = ingredientId;
    data['weight_type_id'] = weightTypeId;
    return data;
  }
}

class Variation {
  String? variationTitle;
  String? variationDescription;

  Variation({this.variationTitle, this.variationDescription});

  Variation.fromJson(Map<String, dynamic> json) {
    variationTitle = json['variation_title'].toString();
    variationDescription = json['variation_description'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['variation_title'] = variationTitle;
    data['variation_description'] = variationDescription;
    return data;
  }
}

class Faq {
  String? faqQuestion;
  String? faqAnswer;

  Faq({this.faqQuestion, this.faqAnswer});

  Faq.fromJson(Map<String, dynamic> json) {
    faqQuestion = json['faq_question'].toString();
    faqAnswer = json['faq_answer'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['faq_question'] = faqQuestion;
    data['faq_answer'] = faqAnswer;
    return data;
  }
}

class ExistingRequirement {
  int? requirementItemId;
  int? requirementId;
  Requirement? requirement;
  String? quantityRequired;
  String? outputQty;
  int? unitId;
  String? unitName;
  String? createdAt;

  ExistingRequirement(
      {this.requirementItemId,
      this.requirementId,
      this.requirement,
      this.quantityRequired,
      this.outputQty,
      this.unitId,
      this.unitName,
      this.createdAt});

  ExistingRequirement.fromJson(Map<String, dynamic> json) {
    requirementItemId = json['requirement_item_id'];
    requirementId = json['requirement_id'];
    requirement = json['requirement'] != null
        ? Requirement.fromJson(json['requirement'])
        : null;
    quantityRequired = json['quantity_required'].toString();
    outputQty = json['output_qty'].toString();
    unitId = json['unit_id'];
    unitName = json['unit_name'].toString();
    createdAt = json['created_at'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['requirement_item_id'] = requirementItemId;
    data['requirement_id'] = requirementId;
    if (requirement != null) {
      data['requirement'] = requirement!.toJson();
    }
    data['quantity_required'] = quantityRequired;
    data['output_qty'] = outputQty;
    data['unit_id'] = unitId;
    data['unit_name'] = unitName;
    data['created_at'] = createdAt;
    return data;
  }
}

class Requirement {
  int? id;
  String? prodDate;
  String? totalCost;
  String? calculationStatus;
  String? calculatedAt;
  String? addedByName;

  Requirement(
      {this.id,
      this.prodDate,
      this.totalCost,
      this.calculationStatus,
      this.calculatedAt,
      this.addedByName});

  Requirement.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    prodDate = json['prod_date'].toString();
    totalCost = json['total_cost'].toString();
    calculationStatus = json['calculation_status'].toString();
    calculatedAt = json['calculated_at'].toString();
    addedByName = json['added_by_name'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['prod_date'] = prodDate;
    data['total_cost'] = totalCost;
    data['calculation_status'] = calculationStatus;
    data['calculated_at'] = calculatedAt;
    data['added_by_name'] = addedByName;
    return data;
  }
}
