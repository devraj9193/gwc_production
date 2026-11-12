class SearchDeliveredListModel {
  int? status;
  int? errorCode;
  String? errorMsg;
  List<DeliveredList>? data;

  SearchDeliveredListModel(
      {this.status, this.errorCode, this.errorMsg, this.data});

  SearchDeliveredListModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'];
    errorMsg = json['errorMsg'].toString();
    if (json['data'] != null) {
      data = <DeliveredList>[];
      json['data'].forEach((v) {
        data!.add(DeliveredList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['errorCode'] = errorCode;
    data['errorMsg'] = errorMsg;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class DeliveredList {
  int? id;
  String? name;
  String? email;
  String? phone;
  String? signupDate;

  DeliveredList({this.id, this.name, this.email, this.phone, this.signupDate});

  DeliveredList.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'].toString();
    email = json['email'].toString();
    phone = json['phone'].toString();
    signupDate = json['signup_date'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['email'] = email;
    data['phone'] = phone;
    data['signup_date'] = signupDate;
    return data;
  }
}
