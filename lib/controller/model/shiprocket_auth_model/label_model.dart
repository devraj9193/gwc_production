class LabelModel {
  int? status;
  int? errorCode;
  Data? data;

  LabelModel({
     this.status,
     this.errorCode,
     this.data,
  });

  factory LabelModel.fromJson(Map<String, dynamic> json) => LabelModel(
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
  int? labelCreated;
  String? labelUrl;
  String? response;

  Data({
     this.labelCreated,
     this.labelUrl,
     this.response,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    labelCreated: json["label_created"],
    labelUrl: json["label_url"].toString(),
    response: json["response"].toString(),
  );

  Map<String, dynamic> toJson() => {
    "label_created": labelCreated,
    "label_url": labelUrl,
    "response": response,
  };
}
