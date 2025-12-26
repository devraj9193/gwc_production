class SendPackedModel {
  int status;
  int errorCode;
  String message;

  SendPackedModel({
    required this.status,
    required this.errorCode,
    required this.message,
  });

  factory SendPackedModel.fromJson(Map<String, dynamic> json) => SendPackedModel(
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
