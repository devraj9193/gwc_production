class SubmitUploadFilesModel {
  String status;
  String errorCode;
  String errorMsg;

  SubmitUploadFilesModel({
    required this.status,
    required this.errorCode,
    required this.errorMsg,
  });

  factory SubmitUploadFilesModel.fromJson(Map<String, dynamic> json) => SubmitUploadFilesModel(
    status: json["status"].toString(),
    errorCode: json["errorCode"].toString(),
    errorMsg: json["errorMsg"].toString(),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "errorCode": errorCode,
    "errorMsg": errorMsg,
  };
}
