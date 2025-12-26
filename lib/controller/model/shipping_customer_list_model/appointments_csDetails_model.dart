class CsDetail {
  int? patientId;
  String? finalDiagnosis;

  CsDetail({
     this.patientId,
     this.finalDiagnosis,
  });

  factory CsDetail.fromJson(Map<String, dynamic> json) => CsDetail(
        patientId: json["patient_id"],
        finalDiagnosis: json["final_diagnosis"].toString(),
      );

  Map<String, dynamic> toJson() => {
        "patient_id": patientId,
        "final_diagnosis": finalDiagnosis,
      };
}

class Appointment {
  Appointment({
    this.id,
    this.teamPatientId,
    this.date,
    this.slotStartTime,
    this.slotEndTime,
    this.type,
    this.status,
    this.zoomJoinUrl,
    this.zoomStartUrl,
    this.zoomId,
    this.zoomPassword,
    this.createdAt,
    this.updatedAt,
    this.appointmentDate,
    this.appointmentStartTime,
  });

  int? id;
  String? teamPatientId;
  String? date;
  String? slotStartTime;
  String? slotEndTime;
  String? type;
  String? status;
  String? zoomJoinUrl;
  String? zoomStartUrl;
  String? zoomId;
  String? zoomPassword;
  String? createdAt;
  String? updatedAt;
  String? appointmentDate;
  String? appointmentStartTime;

  factory Appointment.fromJson(Map<String, dynamic> json) => Appointment(
        id: json["id"],
        teamPatientId: json["team_patient_id"].toString(),
        date: json["date"].toString(),
        slotStartTime: json["slot_start_time"].toString(),
        slotEndTime: json["slot_end_time"].toString(),
        type: json["type"].toString(),
        status: json["status"].toString(),
        zoomJoinUrl: json["zoom_join_url"].toString(),
        zoomStartUrl: json["zoom_start_url"].toString(),
        zoomId: json["zoom_id"].toString(),
        zoomPassword: json["zoom_password"].toString(),
        createdAt: json["created_at"].toString(),
        updatedAt: json["updated_at"].toString(),
        appointmentDate: json["appointment_date"].toString(),
        appointmentStartTime: json["appointment_start_time"].toString(),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "team_patient_id": teamPatientId,
        "date": date,
        "slot_start_time": slotStartTime,
        "slot_end_time": slotEndTime,
        "type": type,
        "status": status,
        "zoom_join_url": zoomJoinUrl,
        "zoom_start_url": zoomStartUrl,
        "zoom_id": zoomId,
        "zoom_password": zoomPassword,
        "created_at": createdAt,
        "updated_at": updatedAt,
        "appointment_date": appointmentDate,
        "appointment_start_time": appointmentStartTime,
      };
}
