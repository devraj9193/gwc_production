import 'dart:convert';

import 'dl_model.dart';

class GrnModel {
  int? status;
  int? errorCode;
  String? key;
  Data? data;

  GrnModel({this.status, this.errorCode, this.key, this.data});

  GrnModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'];
    key = json['key'].toString();
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'errorCode': errorCode,
      'key': key,
      'data': data?.toJson(),
    };
  }
}

class Data {
  Map<String, List<GrnItems>>? items;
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
          List<GrnItems>.from((v as List).map((x) => GrnItems.fromJson(x)));
        });
      }

      /// ✅ CASE 2 : API returns LIST
      else if (json['items'] is List) {
        items!["all"] = List<GrnItems>.from(
          (json['items'] as List).map((x) => GrnItems.fromJson(x)),
        );
      }
    }

    statistics = json['statistics'] != null
        ? Statistics.fromJson(json['statistics'])
        : null;

    filters =
    json['filters'] != null ? Filters.fromJson(json['filters']) : null;

    timestamp = json['timestamp'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};

    if (items != null) {
      data['items'] = items!.map(
            (k, v) => MapEntry(k, v.map((x) => x.toJson()).toList()),
      );
    }

    data['statistics'] = statistics?.toJson();
    data['filters'] = filters?.toJson();
    data['timestamp'] = timestamp;

    return data;
  }
}

class GrnItems {
  int? id;
  String? gRNNo;
  List<Items>? items;
  PurchaseOrder? purchaseOrder;
  Vendor? vendor;
  BatchDetails? batchDetails;
  String? visualRemarks;
  String? photo;
  String? status;
  String? statusText;
  String? statusGroup;
  String? receivedBy;
  String? createdAt;
  String? updatedAt;

  GrnItems(
      {this.id,
        this.gRNNo,
        this.items,
        this.purchaseOrder,
        this.vendor,
        this.batchDetails,
        this.visualRemarks,
        this.photo,
        this.status,
        this.statusText,
        this.statusGroup,
        this.receivedBy,
        this.createdAt,
        this.updatedAt});

  GrnItems.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    gRNNo = json['GRN_No'].toString();
    if (json['items'] != null) {
      items = [];

      dynamic rawItems = json['items'];

      List<dynamic> parsedItems = [];

      if (rawItems is String) {
        try {
          parsedItems = jsonDecode(rawItems);
        } catch (e) {
          parsedItems = [];
        }
      } else if (rawItems is List) {
        parsedItems = rawItems;
      }

      items = parsedItems
          .map((e) => Items.fromJson(e))
          .toList();
    }
    purchaseOrder = json['purchase_order'] != null
        ? PurchaseOrder.fromJson(json['purchase_order'])
        : null;
    vendor =
    json['vendor'] != null ? Vendor.fromJson(json['vendor']) : null;
    batchDetails = json['batch_details'] != null
        ? BatchDetails.fromJson(json['batch_details'])
        : null;
    visualRemarks = json['visual_remarks'].toString();
    photo = json['photo'].toString();
    status = json['status'].toString();
    statusText = json['status_text'].toString();
    statusGroup = json['status_group'].toString();
    receivedBy = json['received_by'].toString();
    createdAt = json['created_at'].toString();
    updatedAt = json['updated_at'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['GRN_No'] = gRNNo;
    if (items != null) {
      data['items'] = items!.map((v) => v.toJson()).toList();
    }
    if (purchaseOrder != null) {
      data['purchase_order'] = purchaseOrder!.toJson();
    }
    if (vendor != null) {
      data['vendor'] = vendor!.toJson();
    }
    if (batchDetails != null) {
      data['batch_details'] = batchDetails!.toJson();
    }
    data['visual_remarks'] = visualRemarks;
    data['photo'] = photo;
    data['status'] = status;
    data['status_text'] = statusText;
    data['status_group'] = statusGroup;
    data['received_by'] = receivedBy;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}

class BatchDetails {
  String? number;
  String? mfgDate;
  String? expiryDate;

  BatchDetails({this.number, this.mfgDate, this.expiryDate});

  BatchDetails.fromJson(Map<String, dynamic> json) {
    number = json['number'].toString();
    mfgDate = json['mfg_date'].toString();
    expiryDate = json['expiry_date'].toString();
  }

  Map<String, dynamic> toJson() {
    return {
      'number': number,
      'mfg_date': mfgDate,
      'expiry_date': expiryDate,
    };
  }
}

class ReceivedBy {
  int? id;
  String? name;

  ReceivedBy({this.id, this.name});

  ReceivedBy.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'].toString();
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name};
  }
}

class Statistics {
  String? total;
  String? inTransit;
  String? partiallyReceived;
  String? received;
  String? pendingQc;
  String? rejected;
  String? needsClarification;

  Statistics({
    this.total,
    this.inTransit,
    this.partiallyReceived,
    this.received,
    this.pendingQc,
    this.rejected,
    this.needsClarification,
  });

  Statistics.fromJson(Map<String, dynamic> json) {
    total = json['total'].toString();
    inTransit = json['in_transit'].toString();
    partiallyReceived = json['partially_received'].toString();
    received = json['received'].toString();
    pendingQc = json['pending_qc'].toString();
    rejected = json['rejected'].toString();
    needsClarification = json['needs_clarification'].toString();
  }

  Map<String, dynamic> toJson() {
    return {
      'total': total,
      'in_transit': inTransit,
      'partially_received': partiallyReceived,
      'received': received,
      'pending_qc': pendingQc,
      'rejected': rejected,
      'needs_clarification': needsClarification,
    };
  }
}

class Filters {
  String? fromDate;
  String? toDate;
  String? dateFilter;
  String? status;
  String? poNo;
  String? batchNo;

  Filters({
    this.fromDate,
    this.toDate,
    this.dateFilter,
    this.status,
    this.poNo,
    this.batchNo,
  });

  Filters.fromJson(Map<String, dynamic> json) {
    fromDate = json['from_date'].toString();
    toDate = json['to_date'].toString();
    dateFilter = json['date_filter'].toString();
    status = json['status'].toString();
    poNo = json['po_no'].toString();
    batchNo = json['batch_no'].toString();
  }

  Map<String, dynamic> toJson() {
    return {
      'from_date': fromDate,
      'to_date': toDate,
      'date_filter': dateFilter,
      'status': status,
      'po_no': poNo,
      'batch_no': batchNo,
    };
  }
}

class Vendor {
  int? id;
  String? name;
  String? contactPerson;
  String? phone;
  String? email;
  String? gst;
  String? pan;
  String? address;

  Vendor(
      {this.id,
        this.name,
        this.contactPerson,
        this.phone,
        this.email,
        this.gst,
        this.pan,
        this.address});

  Vendor.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'].toString();
    contactPerson = json['contact_person'].toString();
    phone = json['phone'].toString();
    email = json['email'].toString();
    gst = json['gst'].toString();
    pan = json['pan'].toString();
    address = json['address'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['contact_person'] = contactPerson;
    data['phone'] = phone;
    data['email'] = email;
    data['gst'] = gst;
    data['pan'] = pan;
    data['address'] = address;
    return data;
  }
}
