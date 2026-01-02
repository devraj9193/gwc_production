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
  List<PreviousOrders>? previousOrders;

  CustomOrdersTempList(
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
        this.updatedAt,
        this.previousOrders,});

  CustomOrdersTempList.fromJson(Map<String, dynamic> json) {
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
    if (json['previous_orders'] != null) {
      previousOrders = <PreviousOrders>[];
      json['previous_orders'].forEach((v) {
        previousOrders!.add(PreviousOrders.fromJson(v));
      });
    }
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
    if (previousOrders != null) {
      data['previous_orders'] =
          previousOrders!.map((v) => v.toJson()).toList();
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

//
//
// class GetCustomOrdersTempModel {
//   bool? success;
//   List<CustomOrdersTempList>? data;
//
//   GetCustomOrdersTempModel({this.success, this.data});
//
//   GetCustomOrdersTempModel.fromJson(Map<String, dynamic> json) {
//     success = json['success'];
//     if (json['data'] != null) {
//       data = <CustomOrdersTempList>[];
//       json['data'].forEach((v) {
//         data!.add(CustomOrdersTempList.fromJson(v));
//       });
//     }
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     data['success'] = success;
//     if (this.data != null) {
//       data['data'] = this.data!.map((v) => v.toJson()).toList();
//     }
//     return data;
//   }
// }
//
// class CustomOrdersTempList {
//   int? id;
//   String? itemName;
//   String? price;
//   String? name;
//   String? phone;
//   String? email;
//   String? houseNo;
//   String? address;
//   String? city;
//   String? state;
//   String? pincode;
//   String? awbNumber;
//   String? shipmentId;
//   String? courierPartner;
//   String? labelUrl;
//   String? status;
//   String? addedBy;
//   String? createdAt;
//   String? updatedAt;
//
//   CustomOrdersTempList(
//       {this.id,
//         this.itemName,
//         this.price,
//         this.name,
//         this.phone,
//         this.email,
//         this.houseNo,
//         this.address,
//         this.city,
//         this.state,
//         this.pincode,
//         this.awbNumber,
//         this.shipmentId,
//         this.courierPartner,
//         this.labelUrl,
//         this.status,
//         this.addedBy,
//         this.createdAt,
//         this.updatedAt});
//
//   CustomOrdersTempList.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     itemName = json['item_name'].toString();
//     price = json['price'].toString();
//     name = json['name'].toString();
//     phone = json['phone'].toString();
//     email = json['email'].toString();
//     houseNo = json['house_no'].toString();
//     address = json['address'].toString();
//     city = json['city'].toString();
//     state = json['state'].toString();
//     pincode = json['pincode'].toString();
//     awbNumber = json['awb_number'].toString();
//     shipmentId = json['shipment_id'].toString();
//     courierPartner = json['courier_partner'].toString();
//     labelUrl = json['label_url'].toString();
//     status = json['status'].toString();
//     addedBy = json['added_by'].toString();
//     createdAt = json['created_at'].toString();
//     updatedAt = json['updated_at'].toString();
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     data['id'] = id;
//     data['item_name'] = itemName;
//     data['price'] = price;
//     data['name'] = name;
//     data['phone'] = phone;
//     data['email'] = email;
//     data['house_no'] = houseNo;
//     data['address'] = address;
//     data['city'] = city;
//     data['state'] = state;
//     data['pincode'] = pincode;
//     data['awb_number'] = awbNumber;
//     data['shipment_id'] =  shipmentId;
//     data['courier_partner'] = courierPartner;
//     data['label_url'] = labelUrl;
//     data['status'] = status;
//     data['added_by'] = addedBy;
//     data['created_at'] = createdAt;
//     data['updated_at'] = updatedAt;
//     return data;
//   }
// }
