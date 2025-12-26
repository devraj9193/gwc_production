import 'pending_list_model.dart';

class Orders {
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
  String? etd;
  String? weight;
  String? dimension;
  String? status;
  String? readyToDispatch;
  String? packedBy;
  String? addedBy;
  String? createdAt;
  String? updatedAt;
  String? isManifestSubmitted;
  TeamPatients? teamPatients;

  Orders(
      {this.id,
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
      this.etd,
      this.weight,
      this.dimension,
      this.status,
      this.readyToDispatch,
      this.packedBy,
      this.addedBy,
      this.createdAt,
      this.updatedAt,
      this.isManifestSubmitted,
      this.teamPatients});

  Orders.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    teamPatientId = json['team_patient_id'].toString();
    orderId = json['order_id'].toString();
    shippingId = json['shipping_id'].toString();
    awbCode = json['awb_code'].toString();
    courierName = json['courier_name'].toString();
    courierCompanyId = json['courier_company_id'].toString();
    assignedDateTime = json['assigned_date_time'].toString();
    labelUrl = json['label_url'].toString();
    manifestUrl = json['manifest_url'].toString();
    pickupTokenNumber = json['pickup_token_number'].toString();
    routingCode = json['routing_code'].toString();
    pickupScheduledDate = json['pickup_scheduled_date'].toString();
    etd = json['etd'].toString();
    weight = json['weight'].toString();
    dimension = json['dimension'].toString();
    status = json['status'].toString();
    readyToDispatch = json['ready_to_dispatch'].toString();
    packedBy = json['packed_by'].toString();
    addedBy = json['added_by'].toString();
    createdAt = json['created_at'].toString();
    updatedAt = json['updated_at'].toString();
    isManifestSubmitted = json['is_manifest_submitted'].toString();
    teamPatients = json['team_patients'] != null
        ? TeamPatients.fromJson(json['team_patients'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['team_patient_id'] = teamPatientId;
    data['order_id'] = orderId;
    data['shipping_id'] = shippingId;
    data['awb_code'] = awbCode;
    data['courier_name'] = courierName;
    data['courier_company_id'] = courierCompanyId;
    data['assigned_date_time'] = assignedDateTime;
    data['label_url'] = labelUrl;
    data['manifest_url'] = manifestUrl;
    data['pickup_token_number'] = pickupTokenNumber;
    data['routing_code'] = routingCode;
    data['pickup_scheduled_date'] = pickupScheduledDate;
    data['etd'] = etd;
    data['weight'] = weight;
    data['dimension'] = dimension;
    data['status'] = status;
    data['ready_to_dispatch'] = readyToDispatch;
    data['packed_by'] = packedBy;
    data['added_by'] = addedBy;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['is_manifest_submitted'] = this.isManifestSubmitted;
    if (this.teamPatients != null) {
      data['team_patients'] = this.teamPatients!.toJson();
    }
    return data;
  }
}

class TeamPatients {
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
  String? appointmentDate;
  String? appointmentTime;
  String? updateDate;
  String? updateTime;
  String? manifestUrl;
  String? labelUrl;
  Patient? patient;
  List<CsDetails>? csDetails;
  List<Appointments>? appointments;

  TeamPatients(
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
      this.appointmentDate,
      this.appointmentTime,
      this.updateDate,
      this.updateTime,
      this.manifestUrl,
      this.labelUrl,
      this.patient,
      this.csDetails,
      this.appointments});

  TeamPatients.fromJson(Map<String, dynamic> json) {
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
    appointmentDate = json['appointment_date'].toString();
    appointmentTime = json['appointment_time'].toString();
    updateDate = json['update_date'].toString();
    updateTime = json['update_time'].toString();
    manifestUrl = json['manifest_url'].toString();
    labelUrl = json['label_url'].toString();
    patient =
        json['patient'] != null ? Patient.fromJson(json['patient']) : null;
    if (json['cs_details'] != null) {
      csDetails = <CsDetails>[];
      json['cs_details'].forEach((v) {
        csDetails!.add(CsDetails.fromJson(v));
      });
    }
    if (json['appointments'] != null) {
      appointments = <Appointments>[];
      json['appointments'].forEach((v) {
        appointments!.add(Appointments.fromJson(v));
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
    data['appointment_date'] = appointmentDate;
    data['appointment_time'] = appointmentTime;
    data['update_date'] = updateDate;
    data['update_time'] = updateTime;
    data['manifest_url'] = manifestUrl;
    data['label_url'] = labelUrl;
    if (patient != null) {
      data['patient'] = patient!.toJson();
    }
    if (csDetails != null) {
      data['cs_details'] = csDetails!.map((v) => v.toJson()).toList();
    }
    if (appointments != null) {
      data['appointments'] = appointments!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}
