class SubmitCustomOrdersTempModel {
  bool? success;
  Data? data;
  String? message;

  SubmitCustomOrdersTempModel({this.success, this.data, this.message});

  SubmitCustomOrdersTempModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
    message = json['message'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    data['message'] = message;
    return data;
  }
}

class Data {
  int? status;
  Payload? payload;

  Data({
    this.status,
    this.payload,
  });

  Data.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    payload =
        json['payload'] != null ? Payload.fromJson(json['payload']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    if (payload != null) {
      data['payload'] = payload!.toJson();
    }
    return data;
  }
}

class Payload {
  int? shipmentId;
  String? courierName;
  String? labelUrl;

  Payload({
    this.shipmentId,
    this.courierName,
    this.labelUrl,
  });

  Payload.fromJson(Map<String, dynamic> json) {
    shipmentId = json['shipment_id'];
    courierName = json['courier_name'];
    labelUrl = json['label_url'];
  }

  Map<String, dynamic> toJson() {
    return {
      'shipment_id': shipmentId,
      'courier_name': courierName,
      'label_url': labelUrl,
    };
  }
}

class SubmitCustomOrdersTempPayload {
  final int? shipmentId;
  final String? labelUrl;
  final String? awbCode;
  final int? courierCompanyId;
  final String? courierName;

  SubmitCustomOrdersTempPayload({
    this.shipmentId,
    this.labelUrl,
    this.awbCode,
    this.courierCompanyId,
    this.courierName,
  });

  factory SubmitCustomOrdersTempPayload.fromJson(
      Map<String, dynamic> json,
      ) {
    return SubmitCustomOrdersTempPayload(
      shipmentId: _toInt(json['shipment_id']),
      labelUrl: json['label_url']?.toString(),
      awbCode: json['awb_code']?.toString(),
      courierCompanyId: _toInt(json['courier_company_id']),
      courierName: json['courier_name']?.toString(),
    );
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }
}

// class Payload {
//   // String? pickupLocationAdded;
//   // String? orderCreated;
//   // String? awbGenerated;
//   // String? labelGenerated;
//   // String? pickupGenerated;
//   // String? manifestGenerated;
//   // String? pickupScheduledDate;
//   // String? pickupBookedDate;
//   // String? orderId;
//   String? shipmentId;
//   // String? awbCode;
//   // String? courierCompanyId;
//   String? courierName;
//   // AssignedDateTime? assignedDateTime;
//   // String? appliedWeight;
//   // String? cod;
//   String? labelUrl;
//   // String? manifestUrl;
//   // String? routingCode;
//   // String? rtoRoutingCode;
//   // String? pickupTokenNumber;
//   // String? channelOrderId;
//
//   Payload({
//     // this.pickupLocationAdded,
//     // this.orderCreated,
//     // this.awbGenerated,
//     // this.labelGenerated,
//     // this.pickupGenerated,
//     // this.manifestGenerated,
//     // this.pickupScheduledDate,
//     // this.pickupBookedDate,
//     // this.orderId,
//     this.shipmentId,
//     // this.awbCode,
//     // this.courierCompanyId,
//     this.courierName,
//     // this.assignedDateTime,
//     // this.appliedWeight,
//     // this.cod,
//     this.labelUrl,
//     // this.manifestUrl,
//     // this.routingCode,
//     // this.rtoRoutingCode,
//     // this.pickupTokenNumber,
//     // this.channelOrderId,
//   });
//
//   Payload.fromJson(Map<String, dynamic> json) {
//     // pickupLocationAdded = json['pickup_location_added'].toString();
//     // orderCreated = json['order_created'].toString();
//     // awbGenerated = json['awb_generated'].toString();
//     // labelGenerated = json['label_generated'].toString();
//     // pickupGenerated = json['pickup_generated'].toString();
//     // manifestGenerated = json['manifest_generated'].toString();
//     // pickupScheduledDate = json['pickup_scheduled_date'].toString();
//     // pickupBookedDate = json['pickup_booked_date'].toString();
//     // orderId = json['order_id'].toString();
//     shipmentId = json['shipment_id'].toString();
//     // awbCode = json['awb_code'].toString();
//     // courierCompanyId = json['courier_company_id'].toString();
//     courierName = json['courier_name'].toString();
//     // assignedDateTime = json['assigned_date_time'] != null
//     //     ? AssignedDateTime.fromJson(json['assigned_date_time'])
//     //     : null;
//     // appliedWeight = json['applied_weight'].toString();
//     // cod = json['cod'].toString();
//     labelUrl = json['label_url'].toString();
//     // manifestUrl = json['manifest_url'].toString();
//     // routingCode = json['routing_code'].toString();
//     // rtoRoutingCode = json['rto_routing_code'].toString();
//     // pickupTokenNumber = json['pickup_token_number'].toString();
//     // channelOrderId = json['channel_order_id'].toString();
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     // data['pickup_location_added'] = pickupLocationAdded;
//     // data['order_created'] = orderCreated;
//     // data['awb_generated'] = awbGenerated;
//     // data['label_generated'] = labelGenerated;
//     // data['pickup_generated'] = pickupGenerated;
//     // data['manifest_generated'] = manifestGenerated;
//     // data['pickup_scheduled_date'] = pickupScheduledDate;
//     // data['pickup_booked_date'] = pickupBookedDate;
//     // data['order_id'] = orderId;
//     data['shipment_id'] = shipmentId;
//     // data['awb_code'] = awbCode;
//     // data['courier_company_id'] = courierCompanyId;
//     data['courier_name'] = courierName;
//     // if (assignedDateTime != null) {
//     //   data['assigned_date_time'] = assignedDateTime!.toJson();
//     // }
//     // data['applied_weight'] = appliedWeight;
//     // data['cod'] = cod;
//     // data['label_url'] = labelUrl;
//     // data['manifest_url'] = manifestUrl;
//     // data['routing_code'] = routingCode;
//     // data['rto_routing_code'] = rtoRoutingCode;
//     // data['pickup_token_number'] = pickupTokenNumber;
//     // data['channel_order_id'] = channelOrderId;
//     return data;
//   }
// }

class AssignedDateTime {
  String? date;
  String? timezoneType;
  String? timezone;

  AssignedDateTime({this.date, this.timezoneType, this.timezone});

  AssignedDateTime.fromJson(Map<String, dynamic> json) {
    date = json['date'].toString();
    timezoneType = json['timezone_type'].toString();
    timezone = json['timezone'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['date'] = date;
    data['timezone_type'] = timezoneType;
    data['timezone'] = timezone;
    return data;
  }
}
