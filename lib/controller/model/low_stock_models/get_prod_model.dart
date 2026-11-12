class GetProdModel {
  int? status;
  int? errorCode;
  String? key;
  String? message;
  List<GetProd>? data;

  GetProdModel(
      {this.status, this.errorCode, this.key, this.message, this.data});

  GetProdModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'];
    key = json['key'].toString();
    message = json['message'].toString();
    if (json['data'] != null) {
      data = <GetProd>[];
      json['data'].forEach((v) {
        data!.add(GetProd.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['errorCode'] = errorCode;
    data['key'] = key;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class GetProd {
  int? id;
  String? prodDate;
  String? totalItems;
  String? totalCost;
  String? calculatedItemsCount;
  String? calculatedAt;
  CalculatedData? calculatedData;
  String? status;
  String? addedBy;
  String? addedByName;
  String? createdAt;
  List<Items>? items;

  GetProd({
    this.id,
    this.prodDate,
    this.totalItems,
    this.totalCost,
    this.calculatedItemsCount,
    this.calculatedAt,
    this.calculatedData,this.status,
    this.addedBy,
    this.addedByName,
    this.createdAt,
    this.items,
  });

  GetProd.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    prodDate = json['prod_date'].toString();
    totalItems = json['total_items'].toString();
    totalCost = json['total_cost'].toString();
    calculatedItemsCount = json['calculated_items_count'].toString();
    calculatedAt = json['calculated_at'].toString();
    if (json['calculated_data'] is List &&
        (json['calculated_data'] as List).isNotEmpty) {
      calculatedData = CalculatedData.fromJson(json['calculated_data'][0]);
    } else if (json['calculated_data'] is Map<String, dynamic>) {
      calculatedData = CalculatedData.fromJson(json['calculated_data']);
    } else {
      calculatedData = null;
    }
    status = json['status'].toString();
    addedBy = json['added_by'].toString();
    addedByName = json['added_by_name'].toString();
    createdAt = json['created_at'].toString();
    if (json['items'] != null) {
      items = <Items>[];
      json['items'].forEach((v) {
        items!.add(Items.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['prod_date'] = prodDate;
    data['total_items'] = totalItems;
    data['total_cost'] = totalCost;
    data['calculated_items_count'] = calculatedItemsCount;
    data['calculated_at'] = calculatedAt;
    if (calculatedData != null) {
      data['calculated_data'] = calculatedData!.toJson();
    }
    data['status'] = status;
    data['added_by'] = addedBy;
    data['added_by_name'] = addedByName;
    data['created_at'] = createdAt;
    if (items != null) {
      data['items'] = items!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class CalculatedData {
  String? productItemsCount;
  String? totalRawMaterialsCount;
  String? grandTotalCost;
  List<ProductItems>? productItems;

  CalculatedData(
      {this.productItemsCount,
      this.totalRawMaterialsCount,
      this.grandTotalCost,
      this.productItems});

  CalculatedData.fromJson(Map<String, dynamic> json) {
    productItemsCount = json['product_items_count'].toString();
    totalRawMaterialsCount = json['total_raw_materials_count'].toString();
    grandTotalCost = json['grand_total_cost'].toString();
    if (json['product_items'] != null) {
      productItems = <ProductItems>[];
      json['product_items'].forEach((v) {
        productItems!.add(ProductItems.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['product_items_count'] = productItemsCount;
    data['total_raw_materials_count'] = totalRawMaterialsCount;
    data['grand_total_cost'] = grandTotalCost;
    if (productItems != null) {
      data['product_items'] = productItems!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ProductItems {
  int? productItemId;
  String? productItemName;
  String? requiredQuantity;
  List<RawMaterials>? rawMaterials;

  ProductItems(
      {this.productItemId,
      this.productItemName,
      this.requiredQuantity,
      this.rawMaterials});

  ProductItems.fromJson(Map<String, dynamic> json) {
    productItemId = json['product_item_id'];
    productItemName = json['product_item_name'].toString();
    requiredQuantity = json['required_quantity'].toString();
    if (json['raw_materials'] != null) {
      rawMaterials = <RawMaterials>[];
      json['raw_materials'].forEach((v) {
        rawMaterials!.add(RawMaterials.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['product_item_id'] = productItemId;
    data['product_item_name'] = productItemName;
    data['required_quantity'] = requiredQuantity;
    if (rawMaterials != null) {
      data['raw_materials'] = rawMaterials!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class RawMaterials {
  int? rawMaterialId;
  String? rawMaterialName;
  String? unit;
  String? requiredQuantity;
  String? vendorPricePerUnit;
  String? rawMaterialCost;

  RawMaterials(
      {this.rawMaterialId,
      this.rawMaterialName,
      this.unit,
      this.requiredQuantity,
      this.vendorPricePerUnit,
      this.rawMaterialCost});

  RawMaterials.fromJson(Map<String, dynamic> json) {
    rawMaterialId = json['raw_material_id'];
    rawMaterialName = json['raw_material_name'].toString();
    unit = json['unit'].toString();
    requiredQuantity = json['required_quantity'].toString();
    vendorPricePerUnit = json['vendor_price_per_unit'].toString();
    rawMaterialCost = json['raw_material_cost'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['raw_material_id'] = rawMaterialId;
    data['raw_material_name'] = rawMaterialName;
    data['unit'] = unit;
    data['required_quantity'] = requiredQuantity;
    data['vendor_price_per_unit'] = vendorPricePerUnit;
    data['raw_material_cost'] = rawMaterialCost;
    return data;
  }
}

class Items {
  int? id;
  int? mealItemId;
  String? mealItemName;
  String? mealItemPhoto;
  String? quantity;
  String? unitId;
  String? unitName;
  String? currentStock;
  String? outputQty;
  String? stockAtRequirement;

  Items({
    this.id,
    this.mealItemId,
    this.mealItemName,
    this.mealItemPhoto,
    this.quantity,
    this.unitId,
    this.unitName,
    this.currentStock,
    this.outputQty,this.stockAtRequirement,
  });

  Items.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    mealItemId = json['meal_item_id'];
    mealItemName = json['meal_item_name'].toString();
    mealItemPhoto = json['meal_item_photo'].toString();
    quantity = json['quantity'].toString();
    unitId = json['unit_id'].toString();
    unitName = json['unit_name'].toString();
    currentStock = json['current_stock'].toString();
    outputQty = json['output_qty'].toString();
    stockAtRequirement = json['stock_at_requirement'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['meal_item_id'] = mealItemId;
    data['meal_item_name'] = mealItemName;
    data['meal_item_photo'] = mealItemPhoto;
    data['quantity'] = quantity;
    data['unit_id'] = unitId;
    data['unit_name'] = unitName;
    data['current_stock'] = currentStock;
    data['output_qty'] = outputQty;
    data['stock_at_requirement'] = stockAtRequirement;
    return data;
  }
}

// class GetProdModel {
//   int? status;
//   int? errorCode;
//   String? key;
//   String? message;
//   List<GetProd> data;
//
//   GetProdModel({
//     this.status,
//     this.errorCode,
//     this.key,
//     this.message,
//     required this.data,
//   });
//
//   factory GetProdModel.fromJson(Map<String, dynamic> json) {
//     return GetProdModel(
//       status: json['status'],
//       errorCode: json['errorCode'],
//       key: json['key']?.toString(),
//       message: json['message']?.toString(),
//       data: json['data'] is List
//           ? (json['data'] as List)
//               .map((e) => GetProd.fromJson(e as Map<String, dynamic>))
//               .toList()
//           : <GetProd>[],
//     );
//   }
//
//   Map<String, dynamic> toJson() => {
//         'status': status,
//         'errorCode': errorCode,
//         'key': key,
//         'message': message,
//         'data': data.map((e) => e.toJson()).toList(),
//       };
// }
//
// // ============================================================
//
// class GetProd {
//   int? id;
//   String? prodDate;
//   String? totalItems;
//   String? totalCost;
//   String? calculatedItemsCount;
//   String? calculatedAt;
//   List<CalculatedData> calculatedData;
//   String? addedBy;
//   String? addedByName;
//   String? createdAt;
//   List<Items> items;
//
//   GetProd({
//     this.id,
//     this.prodDate,
//     this.totalItems,
//     this.totalCost,
//     this.calculatedItemsCount,
//     this.calculatedAt,
//     required this.calculatedData,
//     this.addedBy,
//     this.addedByName,
//     this.createdAt,
//     required this.items,
//   });
//
//   factory GetProd.fromJson(Map<String, dynamic> json) {
//     return GetProd(
//       id: json['id'],
//       prodDate: json['prod_date']?.toString(),
//       totalItems: json['total_items']?.toString(),
//       totalCost: json['total_cost']?.toString(),
//       calculatedItemsCount: json['calculated_items_count']?.toString(),
//       calculatedAt: json['calculated_at']?.toString(),
//       calculatedData: json['calculated_data'] is List
//           ? (json['calculated_data'] as List)
//               .map((e) => CalculatedData.fromJson(e as Map<String, dynamic>))
//               .toList()
//           : <CalculatedData>[],
//       addedBy: json['added_by']?.toString(),
//       addedByName: json['added_by_name']?.toString(),
//       createdAt: json['created_at']?.toString(),
//       items: json['items'] is List
//           ? (json['items'] as List)
//               .map((e) => Items.fromJson(e as Map<String, dynamic>))
//               .toList()
//           : <Items>[],
//     );
//   }
//
//   Map<String, dynamic> toJson() => {
//         'id': id,
//         'prod_date': prodDate,
//         'total_items': totalItems,
//         'total_cost': totalCost,
//         'calculated_items_count': calculatedItemsCount,
//         'calculated_at': calculatedAt,
//         'calculated_data': calculatedData.map((e) => e.toJson()).toList(),
//         'added_by': addedBy,
//         'added_by_name': addedByName,
//         'created_at': createdAt,
//         'items': items.map((e) => e.toJson()).toList(),
//       };
// }
//
// // ============================================================
//
// class CalculatedData {
//   String? ingredientMealItemId;
//   String? ingredientName;
//   String? totalNeededQuantity;
//   String? unit;
//   String? currentStock;
//   String? lowStock;
//   String? pricePerUnit;
//   String? totalCost;
//   List<ContributingRequirements> contributingRequirements;
//
//   CalculatedData({
//     this.ingredientMealItemId,
//     this.ingredientName,
//     this.totalNeededQuantity,
//     this.unit,
//     this.currentStock,
//     this.lowStock,
//     this.pricePerUnit,
//     this.totalCost,
//     required this.contributingRequirements,
//   });
//
//   factory CalculatedData.fromJson(Map<String, dynamic> json) {
//     return CalculatedData(
//       ingredientMealItemId: json['ingredient_meal_item_id']?.toString(),
//       ingredientName: json['ingredient_name']?.toString(),
//       totalNeededQuantity: json['total_needed_quantity']?.toString(),
//       unit: json['unit']?.toString(),
//       currentStock: json['current_stock']?.toString(),
//       lowStock: json['low_stock']?.toString(),
//       pricePerUnit: json['price_per_unit']?.toString(),
//       totalCost: json['total_cost']?.toString(),
//       contributingRequirements: json['contributing_requirements'] is List
//           ? (json['contributing_requirements'] as List)
//               .map((e) =>
//                   ContributingRequirements.fromJson(e as Map<String, dynamic>))
//               .toList()
//           : <ContributingRequirements>[],
//     );
//   }
//
//   Map<String, dynamic> toJson() => {
//         'ingredient_meal_item_id': ingredientMealItemId,
//         'ingredient_name': ingredientName,
//         'total_needed_quantity': totalNeededQuantity,
//         'unit': unit,
//         'current_stock': currentStock,
//         'low_stock': lowStock,
//         'price_per_unit': pricePerUnit,
//         'total_cost': totalCost,
//         'contributing_requirements':
//             contributingRequirements.map((e) => e.toJson()).toList(),
//       };
// }
//
// // ============================================================
//
// class ContributingRequirements {
//   int? mainItemId;
//   String? mainItemName;
//   String? mainQty;
//   String? ratioMeasurement;
//   String? contribution;
//
//   ContributingRequirements({
//     this.mainItemId,
//     this.mainItemName,
//     this.mainQty,
//     this.ratioMeasurement,
//     this.contribution,
//   });
//
//   factory ContributingRequirements.fromJson(Map<String, dynamic> json) {
//     return ContributingRequirements(
//       mainItemId: json['main_item_id'],
//       mainItemName: json['main_item_name']?.toString(),
//       mainQty: json['main_qty']?.toString(),
//       ratioMeasurement: json['ratio_measurement']?.toString(),
//       contribution: json['contribution']?.toString(),
//     );
//   }
//
//   Map<String, dynamic> toJson() => {
//         'main_item_id': mainItemId,
//         'main_item_name': mainItemName,
//         'main_qty': mainQty,
//         'ratio_measurement': ratioMeasurement,
//         'contribution': contribution,
//       };
// }
//
// // ============================================================
//
// class Items {
//   int? id;
//   int? mealItemId;
//   String? mealItemName;
//   String? mealItemPhoto;
//   String? quantity;
//   int? unitId;
//   String? unitName;
//   String? currentStock;
//
//   Items({
//     this.id,
//     this.mealItemId,
//     this.mealItemName,
//     this.mealItemPhoto,
//     this.quantity,
//     this.unitId,
//     this.unitName,
//     this.currentStock,
//   });
//
//   factory Items.fromJson(Map<String, dynamic> json) {
//     return Items(
//       id: json['id'],
//       mealItemId: json['meal_item_id'],
//       mealItemName: json['meal_item_name']?.toString(),
//       mealItemPhoto: json['meal_item_photo']?.toString(),
//       quantity: json['quantity']?.toString(),
//       unitId: json['unit_id'],
//       unitName: json['unit_name']?.toString(),
//       currentStock: json['current_stock']?.toString(),
//     );
//   }
//
//   Map<String, dynamic> toJson() => {
//         'id': id,
//         'meal_item_id': mealItemId,
//         'meal_item_name': mealItemName,
//         'meal_item_photo': mealItemPhoto,
//         'quantity': quantity,
//         'unit_id': unitId,
//         'unit_name': unitName,
//         'current_stock': currentStock,
//       };
// }
