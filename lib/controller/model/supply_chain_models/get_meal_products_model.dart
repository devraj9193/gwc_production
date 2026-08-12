import '../create_purchase_model/get_raw_material_model.dart';

class GetMealProductsModel {
  int? status;
  int? errorCode;
  List<MealProducts>? data;

  GetMealProductsModel({this.status, this.errorCode, this.data});

  GetMealProductsModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'];
    if (json['data'] != null) {
      data = <MealProducts>[];
      json['data'].forEach((v) {
        data!.add(MealProducts.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = <String, dynamic>{};
    json['status'] = status;
    json['errorCode'] = errorCode;
    if (data != null) {
      json['data'] = data!.map((v) => v.toJson()).toList();
    }
    return json;
  }
}

class MealProducts {
  int? id;
  String? name;
  String? mealTypeName;
  String? categoryId;
  String? mealCategoryId;
  String? price;
  String? flavours;
  String? ingredient;
  String? variation;
  String? benefits;
  String? faq;
  String? howToStore;
  String? cookingTime;
  String? subtitle;
  String? itemPhoto;
  Category? category;
  WeightType? weightType;

  MealProducts(
      {this.id,
        this.name,
        this.mealTypeName,
        this.categoryId,
        this.mealCategoryId,
        this.price,
        this.flavours,
        this.ingredient,
        this.variation,
        this.benefits,
        this.faq,
        this.howToStore,
        this.cookingTime,
        this.subtitle,
        this.itemPhoto,
        this.category,
        this.weightType});

  MealProducts.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'].toString();
    mealTypeName = json['meal_type_name'].toString();
    categoryId = json['category_id'].toString();
    mealCategoryId = json['meal_category_id'].toString();
    price = json['price'].toString();
    flavours = json['flavours'].toString();
    ingredient = json['ingredient'].toString();
    variation = json['variation'].toString();
    benefits = json['benefits'].toString();
    faq = json['faq'].toString();
    howToStore = json['how_to_store'].toString();
    cookingTime = json['cooking_time'].toString();
    subtitle = json['subtitle'].toString();
    itemPhoto = json['item_photo'].toString();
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
    data['name'] = name;
    data['meal_type_name'] = mealTypeName;
    data['category_id'] = categoryId;
    data['meal_category_id'] = mealCategoryId;
    data['price'] = price;
    data['flavours'] = flavours;
    data['ingredient'] = ingredient;
    data['variation'] = variation;
    data['benefits'] = benefits;
    data['faq'] = faq;
    data['how_to_store'] = howToStore;
    data['cooking_time'] = cookingTime;
    data['subtitle'] = subtitle;
    data['item_photo'] = itemPhoto;
    if (category != null) {
      data['category'] = category!.toJson();
    }
    if (weightType != null) {
      data['weight_type'] = weightType!.toJson();
    }
    return data;
  }
}