import 'orders_completed_model.dart';
import 'pending_list_model.dart';

class Delivered {
  int? id;
  String? teamId;
  String? patientId;
  String? repeatPatientId;
  String? programId;
  String? assignedDate;
  String? uploadTime;
  String? status;
  String? diagnosis;
  String? diagnosisJson;
  String? mealPlanRejectReason;
  String? userLabelId;
  String? onHold;
  String? onHoldReason;
  String? isJain;
  String? isNight;
  String? isRepeat;
  String? isForiegn;
  String? isTransferred;
  String? approachType;
  String? isReConsult;
  String? repeatDriveLink;
  String? isOffline;
  String? traineeEnabled;
  String? traineeDoctorId;
  String? initialTeam;
  String? isArchieved;
  String? createdAt;
  String? updatedAt;
  String? isManifestSubmitted;
  String? appointmentDate;
  String? appointmentTime;
  String? updateDate;
  String? updateTime;
  String? manifestUrl;
  String? labelUrl;
  Patient? patient;
  List<Appointments>? appointments;
  List<Orders>? orders;
  List<CsDetails>? csDetails;

  Delivered(
      {this.id,
        this.teamId,
        this.patientId,
        this.repeatPatientId,
        this.programId,
        this.assignedDate,
        this.uploadTime,
        this.status,
        this.diagnosis,
        this.diagnosisJson,
        this.mealPlanRejectReason,
        this.userLabelId,
        this.onHold,
        this.onHoldReason,
        this.isJain,
        this.isNight,
        this.isRepeat,
        this.isForiegn,
        this.isTransferred,
        this.approachType,
        this.isReConsult,
        this.repeatDriveLink,
        this.isOffline,
        this.traineeEnabled,
        this.traineeDoctorId,
        this.initialTeam,
        this.isArchieved,
        this.createdAt,
        this.updatedAt,
        this.isManifestSubmitted,
        this.appointmentDate,
        this.appointmentTime,
        this.updateDate,
        this.updateTime,
        this.manifestUrl,
        this.labelUrl,
        this.patient,
        this.appointments,
        this.orders,
        this.csDetails});

  Delivered.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    teamId = json['team_id'].toString();
    patientId = json['patient_id'].toString();
    repeatPatientId = json['repeat_patient_id'].toString();
    programId = json['program_id'].toString();
    assignedDate = json['assigned_date'].toString();
    uploadTime = json['upload_time'].toString();
    status = json['status'].toString();
    diagnosis = json['diagnosis'].toString();
    diagnosisJson = json['diagnosis_json'].toString();
    mealPlanRejectReason = json['meal_plan_reject_reason'].toString();
    userLabelId = json['user_label_id'].toString();
    onHold = json['on_hold'].toString();
    onHoldReason = json['on_hold_reason'].toString();
    isJain = json['is_jain'].toString();
    isNight = json['is_night'].toString();
    isRepeat = json['is_repeat'].toString();
    isForiegn = json['is_foriegn'].toString();
    isTransferred = json['is_transferred'].toString();
    approachType = json['approach_type'].toString();
    isReConsult = json['is_re_consult'].toString();
    repeatDriveLink = json['repeat_drive_link'].toString();
    isOffline = json['is_offline'].toString();
    traineeEnabled = json['trainee_enabled'].toString();
    traineeDoctorId = json['trainee_doctor_id'].toString();
    initialTeam = json['initial_team'].toString();
    isArchieved = json['is_archieved'].toString();
    createdAt = json['created_at'].toString();
    updatedAt = json['updated_at'].toString();
    isManifestSubmitted = json['is_manifest_submitted'].toString();
    appointmentDate = json['appointment_date'].toString();
    appointmentTime = json['appointment_time'].toString();
    updateDate = json['update_date'].toString();
    updateTime = json['update_time'].toString();
    manifestUrl = json['manifest_url'].toString();
    labelUrl = json['label_url'].toString();
    patient =
    json['patient'] != null ? Patient.fromJson(json['patient']) : null;
    if (json['appointments'] != null) {
      appointments = <Appointments>[];
      json['appointments'].forEach((v) {
        appointments!.add(Appointments.fromJson(v));
      });
    }
    if (json['orders'] != null) {
      orders = <Orders>[];
      json['orders'].forEach((v) {
        orders!.add(Orders.fromJson(v));
      });
    }
    if (json['cs_details'] != null) {
      csDetails = <CsDetails>[];
      json['cs_details'].forEach((v) {
        csDetails!.add(CsDetails.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['team_id'] = teamId;
    data['patient_id'] = patientId;
    data['repeat_patient_id'] = repeatPatientId;
    data['program_id'] = programId;
    data['assigned_date'] = assignedDate;
    data['upload_time'] = uploadTime;
    data['status'] = status;
    data['diagnosis'] = diagnosis;
    data['diagnosis_json'] = diagnosisJson;
    data['meal_plan_reject_reason'] = mealPlanRejectReason;
    data['user_label_id'] = userLabelId;
    data['on_hold'] = onHold;
    data['on_hold_reason'] = onHoldReason;
    data['is_jain'] = isJain;
    data['is_night'] = isNight;
    data['is_repeat'] = isRepeat;
    data['is_foriegn'] = isForiegn;
    data['is_transferred'] = isTransferred;
    data['approach_type'] = approachType;
    data['is_re_consult'] = isReConsult;
    data['repeat_drive_link'] = repeatDriveLink;
    data['is_offline'] = isOffline;
    data['trainee_enabled'] = traineeEnabled;
    data['trainee_doctor_id'] = traineeDoctorId;
    data['initial_team'] = initialTeam;
    data['is_archieved'] = isArchieved;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['is_manifest_submitted'] = isManifestSubmitted;
    data['appointment_date'] = appointmentDate;
    data['appointment_time'] = appointmentTime;
    data['update_date'] = updateDate;
    data['update_time'] = updateTime;
    data['manifest_url'] = manifestUrl;
    data['label_url'] = labelUrl;
    if (patient != null) {
      data['patient'] = patient!.toJson();
    }
    if (appointments != null) {
      data['appointments'] = appointments!.map((v) => v.toJson()).toList();
    }
    if (orders != null) {
      data['orders'] = orders!.map((v) => v.toJson()).toList();
    }
    if (csDetails != null) {
      data['cs_details'] = csDetails!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}
