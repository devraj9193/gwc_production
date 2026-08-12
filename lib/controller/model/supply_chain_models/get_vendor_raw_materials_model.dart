class VendorRawMaterialsModel {
  int? status;
  int? errorCode;
  List<VendorRawMaterials>? data;

  VendorRawMaterialsModel({this.status, this.errorCode, this.data});

  VendorRawMaterialsModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'];
    if (json['data'] != null) {
      data = <VendorRawMaterials>[];
      json['data'].forEach((v) {
        data!.add(VendorRawMaterials.fromJson(v));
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

class VendorRawMaterials {int?  mappedRawMaterialId;
  int? vendorId;
  String? vendorName;
  String? rawMaterialId;
  String? rawMaterialName;
  String? category;
  String? weightType;
  String? thumbnail;
  String? pricePerUnit;
  String? unit;
  String? hSNCode;
  String? deliveryDays;
  String? shelfLife;
  String? coaFile;
  String? maxOrderQty;
  String? minOrderQty;

  VendorRawMaterials({this.mappedRawMaterialId,
    this.vendorId,
    this.vendorName,
    this.rawMaterialId,
    this.rawMaterialName,
    this.category,
    this.weightType,
    this.thumbnail,
    this.pricePerUnit,
    this.unit,
    this.hSNCode,
    this.deliveryDays,
    this.shelfLife,
    this.coaFile,this.maxOrderQty,this.minOrderQty,  });

  VendorRawMaterials.fromJson(Map<String, dynamic> json) {
    mappedRawMaterialId = json['mapped_raw_material_id'];
    vendorId = json['vendor_id'];
    vendorName = json['vendor_name'].toString();
    rawMaterialId = json['raw_material_id'].toString();
    rawMaterialName = json['raw_material_name'].toString();
    category = json['category'].toString();
    weightType = json['weight_type'].toString();
    thumbnail = json['thumbnail'].toString();
    pricePerUnit = json['price_per_unit'].toString();
    unit = json['unit'].toString();
    hSNCode = json['HSN_code'].toString();
    deliveryDays = json['delivery_days'].toString();
    shelfLife = json['shelf_life'].toString();
    coaFile = json['coa_file'].toString();
    maxOrderQty = json['max_order_qty'].toString();
    minOrderQty = json['min_order_qty'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['mapped_raw_material_id'] = mappedRawMaterialId;
    data['vendor_id'] = vendorId;
    data['vendor_name'] = vendorName;
    data['raw_material_id'] = rawMaterialId;
    data['raw_material_name'] = rawMaterialName;
    data['category'] = category;
    data['weight_type'] = weightType;
    data['thumbnail'] = thumbnail;
    data['price_per_unit'] = pricePerUnit;
    data['unit'] = unit;
    data['HSN_code'] = hSNCode;
    data['delivery_days'] = deliveryDays;
    data['shelf_life'] = shelfLife;
    data['coa_file'] = coaFile;
    data['max_order_qty'] = maxOrderQty;
    data['min_order_qty'] = minOrderQty;
    return data;
  }
}
