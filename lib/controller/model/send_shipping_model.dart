// To parse this JSON data, do
//
//     final sendShippingStatusModel = sendShippingStatusModelFromJson(jsonString);

import 'dart:convert';

SendShippingStatusModel sendShippingStatusModelFromJson(String str) => SendShippingStatusModel.fromJson(json.decode(str));

String sendShippingStatusModelToJson(SendShippingStatusModel data) => json.encode(data.toJson());

class SendShippingStatusModel {
  String? status;
  String? errorCode;
  String? data;
  String? message;

  SendShippingStatusModel({
     this.status,
     this.errorCode,
     this.data,
    this.message,
  });

  factory SendShippingStatusModel.fromJson(Map<String, dynamic> json) => SendShippingStatusModel(
    status: json["status"].toString(),
    errorCode: json["errorCode"].toString(),
    data: json["data"].toString(),
      message:json['message'].toString(),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "errorCode": errorCode,
    "data": data,
    'message':message,
  };
}
