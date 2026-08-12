class LowRawMaterialModel {
  int? status;
  int? errorCode;
  String? key;
  List<LowRawMaterial>? data;

  LowRawMaterialModel({this.status, this.errorCode, this.key, this.data});

  LowRawMaterialModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'];
    key = json['key'].toString();
    if (json['data'] != null) {
      data = <LowRawMaterial>[];
      json['data'].forEach((v) {
        data!.add(LowRawMaterial.fromJson(v));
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

class LowRawMaterial {
  int? id;
  String? rawMaterialName;
  String? rawMaterialThumbnail;
  String? category;
  String? weightUnit;
  String? currentStock;
  String? thresholdQty;
  String? tax;
  String? typeText;
  String? typeBadgeClass;
  String? status;
  String? addedBy;
  ExistingPo? existingPo;
  List<ExistingPo>? allExistingPos;
  List<Vendors>? vendors;

  LowRawMaterial({
    this.id,
    this.rawMaterialName,
    this.rawMaterialThumbnail,
    this.category,
    this.weightUnit,
    this.currentStock,
    this.thresholdQty,
    this.tax,
    this.typeText,
    this.typeBadgeClass,
    this.status,
    this.addedBy,
    this.existingPo,
    this.allExistingPos,
    this.vendors,
  });

  LowRawMaterial.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    rawMaterialName = json['raw_material_name'].toString();
    rawMaterialThumbnail = json['raw_material_thumbnail'].toString();
    category = json['category'].toString();
    weightUnit = json['weight_unit'].toString();
    currentStock = json['current_stock'].toString();
    thresholdQty = json['threshold_qty'].toString();
    tax = json['tax'].toString();
    typeText = json['type_text'].toString();
    typeBadgeClass = json['type_badge_class'].toString();
    status = json['status'].toString();
    addedBy = json['added_by'].toString();
    existingPo = json['existing_po'] != null
        ? ExistingPo.fromJson(json['existing_po'])
        : null;
    if (json['all_existing_pos'] != null) {
      allExistingPos = <ExistingPo>[];
      json['all_existing_pos'].forEach((v) {
        allExistingPos!.add(ExistingPo.fromJson(v));
      });
    }
    if (json['vendors'] != null) {
      vendors = <Vendors>[];
      json['vendors'].forEach((v) {
        vendors!.add(Vendors.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['raw_material_name'] = rawMaterialName;
    data['raw_material_thumbnail'] = rawMaterialThumbnail;
    data['category'] = category;
    data['weight_unit'] = weightUnit;
    data['current_stock'] = currentStock;
    data['threshold_qty'] = thresholdQty;
    data['tax'] = tax;
    data['type_text'] = typeText;
    data['type_badge_class'] = typeBadgeClass;
    data['status'] = status;
    data['added_by'] = addedBy;
    if (existingPo != null) {
      data['existing_po'] = existingPo!.toJson();
    }
    if (allExistingPos != null) {
      data['all_existing_pos'] =
          allExistingPos!.map((v) => v.toJson()).toList();
    }
    if (vendors != null) {
      data['vendors'] = vendors!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ExistingPo {
  int? poId;
  String? pONo;
  String? pRNo;
  String? vendorId;
  String? vendorName;
  String? vendorPhone;
  String? vendorEmail;
  String? status;
  String? poExpiryDate;
  String? requiredByDate;
  String? createdAt;
  String? priority;
  String? location;
  String? purpose;
  String? quantity;
  String? pricePerUnit;
  String? total;
  String? unit;
  String? taxPercent;
  String? taxAmount;
  String? grandTotal;

  ExistingPo(
      {this.poId,
        this.pONo,
        this.pRNo,
        this.vendorId,
        this.vendorName,
        this.vendorPhone,
        this.vendorEmail,
        this.status,
        this.poExpiryDate,
        this.requiredByDate,
        this.createdAt,
        this.priority,
        this.location,
        this.purpose,
        this.quantity,
        this.pricePerUnit,
        this.total,
        this.unit,
        this.taxPercent,
        this.taxAmount,
        this.grandTotal});

  ExistingPo.fromJson(Map<String, dynamic> json) {
    poId = json['po_id'];
    pONo = json['PO_No'].toString();
    pRNo = json['PR_No'].toString();
    vendorId = json['vendor_id'].toString();
    vendorName = json['vendor_name'].toString();
    vendorPhone = json['vendor_phone'].toString();
    vendorEmail = json['vendor_email'].toString();
    status = json['status'].toString();
    poExpiryDate = json['po_expiry_date'].toString();
    requiredByDate = json['required_by_date'].toString();
    createdAt = json['created_at'].toString();
    priority = json['priority'].toString();
    location = json['location'].toString();
    purpose = json['purpose'].toString();
    quantity = json['quantity'].toString();
    pricePerUnit = json['price_per_unit'].toString();
    total = json['total'].toString();
    unit = json['unit'].toString();
    taxPercent = json['tax_percent'].toString();
    taxAmount = json['tax_amount'].toString();
    grandTotal = json['grand_total'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['po_id'] = poId;
    data['PO_No'] = pONo;
    data['PR_No'] = pRNo;
    data['vendor_id'] = vendorId;
    data['vendor_name'] = vendorName;
    data['vendor_phone'] = vendorPhone;
    data['vendor_email'] = vendorEmail;
    data['status'] = status;
    data['po_expiry_date'] = poExpiryDate;
    data['required_by_date'] = requiredByDate;
    data['created_at'] = createdAt;
    data['priority'] = priority;
    data['location'] = location;
    data['purpose'] = purpose;
    data['quantity'] = quantity;
    data['price_per_unit'] = pricePerUnit;
    data['total'] = total;
    data['unit'] = unit;
    data['tax_percent'] = taxPercent;
    data['tax_amount'] = taxAmount;
    data['grand_total'] = grandTotal;
    return data;
  }
}

class Vendors {
  int? vendorId;
  String? vendorName;
  String? vendorPhone;
  String? vendorEmail;
  String? pricePerUnit;
  String? mappingUnit;
  String? deliveryDays;
  String? shelfLife;
  String? isPrimary;
  String? moq;

  Vendors({
    this.vendorId,
    this.vendorName,
    this.vendorPhone,
    this.vendorEmail,
    this.pricePerUnit,
    this.mappingUnit,
    this.deliveryDays,
    this.shelfLife,
    this.isPrimary,
    this.moq,
  });

  Vendors.fromJson(Map<String, dynamic> json) {
    vendorId = json['vendor_id'];
    vendorName = json['vendor_name'].toString();
    vendorPhone = json['vendor_phone'].toString();
    vendorEmail = json['vendor_email'].toString();
    pricePerUnit = json['price_per_unit'].toString();
    mappingUnit = json['mapping_unit'].toString();
    deliveryDays = json['delivery_days'].toString();
    shelfLife = json['shelf_life'].toString();
    isPrimary = json['is_primary'].toString();
    moq = json['min_order_qty'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['vendor_id'] = vendorId;
    data['vendor_name'] = vendorName;
    data['vendor_phone'] = vendorPhone;
    data['vendor_email'] = vendorEmail;
    data['price_per_unit'] = pricePerUnit;
    data['mapping_unit'] = mappingUnit;
    data['delivery_days'] = deliveryDays;
    data['shelf_life'] = shelfLife;
    data['is_primary'] = isPrimary;
    data['min_order_qty'] = moq;
    return data;
  }
}
