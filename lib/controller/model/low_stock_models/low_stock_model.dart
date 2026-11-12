import '../product_models/products_model.dart';

class LowStockModel {
  int? status;
  int? errorCode;
  String? key;
  List<ProductsList>? data;

  LowStockModel({this.status, this.errorCode, this.key, this.data});

  LowStockModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'];
    key = json['key'].toString();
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
    data['key'] = key;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

// class LowStock {
//   int? id;
//   String? name;
//   String? itemPhoto;
//   String? category;
//   String? weightType;
//   String? currentStock;
//   String? thresholdQty;
//   String? status;
//   ExistingRequirement? existingRequirement;
//
//   LowStock({
//     this.id,
//     this.name,
//     this.itemPhoto,
//     this.category,
//     this.weightType,
//     this.currentStock,
//     this.thresholdQty,
//     this.status,
//     this.existingRequirement,
//   });
//
//   LowStock.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     name = json['name'].toString();
//     itemPhoto = json['item_photo'].toString();
//     category = json['category'].toString();
//     weightType = json['weight_unit'].toString();
//     currentStock = json['current_stock'].toString();
//     thresholdQty = json['threshold_qty'].toString();
//     status = json['status'].toString();
//     existingRequirement = json['existing_requirement'] != null
//         ? ExistingRequirement.fromJson(json['existing_requirement'])
//         : null;
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     data['id'] = id;
//     data['name'] = name;
//     data['item_photo'] = itemPhoto;
//     data['category'] = category;
//     data['weight_unit'] = weightType;
//     data['current_stock'] = currentStock;
//     data['threshold_qty'] = thresholdQty;
//     data['status'] = status;
//     if (existingRequirement != null) {
//       data['existing_requirement'] = existingRequirement!.toJson();
//     }
//     return data;
//   }
// }

// class ExistingRequirement {
//   int? requirementItemId;
//   int? requirementId;
//   Requirement? requirement;
//   String? quantityRequired;
//   String? outputQty;
//   int? unitId;
//   String? unitName;
//   String? createdAt;
//
//   ExistingRequirement(
//       {this.requirementItemId,
//         this.requirementId,
//         this.requirement,
//         this.quantityRequired,
//         this.outputQty,
//         this.unitId,
//         this.unitName,
//         this.createdAt});
//
//   ExistingRequirement.fromJson(Map<String, dynamic> json) {
//     requirementItemId = json['requirement_item_id'];
//     requirementId = json['requirement_id'];
//     requirement = json['requirement'] != null
//         ? Requirement.fromJson(json['requirement'])
//         : null;
//     quantityRequired = json['quantity_required'].toString();
//     outputQty = json['output_qty'].toString();
//     unitId = json['unit_id'];
//     unitName = json['unit_name'].toString();
//     createdAt = json['created_at'].toString();
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     data['requirement_item_id'] = requirementItemId;
//     data['requirement_id'] = requirementId;
//     if (requirement != null) {
//       data['requirement'] = requirement!.toJson();
//     }
//     data['quantity_required'] = quantityRequired;
//     data['output_qty'] = outputQty;
//     data['unit_id'] = unitId;
//     data['unit_name'] = unitName;
//     data['created_at'] = createdAt;
//     return data;
//   }
// }
//
// class Requirement {
//   int? id;
//   String? prodDate;
//   String? totalCost;
//   String? calculationStatus;
//   String? calculatedAt;
//   String? addedByName;
//
//   Requirement(
//       {this.id,
//         this.prodDate,
//         this.totalCost,
//         this.calculationStatus,
//         this.calculatedAt,
//         this.addedByName});
//
//   Requirement.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     prodDate = json['prod_date'].toString();
//     totalCost = json['total_cost'].toString();
//     calculationStatus = json['calculation_status'].toString();
//     calculatedAt = json['calculated_at'].toString();
//     addedByName = json['added_by_name'].toString();
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     data['id'] = id;
//     data['prod_date'] = prodDate;
//     data['total_cost'] = totalCost;
//     data['calculation_status'] = calculationStatus;
//     data['calculated_at'] = calculatedAt;
//     data['added_by_name'] = addedByName;
//     return data;
//   }
// }