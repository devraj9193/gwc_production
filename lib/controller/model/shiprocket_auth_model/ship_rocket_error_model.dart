class ShipRocketErrorModel {
  String? message;
  String? statusCode;

  ShipRocketErrorModel({
     this.message,
     this.statusCode,
  });

  factory ShipRocketErrorModel.fromJson(Map<String, dynamic> json) => ShipRocketErrorModel(
    message: json["message"].toString(),
    statusCode: json["status_code"].toString(),
  );

  Map<String, dynamic> toJson() => {
    "message": message,
    "status_code": statusCode,
  };
}
