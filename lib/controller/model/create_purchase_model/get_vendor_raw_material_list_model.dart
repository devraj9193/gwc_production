class GetVendorRawMaterialListModel {
  int? status;
  int? errorCode;
  Map<String, List<VendorRawMaterial>>? data;

  GetVendorRawMaterialListModel({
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

  GetVendorRawMaterialListModel.fromMap(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'];
    print(json['data']);
    data = Map.from(json["data"]).map((k, v) =>
        MapEntry<String, List<VendorRawMaterial>>(
            k,
            List<VendorRawMaterial>.from(
                v.map((x) => VendorRawMaterial.fromJson(x)))));
    // print("fromMap: $data");
  }
}

class VendorRawMaterial {
  int? id;
  String? rawMaterialName;
  String? pricePerUnit;
  String? unit;
  String? hSNCode;
  String? deliveryDays;
  String? shelfLife;
  String? coaFile;
  String? thumbnail;

  VendorRawMaterial(
      {this.id,
      this.rawMaterialName,
      this.pricePerUnit,
      this.unit,
      this.hSNCode,
      this.deliveryDays,
      this.shelfLife,
      this.coaFile,
      this.thumbnail});

  VendorRawMaterial.fromJson(Map<String, dynamic> json) {
    id = json['raw_material_id'];
    rawMaterialName = json['raw_material_name'].toString();
    pricePerUnit = json['price_per_unit'].toString();
    unit = json['unit'].toString();
    hSNCode = json['HSN_code'].toString();
    deliveryDays = json['delivery_days'].toString();
    shelfLife = json['shelf_life'].toString();
    coaFile = json['coa_file'].toString();
    thumbnail = json['thumbnail'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['raw_material_id'] = id;
    data['raw_material_name'] = rawMaterialName;
    data['price_per_unit'] = pricePerUnit;
    data['unit'] = unit;
    data['HSN_code'] = hSNCode;
    data['delivery_days'] = deliveryDays;
    data['shelf_life'] = shelfLife;
    data['coa_file'] = coaFile;
    data['thumbnail'] = thumbnail;
    return data;
  }
}
