class Pending {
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
  List<CsDetails>? csDetails;

  Pending(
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
        this.csDetails});

  Pending.fromJson(Map<String, dynamic> json) {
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
    if (csDetails != null) {
      data['cs_details'] = csDetails!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Patient {
  int? id;
  String? userId;
  String? maritalStatus;
  String? address2;
  String? city;
  String? state;
  String? country;
  String? weight;
  String? bMI;
  String? bMR;
  String? status;
  String? shippingDeliveryDate;
  String? rejectedReason;
  String? notes;
  String? isNoteRead;
  String? ticketId;
  String? prepMealNote;
  String? detoxMealNote;
  String? healingMealNote;
  String? nourishMealNote;
  String? doctorAnalysis;
  String? doctorVataAnalysisContent;
  String? doctorPittaAnalysisContent;
  String? doctorKaphaAnalysisContent;
  String? doctorAgniAnalysisContent;
  String? doctorAmaAnalysisContent;
  String? doctorReasonAnalysisContent;
  String? managerAnalysis;
  String? managerVataAnalysisContent;
  String? managerPittaAnalysisContent;
  String? managerKaphaAnalysisContent;
  String? managerAgniAnalysisContent;
  String? managerAmaAnalysisContent;
  String? managerReasonAnalysisContent;
  String? doctorConclusion;
  String? summaryReportUrl;
  String? isArchieved;
  String? createdAt;
  String? updatedAt;
  User? user;

  Patient(
      {this.id,
        this.userId,
        this.maritalStatus,
        this.address2,
        this.city,
        this.state,
        this.country,
        this.weight,
        this.bMI,
        this.bMR,
        this.status,
        this.shippingDeliveryDate,
        this.rejectedReason,
        this.notes,
        this.isNoteRead,
        this.ticketId,
        this.prepMealNote,
        this.detoxMealNote,
        this.healingMealNote,
        this.nourishMealNote,
        this.doctorAnalysis,
        this.doctorVataAnalysisContent,
        this.doctorPittaAnalysisContent,
        this.doctorKaphaAnalysisContent,
        this.doctorAgniAnalysisContent,
        this.doctorAmaAnalysisContent,
        this.doctorReasonAnalysisContent,
        this.managerAnalysis,
        this.managerVataAnalysisContent,
        this.managerPittaAnalysisContent,
        this.managerKaphaAnalysisContent,
        this.managerAgniAnalysisContent,
        this.managerAmaAnalysisContent,
        this.managerReasonAnalysisContent,
        this.doctorConclusion,
        this.summaryReportUrl,
        this.isArchieved,
        this.createdAt,
        this.updatedAt,
        this.user});

  Patient.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['user_id'].toString();
    maritalStatus = json['marital_status'].toString();
    address2 = json['address2'].toString();
    city = json['city'].toString();
    state = json['state'].toString();
    country = json['country'].toString();
    weight = json['weight'].toString();
    bMI = json['BMI'].toString();
    bMR = json['BMR'].toString();
    status = json['status'].toString();
    shippingDeliveryDate = json['shipping_delivery_date'].toString();
    rejectedReason = json['rejected_reason'].toString();
    notes = json['notes'].toString();
    isNoteRead = json['is_note_read'].toString();
    ticketId = json['ticket_id'].toString();
    prepMealNote = json['prep_meal_note'].toString();
    detoxMealNote = json['detox_meal_note'].toString();
    healingMealNote = json['healing_meal_note'].toString();
    nourishMealNote = json['nourish_meal_note'].toString();
    doctorAnalysis = json['doctor_analysis'].toString();
    doctorVataAnalysisContent = json['doctor_vata_analysis_content'].toString();
    doctorPittaAnalysisContent = json['doctor_pitta_analysis_content'].toString();
    doctorKaphaAnalysisContent = json['doctor_kapha_analysis_content'].toString();
    doctorAgniAnalysisContent = json['doctor_agni_analysis_content'].toString();
    doctorAmaAnalysisContent = json['doctor_ama_analysis_content'].toString();
    doctorReasonAnalysisContent = json['doctor_reason_analysis_content'].toString();
    managerAnalysis = json['manager_analysis'].toString();
    managerVataAnalysisContent = json['manager_vata_analysis_content'].toString();
    managerPittaAnalysisContent = json['manager_pitta_analysis_content'].toString();
    managerKaphaAnalysisContent = json['manager_kapha_analysis_content'].toString();
    managerAgniAnalysisContent = json['manager_agni_analysis_content'].toString();
    managerAmaAnalysisContent = json['manager_ama_analysis_content'].toString();
    managerReasonAnalysisContent = json['manager_reason_analysis_content'].toString();
    doctorConclusion = json['doctor_conclusion'].toString();
    summaryReportUrl = json['summary_report_url'].toString();
    isArchieved = json['is_archieved'].toString();
    createdAt = json['created_at'].toString();
    updatedAt = json['updated_at'].toString();
    user = json['user'] != null ? User.fromJson(json['user']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['user_id'] = userId;
    data['marital_status'] = maritalStatus;
    data['address2'] = address2;
    data['city'] = city;
    data['state'] = state;
    data['country'] = country;
    data['weight'] = weight;
    data['BMI'] = bMI;
    data['BMR'] = bMR;
    data['status'] = status;
    data['shipping_delivery_date'] = shippingDeliveryDate;
    data['rejected_reason'] = rejectedReason;
    data['notes'] = notes;
    data['is_note_read'] = isNoteRead;
    data['ticket_id'] = ticketId;
    data['prep_meal_note'] = prepMealNote;
    data['detox_meal_note'] = detoxMealNote;
    data['healing_meal_note'] = healingMealNote;
    data['nourish_meal_note'] = nourishMealNote;
    data['doctor_analysis'] = doctorAnalysis;
    data['doctor_vata_analysis_content'] = doctorVataAnalysisContent;
    data['doctor_pitta_analysis_content'] = doctorPittaAnalysisContent;
    data['doctor_kapha_analysis_content'] = doctorKaphaAnalysisContent;
    data['doctor_agni_analysis_content'] = doctorAgniAnalysisContent;
    data['doctor_ama_analysis_content'] = doctorAmaAnalysisContent;
    data['doctor_reason_analysis_content'] = doctorReasonAnalysisContent;
    data['manager_analysis'] = managerAnalysis;
    data['manager_vata_analysis_content'] = managerVataAnalysisContent;
    data['manager_pitta_analysis_content'] = managerPittaAnalysisContent;
    data['manager_kapha_analysis_content'] = managerKaphaAnalysisContent;
    data['manager_agni_analysis_content'] = managerAgniAnalysisContent;
    data['manager_ama_analysis_content'] = managerAmaAnalysisContent;
    data['manager_reason_analysis_content'] = managerReasonAnalysisContent;
    data['doctor_conclusion'] = doctorConclusion;
    data['summary_report_url'] = summaryReportUrl;
    data['is_archieved'] = isArchieved;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    if (user != null) {
      data['user'] = user!.toJson();
    }
    return data;
  }
}

class User {
  int? id;
  String? roleId;
  String? name;
  String? fname;
  String? lname;
  String? email;
  String? emailVerifiedAt;
  String? countryCode;
  String? phone;
  String? phone2;
  String? gender;
  String? profession;
  String? profile;
  String? address;
  String? otp;
  String? passOtp;
  String? deviceToken;
  String? webDeviceToken;
  String? deviceType;
  String? deviceId;
  String? age;
  String? kaleyraUserId;
  String? chatId;
  String? loginUsername;
  String? pincode;
  String? isDoctorAdmin;
  String? isTrainee;
  String? underAdminDoctor;
  String? successUserId;
  String? cetUserId;
  String? cetCompleted;
  String? uvUserId;
  String? isActive;
  String? addedBy;
  String? latitude;
  String? longitude;
  String? createdAt;
  String? updatedAt;
  String? signupDate;

  User(
      {this.id,
        this.roleId,
        this.name,
        this.fname,
        this.lname,
        this.email,
        this.emailVerifiedAt,
        this.countryCode,
        this.phone,
        this.phone2,
        this.gender,
        this.profession,
        this.profile,
        this.address,
        this.otp,
        this.passOtp,
        this.deviceToken,
        this.webDeviceToken,
        this.deviceType,
        this.deviceId,
        this.age,
        this.kaleyraUserId,
        this.chatId,
        this.loginUsername,
        this.pincode,
        this.isDoctorAdmin,
        this.isTrainee,
        this.underAdminDoctor,
        this.successUserId,
        this.cetUserId,
        this.cetCompleted,
        this.uvUserId,
        this.isActive,
        this.addedBy,
        this.latitude,
        this.longitude,
        this.createdAt,
        this.updatedAt,
        this.signupDate});

  User.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    roleId = json['role_id'].toString();
    name = json['name'].toString();
    fname = json['fname'].toString();
    lname = json['lname'].toString();
    email = json['email'].toString();
    emailVerifiedAt = json['email_verified_at'].toString();
    countryCode = json['country_code'].toString();
    phone = json['phone'].toString();
    phone2 = json['phone2'].toString();
    gender = json['gender'].toString();
    profession = json['profession'].toString();
    profile = json['profile'].toString();
    address = json['address'].toString();
    otp = json['otp'].toString();
    passOtp = json['pass_otp'].toString();
    deviceToken = json['device_token'].toString();
    webDeviceToken = json['web_device_token'].toString();
    deviceType = json['device_type'].toString();
    deviceId = json['device_id'].toString();
    age = json['age'].toString();
    kaleyraUserId = json['kaleyra_user_id'].toString();
    chatId = json['chat_id'].toString();
    loginUsername = json['login_username'].toString();
    pincode = json['pincode'].toString();
    isDoctorAdmin = json['is_doctor_admin'].toString();
    isTrainee = json['is_trainee'].toString();
    underAdminDoctor = json['under_admin_doctor'].toString();
    successUserId = json['success_user_id'].toString();
    cetUserId = json['cet_user_id'].toString();
    cetCompleted = json['cet_completed'].toString();
    uvUserId = json['uv_user_id'].toString();
    isActive = json['is_active'].toString();
    addedBy = json['added_by'].toString();
    latitude = json['latitude'].toString();
    longitude = json['longitude'].toString();
    createdAt = json['created_at'].toString();
    updatedAt = json['updated_at'].toString();
    signupDate = json['signup_date'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['role_id'] = roleId;
    data['name'] = name;
    data['fname'] = fname;
    data['lname'] = lname;
    data['email'] = email;
    data['email_verified_at'] = emailVerifiedAt;
    data['country_code'] = countryCode;
    data['phone'] = phone;
    data['phone2'] = phone2;
    data['gender'] = gender;
    data['profession'] = profession;
    data['profile'] = profile;
    data['address'] = address;
    data['otp'] = otp;
    data['pass_otp'] = passOtp;
    data['device_token'] = deviceToken;
    data['web_device_token'] = webDeviceToken;
    data['device_type'] = deviceType;
    data['device_id'] = deviceId;
    data['age'] = age;
    data['kaleyra_user_id'] = kaleyraUserId;
    data['chat_id'] = chatId;
    data['login_username'] = loginUsername;
    data['pincode'] = pincode;
    data['is_doctor_admin'] = isDoctorAdmin;
    data['is_trainee'] = isTrainee;
    data['under_admin_doctor'] = underAdminDoctor;
    data['success_user_id'] = successUserId;
    data['cet_user_id'] = cetUserId;
    data['cet_completed'] = cetCompleted;
    data['uv_user_id'] = uvUserId;
    data['is_active'] = isActive;
    data['added_by'] = addedBy;
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['signup_date'] = signupDate;
    return data;
  }
}

class Appointments {
  int? id;
  String? teamPatientId;
  String? date;
  String? slotStartTime;
  String? slotEndTime;
  String? type;
  String? status;
  String? kaleyraUserUrl;
  String? kaleyraDoctorUrl;
  String? kaleyraAdminUrl;
  String? kaleyraRoomId;
  String? kaleyraCallStatus;
  String? kaleyraConnectedUsers;
  String? eventId;
  String? eventIdDoctor;
  String? eventIdAdminDoctor;
  String? consultationDetails;
  String? ppcDetails;
  String? bookedBy;
  String? createdAt;
  String? updatedAt;
  String? appointmentDate;
  String? appointmentStartTime;

  Appointments(
      {this.id,
        this.teamPatientId,
        this.date,
        this.slotStartTime,
        this.slotEndTime,
        this.type,
        this.status,
        this.kaleyraUserUrl,
        this.kaleyraDoctorUrl,
        this.kaleyraAdminUrl,
        this.kaleyraRoomId,
        this.kaleyraCallStatus,
        this.kaleyraConnectedUsers,
        this.eventId,
        this.eventIdDoctor,
        this.eventIdAdminDoctor,
        this.consultationDetails,
        this.ppcDetails,
        this.bookedBy,
        this.createdAt,
        this.updatedAt,
        this.appointmentDate,
        this.appointmentStartTime});

  Appointments.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    teamPatientId = json['team_patient_id'].toString();
    date = json['date'].toString();
    slotStartTime = json['slot_start_time'].toString();
    slotEndTime = json['slot_end_time'].toString();
    type = json['type'].toString();
    status = json['status'].toString();
    kaleyraUserUrl = json['kaleyra_user_url'].toString();
    kaleyraDoctorUrl = json['kaleyra_doctor_url'].toString();
    kaleyraAdminUrl = json['kaleyra_admin_url'].toString();
    kaleyraRoomId = json['kaleyra_room_id'].toString();
    kaleyraCallStatus = json['kaleyra_call_status'].toString();
    kaleyraConnectedUsers = json['kaleyra_connected_users'].toString();
    eventId = json['event_id'].toString();
    eventIdDoctor = json['event_id_doctor'].toString();
    eventIdAdminDoctor = json['event_id_admin_doctor'].toString();
    consultationDetails = json['consultation_details'].toString();
    ppcDetails = json['ppc_details'].toString();
    bookedBy = json['booked_by'].toString();
    createdAt = json['created_at'].toString();
    updatedAt = json['updated_at'].toString();
    appointmentDate = json['appointment_date'].toString();
    appointmentStartTime = json['appointment_start_time'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['team_patient_id'] = teamPatientId;
    data['date'] = date;
    data['slot_start_time'] = slotStartTime;
    data['slot_end_time'] = slotEndTime;
    data['type'] = type;
    data['status'] = status;
    data['kaleyra_user_url'] = kaleyraUserUrl;
    data['kaleyra_doctor_url'] = kaleyraDoctorUrl;
    data['kaleyra_admin_url'] = kaleyraAdminUrl;
    data['kaleyra_room_id'] = kaleyraRoomId;
    data['kaleyra_call_status'] = kaleyraCallStatus;
    data['kaleyra_connected_users'] = kaleyraConnectedUsers;
    data['event_id'] = eventId;
    data['event_id_doctor'] = eventIdDoctor;
    data['event_id_admin_doctor'] = eventIdAdminDoctor;
    data['consultation_details'] = consultationDetails;
    data['ppc_details'] = ppcDetails;
    data['booked_by'] = bookedBy;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['appointment_date'] = appointmentDate;
    data['appointment_start_time'] = appointmentStartTime;
    return data;
  }
}

class CsDetails {
  String? patientId;
  String? finalDiagnosis;

  CsDetails({this.patientId, this.finalDiagnosis});

  CsDetails.fromJson(Map<String, dynamic> json) {
    patientId = json['patient_id'].toString();
    finalDiagnosis = json['final_diagnosis'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['patient_id'] = patientId;
    data['final_diagnosis'] = finalDiagnosis;
    return data;
  }
}