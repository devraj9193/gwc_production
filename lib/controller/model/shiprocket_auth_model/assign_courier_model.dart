class AssignCourierModel {
  int? status;
  int? errorCode;
  AssignCourierModelData? data;

  AssignCourierModel({
     this.status,
     this.errorCode,
     this.data,
  });

  factory AssignCourierModel.fromJson(Map<String, dynamic> json) => AssignCourierModel(
    status: json["status"],
    errorCode: json["errorCode"],
    data: AssignCourierModelData.fromJson(json["data"]),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "errorCode": errorCode,
    "data": data?.toJson(),
  };
}

class AssignCourierModelData {
  String? awbAssignStatus;
  Response? response;
  String? noPickupPopup;
  String? quickPick;

  AssignCourierModelData({
     this.awbAssignStatus,
     this.response,
     this.noPickupPopup,
     this.quickPick,
  });

  factory AssignCourierModelData.fromJson(Map<String, dynamic> json) => AssignCourierModelData(
    awbAssignStatus: json["awb_assign_status"].toString(),
    response: Response.fromJson(json["response"]),
    noPickupPopup: json["no_pickup_popup"].toString(),
    quickPick: json["quick_pick"].toString(),
  );

  Map<String, dynamic> toJson() => {
    "awb_assign_status": awbAssignStatus,
    "response": response?.toJson(),
    "no_pickup_popup": noPickupPopup,
    "quick_pick": quickPick,
  };
}

class Response {
  Data? data;

  Response({
     this.data,
  });

  factory Response.fromJson(Map<String, dynamic> json) => Response(
    data: Data.fromJson(json["data"]),
  );

  Map<String, dynamic> toJson() => {
    "data": data?.toJson(),
  };
}

class Data {
  String? courierCompanyId;
  String? awbAssignError;
  String? awbCode;
  String? cod;
  String? orderId;
  String? shipmentId;
  String? awbCodeStatus;
  AssignedDateTime? assignedDateTime;
  String? appliedWeight;
  String? companyId;
  String? courierName;
  String? childCourierName;
  String? freightCharges;
  String? bluedartClusterCode;
  String? routingCode;
  String? rtoRoutingCode;
  String? invoiceNo;
  String? transporterId;
  String? transporterName;
  ShippedBy? shippedBy;

  Data({
     this.courierCompanyId,
    this.awbAssignError,
     this.awbCode,
     this.cod,
     this.orderId,
     this.shipmentId,
     this.awbCodeStatus,
     this.assignedDateTime,
     this.appliedWeight,
     this.companyId,
     this.courierName,
     this.childCourierName,
     this.freightCharges,
     this.bluedartClusterCode,
     this.routingCode,
     this.rtoRoutingCode,
     this.invoiceNo,
     this.transporterId,
     this.transporterName,
     this.shippedBy,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    courierCompanyId: json["courier_company_id"].toString(),
    awbAssignError: json['awb_assign_error'].toString(),
    awbCode: json["awb_code"].toString(),
    cod: json["cod"].toString(),
    orderId: json["order_id"].toString(),
    shipmentId: json["shipment_id"].toString(),
    awbCodeStatus: json["awb_code_status"].toString(),
    assignedDateTime: AssignedDateTime.fromJson(json["assigned_date_time"]),
    appliedWeight: json["applied_weight"].toString(),
    companyId: json["company_id"].toString(),
    courierName: json["courier_name"].toString(),
    childCourierName: json["child_courier_name"].toString(),
    freightCharges: json["freight_charges"].toString(),
    bluedartClusterCode: json["bluedart_cluster_code"].toString(),
    routingCode: json["routing_code"].toString(),
    rtoRoutingCode: json["rto_routing_code"].toString(),
    invoiceNo: json["invoice_no"].toString(),
    transporterId: json["transporter_id"].toString(),
    transporterName: json["transporter_name"].toString(),
    shippedBy: ShippedBy.fromJson(json["shipped_by"]),
  );

  Map<String, dynamic> toJson() => {
    "courier_company_id": courierCompanyId,
    'awb_assign_error':awbAssignError,
    "awb_code": awbCode,
    "cod": cod,
    "order_id": orderId,
    "shipment_id": shipmentId,
    "awb_code_status": awbCodeStatus,
    "assigned_date_time": assignedDateTime?.toJson(),
    "applied_weight": appliedWeight,
    "company_id": companyId,
    "courier_name": courierName,
    "child_courier_name": childCourierName,
    "freight_charges": freightCharges,
    "bluedart_cluster_code": bluedartClusterCode,
    "routing_code": routingCode,
    "rto_routing_code": rtoRoutingCode,
    "invoice_no": invoiceNo,
    "transporter_id": transporterId,
    "transporter_name": transporterName,
    "shipped_by": shippedBy?.toJson(),
  };
}

class AssignedDateTime {
  String? date;
  String? timezoneType;
  String? timezone;

  AssignedDateTime({
     this.date,
     this.timezoneType,
     this.timezone,
  });

  factory AssignedDateTime.fromJson(Map<String, dynamic> json) => AssignedDateTime(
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

class ShippedBy {
  String? shipperCompanyName;
  String? shipperAddress1;
  String? shipperAddress2;
  String? shipperCity;
  String? shipperState;
  String? shipperCountry;
  String? shipperPostcode;
  String? shipperFirstMileActivated;
  String? shipperPhone;
  String? lat;
  String? long;
  String? shipperEmail;
  ExtraInfo? extraInfo;
  String? rtoCompanyName;
  String? rtoAddress1;
  String? rtoAddress2;
  String? rtoCity;
  String? rtoState;
  String? rtoCountry;
  String? rtoPostcode;
  String? rtoPhone;
  String? rtoEmail;

  ShippedBy({
     this.shipperCompanyName,
     this.shipperAddress1,
     this.shipperAddress2,
     this.shipperCity,
     this.shipperState,
     this.shipperCountry,
     this.shipperPostcode,
     this.shipperFirstMileActivated,
     this.shipperPhone,
     this.lat,
     this.long,
     this.shipperEmail,
     this.extraInfo,
     this.rtoCompanyName,
     this.rtoAddress1,
     this.rtoAddress2,
     this.rtoCity,
     this.rtoState,
     this.rtoCountry,
     this.rtoPostcode,
     this.rtoPhone,
     this.rtoEmail,
  });

  factory ShippedBy.fromJson(Map<String, dynamic> json) => ShippedBy(
    shipperCompanyName: json["shipper_company_name"].toString(),
    shipperAddress1: json["shipper_address_1"].toString(),
    shipperAddress2: json["shipper_address_2"].toString(),
    shipperCity: json["shipper_city"].toString(),
    shipperState: json["shipper_state"].toString(),
    shipperCountry: json["shipper_country"].toString(),
    shipperPostcode: json["shipper_postcode"].toString(),
    shipperFirstMileActivated: json["shipper_first_mile_activated"].toString(),
    shipperPhone: json["shipper_phone"].toString(),
    lat: json["lat"].toString(),
    long: json["long"].toString(),
    shipperEmail: json["shipper_email"].toString(),
    extraInfo: ExtraInfo.fromJson(json["extra_info"]),
    rtoCompanyName: json["rto_company_name"].toString(),
    rtoAddress1: json["rto_address_1"].toString(),
    rtoAddress2: json["rto_address_2"].toString(),
    rtoCity: json["rto_city"].toString(),
    rtoState: json["rto_state"].toString(),
    rtoCountry: json["rto_country"].toString(),
    rtoPostcode: json["rto_postcode"].toString(),
    rtoPhone: json["rto_phone"].toString(),
    rtoEmail: json["rto_email"].toString(),
  );

  Map<String, dynamic> toJson() => {
    "shipper_company_name": shipperCompanyName,
    "shipper_address_1": shipperAddress1,
    "shipper_address_2": shipperAddress2,
    "shipper_city": shipperCity,
    "shipper_state": shipperState,
    "shipper_country": shipperCountry,
    "shipper_postcode": shipperPostcode,
    "shipper_first_mile_activated": shipperFirstMileActivated,
    "shipper_phone": shipperPhone,
    "lat": lat,
    "long": long,
    "shipper_email": shipperEmail,
    "extra_info": extraInfo?.toJson(),
    "rto_company_name": rtoCompanyName,
    "rto_address_1": rtoAddress1,
    "rto_address_2": rtoAddress2,
    "rto_city": rtoCity,
    "rto_state": rtoState,
    "rto_country": rtoCountry,
    "rto_postcode": rtoPostcode,
    "rto_phone": rtoPhone,
    "rto_email": rtoEmail,
  };
}

class ExtraInfo {
  String? source;
  String? delhiveryAirAdvantageClientwareId;
  String? delhiverySurfaceAdvantageClientwareId;

  ExtraInfo({
     this.source,
     this.delhiveryAirAdvantageClientwareId,
     this.delhiverySurfaceAdvantageClientwareId,
  });

  factory ExtraInfo.fromJson(Map<String, dynamic> json) => ExtraInfo(
    source: json["source"].toString(),
    delhiveryAirAdvantageClientwareId: json["delhivery_air_advantage_clientware_id"].toString(),
    delhiverySurfaceAdvantageClientwareId: json["delhivery_surface_advantage_clientware_id"].toString(),
  );

  Map<String, dynamic> toJson() => {
    "source": source,
    "delhivery_air_advantage_clientware_id": delhiveryAirAdvantageClientwareId,
    "delhivery_surface_advantage_clientware_id": delhiverySurfaceAdvantageClientwareId,
  };
}
