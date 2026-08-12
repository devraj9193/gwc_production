class GetUserLeaves {
  bool? success;
  StatusWise? statusWise;

  GetUserLeaves({this.success, this.statusWise});

  GetUserLeaves.fromJson(Map<String, dynamic> json) {
    success = json['success'];

    statusWise = json['status_wise'] != null
        ? StatusWise.fromJson(json['status_wise'])
        : null;
  }
}

class StatusWise {
  List<Leaves>? pending;
  List<Leaves>? approved;
  List<Leaves>? declined;

  StatusWise({
    this.pending,
    this.approved,
    this.declined,
  });

  StatusWise.fromJson(Map<String, dynamic> json) {
    pending =
        (json['pending'] as List?)?.map((e) => Leaves.fromJson(e)).toList();

    approved =
        (json['approved'] as List?)?.map((e) => Leaves.fromJson(e)).toList();

    declined =
        (json['declined'] as List?)?.map((e) => Leaves.fromJson(e)).toList();
  }
}

class Leaves {
  int? id;
  int? userId;
  String? role;
  String? name;
  String? shiftId;
  String? leaveType;
  String? leaveStartDate;
  String? leaveEndDate;
  String? leaveStartTime;
  String? leaveEndTime;
  String? isUserLeave;
  String? isSubstitued;
  String? substituteDocId;
  String? status;
  String? reason;
  String? createdAt;
  String? updatedAt;

  Leaves({
    this.id,
    this.userId,
    this.role,
    this.name,
    this.shiftId,
    this.leaveType,
    this.leaveStartDate,
    this.leaveEndDate,
    this.leaveStartTime,
    this.leaveEndTime,
    this.isUserLeave,
    this.isSubstitued,
    this.substituteDocId,
    this.status,
    this.reason,
    this.createdAt,
    this.updatedAt,
  });

  Leaves.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['user_id'];
    role = json['role'].toString();
    name = json['user_name'].toString();
    shiftId = json['shift_id'].toString();
    leaveType = json['leave_type'].toString();
    leaveStartDate = json['leave_start_date'].toString();
    leaveEndDate = json['leave_end_date'].toString();
    leaveStartTime = json['leave_start_time'].toString();
    leaveEndTime = json['leave_end_time'].toString();
    isUserLeave = json['is_user_leave'].toString();
    isSubstitued = json['is_substitued'].toString();
    substituteDocId = json['substitute_doc_id'].toString();
    status = json['status'].toString();
    reason = json['reason'].toString();
    createdAt = json['created_at'].toString();
    updatedAt = json['updated_at'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['user_id'] = userId;
    data['role'] = role;
    data['user_name'] = name;
    data['shift_id'] = shiftId;
    data['leave_type'] = leaveType;
    data['leave_start_date'] = leaveStartDate;
    data['leave_end_date'] = leaveEndDate;
    data['leave_start_time'] = leaveStartTime;
    data['leave_end_time'] = leaveEndTime;
    data['is_user_leave'] = isUserLeave;
    data['is_substitued'] = isSubstitued;
    data['substitute_doc_id'] = substituteDocId;
    data['status'] = status;
    data['reason'] = reason;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}
