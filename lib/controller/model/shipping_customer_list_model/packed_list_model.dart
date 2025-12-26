import 'package:gwc_shipping_web/controller/model/shipping_customer_list_model/pending_list_model.dart';

import 'appointments_csDetails_model.dart';
import 'order_complete_model.dart';

class Approved {
  Approved({
    this.id,
    this.teamId,
    this.patientId,
    this.programId,
    this.assignedDate,
    this.uploadTime,
    this.status,
    this.userLabelId,
    this.isJain,
    this.isRepeat,
    this.isArchieved,
    this.createdAt,
    this.updatedAt,
    this.appointmentDate,
    this.appointmentTime,
    this.updateDate,
    this.updateTime,
    this.manifestUrl,
    this.labelUrl,
    this.isManifestSubmitted,
    this.patient,
    this.appointments,
    this.orders,
    this.csDetails,
  });

  int? id;
  String? teamId;
  String? patientId;
  String? programId;
  String? assignedDate;
  String? uploadTime;
  String? status;
  String? isJain;
  String? isRepeat;
  String? userLabelId;
  String? isArchieved;
  String? createdAt;
  String? updatedAt;
  String? appointmentDate;
  String? appointmentTime;
  String? updateDate;
  String? updateTime;
  String? manifestUrl;
  String? labelUrl;
  String? isManifestSubmitted;
  Patient? patient;
  List<Appointment>? appointments;
  List<Order>? orders;
  List<CsDetail>? csDetails;

  factory Approved.fromJson(Map<String, dynamic> json) => Approved(
        id: json["id"],
        teamId: json["team_id"].toString(),
        patientId: json["patient_id"].toString(),
        programId: json["program_id"].toString(),
        assignedDate: json["assigned_date"].toString(),
        uploadTime: json["upload_time"].toString(),
        status: json["status"].toString(),
        isJain: json['is_jain'].toString(),
        isRepeat: json['is_repeat'].toString(),
        userLabelId: json['user_label_id'].toString(),
        isArchieved: json["is_archieved"].toString(),
        createdAt: json["created_at"].toString(),
        updatedAt: json["updated_at"].toString(),
        appointmentDate: json["appointment_date"].toString(),
        appointmentTime: json["appointment_time"].toString(),
        updateDate: json["update_date"].toString(),
        updateTime: json["update_time"].toString(),
        manifestUrl: json["manifest_url"].toString(),
        labelUrl: json["label_url"].toString(),
        isManifestSubmitted: json['is_manifest_submitted'].toString(),
        patient: Patient.fromJson(json["patient"]),
        appointments: List<Appointment>.from(
            json["appointments"].map((x) => Appointment.fromJson(x))),
        orders: List<Order>.from(json["orders"].map((x) => Order.fromJson(x))),
        csDetails: List<CsDetail>.from(
            json["cs_details"].map((x) => CsDetail.fromJson(x))),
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
        "is_archieved": isArchieved,
        "created_at": createdAt,
        "updated_at": updatedAt,
        "appointment_date": appointmentDate,
        "appointment_time": appointmentTime,
        "update_date": updateDate,
        "update_time": updateTime,
        "manifest_url": manifestUrl,
        "label_url": labelUrl,
        'is_manifest_submitted': isManifestSubmitted,
        "patient": patient?.toJson(),
        "appointments":
            List<dynamic>.from(appointments!.map((x) => x.toJson())),
        "orders": List<dynamic>.from(orders!.map((x) => x.toJson())),
        "cs_details": List<dynamic>.from(csDetails!.map((x) => x.toJson())),
      };
}
