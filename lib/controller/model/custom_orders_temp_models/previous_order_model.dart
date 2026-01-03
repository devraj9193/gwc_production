class PreviousOrderModel {
  int? status;
  int? errorCode;
  String? message;
  Data? data;

  PreviousOrderModel({this.status, this.errorCode, this.message, this.data});

  PreviousOrderModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'];
    message = json['message'].toString();
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['errorCode'] = errorCode;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  String? phone;
  int? totalOrders;
  String? latestOrderDate;
  List<PreviousOrders>? orders;

  Data({this.phone, this.totalOrders, this.latestOrderDate, this.orders});

  Data.fromJson(Map<String, dynamic> json) {
    phone = json['phone'].toString();
    totalOrders = json['total_orders'];
    latestOrderDate = json['latest_order_date'].toString();
    if (json['orders'] != null) {
      orders = <PreviousOrders>[];
      json['orders'].forEach((v) {
        orders!.add(PreviousOrders.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['phone'] = phone;
    data['total_orders'] = totalOrders;
    data['latest_order_date'] = latestOrderDate;
    if (orders != null) {
      data['orders'] = orders!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class PreviousOrders {
  int? id;
  String? itemName;
  String? itemNameAlt;
  String? price;
  String? adjustedPrice;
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
  String? isApproved;
  String? isActive;
  String? isMerge;
  String? mergedWith;
  String? updatedAdditional;
  String? itemOptions;
  String? approvedDate;
  String? packedDate;
  String? dispatchedDate;
  String? addedBy;
  String? createdAt;
  String? updatedAt;

  PreviousOrders(
      {this.id,
        this.itemName,
        this.itemNameAlt,
        this.price,
        this.adjustedPrice,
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
        this.isApproved,
        this.isActive,
        this.isMerge,
        this.mergedWith,
        this.updatedAdditional,
        this.itemOptions,
        this.approvedDate,
        this.packedDate,
        this.dispatchedDate,
        this.addedBy,
        this.createdAt,
        this.updatedAt});

  PreviousOrders.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    itemName = json['item_name'].toString();
    itemNameAlt = json['item_name_alt'].toString();
    price = json['price'].toString();
    adjustedPrice = json['adjusted_price'].toString();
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
    isApproved = json['is_approved'].toString();
    isActive = json['is_active'].toString();
    isMerge = json['is_merge'].toString();
    mergedWith = json['merged_with'].toString();
    updatedAdditional = json['updated_additional'].toString();
    itemOptions = json['item_options'].toString();
    approvedDate = json['approved_date'].toString();
    packedDate = json['packed_date'].toString();
    dispatchedDate = json['dispatched_date'].toString();
    addedBy = json['added_by'].toString();
    createdAt = json['created_at'].toString();
    updatedAt = json['updated_at'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['item_name'] = itemName;
    data['item_name_alt'] = itemNameAlt;
    data['price'] = price;
    data['adjusted_price'] = adjustedPrice;
    data['name'] = name;
    data['phone'] = phone;
    data['email'] = email;
    data['house_no'] = houseNo;
    data['address'] = address;
    data['city'] = city;
    data['state'] = state;
    data['pincode'] = pincode;
    data['awb_number'] = awbNumber;
    data['shipment_id'] = shipmentId;
    data['courier_partner'] = courierPartner;
    data['label_url'] = labelUrl;
    data['status'] = status;
    data['is_approved'] = isApproved;
    data['is_active'] = isActive;
    data['is_merge'] = isMerge;
    data['merged_with'] = mergedWith;
    data['updated_additional'] = updatedAdditional;
    data['item_options'] = itemOptions;
    data['approved_date'] = approvedDate;
    data['packed_date'] = packedDate;
    data['dispatched_date'] = dispatchedDate;
    data['added_by'] = addedBy;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}
