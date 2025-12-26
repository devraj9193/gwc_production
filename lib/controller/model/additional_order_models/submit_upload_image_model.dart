class SubmitUploadImageModel {
  bool? status;
  String? message;
  String? fileName;

  SubmitUploadImageModel({this.status, this.message, this.fileName});

  SubmitUploadImageModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'].toString();
    fileName = json['file_name'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['message'] = this.message;
    data['file_name'] = this.fileName;
    return data;
  }
}
