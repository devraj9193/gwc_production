import 'dl_model.dart';

class AddNotesModel {
  int? status;
  int? errorCode;
  String? key;
  String? message;
  Data? data;

  AddNotesModel(
      {this.status, this.errorCode, this.key, this.message, this.data});

  AddNotesModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'];
    key = json['key'].toString();
    message = json['message'].toString();
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['errorCode'] = errorCode;
    data['key'] = key;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  int? dispatchId;
  List<Notes>? notes;

  Data({this.dispatchId, this.notes});

  Data.fromJson(Map<String, dynamic> json) {
    dispatchId = json['dispatch_id'];
    if (json['notes'] != null) {
      notes = <Notes>[];
      json['notes'].forEach((v) {
        notes!.add(Notes.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['dispatch_id'] = dispatchId;
    if (notes != null) {
      data['notes'] = notes!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}
