class GetUserLeaves {
  bool? success;
  List<Leaves>? leaves;

  GetUserLeaves({this.success, this.leaves});

  GetUserLeaves.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    if (json['leaves'] != null) {
      leaves = <Leaves>[];
      json['leaves'].forEach((v) {
        leaves!.add(Leaves.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    if (leaves != null) {
      data['leaves'] = leaves!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Leaves {
  int? id;
  int? userId;
  String? role;
  String? shiftId;
  String? leaveStartDate;
  String? leaveEndDate;
  String? leaveStartTime;
  String? leaveEndTime;
  String? isUserLeave;
  String? isSub;
  String? substituteDocId;
  String? reason;
  String? createdAt;
  String? updatedAt;

  Leaves(
      {this.id,
        this.userId,
        this.role,
        this.shiftId,
        this.leaveStartDate,
        this.leaveEndDate,
        this.leaveStartTime,
        this.leaveEndTime,
        this.isUserLeave,
        this.isSub,
        this.substituteDocId,
        this.reason,
        this.createdAt,
        this.updatedAt});

  Leaves.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['user_id'];
    role = json['role'].toString();
    shiftId = json['shift_id'].toString();
    leaveStartDate = json['leave_start_date'].toString();
    leaveEndDate = json['leave_end_date'].toString();
    leaveStartTime = json['leave_start_time'].toString();
    leaveEndTime = json['leave_end_time'].toString();
    isUserLeave = json['is_user_leave'].toString();
    isSub = json['is_substitued'].toString();
    substituteDocId = json['substitute_doc_id'].toString();
    reason = json['reason'].toString();
    createdAt = json['created_at'].toString();
    updatedAt = json['updated_at'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['user_id'] = userId;
    data['role'] = role;
    data['shift_id'] = shiftId;
    data['leave_start_date'] = leaveStartDate;
    data['leave_end_date'] = leaveEndDate;
    data['leave_start_time'] = leaveStartTime;
    data['leave_end_time'] = leaveEndTime;
    data['is_user_leave'] = isUserLeave;
    data['is_substitued'] = isSub;
    data['substitute_doc_id'] = substituteDocId;
    data['reason'] = reason;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}
