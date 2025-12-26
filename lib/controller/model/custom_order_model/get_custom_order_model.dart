import 'dart:convert';

import '../additional_order_models/get_additional_order_model.dart';

class GetCustomAdditionalOrderModel {
  int? status;
  int? errorCode;
  List<CustomOrder>? data;

  GetCustomAdditionalOrderModel({
    this.status,
    this.errorCode,
    this.data,
  });

  factory GetCustomAdditionalOrderModel.fromJson(Map<String, dynamic> json) =>
      GetCustomAdditionalOrderModel(
        status: json["status"],
        errorCode: json["errorCode"],
        data: List<CustomOrder>.from(
            json["data"].map((x) => CustomOrder.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "errorCode": errorCode,
        "data": List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class CustomOrder {
  int? id;
  String? name;
  String? phone;
  String? email;
  String? houseNo;
  String? address;
  String? city;
  String? state;
  String? country;
  String? pincode;
  String? formUrl;
  String? orderId;
  String? totalAmount;
  String? transactionId;
  String? orderStatus;
  List<ProductOptional>? itemDetails;
  String? createdAt;
  String? updatedAt;
  AdditionalOrderDetails? additionalOrderDetails;

  CustomOrder({
    this.id,
    this.name,
    this.phone,
    this.email,
    this.houseNo,
    this.address,
    this.city,
    this.state,
    this.country,
    this.pincode,
    this.formUrl,
    this.orderId,
    this.totalAmount,
    this.transactionId,
    this.orderStatus,
    this.itemDetails,
    this.createdAt,
    this.updatedAt,
    this.additionalOrderDetails,
  });

  factory CustomOrder.fromJson(Map<String, dynamic> json) => CustomOrder(
        id: json["id"],
        name: json["name"],
        phone: json["phone"],
        email: json["email"],
        houseNo: json["house_no"],
        address: json["address"],
        city: json["city"],
        state: json["state"],
        country: json["country"],
        pincode: json["pincode"],
        formUrl: json["form_url"],
        orderId: json["order_id"],
        totalAmount: json["total_amount"],
        transactionId: json["transaction_id"],
        orderStatus: json["order_status"],
        itemDetails: json["item_details"] != null
            ? (jsonDecode(json["item_details"]) as List)
                .map((item) => ProductOptional.fromJson(item))
                .toList()
            : [],
        // itemDetails: json["item_details"],
        createdAt: json["created_at"],
        updatedAt: json["updated_at"],
        additionalOrderDetails: json["additional_order_details"] == null
            ? null
            : AdditionalOrderDetails.fromJson(json["additional_order_details"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "phone": phone,
        "email": email,
        "house_no": houseNo,
        "address": address,
        "city": city,
        "state": state,
        "country": country,
        "pincode": pincode,
        "form_url": formUrl,
        "order_id": orderId,
        "total_amount": totalAmount,
        "transaction_id": transactionId,
        "order_status": orderStatus,
        "item_details": jsonEncode(itemDetails
            ?.map((e) => e.toJson())
            .toList()), // Convert list to JSON string
        // "item_details": itemDetails,
        "created_at": createdAt,
        "updated_at": updatedAt,
        "additional_order_details": additionalOrderDetails?.toJson(),
      };
}

class ProductOptional {
  String? title;
  String? value;
  String? quantity;

  ProductOptional({
    this.title,
    this.value,
    this.quantity,
  });

  factory ProductOptional.fromJson(Map<String, dynamic> json) =>
      ProductOptional(
        title: json["title"].toString(),
        value: json["value"].toString(),
        quantity: json["quantity"].toString(),
      );

  Map<String, dynamic> toJson() => {
        "title": title,
        "value": value,
        "quantity": quantity,
      };
}

// class CustomOrder {
//   int? id;
//   String? phone;
//   String? name;
//   String? email;
//   String? houseNo;
//   String? address;
//   String? city;
//   String? state;
//   String? pincode;
//   String? country;
//   String? productName;
//   String? productDescription;
//   List<ProductOptional>? productOptional;
//   // String? productOptional;
//   String? totalAmount;
//   String? cfOrderId;
//   String? productTag;
//   String? paymentStatus;
//   String? createdAt;
//   String? updatedAt;
//   AdditionalOrderDetails? additionalOrderDetails;
//
//   CustomOrder({
//     this.id,
//     this.phone,
//     this.name,
//     this.email,
//     this.houseNo,
//     this.address,
//     this.city,
//     this.state,
//     this.pincode,
//     this.country,
//     this.productName,
//     this.productDescription,
//     this.productOptional,
//     this.totalAmount,
//     this.cfOrderId,
//     this.productTag,
//     this.paymentStatus,
//     this.createdAt,
//     this.updatedAt,
//     this.additionalOrderDetails,
//   });
//
//   factory CustomOrder.fromJson(Map<String, dynamic> json) => CustomOrder(
//         id: json["id"],
//         phone: json["phone"].toString(),
//         name: json["name"].toString(),
//         email: json["email"].toString(),
//         houseNo: json['house_no'].toString(),
//         address: json["address"].toString(),
//         city: json["city"].toString(),
//         state: json["state"].toString(),
//         pincode: json["pincode"].toString(),
//         country: json['country'].toString(),
//         productName: json["product_name"].toString(),
//         productDescription: json["product_description"].toString(),
//         productOptional: List<ProductOptional>.from(
//             json["product_optional"].map((x) => ProductOptional.fromJson(x))),
//         // productOptional: json["product_optional"].toString(),
//         totalAmount: json["total_amount"].toString(),
//         cfOrderId: json["cf_order_id"].toString(),
//         productTag: json["product_tag"].toString(),
//         paymentStatus: json["payment_status"].toString(),
//         createdAt: json["created_at"].toString(),
//         updatedAt: json["updated_at"].toString(),
//         additionalOrderDetails: json["additional_order_details"] == null
//             ? null
//             : AdditionalOrderDetails.fromJson(json["additional_order_details"]),
//       );
//
//   Map<String, dynamic> toJson() => {
//         "id": id,
//         "phone": phone,
//         "name": name,
//         "email": email,
//         'house_no': houseNo,
//         "address": address,
//         "city": city,
//         "state": state,
//         "pincode": pincode,
//         'country': country,
//         "product_name": productName,
//         "product_description": productDescription,
//         "product_optional":
//             List<dynamic>.from(productOptional!.map((x) => x.toJson())),
//         // "product_optional": productOptional,
//         "total_amount": totalAmount,
//         "cf_order_id": cfOrderId,
//         "product_tag": productTag,
//         "payment_status": paymentStatus,
//         "created_at": createdAt,
//         "additional_order_details": additionalOrderDetails?.toJson(),
//         "updated_at": updatedAt,
//       };
// }
