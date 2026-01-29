class OrdersListModel {
  int? status;
  int? errorCode;
  Data? data;

  OrdersListModel({this.status, this.errorCode, this.data});

  OrdersListModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['errorCode'] = errorCode;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  Pending? pending;
  Pending? paused;
  Pending? packed;
  Pending? delivered;
  Delivered? orders;

  Data({this.pending, this.paused, this.packed, this.delivered, this.orders});

  Data.fromJson(Map<String, dynamic> json) {
    pending =
        json['pending'] != null ? Pending.fromJson(json['pending']) : null;
    paused = json['paused'] != null ? Pending.fromJson(json['paused']) : null;
    packed = json['packed'] != null ? Pending.fromJson(json['packed']) : null;
    delivered = json['delivered'] != null
        ? Pending.fromJson(json['delivered'])
        : null;
    orders = json['orders'] != null ? Delivered.fromJson(json['orders']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (pending != null) {
      data['pending'] = pending!.toJson();
    }
    if (paused != null) {
      data['paused'] = paused!.toJson();
    }
    if (packed != null) {
      data['packed'] = packed!.toJson();
    }
    if (delivered != null) {
      data['delivered'] = delivered!.toJson();
    }
    if (orders != null) {
      data['orders'] = orders!.toJson();
    }
    return data;
  }
}

class Pending {
  String? currentPage;
  List<PendingList>? data;
  String? firstPageUrl;
  String? from;
  String? lastPage;
  String? lastPageUrl;
  List<Links>? links;
  String? nextPageUrl;
  String? path;
  String? perPage;
  String? prevPageUrl;
  String? to;
  String? total;

  Pending({
    this.currentPage,
    this.data,
    this.firstPageUrl,
    this.from,
    this.lastPage,
    this.lastPageUrl,
    this.links,
    this.nextPageUrl,
    this.path,
    this.perPage,
    this.prevPageUrl,
    this.to,
    this.total,
  });

  Pending.fromJson(Map<String, dynamic> json) {
    currentPage = json['current_page'].toString();
    if (json['data'] != null) {
      data = <PendingList>[];
      json['data'].forEach((v) {
        data!.add(PendingList.fromJson(v));
      });
    }
    firstPageUrl = json['first_page_url'].toString();
    from = json['from'].toString();
    lastPage = json['last_page'].toString();
    lastPageUrl = json['last_page_url'].toString();
    if (json['links'] != null) {
      links = <Links>[];
      json['links'].forEach((v) {
        links!.add(Links.fromJson(v));
      });
    }
    nextPageUrl = json['next_page_url'].toString();
    path = json['path'].toString();
    perPage = json['per_page'].toString();
    prevPageUrl = json['prev_page_url'].toString();
    to = json['to'].toString();
    total = json['total'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['current_page'] = currentPage;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    data['first_page_url'] = firstPageUrl;
    data['from'] = from;
    data['last_page'] = lastPage;
    data['last_page_url'] = lastPageUrl;
    if (links != null) {
      data['links'] = links!.map((v) => v.toJson()).toList();
    }
    data['next_page_url'] = nextPageUrl;
    data['path'] = path;
    data['per_page'] = perPage;
    data['prev_page_url'] = prevPageUrl;
    data['to'] = to;
    data['total'] = total;
    return data;
  }
}

class PendingList {
  String? id;
  String? patientId;
  String? teamId;
  String? isJain;
  String? onHold;
  String? isRepeat;
  String? userLabelId;
  String? status;
  String? isManifestSubmitted;
  Patient? patient;
  List<Orders>? orders;
  List<CsDetails>? csDetails;

  PendingList({
    this.id,
    this.patientId,
    this.teamId,
    this.isJain,
    this.onHold,
    this.userLabelId,
    this.isRepeat,
    this.status,
    this.isManifestSubmitted,
    this.patient,
    this.orders,
    this.csDetails,
  });

  PendingList.fromJson(Map<String, dynamic> json) {
    id = json['id'].toString();
    patientId = json['patient_id'].toString();
    teamId = json['team_id'].toString();
    isJain = json['is_jain'].toString();
    onHold = json['on_hold'].toString();
    isRepeat = json['is_repeat'].toString();
    userLabelId = json['user_label_id'].toString();
    status = json['status'].toString();
    isManifestSubmitted = json['is_manifest_submitted'].toString();
    patient =
        json['patient'] != null ? Patient.fromJson(json['patient']) : null;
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
    data['patient_id'] = patientId;
    data['team_id'] = teamId;
    data['is_jain'] = isJain;
    data['on_hold'] = onHold;
    data['is_repeat'] = isRepeat;
    data['user_label_id'] = userLabelId;
    data['status'] = status;
    data['is_manifest_submitted'] = isManifestSubmitted;
    if (patient != null) {
      data['patient'] = patient!.toJson();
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

class Patient {
  int? id;
  String? city;
  String? address2;
  String? state;
  String? country;
  String? estimatedDeliveryDays;
  String? shippingDeliveryDate;
  String? updatedAt;
  int? userId;
  User? user;

  Patient({
    this.id,
    this.city,
    this.address2,
    this.state,
    this.country,
    this.estimatedDeliveryDays,
    this.shippingDeliveryDate,
    this.userId,
    this.updatedAt,
    this.user,
  });

  Patient.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    city = json['city'].toString();
    address2 = json['address2'].toString();
    state = json['state'].toString();
    country = json['country'].toString();
    userId = json['user_id'];
    estimatedDeliveryDays = json['estimated_delivery_days'].toString();
    shippingDeliveryDate = json['shipping_delivery_date'].toString();
    updatedAt = json['updated_at'].toString();
    user = json['user'] != null ? User.fromJson(json['user']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['city'] = city;
    data['address2'] = address2;
    data['state'] = state;
    data['country'] = country;
    data['estimated_delivery_days'] = estimatedDeliveryDays;
    data['shipping_delivery_date'] = shippingDeliveryDate;
    data['user_id'] = userId;
    data['updated_at'] = updatedAt;
    if (user != null) {
      data['user'] = user!.toJson();
    }
    return data;
  }
}

class User {
  int? id;
  String? name;
  String? address;
  String? pincode;
  String? gender;
  String? signupDate;

  User({
    this.id,
    this.name,
    this.address,
    this.pincode,
    this.gender,
    this.signupDate,
  });

  User.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'].toString();
    address = json['address'].toString();
    pincode = json['pincode'].toString();
    gender = json['gender'].toString();
    signupDate = json['signup_date'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['address'] = address;
    data['pincode'] = pincode;
    data['gender'] = gender;
    data['signup_date'] = signupDate;
    return data;
  }
}

class CsDetails {
  int? patientId;
  String? finalDiagnosis;

  CsDetails({
    this.patientId,
    this.finalDiagnosis,
  });

  CsDetails.fromJson(Map<String, dynamic> json) {
    patientId = json['patient_id'];
    finalDiagnosis = json['final_diagnosis'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['patient_id'] = patientId;
    data['final_diagnosis'] = finalDiagnosis;
    return data;
  }
}

class Links {
  String? url;
  String? label;
  bool? active;

  Links({
    this.url,
    this.label,
    this.active,
  });

  Links.fromJson(Map<String, dynamic> json) {
    url = json['url'].toString();
    label = json['label'].toString();
    active = json['active'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['url'] = url;
    data['label'] = label;
    data['active'] = active;
    return data;
  }
}

class Delivered {
  String? currentPage;
  List<Orders>? data;
  String? firstPageUrl;
  String? from;
  String? lastPage;
  String? lastPageUrl;
  List<Links>? links;
  String? nextPageUrl;
  String? path;
  String? perPage;
  String? prevPageUrl;
  String? to;
  String? total;

  Delivered({
    this.currentPage,
    this.data,
    this.firstPageUrl,
    this.from,
    this.lastPage,
    this.lastPageUrl,
    this.links,
    this.nextPageUrl,
    this.path,
    this.perPage,
    this.prevPageUrl,
    this.to,
    this.total,
  });

  Delivered.fromJson(Map<String, dynamic> json) {
    currentPage = json['current_page'].toString();
    if (json['data'] != null) {
      data = <Orders>[];
      json['data'].forEach((v) {
        data!.add(Orders.fromJson(v));
      });
    }
    firstPageUrl = json['first_page_url'].toString();
    from = json['from'].toString();
    lastPage = json['last_page'].toString();
    lastPageUrl = json['last_page_url'].toString();
    if (json['links'] != null) {
      links = <Links>[];
      json['links'].forEach((v) {
        links!.add(Links.fromJson(v));
      });
    }
    nextPageUrl = json['next_page_url'].toString();
    path = json['path'].toString();
    perPage = json['per_page'].toString();
    prevPageUrl = json['prev_page_url'].toString();
    to = json['to'].toString();
    total = json['total'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['current_page'] = currentPage;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    data['first_page_url'] = firstPageUrl;
    data['from'] = from;
    data['last_page'] = lastPage;
    data['last_page_url'] = lastPageUrl;
    if (links != null) {
      data['links'] = links!.map((v) => v.toJson()).toList();
    }
    data['next_page_url'] = nextPageUrl;
    data['path'] = path;
    data['per_page'] = perPage;
    data['prev_page_url'] = prevPageUrl;
    data['to'] = to;
    data['total'] = total;
    return data;
  }
}

class Orders {
  int? id;
  int? teamPatientId;
  String? orderId;
  String? shippingId;
  String? awbCode;
  String? courierName;
  String? labelUrl;
  String? assignedDateTime;
  String? manifestUrl;
  String? pickupScheduledDate;
  String? status;
  int? isManifestSubmitted;
  TeamPatients? teamPatients;

  Orders(
      {this.id,
      this.teamPatientId,
      this.orderId,
      this.shippingId,
      this.awbCode,
      this.courierName,
      this.labelUrl,
      this.assignedDateTime,
      this.manifestUrl,
      this.pickupScheduledDate,
      this.status,
      this.isManifestSubmitted,
      this.teamPatients,});

  Orders.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    teamPatientId = json['team_patient_id'];
    orderId = json['order_id'].toString();
    shippingId = json['shipping_id'].toString();
    awbCode = json['awb_code'].toString();
    courierName = json['courier_name'].toString();
    labelUrl = json['label_url'].toString();
    assignedDateTime = json['assigned_date_time'].toString();
    manifestUrl = json['manifest_url'].toString();
    pickupScheduledDate = json['pickup_scheduled_date'].toString().toString();
    status = json['status'].toString();
    isManifestSubmitted = json['is_manifest_submitted'];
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
    data['label_url'] = labelUrl;
    data['assigned_date_time'] = assignedDateTime;
    data['manifest_url'] = manifestUrl;
    data['pickup_scheduled_date'] = pickupScheduledDate;
    data['status'] = status;
    data['is_manifest_submitted'] = isManifestSubmitted;
    if (teamPatients != null) {
      data['team_patients'] = teamPatients!.toJson();
    }
    return data;
  }
}

class TeamPatients {
  String? id;
  String? teamId;
  String? patientId;
  String? isRepeat;
  String? isJain;
  String? onHold;
  String? userLabelId;
  String? status;
  Patient? patient;

  TeamPatients(
      {this.id,
        this.teamId,
        this.patientId,
        this.isRepeat,
        this.isJain,
        this.onHold,
        this.userLabelId,
        this.status,
        this.patient,});

  TeamPatients.fromJson(Map<String, dynamic> json) {
    id = json['id'].toString();
    teamId = json['team_id'].toString();
    patientId = json['patient_id'].toString();
    isRepeat = json['is_repeat'].toString();
    isJain = json['is_jain'].toString();
    onHold = json['on_hold'].toString();
    userLabelId = json['user_label_id'].toString();
    status = json['status'].toString();
    patient =
    json['patient'] != null ? Patient.fromJson(json['patient']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['team_id'] = teamId;
    data['patient_id'] = patientId;
    data['is_repeat'] = isRepeat;
    data['is_jain'] = isJain;
    data['on_hold'] = onHold;
    data['user_label_id'] = userLabelId;
    data['status'] = status;
    if (patient != null) {
      data['patient'] = patient!.toJson();
    }
    return data;
  }
}

