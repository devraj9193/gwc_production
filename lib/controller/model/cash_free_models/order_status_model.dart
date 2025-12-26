class CashFreeOrderStatusModel {
  bool? success;
  Data? data;
  String? message;

  CashFreeOrderStatusModel({this.success, this.data, this.message});

  CashFreeOrderStatusModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
    message = json['message'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    data['message'] = message;
    return data;
  }
}

class Data {
  OrderStatus? order;

  Data({this.order});

  Data.fromJson(Map<String, dynamic> json) {
    order = json['order'] != null ? OrderStatus.fromJson(json['order']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (order != null) {
      data['order'] = order!.toJson();
    }
    return data;
  }
}

class OrderStatus {
  String? cartDetails;
  String? cfOrderId;
  String? createdAt;
  CustomerDetails? customerDetails;
  String? entity;
  String? orderAmount;
  String? orderCurrency;
  String? orderExpiryTime;
  String? orderId;
  OrderMeta? orderMeta;
  String? orderNote;
  List<String>? orderSplits;
  String? orderStatus;
  String? orderTags;
  String? paymentSessionId;
  Products? products;
  String? terminalData;

  OrderStatus(
      {this.cartDetails,
      this.cfOrderId,
      this.createdAt,
      this.customerDetails,
      this.entity,
      this.orderAmount,
      this.orderCurrency,
      this.orderExpiryTime,
      this.orderId,
      this.orderMeta,
      this.orderNote,
      this.orderSplits,
      this.orderStatus,
      this.orderTags,
      this.paymentSessionId,
      this.products,
      this.terminalData});

  OrderStatus.fromJson(Map<String, dynamic> json) {
    cartDetails = json['cart_details'].toString();
    cfOrderId = json['cf_order_id'].toString();
    createdAt = json['created_at'].toString();
    customerDetails = json['customer_details'] != null
        ? CustomerDetails.fromJson(json['customer_details'])
        : null;
    entity = json['entity'].toString();
    orderAmount = json['order_amount'].toString();
    orderCurrency = json['order_currency'].toString();
    orderExpiryTime = json['order_expiry_time'].toString();
    orderId = json['order_id'].toString();
    orderMeta = json['order_meta'] != null
        ? OrderMeta.fromJson(json['order_meta'])
        : null;
    orderNote = json['order_note'].toString();
    orderSplits =
        (json['order_splits'] as List?)?.map((e) => e.toString()).toList();
    orderStatus = json['order_status'].toString();
    orderTags = json['order_tags'].toString();
    paymentSessionId = json['payment_session_id'].toString();
    products =
        json['products'] != null ? Products.fromJson(json['products']) : null;
    terminalData = json['terminal_data'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['cart_details'] = cartDetails;
    data['cf_order_id'] = cfOrderId;
    data['created_at'] = createdAt;
    if (customerDetails != null) {
      data['customer_details'] = customerDetails!.toJson();
    }
    data['entity'] = entity;
    data['order_amount'] = orderAmount;
    data['order_currency'] = orderCurrency;
    data['order_expiry_time'] = orderExpiryTime;
    data['order_id'] = orderId;
    if (orderMeta != null) {
      data['order_meta'] = orderMeta!.toJson();
    }
    data['order_note'] = orderNote;
    if (orderSplits != null) data['order_splits'] = orderSplits;
    data['order_status'] = orderStatus;
    data['order_tags'] = orderTags;
    data['payment_session_id'] = paymentSessionId;
    if (products != null) {
      data['products'] = products!.toJson();
    }
    data['terminal_data'] = terminalData;
    return data;
  }
}

class CustomerDetails {
  String? customerId;
  String? customerName;
  String? customerEmail;
  String? customerPhone;
  String? customerUid;

  CustomerDetails(
      {this.customerId,
      this.customerName,
      this.customerEmail,
      this.customerPhone,
      this.customerUid});

  CustomerDetails.fromJson(Map<String, dynamic> json) {
    customerId = json['customer_id'].toString();
    customerName = json['customer_name'].toString();
    customerEmail = json['customer_email'].toString();
    customerPhone = json['customer_phone'].toString();
    customerUid = json['customer_uid'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['customer_id'] = customerId;
    data['customer_name'] = customerName;
    data['customer_email'] = customerEmail;
    data['customer_phone'] = customerPhone;
    data['customer_uid'] = customerUid;
    return data;
  }
}

class OrderMeta {
  String? notifyUrl;
  String? paymentMethods;
  String? paymentMethodsFilters;
  String? returnUrl;

  OrderMeta(
      {this.notifyUrl,
      this.paymentMethods,
      this.paymentMethodsFilters,
      this.returnUrl});

  OrderMeta.fromJson(Map<String, dynamic> json) {
    notifyUrl = json['notify_url'].toString();
    paymentMethods = json['payment_methods'].toString();
    paymentMethodsFilters = json['payment_methods_filters'].toString();
    returnUrl = json['return_url'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['notify_url'] = notifyUrl;
    data['payment_methods'] = paymentMethods;
    data['payment_methods_filters'] = paymentMethodsFilters;
    data['return_url'] = returnUrl;
    return data;
  }
}

class Products {
  OneClickCheckout? oneClickCheckout;
  OneClickCheckout? verifyPay;

  Products({this.oneClickCheckout, this.verifyPay});

  Products.fromJson(Map<String, dynamic> json) {
    oneClickCheckout = json['one_click_checkout'] != null
        ? OneClickCheckout.fromJson(json['one_click_checkout'])
        : null;
    verifyPay = json['verify_pay'] != null
        ? OneClickCheckout.fromJson(json['verify_pay'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (oneClickCheckout != null) {
      data['one_click_checkout'] = oneClickCheckout!.toJson();
    }
    if (verifyPay != null) {
      data['verify_pay'] = verifyPay!.toJson();
    }
    return data;
  }
}

class OneClickCheckout {
  bool? enabled;
  List<String>? conditions;

  OneClickCheckout({this.enabled, this.conditions});

  OneClickCheckout.fromJson(Map<String, dynamic> json) {
    enabled = json['enabled'];
    conditions =
        (json['conditions'] as List?)?.map((e) => e.toString()).toList();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['enabled'] = enabled;
    if (data['conditions'] != null) data['conditions'] = conditions;

    return data;
  }
}
