class SubmitLeaveRequestModel {
  bool? success;
  String? message;

  SubmitLeaveRequestModel({this.success, this.message});

  SubmitLeaveRequestModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'].toString();

  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['message'] = message;

    return data;
  }
}