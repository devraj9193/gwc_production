class GetUserListModel {
  bool? status;
  String? message;
  int? total;
  List<UserList>? data;

  GetUserListModel({this.status, this.message, this.total, this.data});

  GetUserListModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'].toString();
    total = json['total'];
    if (json['data'] != null) {
      data = <UserList>[];
      json['data'].forEach((v) {
        data!.add(UserList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['message'] = message;
    data['total'] = total;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class UserList {
  int? userId;
  String? userName;
  String? email;

  UserList({this.userId, this.userName, this.email});

  UserList.fromJson(Map<String, dynamic> json) {
    userId = json['user_id'];
    userName = json['user_name'].toString();
    email = json['email'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['user_id'] = userId;
    data['user_name'] = userName;
    data['email'] = email;
    return data;
  }
}
