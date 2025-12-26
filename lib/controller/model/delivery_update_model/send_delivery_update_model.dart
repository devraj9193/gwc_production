class SubmitDeliveryUpdateModel {
  int status;
  int errorCode;
  String message;

  SubmitDeliveryUpdateModel({
    required this.status,
    required this.errorCode,
    required this.message,
  });

  factory SubmitDeliveryUpdateModel.fromJson(Map<String, dynamic> json) => SubmitDeliveryUpdateModel(
    status: json["status"],
    errorCode: json["errorCode"],
    message: json["message"],
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "errorCode": errorCode,
    "message": message,
  };
}
