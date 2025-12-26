import 'package:gwc_shipping_web/controller/model/shipping_customer_list_model/pending_list_model.dart';

import 'appointments_csDetails_model.dart';

class Order {
  Order({
    this.id,
    this.teamPatientId,
    this.orderId,
    this.shippingId,
    this.awbCode,
    this.courierName,
    this.courierCompanyId,
    this.assignedDateTime,
    this.labelUrl,
    this.manifestUrl,
    this.pickupTokenNumber,
    this.routingCode,
    this.pickupScheduledDate,
    this.readyToDispatch,
    this.status,
    this.isManifestSubmitted,
    this.addedBy,
    this.createdAt,
    this.updatedAt,
    this.teamPatients,
  });

  int? id;
  String? teamPatientId;
  String? orderId;
  String? shippingId;
  String? awbCode;
  String? courierName;
  String? courierCompanyId;
  String? assignedDateTime;
  String? labelUrl;
  String? manifestUrl;
  String? pickupTokenNumber;
  String? routingCode;
  String? pickupScheduledDate;
  String? readyToDispatch;
  String? status;
  String? isManifestSubmitted;
  String? addedBy;
  String? createdAt;
  String? updatedAt;
  TeamPatients? teamPatients;

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        id: json["id"],
        teamPatientId: json["team_patient_id"].toString(),
        orderId: json["order_id"].toString(),
        shippingId: json["shipping_id"].toString(),
        awbCode: json["awb_code"].toString(),
        courierName: json["courier_name"].toString(),
        courierCompanyId: json["courier_company_id"].toString(),
        assignedDateTime: json["assigned_date_time"].toString(),
        labelUrl: json["label_url"].toString(),
        manifestUrl: json["manifest_url"].toString(),
        pickupTokenNumber: json["pickup_token_number"].toString(),
        routingCode: json["routing_code"].toString(),
        pickupScheduledDate: json["pickup_scheduled_date"].toString(),
        readyToDispatch: json['ready_to_dispatch'].toString(),
        status: json["status"].toString(),
        isManifestSubmitted: json['is_manifest_submitted'].toString(),
        addedBy: json["added_by"].toString(),
        createdAt: json["created_at"].toString(),
        updatedAt: json["updated_at"].toString(),
        teamPatients: json['team_patients'] != null
            ? TeamPatients.fromJson(json['team_patients'])
            : null,
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "team_patient_id": teamPatientId,
        "order_id": orderId,
        "shipping_id": shippingId,
        "awb_code": awbCode,
        "courier_name": courierName,
        "courier_company_id": courierCompanyId,
        "assigned_date_time": assignedDateTime,
        "label_url": labelUrl,
        "manifest_url": manifestUrl,
        "pickup_token_number": pickupTokenNumber,
        "routing_code": routingCode,
        'ready_to_dispatch': readyToDispatch,
        'is_manifest_submitted': isManifestSubmitted,
        "pickup_scheduled_date": pickupScheduledDate,
        "status": status,
        "added_by": addedBy,
        "created_at": createdAt,
        "updated_at": updatedAt,
        "team_patients": teamPatients?.toJson(),
      };
}

class TeamPatients {
  int? id;
  int? teamId;
  int? patientId;
  String? programId;
  String? assignedDate;
  String? uploadTime;
  String? status;
  String? isJain;
  String? isRepeat;
  String? userLabelId;
  String? initialTeam;
  int? isArchieved;
  String? createdAt;
  String? updatedAt;
  String? appointmentDate;
  String? appointmentTime;
  String? updateDate;
  String? updateTime;
  String? manifestUrl;
  String? labelUrl;
  Patient? patient;
  List<CsDetail>? csDetails;
  List<Appointment>? appointments;

  TeamPatients({
    this.id,
    this.teamId,
    this.patientId,
    this.programId,
    this.assignedDate,
    this.uploadTime,
    this.status,
    this.isJain,
    this.isRepeat,
    this.userLabelId,
    this.initialTeam,
    this.isArchieved,
    this.createdAt,
    this.updatedAt,
    this.appointmentDate,
    this.appointmentTime,
    this.updateDate,
    this.updateTime,
    this.manifestUrl,
    this.labelUrl,
    this.patient,
    this.csDetails,
    this.appointments,
  });

  factory TeamPatients.fromJson(Map<String, dynamic> json) => TeamPatients(
        id: json["id"],
        teamId: json["team_id"],
        patientId: json["patient_id"],
        programId: json["program_id"].toString(),
        assignedDate: json["assigned_date"].toString(),
        uploadTime: json["upload_time"].toString(),
        status: json["status"].toString(),
        isJain: json['is_jain'].toString(),
        isRepeat: json['is_repeat'].toString(),
        userLabelId: json['user_label_id'].toString(),
        initialTeam: json["initial_team"].toString(),
        isArchieved: json["is_archieved"],
        createdAt: json["created_at"].toString(),
        updatedAt: json["updated_at"].toString(),
        appointmentDate: json["appointment_date"].toString(),
        appointmentTime: json["appointment_time"].toString(),
        updateDate: json["update_date"].toString(),
        updateTime: json["update_time"].toString(),
        manifestUrl: json["manifest_url"].toString(),
        labelUrl: json["label_url"].toString(),
        patient: Patient.fromJson(json["patient"]),
        csDetails: List<CsDetail>.from(
            json["cs_details"].map((x) => CsDetail.fromJson(x))),
        appointments: List<Appointment>.from(
            json["appointments"].map((x) => Appointment.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "team_id": teamId,
        "patient_id": patientId,
        "program_id": programId,
        "assigned_date": assignedDate,
        "upload_time": uploadTime,
        "status": status,
        'is_jain': isJain,
        'is_repeat': isRepeat,
        'user_label_id': userLabelId,
        "initial_team": initialTeam,
        "is_archieved": isArchieved,
        "created_at": createdAt,
        "updated_at": updatedAt,
        "appointment_date": appointmentDate,
        "appointment_time": appointmentTime,
        "update_date": updateDate,
        "update_time": updateTime,
        "manifest_url": manifestUrl,
        "label_url": labelUrl,
        "patient": patient?.toJson(),
        "cs_details": List<dynamic>.from(csDetails!.map((x) => x.toJson())),
        "appointments":
            List<dynamic>.from(appointments!.map((x) => x.toJson())),
      };
}
