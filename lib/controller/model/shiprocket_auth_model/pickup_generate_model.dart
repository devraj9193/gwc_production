class PickupGenerateModel {
  int? status;
  int? errorCode;
  PickupGenerateModelData? data;

  PickupGenerateModel({
     this.status,
     this.errorCode,
     this.data,
  });

  factory PickupGenerateModel.fromJson(Map<String, dynamic> json) => PickupGenerateModel(
    status: json["status"],
    errorCode: json["errorCode"],
    data: PickupGenerateModelData.fromJson(json["data"]),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "errorCode": errorCode,
    "data": data?.toJson(),
  };
}




class PickupGenerateModelData {
  int? pickupStatus;
  Response? response;

  PickupGenerateModelData({
     this.pickupStatus,
     this.response,
  });

  factory PickupGenerateModelData.fromJson(Map<String, dynamic> json) => PickupGenerateModelData(
    pickupStatus: json["pickup_status"],
    response: Response.fromJson(json["response"]),
  );

  Map<String, dynamic> toJson() => {
    "pickup_status": pickupStatus,
    "response": response?.toJson(),
  };
}

class Response {
  String? pickupTokenNumber;
  String? pickupScheduledDate;
  String? status;
  PickupGeneratedDate? pickupGeneratedDate;
  String? data;

  Response({
     this.pickupTokenNumber,
     this.pickupScheduledDate,
     this.status,
     this.pickupGeneratedDate,
     this.data,
  });

  factory Response.fromJson(Map<String, dynamic> json) => Response(
    pickupTokenNumber: json["pickup_token_number"].toString(),
    pickupScheduledDate: json["pickup_scheduled_date"].toString(),
    status: json["status"].toString(),
    pickupGeneratedDate: PickupGeneratedDate.fromJson(json["pickup_generated_date"]),
    data: json["data"].toString(),
  );

  Map<String, dynamic> toJson() => {
    "pickup_token_number": pickupTokenNumber,
    "pickup_scheduled_date": pickupScheduledDate,
    "status": status,
    "pickup_generated_date": pickupGeneratedDate?.toJson(),
    "data": data,
  };
}

class PickupGeneratedDate {
  String? date;
  String? timezoneType;
  String? timezone;

  PickupGeneratedDate({
     this.date,
     this.timezoneType,
     this.timezone,
  });

  factory PickupGeneratedDate.fromJson(Map<String, dynamic> json) => PickupGeneratedDate(
    date: json["date"].toString(),
    timezoneType: json["timezone_type"].toString(),
    timezone: json["timezone"].toString(),
  );

  Map<String, dynamic> toJson() => {
    "date": date,
    "timezone_type": timezoneType,
    "timezone": timezone,
  };
}
