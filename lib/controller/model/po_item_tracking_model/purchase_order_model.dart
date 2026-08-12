import 'dart:convert';

import 'package:flutter/material.dart';

class PurchaseOrderModel {
  bool? success;
  String? message;
  String? status;
  int? count;
  List<PurchaseOrders>? data;

  PurchaseOrderModel(
      {this.success, this.message, this.status, this.count, this.data});

  PurchaseOrderModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'].toString();
    status = json['status'].toString();
    count = json['count'];
    if (json['data'] != null) {
      data = <PurchaseOrders>[];
      json['data'].forEach((v) {
        data!.add(PurchaseOrders.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['message'] = message;
    data['status'] = status;
    data['count'] = count;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class PurchaseOrders {
  int? id;
  int? vendorId;
  String? pRNo;
  String? pONo;
  List<RawMaterialModel>? rawMaterials;
  String? total;
  String? discountAmount;
  String? shippingCharges;
  String? grandTotal;
  String? poExpiryDate;
  String? periority;
  String? location;
  String? requiredByDate;
  String? purpose;
  String? invoiceType;
  String? status;
  String? rejectedReason;
  String? sentToVendorDate;
  String? pdfPath;
  String? poInvoiceFile;
  String? poInvoiceNotes;
  String? transactionId;
  String? paymentScreenshot;
  String? paymentMode;
  String? paymentDoneDate;
  AddedBy? addedBy;
  String? createdAt;
  String? updatedAt;
  Vendor? vendor;

  PurchaseOrders(
      {this.id,
        this.vendorId,
        this.pRNo,
        this.pONo,
        this.rawMaterials,
        this.total,
        this.discountAmount,
        this.shippingCharges,
        this.grandTotal,
        this.poExpiryDate,
        this.periority,
        this.location,
        this.requiredByDate,
        this.purpose,
        this.invoiceType,
        this.status,
        this.rejectedReason,
        this.sentToVendorDate,
        this.pdfPath,
        this.poInvoiceFile,
        this.poInvoiceNotes,
        this.transactionId,
        this.paymentScreenshot,
        this.paymentMode,
        this.paymentDoneDate,
        this.addedBy,
        this.createdAt,
        this.updatedAt,
        this.vendor});

  PurchaseOrders.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    vendorId = json['vendor_id'];
    pRNo = json['PR_No'].toString();
    pONo = json['PO_No'].toString();
    rawMaterials = _parseRawMaterials(json['raw_materials']);
    total = json['total'].toString();
    discountAmount = json['discount_amount'].toString();
    shippingCharges = json['shipping_charges'].toString();
    grandTotal = json['grand_total'].toString();
    poExpiryDate = json['po_expiry_date'].toString();
    periority = json['periority'].toString();
    location = json['location'].toString();
    requiredByDate = json['required_by_date'].toString();
    purpose = json['purpose'].toString();
    invoiceType = json['invoice_type'].toString();
    status = json['status'].toString();
    rejectedReason = json['rejected_reason'].toString();
    sentToVendorDate = json['sent_to_vendor_date'].toString();
    pdfPath = json['pdf_path'].toString();
    poInvoiceFile = json['po_invoice_file'].toString();
    poInvoiceNotes = json['po_invoice_notes'].toString();
    transactionId = json['transaction_id'].toString();
    paymentScreenshot = json['payment_screenshot'].toString();
    paymentMode = json['payment_mode'].toString();
    paymentDoneDate = json['payment_done_date'].toString();
    addedBy = json['added_by'] != null
        ? AddedBy.fromJson(json['added_by'])
        : null;
    createdAt = json['created_at'].toString();
    updatedAt = json['updated_at'].toString();
    vendor =
    json['vendor'] != null ? Vendor.fromJson(json['vendor']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['vendor_id'] = vendorId;
    data['PR_No'] = pRNo;
    data['PO_No'] = pONo;
    data['raw_materials'] = rawMaterials != null
        ? jsonEncode(rawMaterials!.map((e) => e.toJson()).toList())
        : null;
    data['total'] = total;
    data['discount_amount'] = discountAmount;
    data['shipping_charges'] = shippingCharges;
    data['grand_total'] = grandTotal;
    data['po_expiry_date'] = poExpiryDate;
    data['periority'] = periority;
    data['location'] = location;
    data['required_by_date'] = requiredByDate;
    data['purpose'] = purpose;
    data['invoice_type'] = invoiceType;
    data['status'] = status;
    data['rejected_reason'] = rejectedReason;
    data['sent_to_vendor_date'] = sentToVendorDate;
    data['pdf_path'] = pdfPath;
    data['po_invoice_file'] = poInvoiceFile;
    data['po_invoice_notes'] = poInvoiceNotes;
    data['transaction_id'] = transactionId;
    data['payment_screenshot'] = paymentScreenshot;
    data['payment_mode'] = paymentMode;
    data['payment_done_date'] = paymentDoneDate;
    if (addedBy != null) {
      data['added_by'] = addedBy!.toJson();
    }
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    if (vendor != null) {
      data['vendor'] = vendor!.toJson();
    }
    return data;
  }
}

class AddedBy {
  int? id;
  int? roleId;
  String? name;
  String? email;
  String? countryCode;
  String? phone;
  String? phone2;
  String? gender;
  String? profession;
  String? profile;
  String? address;
  String? age;
  String? pincode;

  AddedBy(
      {this.id,
        this.roleId,
        this.name,
        this.email,
        this.countryCode,
        this.phone,
        this.phone2,
        this.gender,
        this.profession,
        this.profile,
        this.address,
        this.age,
        this.pincode,
      });

  AddedBy.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    roleId = json['role_id'];
    name = json['name'].toString();
    email = json['email'].toString();
    countryCode = json['country_code'].toString();
    phone = json['phone'].toString();
    phone2 = json['phone2'].toString();
    gender = json['gender'].toString();
    profession = json['profession'].toString();
    profile = json['profile'].toString();
    address = json['address'].toString();
    age = json['age'].toString();
    pincode = json['pincode'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['role_id'] = roleId;
    data['name'] = name;
    data['email'] = email;
    data['country_code'] = countryCode;
    data['phone'] = phone;
    data['phone2'] = phone2;
    data['gender'] = gender;
    data['profession'] = profession;
    data['profile'] = profile;
    data['address'] = address;
    data['age'] = age;
    data['pincode'] = pincode;
    return data;
  }
}

class Vendor {
  int? id;
  String? vendorName;
  int? vendorCategoryId;
  int? vendorSubCategoryId;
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
  String? isApproved;
  String? addedBy;
  String? isArchived;
  String? createdAt;
  String? updatedAt;

  Vendor(
      {this.id,
        this.vendorName,
        this.vendorCategoryId,
        this.vendorSubCategoryId,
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
        this.isApproved,
        this.addedBy,
        this.isArchived,
        this.createdAt,
        this.updatedAt});

  Vendor.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    vendorName = json['vendor_name'].toString();
    vendorCategoryId = json['vendor_category_id'];
    vendorSubCategoryId = json['vendor_sub_category_id'];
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
    isApproved = json['is_approved'].toString();
    addedBy = json['added_by'].toString();
    isArchived = json['is_archived'].toString();
    createdAt = json['created_at'].toString();
    updatedAt = json['updated_at'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['vendor_name'] = vendorName;
    data['vendor_category_id'] = vendorCategoryId;
    data['vendor_sub_category_id'] = vendorSubCategoryId;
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
    data['is_approved'] = isApproved;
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

List<RawMaterialModel>? _parseRawMaterials(dynamic value) {
  if (value == null) return null;

  try {
    if (value is String) {
      final decoded = jsonDecode(value);
      return (decoded as List)
          .map((e) => RawMaterialModel.fromJson(e))
          .toList();
    } else if (value is List) {
      return value
          .map((e) => RawMaterialModel.fromJson(e))
          .toList();
    }
  } catch (e) {
    debugPrint("Raw materials parse error: $e");
  }

  return null;
}

class RawMaterialModel {
  final String rawMaterialId;
  final String name;
  final String category;
  final String hsnCode;
  final String price;
  final String quantity;
  final String unit;
  final String taxPercent;
  final String taxAmount;
  final String total;

  RawMaterialModel({
    required this.rawMaterialId,
    required this.name,
    required this.category,
    required this.hsnCode,
    required this.price,
    required this.quantity,
    required this.unit,
    required this.taxPercent,
    required this.taxAmount,
    required this.total,
  });

  factory RawMaterialModel.fromJson(Map<String, dynamic> json) {
    return RawMaterialModel(
      rawMaterialId: json['raw_material_id'].toString(),
      name: json['name'].toString(),
      category: json['category'].toString(),
      hsnCode: json['hsn_code'].toString(),
      price: json['price'].toString(),
      quantity: json['quantity'].toString(),
      unit: json['unit'].toString(),
      taxPercent: json['tax_percent'].toString(),
      taxAmount: json['tax_amount'].toString(),
      total: json['total'].toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "raw_material_id": rawMaterialId,
      "name": name,
      "category": category,
      "hsn_code": hsnCode,
      "price": price,
      "quantity": quantity,
      "unit": unit,
      "tax_percent": taxPercent,
      "tax_amount": taxAmount,
      "total": total,
    };
  }
}