class ShippingProductModel {
  int? status;
  int? errorCode;
  Data? data;

  ShippingProductModel({this.status, this.errorCode, this.data});

  ShippingProductModel.fromJson(Map<String, dynamic> json) {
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
  List<ShippingProductList>? shippingProductList;

  Data({this.shippingProductList});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['shipping_product_list'] != null) {
      shippingProductList = <ShippingProductList>[];
      json['shipping_product_list'].forEach((v) {
        shippingProductList!.add(ShippingProductList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (shippingProductList != null) {
      data['shipping_product_list'] =
          shippingProductList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ShippingProductList {
  int? categoryId;
  String? category;
  List<Item>? items;

  ShippingProductList({this.categoryId, this.category, this.items});

  ShippingProductList.fromJson(Map<String, dynamic> json) {
    categoryId = json['category_id'];
    category = json['category'].toString();
    if (json['items'] != null) {
      items = <Item>[];
      json['items'].forEach((v) {
        items!.add(Item.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['category_id'] = categoryId;
    data['category'] = category;
    if (items != null) {
      data['items'] = items!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Item {
  int? itemId;
  String? name;
  String? totalWeight;
  int? unitId;
  String? unit;
  int? isQaChecked;
  int count;
  List<Flavours>? flavours;

  Item(
      {this.itemId,
        this.name,
        this.totalWeight,
        this.unitId,
        this.unit,
        this.isQaChecked,this.count = 1,
        this.flavours,});

  Item.fromJson(Map<String, dynamic> json)
      : count = 1 {
    itemId = json['item_id'];
    name = json['name'].toString();
    totalWeight = json['total_weight'].toString();
    unitId = json['unit_id'];
    unit = json['unit'].toString();
    isQaChecked = json['is_qa_checked'];

    if (json['flavours'] != null) {
      flavours = <Flavours>[];
      json['flavours'].forEach((v) {
        flavours!.add(Flavours.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['item_id'] = itemId;
    data['name'] = name;
    data['total_weight'] = totalWeight;
    data['unit_id'] = unitId;
    data['unit'] = unit;
    data['is_qa_checked'] = isQaChecked;
    data['count'] = count;
    if (flavours != null) {
      data['flavours'] = flavours!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Flavours {
  int? flavourId;
  String? flavourName;
  String? finalProductName;
  String? individualWeight;
  String? weightAllDays;
  FlavourDetails? flavourDetails;

  Flavours(
      {this.flavourId,
        this.flavourName,
        this.finalProductName,
        this.individualWeight,
        this.weightAllDays,
        this.flavourDetails});

  Flavours.fromJson(Map<String, dynamic> json) {
    flavourId = json['flavour_id'];
    flavourName = json['flavour_name'].toString();
    finalProductName = json['final_product_name'].toString();
    individualWeight = json['individual_weight'].toString();
    weightAllDays = json['weight_all_days'].toString();
    flavourDetails = json['flavour_details'] != null
        ? FlavourDetails.fromJson(json['flavour_details'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['flavour_id'] = flavourId;
    data['flavour_name'] = flavourName;
    data['final_product_name'] = finalProductName;
    data['individual_weight'] = individualWeight;
    data['weight_all_days'] = weightAllDays;
    if (flavourDetails != null) {
      data['flavour_details'] = flavourDetails!.toJson();
    }
    return data;
  }
}

class FlavourDetails {
  int? id;
  String? flavourName;
  String? finalProductName;
  String? thumbnail;
  String? recipeVideo;
  String? howToPrepare;
  String? finalMealName;

  FlavourDetails(
      {this.id,
        this.flavourName,
        this.finalProductName,
        this.thumbnail,
        this.recipeVideo,
        this.howToPrepare,
        this.finalMealName});

  FlavourDetails.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    flavourName = json['flavour_name'].toString();
    finalProductName = json['final_product_name'].toString();
    thumbnail = json['thumbnail'].toString();
    recipeVideo = json['recipe_video'].toString();
    howToPrepare = json['how_to_prepare'].toString();
    finalMealName = json['final_meal_name'].toString();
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
    return data;
  }
}
