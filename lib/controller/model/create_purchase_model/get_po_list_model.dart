class GetPOListModel {
  int? status;
  int? errorCode;
  List<POList>? data;

  GetPOListModel({
    this.status,
    this.errorCode,
    this.data,
  });

  GetPOListModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'];
    if (json['data'] != null) {
      data = <POList>[];
      json['data'].forEach((v) {
        data!.add(POList.fromJson(v));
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

class POList {
  int? id;
  int? vendorId;
  String? pRNo;
  String? pONo;
  String? rawMaterials;
  String? total;
  String? discountAmount;
  String? grandTotal;
  String? poExpiryDate;
  String? periority;
  String? location;
  String? requiredByDate;
  String? purpose;
  String? status;
  String? sentToVendorDate;
  String? pdfPath;
  String? poInvoiceFile;
  String? poInvoiceNotes;
  String? transactionId;
  String? paymentScreenshot;
  String? addedBy;
  String? createdAt;
  String? updatedAt;

  POList(
      {this.id,
      this.vendorId,
      this.pRNo,
      this.pONo,
      this.rawMaterials,
      this.total,
      this.discountAmount,
      this.grandTotal,
      this.poExpiryDate,
      this.periority,
      this.location,
      this.requiredByDate,
      this.purpose,
      this.status,
      this.sentToVendorDate,
      this.pdfPath,
      this.poInvoiceFile,
      this.poInvoiceNotes,
      this.transactionId,
      this.paymentScreenshot,
      this.addedBy,
      this.createdAt,
      this.updatedAt});

  POList.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    vendorId = json['vendor_id'];
    pRNo = json['PR_No'].toString();
    pONo = json['PO_No'].toString();
    rawMaterials = json['raw_materials'].toString();
    total = json['total'].toString();
    discountAmount = json['discount_amount'].toString();
    grandTotal = json['grand_total'].toString();
    poExpiryDate = json['po_expiry_date'].toString();
    periority = json['periority'].toString();
    location = json['location'].toString();
    requiredByDate = json['required_by_date'].toString();
    purpose = json['purpose'].toString();
    status = json['status'].toString();
    sentToVendorDate = json['sent_to_vendor_date'].toString();
    pdfPath = json['pdf_path'].toString();
    poInvoiceFile = json['po_invoice_file'].toString();
    poInvoiceNotes = json['po_invoice_notes'].toString();
    transactionId = json['transaction_id'].toString();
    paymentScreenshot = json['payment_screenshot'].toString();
    addedBy = json['added_by'].toString();
    createdAt = json['created_at'].toString();
    updatedAt = json['updated_at'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['vendor_id'] = vendorId;
    data['PR_No'] = pRNo;
    data['PO_No'] = pONo;
    data['raw_materials'] = rawMaterials;
    data['total'] = total;
    data['discount_amount'] = discountAmount;
    data['grand_total'] = grandTotal;
    data['po_expiry_date'] = poExpiryDate;
    data['periority'] = periority;
    data['location'] = location;
    data['required_by_date'] = requiredByDate;
    data['purpose'] = purpose;
    data['status'] = status;
    data['sent_to_vendor_date'] = sentToVendorDate;
    data['pdf_path'] = pdfPath;
    data['po_invoice_file'] = poInvoiceFile;
    data['po_invoice_notes'] = poInvoiceNotes;
    data['transaction_id'] = transactionId;
    data['payment_screenshot'] = paymentScreenshot;
    data['added_by'] = addedBy;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}
