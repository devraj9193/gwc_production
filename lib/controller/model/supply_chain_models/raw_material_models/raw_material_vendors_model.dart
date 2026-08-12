class RawMaterialVendorsModel {
  int? status;
  int? errorCode;
  List<VendorsDetails>? data;

  RawMaterialVendorsModel({this.status, this.errorCode, this.data});

  RawMaterialVendorsModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'];
    if (json['data'] != null) {
      data = <VendorsDetails>[];
      json['data'].forEach((v) {
        data!.add(VendorsDetails.fromJson(v));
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

class VendorsDetails {
  int? mappedId;
  int? rawMaterialId;
  String? rawMaterialName;
  int? vendorId;String? vendorPhone;
  String? vendorName;
  String? pricePerUnit;
  String? mappingUnit;
  String? unit;
  String? hSNCode;
  String? deliveryDays;
  String? shelfLife;
  String? coaFile;
  String? isPrimary;
  String? moq;

  VendorsDetails(
      {this.mappedId,
      this.rawMaterialId,
      this.rawMaterialName,this.vendorPhone,
      this.vendorId,
      this.vendorName,
      this.mappingUnit,
      this.pricePerUnit,
      this.unit,
      this.hSNCode,
      this.deliveryDays,
      this.shelfLife,
      this.coaFile,
      this.isPrimary,
      this.moq});

  VendorsDetails.fromJson(Map<String, dynamic> json) {
    mappedId = json['mapped_id'];
    rawMaterialId = json['raw_material_id'];
    rawMaterialName = json['raw_material_name'].toString();
    vendorId = json['vendor_id'];
    vendorPhone = json['vendor_phone'].toString();
    vendorName = json['vendor_name'].toString();
    pricePerUnit = json['price_per_unit'].toString();
    mappingUnit = json['mapping_unit'].toString();
    unit = json['unit'].toString();
    hSNCode = json['HSN_code'].toString();
    deliveryDays = json['delivery_days'].toString();
    shelfLife = json['shelf_life'].toString();
    coaFile = json['coa_file'].toString();
    isPrimary = json['is_primary'].toString();
    moq = json['moq'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['mapped_id'] = mappedId;
    data['raw_material_id'] = rawMaterialId;
    data['raw_material_name'] = rawMaterialName;
    data['vendor_phone'] = vendorPhone;
    data['vendor_id'] = vendorId;
    data['mapping_unit'] = mappingUnit;
    data['vendor_name'] = vendorName;
    data['price_per_unit'] = pricePerUnit;
    data['unit'] = unit;
    data['HSN_code'] = hSNCode;
    data['delivery_days'] = deliveryDays;
    data['shelf_life'] = shelfLife;
    data['coa_file'] = coaFile;
    data['is_primary'] = isPrimary;
    data['moq'] = moq;
    return data;
  }
}
