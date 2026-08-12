class DlModel {
  int? status;
  int? errorCode;
  String? key;
  Data? data;

  DlModel({this.status, this.errorCode, this.key, this.data});

  DlModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'];
    key = json['key'].toString();
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['errorCode'] = errorCode;
    data['key'] = key;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  Map<String, List<DlItems>>? items;
  Statistics? statistics;
  Filters? filters;
  String? timestamp;

  Data({this.items, this.statistics, this.filters, this.timestamp});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['items'] != null) {
      items = {};

      /// ✅ CASE 1 : API returns MAP
      if (json['items'] is Map) {
        (json['items'] as Map).forEach((k, v) {
          items![k.toString()] =
          List<DlItems>.from((v as List).map((x) => DlItems.fromJson(x)));
        });
      }

      /// ✅ CASE 2 : API returns LIST
      else if (json['items'] is List) {
        items!["all"] = List<DlItems>.from(
          (json['items'] as List).map((x) => DlItems.fromJson(x)),
        );
      }
    }

    statistics = json['statistics'] != null
        ? Statistics.fromJson(json['statistics'])
        : null;

    filters =
    json['filters'] != null ? Filters.fromJson(json['filters']) : null;

    timestamp = json['timestamp']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (items != null) {
      data['items'] = items!.map(
            (k, v) => MapEntry(k, v.map((x) => x.toJson()).toList()),
      );
    }
    if (statistics != null) {
      data['statistics'] = statistics!.toJson();
    }
    if (filters != null) {
      data['filters'] = filters!.toJson();
    }
    data['timestamp'] = timestamp;
    return data;
  }
}

class DlItems {
  int? id;
  String? dispatchType;
  List<Items>? items;
  PurchaseOrder? purchaseOrder;
  Vendor? vendor;
  DispatchDetails? dispatchDetails;
  Documents? documents;
  Dates? dates;
  String? status;
  String? statusText;
  String? statusGroup;
  List<Notes>? notes;
  String? createdAt;
  String? updatedAt;

  DlItems(
      {this.id,
        this.dispatchType,
        this.items,
        this.purchaseOrder,
        this.vendor,
        this.dispatchDetails,
        this.documents,
        this.dates,
        this.status,
        this.statusText,
        this.statusGroup,this.notes,
        this.createdAt,
        this.updatedAt});

  DlItems.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    dispatchType = json['dispatch_type'];
    if (json['items'] != null) {
      items = <Items>[];
      json['items'].forEach((v) {
        items!.add(Items.fromJson(v));
      });
    }
    purchaseOrder = json['purchase_order'] != null
        ? PurchaseOrder.fromJson(json['purchase_order'])
        : null;
    vendor =
    json['vendor'] != null ? Vendor.fromJson(json['vendor']) : null;
    dispatchDetails = json['dispatch_details'] != null
        ? DispatchDetails.fromJson(json['dispatch_details'])
        : null;
    documents = json['documents'] != null
        ? Documents.fromJson(json['documents'])
        : null;
    dates = json['dates'] != null ? Dates.fromJson(json['dates']) : null;
    status = json['status'].toString();
    statusText = json['status_text'].toString();
    statusGroup = json['status_group'].toString();
    if (json['notes'] != null) {
      notes = <Notes>[];
      json['notes'].forEach((v) {
        notes!.add(Notes.fromJson(v));
      });
    }
    createdAt = json['created_at'].toString();
    updatedAt = json['updated_at'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['dispatch_type'] = dispatchType;
    if (items != null) {
      data['items'] = items!.map((v) => v.toJson()).toList();
    }
    if (purchaseOrder != null) {
      data['purchase_order'] = purchaseOrder!.toJson();
    }
    if (vendor != null) {
      data['vendor'] = vendor!.toJson();
    }
    if (dispatchDetails != null) {
      data['dispatch_details'] = dispatchDetails!.toJson();
    }
    if (documents != null) {
      data['documents'] = documents!.toJson();
    }
    if (dates != null) {
      data['dates'] = dates!.toJson();
    }
    data['status'] = status;
    data['status_text'] = statusText;
    data['status_group'] = statusGroup;
    if (notes != null) {
      data['notes'] = notes!.map((v) => v.toJson()).toList();
    }
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}

class Items {
  String? rawMaterialId;
  String? name;
  String? category;
  String? hsnCode;
  String? price;
  String? quantity;
  String? unit;
  String? taxPercent;
  String? taxAmount;
  String? total;
  String? receivedQty;

  Items(
      {this.rawMaterialId,
        this.name,
        this.category,
        this.hsnCode,
        this.price,
        this.quantity,
        this.unit,
        this.taxPercent,
        this.taxAmount,
        this.total,
        this.receivedQty});

  Items.fromJson(Map<String, dynamic> json) {
    rawMaterialId = json['raw_material_id'].toString();
    name = json['name'].toString();
    category = json['category'].toString();
    hsnCode = json['hsn_code'].toString();
    price = json['price'].toString();
    quantity = json['quantity'].toString();
    unit = json['unit'].toString();
    taxPercent = json['tax_percent'].toString();
    taxAmount = json['tax_amount'].toString();
    total = json['total'].toString();
    receivedQty = json['received_qty'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['raw_material_id'] = rawMaterialId;
    data['name'] = name;
    data['category'] = category;
    data['hsn_code'] = hsnCode;
    data['price'] = price;
    data['quantity'] = quantity;
    data['unit'] = unit;
    data['tax_percent'] = taxPercent;
    data['tax_amount'] = taxAmount;
    data['total'] = total;
    data['received_qty'] = receivedQty;
    return data;
  }
}

class PurchaseOrder {
  int? id;
  String? pONo;
  String? priority;
  String? location;
  String? purpose;
  List<Items>? rawMaterials;

  PurchaseOrder(
      {this.id,
        this.pONo,
        this.priority,
        this.location,
        this.purpose,
        this.rawMaterials});

  PurchaseOrder.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    pONo = json['PO_No'].toString();
    priority = json['priority'].toString();
    location = json['location'].toString();
    purpose = json['purpose'].toString();
    if (json['raw_materials'] != null) {
      rawMaterials = <Items>[];
      json['raw_materials'].forEach((v) {
        rawMaterials!.add(Items.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['PO_No'] = pONo;
    data['priority'] = priority;
    data['location'] = location;
    data['purpose'] = purpose;
    if (rawMaterials != null) {
      data['raw_materials'] =
          rawMaterials!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Vendor {
  int? id;
  String? name;
  String? phone;
  String? email;
  String? gst;
  String? pan;

  Vendor({this.id, this.name, this.phone, this.email, this.gst, this.pan});

  Vendor.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'].toString();
    phone = json['phone'].toString();
    email = json['email'].toString();
    gst = json['gst'].toString();
    pan = json['pan'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['phone'] = phone;
    data['email'] = email;
    data['gst'] = gst;
    data['pan'] = pan;
    return data;
  }
}

class DispatchDetails {
  String? date;
  String? vehicleNumber;
  String? trackingId;
  String? logisticPartnerId;
  String? logisticPartnerName;
  String? trackingLink;

  DispatchDetails(
      {this.date,
        this.vehicleNumber,
        this.trackingId,
        this.logisticPartnerId,
        this.logisticPartnerName,
        this.trackingLink});

  DispatchDetails.fromJson(Map<String, dynamic> json) {
    date = json['date'].toString();
    vehicleNumber = json['vehicle_number'].toString();
    trackingId = json['tracking_id'].toString();
    logisticPartnerId = json['logistic_partner_id'].toString();
    logisticPartnerName = json['logistic_partner_name'].toString();
    trackingLink = json['tracking_link'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['date'] = date;
    data['vehicle_number'] = vehicleNumber;
    data['tracking_id'] = trackingId;
    data['logistic_partner_id'] = logisticPartnerId;
    data['logistic_partner_name'] = logisticPartnerName;
    data['tracking_link'] = trackingLink;
    return data;
  }
}

class Documents {
  String? invoice;
  String? deliveryChallan;
  String? certificateAnalysis;

  Documents({this.invoice, this.deliveryChallan, this.certificateAnalysis});

  Documents.fromJson(Map<String, dynamic> json) {
    invoice = json['invoice'].toString();
    deliveryChallan = json['delivery_challan'].toString();
    certificateAnalysis = json['certificate_analysis'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['invoice'] = invoice;
    data['delivery_challan'] = deliveryChallan;
    data['certificate_analysis'] = certificateAnalysis;
    return data;
  }
}

class Dates {
  String? etd;
  String? dispatchDate;
  String? daysUntilEtd;
  String? isOverdue;

  Dates({this.etd, this.dispatchDate, this.daysUntilEtd, this.isOverdue});

  Dates.fromJson(Map<String, dynamic> json) {
    etd = json['etd'].toString();
    dispatchDate = json['dispatch_date'].toString();
    daysUntilEtd = json['days_until_etd'].toString();
    isOverdue = json['is_overdue'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['etd'] = etd;
    data['dispatch_date'] = dispatchDate;
    data['days_until_etd'] = daysUntilEtd;
    data['is_overdue'] = isOverdue;
    return data;
  }
}

class Statistics {
  String? total;
  String? readyToDispatch;
  String? inTransit;
  String? delivered;
  String? partiallyDelivered;
  String? delayed;
  String? deliveryFailed;
  EtdStats? etdStats;

  Statistics(
      {this.total,
        this.readyToDispatch,
        this.inTransit,
        this.delivered,
        this.partiallyDelivered,
        this.delayed,
        this.deliveryFailed,
        this.etdStats});

  Statistics.fromJson(Map<String, dynamic> json) {
    total = json['total'].toString();
    readyToDispatch = json['ready_to_dispatch'].toString();
    inTransit = json['in_transit'].toString();
    delivered = json['delivered'].toString();
    partiallyDelivered = json['partially_delivered'].toString();
    delayed = json['delayed'].toString();
    deliveryFailed = json['delivery_failed'].toString();
    etdStats = json['etd_stats'] != null
        ? EtdStats.fromJson(json['etd_stats'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['total'] = total;
    data['ready_to_dispatch'] = readyToDispatch;
    data['in_transit'] = inTransit;
    data['delivered'] = delivered;
    data['partially_delivered'] = partiallyDelivered;
    data['delayed'] = delayed;
    data['delivery_failed'] = deliveryFailed;
    if (etdStats != null) {
      data['etd_stats'] = etdStats!.toJson();
    }
    return data;
  }
}

class EtdStats {
  String? overdue;
  String? upcoming;

  EtdStats({this.overdue, this.upcoming});

  EtdStats.fromJson(Map<String, dynamic> json) {
    overdue = json['overdue'].toString();
    upcoming = json['upcoming'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['overdue'] = overdue;
    data['upcoming'] = upcoming;
    return data;
  }
}

class Filters {
  String? fromEtd;
  String? toEtd;
  String? status;

  Filters({this.fromEtd, this.toEtd, this.status});

  Filters.fromJson(Map<String, dynamic> json) {
    fromEtd = json['from_etd'].toString();
    toEtd = json['to_etd'].toString();
    status = json['status'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['from_etd'] = fromEtd;
    data['to_etd'] = toEtd;
    data['status'] = status;
    return data;
  }
}

class Notes {
  String? writtenById;
  String? writtenBy;
  String? writtenAt;
  String? note;
  String? status;

  Notes(
      {this.writtenById,
        this.writtenBy,
        this.writtenAt,
        this.note,
        this.status});

  Notes.fromJson(Map<String, dynamic> json) {
    writtenById = json['written_by_id'].toString();
    writtenBy = json['written_by'].toString();
    writtenAt = json['written_at'].toString();
    note = json['note'].toString();
    status = json['status'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['written_by_id'] = writtenById;
    data['written_by'] = writtenBy;
    data['written_at'] = writtenAt;
    data['note'] = note;
    data['status'] = status;
    return data;
  }
}