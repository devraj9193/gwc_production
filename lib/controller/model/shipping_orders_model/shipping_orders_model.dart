import 'package:gwc_shipping_web/controller/model/shipping_orders_model/pending_list_model.dart';

import 'delivered_list_model.dart';
import 'orders_completed_model.dart';
import 'packed_list_model.dart';

class ShippingOrdersModel {
  int? status;
  int? errorCode;
  Data? data;

  ShippingOrdersModel({this.status, this.errorCode, this.data});

  ShippingOrdersModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['errorCode'] = errorCode;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  List<Pending>? pending;
  List<Pending>? paused;
  List<Packed>? packed;
  List<Delivered>? delivered;
  List<Orders>? orders;

  Data({this.pending, this.paused, this.packed, this.delivered, this.orders});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['pending'] != null) {
      pending = <Pending>[];
      json['pending'].forEach((v) {
        pending!.add(Pending.fromJson(v));
      });
    }
    if (json['paused'] != null) {
      paused = <Pending>[];
      json['paused'].forEach((v) {
        paused!.add(Pending.fromJson(v));
      });
    }
    if (json['packed'] != null) {
      packed = <Packed>[];
      json['packed'].forEach((v) {
        packed!.add(Packed.fromJson(v));
      });
    }
    if (json['delivered'] != null) {
      delivered = <Delivered>[];
      json['delivered'].forEach((v) {
        delivered!.add(Delivered.fromJson(v));
      });
    }
    if (json['orders'] != null) {
      orders = <Orders>[];
      json['orders'].forEach((v) {
        orders!.add(Orders.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (pending != null) {
      data['pending'] = pending!.map((v) => v.toJson()).toList();
    }
    if (paused != null) {
      data['paused'] = paused!.map((v) => v.toJson()).toList();
    }
    if (packed != null) {
      data['packed'] = packed!.map((v) => v.toJson()).toList();
    }
    if (delivered != null) {
      data['delivered'] = delivered!.map((v) => v.toJson()).toList();
    }
    if (orders != null) {
      data['orders'] = orders!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}