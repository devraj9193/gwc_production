class ShipRocketOrderListModel {
  int? status;
  int? errorCode;
  Data? data;

  ShipRocketOrderListModel({
    this.status,
    this.errorCode,
    this.data,
  });

  factory ShipRocketOrderListModel.fromJson(Map<String, dynamic> json) =>
      ShipRocketOrderListModel(
        status: json["status"],
        errorCode: json["errorCode"],
        data: Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "errorCode": errorCode,
        "data": data?.toJson(),
      };
}

class Data {
  List<OrderList>? data;

  Data({
    this.data,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        data: List<OrderList>.from(
            json["data"].map((x) => OrderList.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "data": List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class OrderList {
  String? id;
  String? channelId;
  String? channelName;
  String? channelOrderId;
  String? customerName;
  String? customerEmail;
  String? customerPhone;
  String? customerAddress;
  String? customerAddress2;
  String? customerCity;
  String? customerCountry;
  String? customerState;
  String? customerPincode;
  String? channelCreatedAt;
  String? pickupLocation;
  String? total;
  String? updatedAt;
  String? paymentMethod;
  String? giftWrapCharges;
  String? otherCharges;
  String? discount;
  String? status;
  String? comment;
  String? etdDate;
  List<Shipment>? shipments;
  List<ItemProduct>? products;

  OrderList({
    this.id,
    this.channelId,
    this.channelName,
    this.channelOrderId,
    this.customerName,
    this.customerEmail,
    this.customerPhone,
    this.customerAddress,
    this.customerAddress2,
    this.customerCity,
    this.customerCountry,
    this.customerState,
    this.customerPincode,
    this.channelCreatedAt,
    this.pickupLocation,
    this.total,
    this.updatedAt,
    this.status,
    this.comment,
    this.paymentMethod,
    this.giftWrapCharges,
    this.otherCharges,
    this.discount,
    this.etdDate,
    this.shipments,
    this.products,
  });

  factory OrderList.fromJson(Map<String, dynamic> json) => OrderList(
        id: json['id'].toString(),
        channelId: json['channel_id'].toString(),
        channelName: json["channel_name"].toString(),
        channelOrderId: json["channel_order_id"].toString(),
        customerName: json["customer_name"].toString(),
        customerEmail: json["customer_email"].toString(),
        customerPhone: json["customer_phone"].toString(),
        customerAddress: json["customer_address"].toString(),
        customerAddress2: json["customer_address_2"].toString(),
        customerCity: json["customer_city"].toString(),
        customerState: json["customer_state"].toString(),
        customerCountry: json['customer_country'].toString(),
        customerPincode: json["customer_pincode"].toString(),
        channelCreatedAt: json['channel_created_at'].toString(),
        pickupLocation: json['pickup_location'].toString(),
        total: json['total'].toString(),
        updatedAt: json['updated_at'].toString(),
        status: json['status'].toString(),
        comment: json['comment'].toString(),
        paymentMethod: json['payment_method'].toString(),
        giftWrapCharges: json['giftwrap_charges'].toString(),
        otherCharges: json['other_charges'].toString(),
        discount: json['discount'].toString(),
        etdDate: json['etd_date'].toString(),
        shipments: List<Shipment>.from(
            json["shipments"].map((x) => Shipment.fromJson(x))),
        products: List<ItemProduct>.from(
            json["products"].map((x) => ItemProduct.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'channel_id': channelId,
        "channel_name": channelName,
        "channel_order_id": channelOrderId,
        "customer_name": customerName,
        "customer_email": customerEmail,
        "customer_phone": customerPhone,
        "customer_address": customerAddress,
        "customer_address_2": customerAddress2,
        "customer_city": customerCity,
        "customer_state": customerState,
        'customer_country': customerCountry,
        "customer_pincode": customerPincode,
        'channel_created_at': channelCreatedAt,
        'pickup_location': pickupLocation,
        'total': total,
        'comment': comment,
        'payment_method': paymentMethod,
        'giftwrap_charges': giftWrapCharges,
        'other_charges': otherCharges,
        'discount': discount,
        'status': status,
        'etd_date': etdDate,
        'updated_at': updatedAt,
        "shipments": List<dynamic>.from(shipments!.map((x) => x.toJson())),
        "products": List<dynamic>.from(products!.map((x) => x.toJson())),
      };
}

class Shipment {
  int? id;
  String? courier;
  String? weight;
  String? shippingCharges;
  String? pickupScheduledDate;
  String? awb;

  Shipment({
    this.id,
    this.courier,
    this.weight,
    this.shippingCharges,
    this.pickupScheduledDate,
    this.awb,
  });

  factory Shipment.fromJson(Map<String, dynamic> json) => Shipment(
        id: json['id'],
        courier: json["courier"].toString(),
        weight: json['weight'].toString(),
        shippingCharges: json['shipping_charges'].toString(),
        pickupScheduledDate: json['pickup_scheduled_date'].toString(),
        awb: json['awb'].toString(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        "courier": courier,
        'weight': weight,
        'shipping_charges': shippingCharges,
        'pickup_scheduled_date': pickupScheduledDate,
        'awb': awb,
      };
}

class ItemProduct {
  int? id;
  String? channelOrderProductId;
  String? name;
  String? channelSku;
  String? quantity;
  String? productId;
  String? available;
  String? status;
  String? price;
  String? productCost;
  String? statusCode;
  String? hsn;
  String? discount;
  String? discountIncludingTax;
  String? sellingPrice;
  String? mrp;
  String? taxPercentage;
  String? description;

  ItemProduct({
    this.id,
    this.channelOrderProductId,
    this.name,
    this.channelSku,
    this.quantity,
    this.productId,
    this.available,
    this.status,
    this.price,
    this.productCost,
    this.statusCode,
    this.hsn,
    this.discount,
    this.discountIncludingTax,
    this.sellingPrice,
    this.mrp,
    this.taxPercentage,
    this.description,
  });

  factory ItemProduct.fromJson(Map<String, dynamic> json) => ItemProduct(
        id: json["id"],
        channelOrderProductId: json["channel_order_product_id"].toString(),
        name: json["name"].toString(),
        channelSku: json["channel_sku"].toString(),
        quantity: json["quantity"].toString(),
        productId: json["product_id"].toString(),
        available: json["available"].toString(),
        status: json["status"].toString(),
        price: json["price"].toString(),
        productCost: json["product_cost"].toString(),
        statusCode: json["status_code"].toString(),
        hsn: json["hsn"].toString(),
        discount: json["discount"].toString(),
        discountIncludingTax: json["discount_including_tax"].toString(),
        sellingPrice: json["selling_price"].toString(),
        mrp: json["mrp"].toString(),
        taxPercentage: json["tax_percentage"].toString(),
        description: json["description"].toString(),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "channel_order_product_id": channelOrderProductId,
        "name": name,
        "channel_sku": channelSku,
        "quantity": quantity,
        "product_id": productId,
        "available": available,
        "status": status,
        "price": price,
        "product_cost": productCost,
        "status_code": statusCode,
        "hsn": hsn,
        "discount": discount,
        "discount_including_tax": discountIncludingTax,
        "selling_price": sellingPrice,
        "mrp": mrp,
        "tax_percentage": taxPercentage,
        "description": description,
      };
}
