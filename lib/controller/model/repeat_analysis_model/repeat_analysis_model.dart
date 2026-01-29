class RepeatAnalysisModel {
  int? status;
  int? errorCode;
  List<RepeatAnalysis>? data;
  Summary? summary;

  RepeatAnalysisModel({this.status, this.errorCode, this.data, this.summary});

  RepeatAnalysisModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'];
    if (json['data'] != null) {
      data = <RepeatAnalysis>[];
      json['data'].forEach((v) {
        data!.add(RepeatAnalysis.fromJson(v));
      });
    }
    summary =
        json['summary'] != null ? Summary.fromJson(json['summary']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['errorCode'] = errorCode;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    if (summary != null) {
      data['summary'] = summary!.toJson();
    }
    return data;
  }
}

class RepeatAnalysis {
  String? baseProductName;
  int? totalOrders;
  int? repeatOrders;
  int? repeatBuyersCount;
  String? repeatPurchaseRate;
  List<RepeatBuyersDetails>? repeatBuyersDetails;

  RepeatAnalysis(
      {this.baseProductName,
      this.totalOrders,
      this.repeatOrders,
      this.repeatBuyersCount,
      this.repeatPurchaseRate,
      this.repeatBuyersDetails});

  RepeatAnalysis.fromJson(Map<String, dynamic> json) {
    baseProductName = json['base_product_name'].toString();
    totalOrders = json['total_orders'];
    repeatOrders = json['repeat_orders'];
    repeatBuyersCount = json['repeat_buyers_count'];
    repeatPurchaseRate = json['repeat_purchase_rate'].toString();
    if (json['repeat_buyers_details'] != null) {
      repeatBuyersDetails = <RepeatBuyersDetails>[];
      json['repeat_buyers_details'].forEach((v) {
        repeatBuyersDetails!.add(RepeatBuyersDetails.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['base_product_name'] = baseProductName;
    data['total_orders'] = totalOrders;
    data['repeat_orders'] = repeatOrders;
    data['repeat_buyers_count'] = repeatBuyersCount;
    data['repeat_purchase_rate'] = repeatPurchaseRate;
    if (repeatBuyersDetails != null) {
      data['repeat_buyers_details'] =
          repeatBuyersDetails!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class RepeatBuyersDetails {
  String? name;
  String? email;
  String? phone;
  String? address;
  String? city;
  String? state;
  String? pincode;
  String? purchaseCount;
  String? totalSpent;
  String? firstOrderDate;
  String? lastOrderDate;
  List<OrderDetails>? orderDetails;

  RepeatBuyersDetails(
      {this.name,
      this.email,
      this.phone,
      this.address,
      this.city,
      this.state,
      this.pincode,
      this.purchaseCount,
      this.totalSpent,
      this.firstOrderDate,
      this.lastOrderDate,
      this.orderDetails});

  RepeatBuyersDetails.fromJson(Map<String, dynamic> json) {
    name = json['name'].toString();
    email = json['email'].toString();
    phone = json['phone'].toString();
    address = json['address'].toString();
    city = json['city'].toString();
    state = json['state'].toString();
    pincode = json['pincode'].toString();
    purchaseCount = json['purchase_count'].toString();
    totalSpent = json['total_spent'].toString();
    firstOrderDate = json['first_order_date'].toString();
    lastOrderDate = json['last_order_date'].toString();
    if (json['order_details'] != null) {
      orderDetails = <OrderDetails>[];
      json['order_details'].forEach((v) {
        orderDetails!.add(OrderDetails.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['email'] = email;
    data['phone'] = phone;
    data['address'] = address;
    data['city'] = city;
    data['state'] = state;
    data['pincode'] = pincode;
    data['purchase_count'] = purchaseCount;
    data['total_spent'] = totalSpent;
    data['first_order_date'] = firstOrderDate;
    data['last_order_date'] = lastOrderDate;
    if (orderDetails != null) {
      data['order_details'] = orderDetails!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class OrderDetails {
  String? date;
  String? itemName;
  String? price;

  OrderDetails({this.date, this.itemName, this.price});

  OrderDetails.fromJson(Map<String, dynamic> json) {
    date = json['date'].toString();
    itemName = json['item_name'].toString();
    price = json['price'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['date'] = date;
    data['item_name'] = itemName;
    data['price'] = price;
    return data;
  }
}

class Summary {
  int? totalBaseProducts;
  int? totalRepeatBuyersAcrossAllProducts;
  int? totalOrdersAcrossAllProducts;

  Summary(
      {this.totalBaseProducts,
      this.totalRepeatBuyersAcrossAllProducts,
      this.totalOrdersAcrossAllProducts});

  Summary.fromJson(Map<String, dynamic> json) {
    totalBaseProducts = json['total_base_products'];
    totalRepeatBuyersAcrossAllProducts =
        json['total_repeat_buyers_across_all_products'];
    totalOrdersAcrossAllProducts = json['total_orders_across_all_products'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['total_base_products'] = totalBaseProducts;
    data['total_repeat_buyers_across_all_products'] =
        totalRepeatBuyersAcrossAllProducts;
    data['total_orders_across_all_products'] = totalOrdersAcrossAllProducts;
    return data;
  }
}
