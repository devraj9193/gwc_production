class GetOtherPackedModel {
  int? status;
  int? errorCode;
  GetOtherPacked? data;

  GetOtherPackedModel({
     this.status,
     this.errorCode,
     this.data,
  });

  factory GetOtherPackedModel.fromJson(Map<String, dynamic> json) => GetOtherPackedModel(
    status: json["status"],
    errorCode: json["errorCode"],
    data: GetOtherPacked.fromJson(json["data"]),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "errorCode": errorCode,
    "data": data?.toJson(),
  };
}

class GetOtherPacked {
  String? id;
  String? teamPatientId;
  String? label;
  String? wLetter;
  String? glassBottle;
  String? beforeImage;
  String? outerBox;
  String? bubbleWrap;
  String? accurateLabel;
  String? afterImage;
  String? createdAt;
  String? updatedAt;

  GetOtherPacked({
     this.id,
     this.teamPatientId,
     this.label,
     this.wLetter,
     this.glassBottle,
     this.beforeImage,
     this.outerBox,
     this.bubbleWrap,
     this.accurateLabel,
     this.afterImage,
     this.createdAt,
     this.updatedAt,
  });

  factory GetOtherPacked.fromJson(Map<String, dynamic> json) => GetOtherPacked(
    id: json["id"].toString(),
    teamPatientId: json["team_patient_id"].toString(),
    label: json["label"].toString(),
    wLetter: json["w_letter"].toString(),
    glassBottle: json["glass_bottle"].toString(),
    beforeImage: json["before_image"].toString(),
    outerBox: json["outer_box"].toString(),
    bubbleWrap: json["bubble_wrap"].toString(),
    accurateLabel: json["accurate_label"].toString(),
    afterImage: json["after_image"].toString(),
    createdAt: json["created_at"].toString(),
    updatedAt: json["updated_at"].toString(),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "team_patient_id": teamPatientId,
    "label": label,
    "w_letter": wLetter,
    "glass_bottle": glassBottle,
    "before_image": beforeImage,
    "outer_box": outerBox,
    "bubble_wrap": bubbleWrap,
    "accurate_label": accurateLabel,
    "after_image": afterImage,
    "created_at": createdAt,
    "updated_at": updatedAt,
  };
}
