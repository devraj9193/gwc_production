class GetRawMaterialStockModel {
  int? status;
  int? errorCode;
  String? message;
  List<GetRawMaterials>? data;

  GetRawMaterialStockModel(
      {this.status, this.errorCode, this.message, this.data});

  GetRawMaterialStockModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'];
    message = json['message'].toString();
    if (json['data'] != null) {
      data = <GetRawMaterials>[];
      json['data'].forEach((v) {
        data!.add(GetRawMaterials.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['errorCode'] = errorCode;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class GetRawMaterials {
  int? id;
  int? prodRequirementId;
  List<RawMaterialStock>? rawMaterials;
  String? deductedBy;
  String? deductedAt;

  GetRawMaterials(
      {this.id,
        this.prodRequirementId,
        this.rawMaterials,
        this.deductedBy,
        this.deductedAt});

  GetRawMaterials.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    prodRequirementId = json['prod_requirement_id'];
    if (json['raw_materials'] != null) {
      rawMaterials = <RawMaterialStock>[];
      json['raw_materials'].forEach((v) {
        rawMaterials!.add(RawMaterialStock.fromJson(v));
      });
    }
    deductedBy = json['deducted_by'].toString();
    deductedAt = json['deducted_at'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['prod_requirement_id'] = prodRequirementId;
    if (rawMaterials != null) {
      data['raw_materials'] =
          rawMaterials!.map((v) => v.toJson()).toList();
    }
    data['deducted_by'] = deductedBy;
    data['deducted_at'] = deductedAt;
    return data;
  }
}

class RawMaterialStock {
  int? rawMaterialId;
  String? rawMaterialName;
  String? status;
  String? previousStock;
  String? deductedQty;
  String? newStock;

  RawMaterialStock(
      {this.rawMaterialId,
        this.rawMaterialName,
        this.status,
        this.previousStock,
        this.deductedQty,
        this.newStock});

  RawMaterialStock.fromJson(Map<String, dynamic> json) {
    rawMaterialId = json['raw_material_id'];
    rawMaterialName = json['raw_material_name'].toString();
    status = json['status'].toString();
    previousStock = json['previous_stock'].toString();
    deductedQty = json['deducted_qty'].toString();
    newStock = json['new_stock'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['raw_material_id'] = rawMaterialId;
    data['raw_material_name'] = rawMaterialName;
    data['status'] = status;
    data['previous_stock'] = previousStock;
    data['deducted_qty'] = deductedQty;
    data['new_stock'] = newStock;
    return data;
  }
}
