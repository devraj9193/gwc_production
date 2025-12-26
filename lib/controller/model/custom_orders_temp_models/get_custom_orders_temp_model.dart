class GetCustomOrdersTempModel {
  bool? success;
  List<CustomOrdersTempList>? data;

  GetCustomOrdersTempModel({this.success, this.data});

  GetCustomOrdersTempModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    if (json['data'] != null) {
      data = <CustomOrdersTempList>[];
      json['data'].forEach((v) {
        data!.add(CustomOrdersTempList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class CustomOrdersTempList {
  int? id;
  String? itemName;
  String? price;
  String? name;
  String? phone;
  String? email;
  String? houseNo;
  String? address;
  String? city;
  String? state;
  String? pincode;
  String? awbNumber;
  String? shipmentId;
  String? courierPartner;
  String? labelUrl;
  String? status;
  String? addedBy;
  String? createdAt;
  String? updatedAt;

  CustomOrdersTempList(
      {this.id,
        this.itemName,
        this.price,
        this.name,
        this.phone,
        this.email,
        this.houseNo,
        this.address,
        this.city,
        this.state,
        this.pincode,
        this.awbNumber,
        this.shipmentId,
        this.courierPartner,
        this.labelUrl,
        this.status,
        this.addedBy,
        this.createdAt,
        this.updatedAt});

  CustomOrdersTempList.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    itemName = json['item_name'].toString();
    price = json['price'].toString();
    name = json['name'].toString();
    phone = json['phone'].toString();
    email = json['email'].toString();
    houseNo = json['house_no'].toString();
    address = json['address'].toString();
    city = json['city'].toString();
    state = json['state'].toString();
    pincode = json['pincode'].toString();
    awbNumber = json['awb_number'].toString();
    shipmentId = json['shipment_id'].toString();
    courierPartner = json['courier_partner'].toString();
    labelUrl = json['label_url'].toString();
    status = json['status'].toString();
    addedBy = json['added_by'].toString();
    createdAt = json['created_at'].toString();
    updatedAt = json['updated_at'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['item_name'] = itemName;
    data['price'] = price;
    data['name'] = name;
    data['phone'] = phone;
    data['email'] = email;
    data['house_no'] = houseNo;
    data['address'] = address;
    data['city'] = city;
    data['state'] = state;
    data['pincode'] = pincode;
    data['awb_number'] = awbNumber;
    data['shipment_id'] =  shipmentId;
    data['courier_partner'] = courierPartner;
    data['label_url'] = labelUrl;
    data['status'] = status;
    data['added_by'] = addedBy;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}
