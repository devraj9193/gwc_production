class GetUploadPhotosModel {
  bool? status;
  String? message;
  int? total;
  List<UploadedPhotos>? data;

  GetUploadPhotosModel({this.status, this.message, this.total, this.data});

  GetUploadPhotosModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'].toString();
    total = json['total'];
    if (json['data'] != null) {
      data = <UploadedPhotos>[];
      json['data'].forEach((v) {
        data!.add(UploadedPhotos.fromJson(v));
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

class UploadedPhotos {
  int? id;
  String? image;
  String? imageUrl;
  String? description;
  String? addedBy;
  String? addedById;
  String? isReviewed;
  String? reviewStatus;
  String? createdAt;
  String? updatedAt;
  String? formattedDate;

  UploadedPhotos(
      {this.id,
        this.image,
        this.imageUrl,
        this.description,
        this.addedBy,
        this.addedById,
        this.isReviewed,
        this.reviewStatus,
        this.createdAt,
        this.updatedAt,
        this.formattedDate});

  UploadedPhotos.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    image = json['image'].toString();
    imageUrl = json['image_url'].toString();
    description = json['description'].toString();
    addedBy = json['added_by'].toString();
    addedById = json['added_by_id'].toString();
    isReviewed = json['is_reviewed'].toString();
    reviewStatus = json['review_status'].toString();
    createdAt = json['created_at'].toString();
    updatedAt = json['updated_at'].toString();
    formattedDate = json['formatted_date'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['image'] = image;
    data['image_url'] = imageUrl;
    data['description'] = description;
    data['added_by'] = addedBy;
    data['added_by_id'] = addedById;
    data['is_reviewed'] = isReviewed;
    data['review_status'] = reviewStatus;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['formatted_date'] = formattedDate;
    return data;
  }
}
