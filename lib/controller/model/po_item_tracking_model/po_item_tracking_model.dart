class PoItemTrackingModel {
  int? status;
  int? errorCode;
  String? key;
  PoTrackingModel? data;

  PoItemTrackingModel({this.status, this.errorCode, this.key, this.data});

  PoItemTrackingModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'];
    key = json['key'].toString();
    data = json['data'] != null ? PoTrackingModel.fromJson(json['data']) : null;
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

class PoTrackingModel {
  PurchaseOrder? purchaseOrder;
  Summary? summary;
  List<OrderedItems>? orderedItems;
  List<DispatchedItems>? dispatchedItems;
  List<ReceivedItems>? receivedItems;
  List<QcItems>? qcItems;
  String? timestamp;

  PoTrackingModel(
      {this.purchaseOrder,
        this.summary,
        this.orderedItems,
        this.dispatchedItems,
        this.receivedItems,
        this.qcItems,
        this.timestamp});

  PoTrackingModel.fromJson(Map<String, dynamic> json) {
    purchaseOrder = json['purchase_order'] != null
        ? PurchaseOrder.fromJson(json['purchase_order'])
        : null;
    summary =
    json['summary'] != null ? Summary.fromJson(json['summary']) : null;
    if (json['ordered_items'] != null) {
      orderedItems = <OrderedItems>[];
      json['ordered_items'].forEach((v) {
        orderedItems!.add(OrderedItems.fromJson(v));
      });
    }
    if (json['dispatched_items'] != null) {
      dispatchedItems = <DispatchedItems>[];
      json['dispatched_items'].forEach((v) {
        dispatchedItems!.add(DispatchedItems.fromJson(v));
      });
    }
    if (json['received_items'] != null) {
      receivedItems = <ReceivedItems>[];
      json['received_items'].forEach((v) {
        receivedItems!.add(ReceivedItems.fromJson(v));
      });
    }
    if (json['qc_items'] != null) {
      qcItems = <QcItems>[];
      json['qc_items'].forEach((v) {
        qcItems!.add(QcItems.fromJson(v));
      });
    }
    timestamp = json['timestamp'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (purchaseOrder != null) {
      data['purchase_order'] = purchaseOrder!.toJson();
    }
    if (summary != null) {
      data['summary'] = summary!.toJson();
    }
    if (orderedItems != null) {
      data['ordered_items'] =
          orderedItems!.map((v) => v.toJson()).toList();
    }
    if (dispatchedItems != null) {
      data['dispatched_items'] =
          dispatchedItems!.map((v) => v.toJson()).toList();
    }
    if (receivedItems != null) {
      data['received_items'] =
          receivedItems!.map((v) => v.toJson()).toList();
    }
    if (qcItems != null) {
      data['qc_items'] = qcItems!.map((v) => v.toJson()).toList();
    }
    data['timestamp'] = timestamp;
    return data;
  }
}

class PurchaseOrder {
  int? id;
  String? pONo;

  PurchaseOrder({this.id, this.pONo});

  PurchaseOrder.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    pONo = json['PO_No'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['PO_No'] = pONo;
    return data;
  }
}

class Summary {
  String? totalOrdered;
  String? totalDispatched;
  String? totalReceived;
  String? totalQc;

  Summary(
      {this.totalOrdered,
        this.totalDispatched,
        this.totalReceived,
        this.totalQc});

  Summary.fromJson(Map<String, dynamic> json) {
    totalOrdered = json['total_ordered'].toString();
    totalDispatched = json['total_dispatched'].toString();
    totalReceived = json['total_received'].toString();
    totalQc = json['total_qc'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['total_ordered'] = totalOrdered;
    data['total_dispatched'] = totalDispatched;
    data['total_received'] = totalReceived;
    data['total_qc'] = totalQc;
    return data;
  }
}

class OrderedItems {
  String? rawMaterialId;
  String? name;
  String? category;
  String? orderedQty;
  String? unit;
  String? price;
  String? total;

  OrderedItems(
      {this.rawMaterialId,
        this.name,
        this.category,
        this.orderedQty,
        this.unit,
        this.price,
        this.total});

  OrderedItems.fromJson(Map<String, dynamic> json) {
    rawMaterialId = json['raw_material_id'].toString();
    name = json['name'].toString();
    category = json['category'].toString();
    orderedQty = json['ordered_qty'].toString();
    unit = json['unit'].toString();
    price = json['price'].toString();
    total = json['total'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['raw_material_id'] = rawMaterialId;
    data['name'] = name;
    data['category'] = category;
    data['ordered_qty'] = orderedQty;
    data['unit'] = unit;
    data['price'] = price;
    data['total'] = total;
    return data;
  }
}

class DispatchedItems {
  String? rawMaterialId;
  String? name;
  String? category;
  String? dispatchedQty;
  String? receivedQty;
  String? unit;

  DispatchedItems(
      {this.rawMaterialId,
        this.name,
        this.category,
        this.dispatchedQty,
        this.receivedQty,
        this.unit});

  DispatchedItems.fromJson(Map<String, dynamic> json) {
    rawMaterialId = json['raw_material_id'].toString();
    name = json['name'].toString();
    category = json['category'].toString();
    dispatchedQty = json['dispatched_qty'].toString();
    receivedQty = json['received_qty'].toString();
    unit = json['unit'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['raw_material_id'] = rawMaterialId;
    data['name'] = name;
    data['category'] = category;
    data['dispatched_qty'] = dispatchedQty;
    data['received_qty'] = receivedQty;
    data['unit'] = unit;
    return data;
  }
}

class ReceivedItems {
  String? rawMaterialId;
  String? name;
  String? category;
  String? orderedQty;
  String? receivedQty;
  String? unit;

  ReceivedItems(
      {this.rawMaterialId,
        this.name,
        this.category,
        this.orderedQty,
        this.receivedQty,
        this.unit});

  ReceivedItems.fromJson(Map<String, dynamic> json) {
    rawMaterialId = json['raw_material_id'].toString();
    name = json['name'].toString();
    category = json['category'].toString();
    orderedQty = json['ordered_qty'].toString();
    receivedQty = json['received_qty'].toString();
    unit = json['unit'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['raw_material_id'] = rawMaterialId;
    data['name'] = name;
    data['category'] = category;
    data['ordered_qty'] = orderedQty;
    data['received_qty'] = receivedQty;
    data['unit'] = unit;
    return data;
  }
}

class QcItems {
  String? rawMaterialId;
  String? name;
  String? category;
  String? qty;
  String? receivedQty;
  String? unit;
  String? qcStatus;

  QcItems(
      {this.rawMaterialId,
        this.name,
        this.category,
        this.qty,
        this.receivedQty,
        this.unit,
        this.qcStatus});

  QcItems.fromJson(Map<String, dynamic> json) {
    rawMaterialId = json['raw_material_id'].toString();
    name = json['name'].toString();
    category = json['category'].toString();
    qty = json['qty'].toString();
    receivedQty = json['received_qty'].toString();
    unit = json['unit'].toString();
    qcStatus = json['qc_status'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['raw_material_id'] = rawMaterialId;
    data['name'] = name;
    data['category'] = category;
    data['qty'] = qty;
    data['received_qty'] = receivedQty;
    data['unit'] = unit;
    data['qc_status'] = qcStatus;
    return data;
  }
}
