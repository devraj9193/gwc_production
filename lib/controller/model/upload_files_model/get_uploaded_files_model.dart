class GetUploadedFilesModel {
  int? status;
  int? errorCode;
  String? key;
  List<UploadedFiles>? data;

  GetUploadedFilesModel({
     this.status,
     this.errorCode,
     this.key,
     this.data,
  });

  factory GetUploadedFilesModel.fromJson(Map<String, dynamic> json) => GetUploadedFilesModel(
    status: json["status"],
    errorCode: json["errorCode"],
    key: json["key"].toString(),
    data: List<UploadedFiles>.from(json["data"].map((x) => UploadedFiles.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "errorCode": errorCode,
    "key": key,
    "data": List<dynamic>.from(data!.map((x) => x.toJson())),
  };
}

class UploadedFiles {
  int? id;
  int? teamPatientId;
  String? orderId;
  String? type;
  String? photo;
  String? addedBy;
  String? createdAt;
  String? updatedAt;

  UploadedFiles({
     this.id,
     this.teamPatientId,
     this.orderId,
     this.type,
     this.photo,
     this.addedBy,
     this.createdAt,
     this.updatedAt,
  });

  factory UploadedFiles.fromJson(Map<String, dynamic> json) => UploadedFiles(
    id: json["id"],
    teamPatientId: json["team_patient_id"],
    orderId: json["order_id"].toString(),
    type: json["type"].toString(),
    photo: json["photo"].toString(),
    addedBy: json["added_by"].toString(),
    createdAt: json["created_at"].toString(),
    updatedAt: json["updated_at"].toString(),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "team_patient_id": teamPatientId,
    "order_id": orderId,
    "type": type,
    "photo": photo,
    "added_by": addedBy,
    "created_at": createdAt,
    "updated_at": updatedAt,
  };
}
