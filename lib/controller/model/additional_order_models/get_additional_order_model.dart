import 'dart:convert';

class GetAdditionalOrderModel {
  int? status;
  int? errorCode;
  List<AdditionalOrders>? data;

  GetAdditionalOrderModel({
    this.status,
    this.errorCode,
    this.data,
  });

  factory GetAdditionalOrderModel.fromJson(Map<String, dynamic> json) =>
      GetAdditionalOrderModel(
        status: json["status"],
        errorCode: json["errorCode"],
        data: List<AdditionalOrders>.from(
            json["data"].map((x) => AdditionalOrders.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "errorCode": errorCode,
        "data": List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class AdditionalOrders {
  int? id;
  String? phone;
  String? name;
  String? email;
  String? houseNo;
  String? address;
  String? city;
  String? state;
  String? country;
  String? pincode;
  String? isOrientationDone;
  List<ProductDetail>? productDetails;
  // String? productDetails;
  String? paymentId;
  String? razorpayOrderId;
  String? paymentStatus;
  String? totalAmount;
  String? employeeAmount;
  String? notes;
  String? createdAt;
  String? updatedAt;
  String? packageImageUrl;
  AdditionalOrderDetails? additionalOrderDetails;

  int? isProgramUser;
  int? isOrientationUser;
  int? isFeedbackUser;

  String? signupDate;
  String? orientationDate;
  String? feedbackCallDate;

  String? doctorName;
  String? grrDate;
  String? type9BookingDate;

  AdditionalOrders({
    this.id,
    this.phone,
    this.name,
    this.email,
    this.houseNo,
    this.address,
    this.city,
    this.state,
    this.country,
    this.pincode,
    this.isOrientationDone,
    this.productDetails,
    this.paymentId,
    this.razorpayOrderId,
    this.paymentStatus,
    this.totalAmount,
    this.employeeAmount,
    this.notes,
    this.createdAt,
    this.updatedAt,
    this.packageImageUrl,
    this.additionalOrderDetails,
    this.isProgramUser,
    this.isOrientationUser,
    this.isFeedbackUser,
    this.signupDate,
    this.orientationDate,
    this.feedbackCallDate,
    this.doctorName,
    this.grrDate,
    this.type9BookingDate,
  });

  factory AdditionalOrders.fromJson(Map<String, dynamic> json) =>
      AdditionalOrders(
        id: json["id"],
        phone: json["phone"].toString(),
        name: json["name"].toString(),
        email: json["email"].toString(),
        houseNo: json["house_no"].toString(),
        address: json["address"].toString(),
        city: json["city"].toString(),
        state: json["state"].toString(),
        country: json["country"].toString(),
        pincode: json["pincode"].toString(),
        isOrientationDone: json['is_orientation_done'].toString(),
        productDetails: json["product_details"] != null
            ? (jsonDecode(json["product_details"]) as List)
                .map((item) => ProductDetail.fromJson(item))
                .toList()
            : [],
        // productDetails: json["product_details"].toString(),
        paymentId: json["payment_id"].toString(),
        razorpayOrderId: json["razorpay_order_id"].toString(),
        paymentStatus: json["payment_status"].toString(),
        totalAmount: json["total_amount"].toString(),
        employeeAmount: json['employee_amount'].toString(),
        notes: json['notes'].toString(),
        createdAt: json["created_at"].toString(),
        updatedAt: json["updated_at"].toString(),
        packageImageUrl: json['package_image_url'].toString(),
        additionalOrderDetails: json["additional_order_details"] == null
            ? null
            : AdditionalOrderDetails.fromJson(json["additional_order_details"]),
        isProgramUser: json["is_program_user"] is int
            ? json["is_program_user"]
            : int.tryParse(json["is_program_user"]?.toString() ?? ''),

        isOrientationUser: json["is_orientation_user"] is int
            ? json["is_orientation_user"]
            : int.tryParse(json["is_orientation_user"]?.toString() ?? ''),

        isFeedbackUser: json["is_feedback_user"] is int
            ? json["is_feedback_user"]
            : int.tryParse(json["is_feedback_user"]?.toString() ?? ''),

        signupDate: json["signup_date"]?.toString(),
        orientationDate: json["orientation_date"]?.toString(),
        feedbackCallDate: json["feedback_call_date"]?.toString(),
        doctorName: json["doctor_name"]?.toString(),
        grrDate: json["grr_date"]?.toString(),
        type9BookingDate: json['type9_booking_date'].toString(),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "phone": phone,
        "name": name,
        "email": email,
        "house_no": houseNo,
        "address": address,
        "city": city,
        "state": state,
        "country": country,
        "pincode": pincode,
        "is_orientation_done": isOrientationDone,
        "product_details": jsonEncode(productDetails
            ?.map((e) => e.toJson())
            .toList()), // Convert list to JSON string
        // "product_details": productDetails,
        "payment_id": paymentId,
        "razorpay_order_id": razorpayOrderId,
        "payment_status": paymentStatus,
        "total_amount": totalAmount,
        'employee_amount': employeeAmount,
        'notes': notes,
        "created_at": createdAt,
        "updated_at": updatedAt,
        'package_image_url': packageImageUrl,
        "additional_order_details": additionalOrderDetails?.toJson(),
        "is_program_user": isProgramUser,
        "is_orientation_user": isOrientationUser,
        "is_feedback_user": isFeedbackUser,

        "signup_date": signupDate,
        "orientation_date": orientationDate,
        "feedback_call_date": feedbackCallDate,

        "doctor_name": doctorName,
        "grr_date": grrDate,
        "type9_booking_date": type9BookingDate,
      };
}

class ProductDetail {
  int? itemId;
  String? itemName;
  String? itemQty;
  String? itemWeight;
  String? itemPrice;
  String? itemUnitId;
  String? itemUnit;
  String? itemServings;
  String? flavorName;

  ProductDetail({
    this.itemId,
    this.itemName,
    this.itemQty,
    this.itemWeight,
    this.itemPrice,
    this.itemUnitId,
    this.itemUnit,
    this.itemServings,
    this.flavorName,
  });

  factory ProductDetail.fromJson(Map<String, dynamic> json) {
    return ProductDetail(
      itemId: json["item_id"] is int
          ? json["item_id"]
          : int.tryParse(json["item_id"]?.toString() ?? ""),
      itemName: json["item_name"]?.toString(),
      itemQty: json["item_qty"]?.toString(),
      itemWeight: json["item_weight"]?.toString(),
      itemPrice: json["item_price"]?.toString(),
      itemUnitId: json["item_unit_id"]?.toString(),
      itemUnit: json["item_unit"]?.toString(),
      itemServings: json["item_servings"]?.toString(),
      flavorName: json["flavor_name"]?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "item_id": itemId,
      "item_name": itemName,
      "item_qty": itemQty,
      "item_weight": itemWeight,
      "item_price": itemPrice,
      "item_unit_id": itemUnitId,
      "item_unit": itemUnit,
      "item_servings": itemServings,
      "flavor_name": flavorName,
    };
  }
}

class AdditionalOrderDetails {
  int? id;
  int? additionalRazorpayId;
  String? orderId;
  String? shippingId;
  String? awbCode;
  String? courierName;
  String? courierCompanyId;
  String? assignedDateTime;
  String? labelUrl;
  String? manifestUrl;
  String? pickupTokenNumber;
  String? routingCode;
  String? pickupScheduledDate;
  String? etd;
  String? weight;
  String? dimension;
  String? status;
  String? createdAt;
  String? updatedAt;

  AdditionalOrderDetails({
    this.id,
    this.additionalRazorpayId,
    this.orderId,
    this.shippingId,
    this.awbCode,
    this.courierName,
    this.courierCompanyId,
    this.assignedDateTime,
    this.labelUrl,
    this.manifestUrl,
    this.pickupTokenNumber,
    this.routingCode,
    this.pickupScheduledDate,
    this.etd,
    this.weight,
    this.dimension,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory AdditionalOrderDetails.fromJson(Map<String, dynamic> json) =>
      AdditionalOrderDetails(
        id: json["id"],
        additionalRazorpayId: json["additional_razorpay_id"],
        orderId: json["order_id"].toString(),
        shippingId: json["shipping_id"].toString(),
        awbCode: json["awb_code"].toString(),
        courierName: json["courier_name"].toString(),
        courierCompanyId: json["courier_company_id"].toString(),
        assignedDateTime: json["assigned_date_time"].toString(),
        labelUrl: json["label_url"].toString(),
        manifestUrl: json["manifest_url"].toString(),
        pickupTokenNumber: json["pickup_token_number"].toString(),
        routingCode: json["routing_code"].toString(),
        pickupScheduledDate: json["pickup_scheduled_date"].toString(),
        etd: json["etd"].toString(),
        weight: json["weight"].toString(),
        dimension: json["dimension"].toString(),
        status: json["status"].toString(),
        createdAt: json["created_at"].toString(),
        updatedAt: json["updated_at"].toString(),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "additional_razorpay_id": additionalRazorpayId,
        "order_id": orderId,
        "shipping_id": shippingId,
        "awb_code": awbCode,
        "courier_name": courierName,
        "courier_company_id": courierCompanyId,
        "assigned_date_time": assignedDateTime,
        "label_url": labelUrl,
        "manifest_url": manifestUrl,
        "pickup_token_number": pickupTokenNumber,
        "routing_code": routingCode,
        "pickup_scheduled_date": pickupScheduledDate,
        "etd": etd,
        "weight": weight,
        "dimension": dimension,
        "status": status,
        "created_at": createdAt,
        "updated_at": updatedAt,
      };
}
