import 'dart:convert';

class GetVendorsListModel {
  int? status;
  int? errorCode;
  Data? data;

  GetVendorsListModel({this.status, this.errorCode, this.data});

  GetVendorsListModel.fromJson(Map<String, dynamic> json) {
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
  List<VendorList>? vendors;
  List<VendorCategoriesList>? categories;
  List<VendorSubCategoriesList>? subCategories;
  List<CourierPartners>? courierPartners;

  Data({
    this.vendors,
    this.categories,
    this.subCategories,
    this.courierPartners,
  });

  Data.fromJson(Map<String, dynamic> json) {
    if (json['vendors'] != null) {
      vendors = <VendorList>[];
      json['vendors'].forEach((v) {
        vendors!.add(VendorList.fromJson(v));
      });
    }
    if (json['categories'] != null) {
      categories = <VendorCategoriesList>[];
      json['categories'].forEach((v) {
        categories!.add(VendorCategoriesList.fromJson(v));
      });
    }
    if (json['sub_categories'] != null) {
      subCategories = <VendorSubCategoriesList>[];
      json['sub_categories'].forEach((v) {
        subCategories!.add(VendorSubCategoriesList.fromJson(v));
      });
    }
    if (json['courier_partners'] != null) {
      courierPartners = <CourierPartners>[];
      json['courier_partners'].forEach((v) {
        courierPartners!.add(CourierPartners.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (vendors != null) {
      data['vendors'] = vendors!.map((v) => v.toJson()).toList();
    }
    if (categories != null) {
      data['categories'] = categories!.map((v) => v.toJson()).toList();
    }
    if (subCategories != null) {
      data['sub_categories'] = subCategories!.map((v) => v.toJson()).toList();
    }
    if (courierPartners != null) {
      data['courier_partners'] =
          courierPartners!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class VendorList {
  int? id;
  String? vendorName;

  int? vendorCategoryId;
  int? vendorSubCategoryId;

  List<CategoryList>? associatedCategories;

  String? businessType;
  String? contactPersonName;
  String? phoneNumber;
  String? emailId;

  Address? address;
  String? thumbnail;

  String? fssaiLicenseNumber;
  String? licenseExpiryDate;
  String? gstNumber;
  String? panNumber;

  BankDetailsModel? bankDetails;

  String? shippingVia;
  String? shippingTerms;
  String? supplierCode;
  String? termsAndCondition;

  Documents? documents;

  String? creditPeriodDays;
  String? creditThresholdRs;

  int? addedBy;
  String? isArchived;
  String? isApproved;

  String? createdAt;
  String? updatedAt;

  VendorCategoriesList? vendorCategory;
  VendorSubCategoriesList? vendorSubCategory;

  VendorList();

  factory VendorList.fromJson(Map<String, dynamic> json) {
    return VendorList()
      ..id = json['id']
      ..vendorName = json['vendor_name']?.toString()

      ..vendorCategoryId = json['vendor_category_id']
      ..vendorSubCategoryId = json['vendor_sub_category_id']

      ..associatedCategories =
      (json['associated_categories'] as List?)
          ?.map((e) => CategoryList.fromJson(e))
          .toList()

      ..businessType = json['business_type']?.toString()
      ..contactPersonName = json['contact_person_name']?.toString()
      ..phoneNumber = json['phone_number']?.toString()
      ..emailId = json['email_id']?.toString()

      ..thumbnail = json['thumbnail']?.toString()

      ..fssaiLicenseNumber = json['fssai_license_number']?.toString()
      ..licenseExpiryDate = json['license_expiry_date']?.toString()
      ..gstNumber = json['gst_number']?.toString()
      ..panNumber = json['pan_number']?.toString()

      ..shippingVia = json['shipping_via']?.toString()
      ..shippingTerms = json['shipping_terms']?.toString()
      ..supplierCode = json['supplier_code']?.toString()
      ..termsAndCondition = json['terms_and_condition']?.toString()

      ..creditPeriodDays = json['credit_period_days']?.toString()
      ..creditThresholdRs = json['credit_threhold_rs']?.toString()

      ..addedBy = json['added_by']

      ..isArchived = json['is_archived']?.toString()
      ..isApproved = json['is_approved']?.toString()

      ..createdAt = json['created_at']?.toString()
      ..updatedAt = json['updated_at']?.toString()

    // 🔥 SAFE PARSING
      ..address = _parseAddress(json['address'])
      ..bankDetails = _parseBank(json['bank_details'])
      ..documents = _parseDocuments(json['documents'])

      ..vendorCategory = json['vendor_category'] != null
          ? VendorCategoriesList.fromJson(json['vendor_category'])
          : null

      ..vendorSubCategory = json['vendor_sub_category'] != null
          ? VendorSubCategoriesList.fromJson(json['vendor_sub_category'])
          : null;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'vendor_name': vendorName,
      'vendor_category_id': vendorCategoryId,
      'vendor_sub_category_id': vendorSubCategoryId,

      'associated_categories':
      associatedCategories?.map((e) => e.toJson()).toList(),

      'business_type': businessType,
      'contact_person_name': contactPersonName,
      'phone_number': phoneNumber,
      'email_id': emailId,

      'address': address != null ? jsonEncode(address!.toJson()) : null,
      'bank_details':
      bankDetails != null ? jsonEncode(bankDetails!.toJson()) : null,

      'thumbnail': thumbnail,

      'fssai_license_number': fssaiLicenseNumber,
      'license_expiry_date': licenseExpiryDate,
      'gst_number': gstNumber,
      'pan_number': panNumber,

      'shipping_via': shippingVia,
      'shipping_terms': shippingTerms,
      'supplier_code': supplierCode,
      'terms_and_condition': termsAndCondition,

      'credit_period_days': creditPeriodDays,
      'credit_threhold_rs': creditThresholdRs,

      'documents':
      documents != null ? jsonEncode(documents!.toJson()) : null,

      'added_by': addedBy,
      'is_archived': isArchived,
      'is_approved': isApproved,

      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}

Address? _parseAddress(dynamic value) {
  if (value == null) return null;
  if (value is String) return Address.fromJsonString(value);
  return Address.fromJson(value);
}

BankDetailsModel? _parseBank(dynamic value) {
  if (value == null) return null;
  if (value is String) return BankDetailsModel.fromJsonString(value);
  return BankDetailsModel.fromJson(value);
}

Documents? _parseDocuments(dynamic value) {
  if (value == null) return null;
  if (value is String) return Documents.fromJsonString(value);
  return Documents.fromJson(value);
}

class AssociatedCategories {
  int? id;
  String? categoryName;
  String? categoryType;
  String? categoryThumbnail;

  AssociatedCategories(
      {this.id, this.categoryName, this.categoryType, this.categoryThumbnail});

  AssociatedCategories.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    categoryName = json['category_name'].toString();
    categoryType = json['category_type'].toString();
    categoryThumbnail = json['category_thumbnail'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['category_name'] = categoryName;
    data['category_type'] = categoryType;
    data['category_thumbnail'] = categoryThumbnail;
    return data;
  }
}

class Address {
  String? street;
  String? city;
  String? state;
  String? pincode;

  Address({this.street, this.city, this.state, this.pincode});

  factory Address.fromJsonString(String jsonString) {
    final Map<String, dynamic> data =
        jsonDecode(jsonString.isEmpty ? '{}' : jsonString);
    return Address(
      street: data['street']?.toString(),
      city: data['city']?.toString(),
      state: data['state']?.toString(),
      pincode: data['pincode']?.toString(),
    );
  }

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      street: json['street']?.toString(),
      city: json['city']?.toString(),
      state: json['state']?.toString(),
      pincode: json['pincode']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'street': street,
      'city': city,
      'state': state,
      'pincode': pincode,
    };
  }
}

class BankDetailsModel {
  String? accountNo;
  String? ifscCode;
  String? upiId;

  BankDetailsModel({this.accountNo, this.ifscCode, this.upiId});

  factory BankDetailsModel.fromJsonString(String jsonString) {
    final Map<String, dynamic> data =
        jsonDecode(jsonString.isEmpty ? '{}' : jsonString);
    return BankDetailsModel(
      accountNo: data['account_no']?.toString(),
      ifscCode: data['ifsc_code']?.toString(),
      upiId: data['upi_id']?.toString(),
    );
  }

  factory BankDetailsModel.fromJson(Map<String, dynamic> json) {
    return BankDetailsModel(
      accountNo: json['account_no']?.toString(),
      ifscCode: json['ifsc_code']?.toString(),
      upiId: json['upi_id']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'account_no': accountNo,
      'ifsc_code': ifscCode,
      'upi_id': upiId,
    };
  }
}

class Documents {
  String? fssaiCertificate;
  String? gstCertificate;

  Documents({this.fssaiCertificate, this.gstCertificate});

  // ADD THIS
  factory Documents.fromJsonString(String jsonString) {
    final Map<String, dynamic> data =
        jsonDecode(jsonString.isEmpty ? '{}' : jsonString);
    return Documents(
      fssaiCertificate: data['fssai_certificate']?.toString(),
      gstCertificate: data['gst_certificate']?.toString(),
    );
  }

  Documents.fromJson(Map<String, dynamic> json) {
    fssaiCertificate = json['fssai_certificate']?.toString();
    gstCertificate = json['gst_certificate']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['fssai_certificate'] = fssaiCertificate;
    data['gst_certificate'] = gstCertificate;
    return data;
  }
}

class CourierPartners {
  int? id;
  String? courierPartnerName;
  String? trackingLink;
  String? parameter;
  String? isArchived;

  CourierPartners(
      {this.id, this.courierPartnerName, this.trackingLink, this.parameter,this.isArchived,});

  CourierPartners.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    courierPartnerName = json['courier_partner_name'].toString();
    trackingLink = json['tracking_link'].toString();
    parameter = json['parameter'].toString();
    isArchived = json['is_archived'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['courier_partner_name'] = courierPartnerName;
    data['tracking_link'] = trackingLink;
    data['parameter'] = parameter;
    data['is_archived'] = isArchived;
    return data;
  }
}

class VendorCategoriesList {
  int? id;
  String? categoryName;
  int? addedBy;
  int? isArchived;
  String? createdAt;
  String? updatedAt;

  VendorCategoriesList({
    this.id,
    this.categoryName,
    this.addedBy,
    this.isArchived,
    this.createdAt,
    this.updatedAt,
  });

  VendorCategoriesList.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    categoryName = json['category_name'];
    addedBy = json['added_by'];
    isArchived = json['is_archived'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['category_name'] = categoryName;
    data['added_by'] = addedBy;
    data['is_archived'] = isArchived;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}

class VendorSubCategoriesList {
  int? id;
  int? prodVendorCategoryId;
  String? subCategoryName;
  int? addedBy;
  int? isArchived;
  String? createdAt;
  String? updatedAt;

  VendorSubCategoriesList(
      {this.id,
      this.prodVendorCategoryId,
      this.subCategoryName,
      this.addedBy,
      this.isArchived,
      this.createdAt,
      this.updatedAt});

  VendorSubCategoriesList.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    prodVendorCategoryId = json['prod_vendor_category_id'];
    subCategoryName = json['sub_category_name'];
    addedBy = json['added_by'];
    isArchived = json['is_archived'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['prod_vendor_category_id'] = prodVendorCategoryId;
    data['sub_category_name'] = subCategoryName;
    data['added_by'] = addedBy;
    data['is_archived'] = isArchived;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}

class CategoryList {
  int? id;
  String? categoryName;
  String? categoryType;
  String? categoryThumbnail;
  String? isArchived;
  String? addedBy;
  String? createdAt;
  String? updatedAt;

  CategoryList({
    this.id,
    this.categoryName,
    this.categoryType,
    this.categoryThumbnail,
    this.isArchived,
    this.addedBy,
    this.createdAt,
    this.updatedAt,
  });

  CategoryList.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    categoryName = json['category_name'].toString();
    categoryType =json['category_type'].toString();
    categoryThumbnail = json['category_thumbnail'].toString();
    isArchived = json['is_archived'].toString();
    addedBy = json['added_by'].toString();
    createdAt = json['created_at'].toString();
    updatedAt = json['updated_at'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['category_name'] = categoryName;
    data['category_type'] = categoryType;
    data['category_thumbnail'] = categoryThumbnail;
    data['is_archived'] = isArchived;
    data['added_by'] = addedBy;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}
