class GetVendorListModel {
  int? status;
  int? errorCode;
  List<VendorList>? data;

  GetVendorListModel({this.status, this.errorCode, this.data});

  GetVendorListModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'];
    if (json['data'] != null) {
      data = <VendorList>[];
      json['data'].forEach((v) {
        data!.add(VendorList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['errorCode'] = errorCode;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class VendorList {
  int? id;
  String? vendorName;
  String? businessType;
  String? contactPersonName;
  String? phoneNumber;
  String? emailId;
  String? address;
  String? thumbnail;
  String? fssaiLicenseNumber;
  String? licenseExpiryDate;
  String? gstNumber;
  String? panNumber;
  String? bankDetails;
  String? shippingVia;
  String? shippingTerms;
  String? supplierCode;
  String? termsAndCondition;
  Documents? documents;
  String? addedBy;
  String? isArchived;
  String? createdAt;
  String? updatedAt;

  VendorList(
      {this.id,
        this.vendorName,
        this.businessType,
        this.contactPersonName,
        this.phoneNumber,
        this.emailId,
        this.address,
        this.thumbnail,
        this.fssaiLicenseNumber,
        this.licenseExpiryDate,
        this.gstNumber,
        this.panNumber,
        this.bankDetails,
        this.shippingVia,
        this.shippingTerms,
        this.supplierCode,
        this.termsAndCondition,
        this.documents,
        this.addedBy,
        this.isArchived,
        this.createdAt,
        this.updatedAt});

  VendorList.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    vendorName = json['vendor_name'].toString();
    businessType = json['business_type'].toString();
    contactPersonName = json['contact_person_name'].toString();
    phoneNumber = json['phone_number'].toString();
    emailId = json['email_id'].toString();
    address = json['address'].toString();
    thumbnail = json['thumbnail'].toString();
    fssaiLicenseNumber = json['fssai_license_number'].toString();
    licenseExpiryDate = json['license_expiry_date'].toString();
    gstNumber = json['gst_number'].toString();
    panNumber = json['pan_number'].toString();
    bankDetails = json['bank_details'].toString();
    shippingVia = json['shipping_via'].toString();
    shippingTerms = json['shipping_terms'].toString();
    supplierCode = json['supplier_code'].toString();
    termsAndCondition = json['terms_and_condition'].toString();
    documents = json['documents'] != null
        ? Documents.fromJson(json['documents'])
        : null;
    addedBy = json['added_by'].toString();
    isArchived = json['is_archived'].toString();
    createdAt = json['created_at'].toString();
    updatedAt = json['updated_at'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['vendor_name'] = vendorName;
    data['business_type'] = businessType;
    data['contact_person_name'] = contactPersonName;
    data['phone_number'] = phoneNumber;
    data['email_id'] = emailId;
    data['address'] = address;
    data['thumbnail'] = thumbnail;
    data['fssai_license_number'] = fssaiLicenseNumber;
    data['license_expiry_date'] = licenseExpiryDate;
    data['gst_number'] = gstNumber;
    data['pan_number'] = panNumber;
    data['bank_details'] = bankDetails;
    data['shipping_via'] = shippingVia;
    data['shipping_terms'] = shippingTerms;
    data['supplier_code'] = supplierCode;
    data['terms_and_condition'] = termsAndCondition;
    if (documents != null) {
      data['documents'] = documents!.toJson();
    }
    data['added_by'] = addedBy;
    data['is_archived'] = isArchived;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}

class Documents {
  String? fssaiCertificate;
  String? gstCertificate;

  Documents({this.fssaiCertificate, this.gstCertificate});

  Documents.fromJson(Map<String, dynamic> json) {
    fssaiCertificate = json['fssai_certificate'].toString();
    gstCertificate = json['gst_certificate'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['fssai_certificate'] = fssaiCertificate;
    data['gst_certificate'] = gstCertificate;
    return data;
  }
}
