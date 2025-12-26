class GetDeliveryUpdateModel {
  int? status;
  int? errorCode;
  GetDeliveryUpdateDetails? data;

  GetDeliveryUpdateModel({
     this.status,
     this.errorCode,
     this.data,
  });

  factory GetDeliveryUpdateModel.fromJson(Map<String, dynamic> json) => GetDeliveryUpdateModel(
    status: json["status"],
    errorCode: json["errorCode"],
    data: GetDeliveryUpdateDetails.fromJson(json["data"]),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "errorCode": errorCode,
    "data": data?.toJson(),
  };
}

class GetDeliveryUpdateDetails {
  int? id;
  String? userId;
  String? orderId;
  String? mainFestId;
  String? courierName;
  String? totalShipments;
  String? awbNumber;
  String? contents;
  String? userName;
  String? userPhone;
  String? userAddress;
  String? pickUpDate;
  String? pickUpTime;
  String? pickUpPersonName;
  String? pickUpPersonSign;
  DateTime? createdAt;
  DateTime? updatedAt;

  GetDeliveryUpdateDetails({
     this.id,
     this.userId,
     this.orderId,
     this.mainFestId,
     this.courierName,
     this.totalShipments,
     this.awbNumber,
     this.userName,
     this.userPhone,
    this.contents,
     this.userAddress,
     this.pickUpDate,
     this.pickUpTime,
     this.pickUpPersonName,
     this.pickUpPersonSign,
     this.createdAt,
     this.updatedAt,
  });

  factory GetDeliveryUpdateDetails.fromJson(Map<String, dynamic> json) => GetDeliveryUpdateDetails(
    id: json["id"],
    userId: json["user_id"].toString(),
    orderId: json["order_id"].toString(),
    mainFestId: json["mainFestId"].toString(),
    courierName: json["courier_name"].toString(),
    totalShipments: json["total_shipments"].toString(),
    awbNumber: json["awb_number"].toString(),
    userName: json["user_name"].toString(),
    userPhone: json["user_phone"].toString(),
    userAddress: json["user_address"].toString(),
      contents: json['contents'].toString(),
    pickUpDate: json["pick_up_date"].toString(),
    pickUpTime: json["pick_up_time"].toString(),
    pickUpPersonName: json["pick_up_person_name"].toString(),
    pickUpPersonSign: json["pick_up_person_sign"].toString(),
    createdAt: DateTime.parse(json["created_at"]),
    updatedAt: DateTime.parse(json["updated_at"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "user_id": userId,
    "order_id": orderId,
    "mainFestId": mainFestId,
    "courier_name": courierName,
    "total_shipments": totalShipments,
    "awb_number": awbNumber,
    "user_name": userName,
    "user_phone": userPhone,
    "contents": contents,
    "user_address": userAddress,
    "pick_up_date": pickUpDate,
    "pick_up_time": pickUpTime,
    "pick_up_person_name": pickUpPersonName,
    "pick_up_person_sign": pickUpPersonSign,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
  };
}
