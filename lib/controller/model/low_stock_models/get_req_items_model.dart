class ReqItemsModel {
  int? status;
  int? errorCode;
  String? key;
  List<ReqItems>? data;
  String? message;

  ReqItemsModel(
      {this.status, this.errorCode, this.key, this.data, this.message});

  ReqItemsModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'];
    key = json['key'].toString();
    if (json['data'] != null) {
      data = <ReqItems>[];
      json['data'].forEach((v) {
        data!.add(ReqItems.fromJson(v));
      });
    }
    message = json['message'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['errorCode'] = errorCode;
    data['key'] = key;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    data['message'] = message;
    return data;
  }
}

class ReqItems {
  int? requirementId;
  String? prodDate;
  String? addedBy;
  int? itemsCount;
  List<Items>? items;

  ReqItems(
      {this.requirementId,
        this.prodDate,
        this.addedBy,
        this.itemsCount,
        this.items});

  ReqItems.fromJson(Map<String, dynamic> json) {
    requirementId = json['requirement_id'];
    prodDate = json['prod_date'].toString();
    addedBy = json['added_by'].toString();
    itemsCount = json['items_count'];
    if (json['items'] != null) {
      items = <Items>[];
      json['items'].forEach((v) {
        items!.add(Items.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['requirement_id'] = requirementId;
    data['prod_date'] = prodDate;
    data['added_by'] = addedBy;
    data['items_count'] = itemsCount;
    if (items != null) {
      data['items'] = items!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Items {
  int? id;
  int? mealItemId;
  String? mealItemName;
  String? mealItemPhoto;
  String? quantity;
  String? outputQty;
  String? receiverOutputQty;
  String? stockAtRequirement;
  String? wastage;
  String? unit;
  String? receiverImage;
  String? managerImage;
  List<String>? itemImages;
  String? approvalStatus;
  String? updatedAt;

  Items(
      {this.id,
        this.mealItemId,
        this.mealItemName,
        this.mealItemPhoto,
        this.quantity,
        this.outputQty,
        this.receiverOutputQty,this.stockAtRequirement,
        this.wastage,
        this.unit,this.receiverImage,this.managerImage,
        this.itemImages,
        this.approvalStatus,
        this.updatedAt});

  Items.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    mealItemId = json['meal_item_id'];
    mealItemName = json['meal_item_name'].toString();
    mealItemPhoto = json['meal_item_photo'].toString();
    quantity = json['quantity'].toString();
    outputQty = json['output_qty'].toString();
    receiverOutputQty = json['reciever_output_qty'].toString();
    stockAtRequirement = json['stock_at_requirement'].toString();
    wastage = json['wastage'].toString();
    unit = json['unit'].toString();
    receiverImage = json['reciever_image'].toString();
    itemImages = json['item_images'].cast<String>();
    managerImage = json['manager_image'].toString();
    approvalStatus = json['approval_status'].toString();
    updatedAt = json['updated_at'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['meal_item_id'] = mealItemId;
    data['meal_item_name'] = mealItemName;
    data['meal_item_photo'] = mealItemPhoto;
    data['quantity'] = quantity;
    data['output_qty'] = outputQty;
    data['reciever_output_qty'] = receiverOutputQty;
    data['stock_at_requirement'] = stockAtRequirement;
    data['wastage'] = wastage;
    data['unit'] = unit;
    data['item_images'] = itemImages;
    data['reciever_image'] = receiverImage;
    data['manager_image'] = managerImage;
    data['approval_status'] = approvalStatus;
    data['updated_at'] = updatedAt;
    return data;
  }
}
