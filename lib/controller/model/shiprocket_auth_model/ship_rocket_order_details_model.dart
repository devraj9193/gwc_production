class ShipRocketOrderDetailsModel {
  int status;
  int errorCode;
  OrderDetails data;

  ShipRocketOrderDetailsModel({
    required this.status,
    required this.errorCode,
    required this.data,
  });

  factory ShipRocketOrderDetailsModel.fromJson(Map<String, dynamic> json) => ShipRocketOrderDetailsModel(
    status: json["status"],
    errorCode: json["errorCode"],
    data: OrderDetails.fromJson(json["data"]),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "errorCode": errorCode,
    "data": data.toJson(),
  };
}

class OrderDetails {
  DataData data;

  OrderDetails({
    required this.data,
  });

  factory OrderDetails.fromJson(Map<String, dynamic> json) => OrderDetails(
    data: DataData.fromJson(json["data"]),
  );

  Map<String, dynamic> toJson() => {
    "data": data.toJson(),
  };
}

class DataData {
  List<Product> products;
  Shipments shipments;
  Others others;

  // int id;
  // int channelId;
  // dynamic lastMileAwb;
  // dynamic lastMileAwbTrackUrl;
  // dynamic lastMileCourierName;
  // String channelName;
  // String baseChannelCode;
  // int isInternational;
  // int isDocument;
  // String channelOrderId;
  // String customerName;
  // String customerEmail;
  // String customerPhone;
  // String customerAddress;
  // String customerAddress2;
  // String customerCity;
  // String rtoRisk;
  // String addressRisk;
  // String orderRisk;
  // String addressScore;
  // String addressCategory;
  // int rtoShow;
  // String customerState;
  // String customerPincode;
  // String customerCountry;
  // String pickupCode;
  // String? pickupLocation;
  // // int pickupLocationId;
  // // String pickupId;
  // int shipType;
  // int courierMode;
  // String currency;
  // int countryCode;
  // int exchangeRateUsd;
  // int exchangeRateInr;
  // int stateCode;
  // String paymentStatus;
  // String deliveryCode;
  // int total;
  // int totalInr;
  // int totalUsd;
  // String netTotal;
  // String otherCharges;
  // String otherDiscounts;
  // String giftwrapCharges;
  // int expedited;
  // String sla;
  // int cod;
  // int tax;
  // String totalKeralaCess;
  // int discount;
  // String status;
  // dynamic subStatus;
  // int statusCode;
  // String masterStatus;
  // String paymentMethod;
  // String codRecievedHoverText;
  // int purposeOfShipment;
  // String channelCreatedAt;
  // String createdAt;
  // String orderDate;
  // String updatedAt;
  //
  // String invoiceNo;
  // DateTime invoiceDate;
  //
  // AwbData awbData;
  // OrderInsurance orderInsurance;
  // String returnPickupData;
  // String companyLogo;
  // int allowReturn;
  // int isReturn;
  // int isIncomplete;
  // List<dynamic> errors;
  // dynamic paymentCode;
  // String billingCity;
  // String billingName;
  // String billingEmail;
  // String billingPhone;
  // String billingAlternatePhone;
  // String billingStateName;
  // String billingAddress;
  // String billingCountryName;
  // String billingPincode;
  // String billingAddress2;
  // String billingMobileCountryCode;
  // String isdCode;
  // int billingStateId;
  // int billingCountryId;
  // String freightDescription;
  // String resellerName;
  // int shippingIsBilling;
  // dynamic companyName;
  // String shippingTitle;
  // bool allowChannelOrderSync;
  // String uibTooltipText;
  // dynamic apiOrderId;
  // int allowMultiship;
  // List<dynamic> otherSubOrders;
  //
  // String internationalB2B;
  // String fbaOrder;
  // String customClearanceMode;
  // int isOrderVerified;
  // ExtraInfo extraInfo;
  // PackageList packageList;
  // int dup;
  // bool isBlackboxSeller;
  // String shippingMethod;
  // List<dynamic> refundDetail;
  // PickupAddress pickupAddress;
  // String ewayBillNumber;
  // String ewayBillUrl;
  // bool ewayRequired;
  // String irnNo;
  // dynamic engage;
  // bool sellerCanEdit;
  // bool sellerCanCancell;
  // bool isPostShipStatus;
  // String orderTag;
  // String internationalOrderTag;
  // String qcStatus;
  // String onHoldReason;
  // List<dynamic> onHoldDocuments;
  // dynamic qcReason;
  // String qcImage;
  // List<dynamic> productQc;
  // List<dynamic> courierQcImage;
  // dynamic sellerRequest;
  // bool changePaymentMode;
  // String etdDate;
  // dynamic outForDeliveryDate;
  // dynamic deliveredDate;
  // String remittanceDate;
  // String remittanceUtr;
  // String remittanceStatus;
  // String shippingBill;
  // String quickPick;
  // String shippingBillNumber;
  // String comment;
  // List<dynamic> excData;
  // dynamic exchangeAwb;
  // dynamic exchangeStatus;
  // String rtoPrediction;
  // String marketplaceId;
  // String marketplaceName;
  // bool canEditDimension;
  // dynamic partialCodValue;
  // dynamic partialCodCollected;
  // bool insuranceExcluded;
  // String clusterCode;
  // TransactionDetail transactionDetail;
  // String fulfillmentTat;
  // dynamic wmsFulfillmentTatDatetime;
  // String fulfillmentStatus;
  // String qcBadImages;
  // String putawayReturnVideo;
  // FulfillmentDetails fulfillmentDetails;
  // List<dynamic> sender;
  // dynamic commission;
  // List<dynamic> receiver;
  // // bool couponIsVisible;
  // // String coupons;

  DataData({
    required this.products,
    required this.shipments,
    required this.others,

    // required this.id,
    // required this.channelId,
    // required this.lastMileAwb,
    // required this.lastMileAwbTrackUrl,
    // required this.lastMileCourierName,
    // required this.channelName,
    // required this.baseChannelCode,
    // required this.isInternational,
    // required this.isDocument,
    // required this.channelOrderId,
    // required this.customerName,
    // required this.customerEmail,
    // required this.customerPhone,
    // required this.customerAddress,
    // required this.customerAddress2,
    // required this.customerCity,
    // required this.rtoRisk,
    // required this.addressRisk,
    // required this.orderRisk,
    // required this.addressScore,
    // required this.addressCategory,
    // required this.rtoShow,
    // required this.customerState,
    // required this.customerPincode,
    // required this.customerCountry,
    // required this.pickupCode,
    // this.pickupLocation,
    // // required this.pickupLocationId,
    // // required this.pickupId,
    // required this.shipType,
    // required this.courierMode,
    // required this.currency,
    // required this.countryCode,
    // required this.exchangeRateUsd,
    // required this.exchangeRateInr,
    // required this.stateCode,
    // required this.paymentStatus,
    // required this.deliveryCode,
    // required this.total,
    // required this.totalInr,
    // required this.totalUsd,
    // required this.netTotal,
    // required this.otherCharges,
    // required this.otherDiscounts,
    // required this.giftwrapCharges,
    // required this.expedited,
    // required this.sla,
    // required this.cod,
    // required this.tax,
    // required this.totalKeralaCess,
    // required this.discount,
    // required this.status,
    // required this.subStatus,
    // required this.statusCode,
    // required this.masterStatus,
    // required this.paymentMethod,
    // required this.codRecievedHoverText,
    // required this.purposeOfShipment,
    // required this.channelCreatedAt,
    // required this.createdAt,
    // required this.orderDate,
    // required this.updatedAt,
    //
    //
    // required this.invoiceNo,
    // required this.invoiceDate,
    //
    // required this.awbData,
    // required this.orderInsurance,
    // required this.returnPickupData,
    // required this.companyLogo,
    // required this.allowReturn,
    // required this.isReturn,
    // required this.isIncomplete,
    // required this.errors,
    // required this.paymentCode,
    // required this.billingCity,
    // required this.billingName,
    // required this.billingEmail,
    // required this.billingPhone,
    // required this.billingAlternatePhone,
    // required this.billingStateName,
    // required this.billingAddress,
    // required this.billingCountryName,
    // required this.billingPincode,
    // required this.billingAddress2,
    // required this.billingMobileCountryCode,
    // required this.isdCode,
    // required this.billingStateId,
    // required this.billingCountryId,
    // required this.freightDescription,
    // required this.resellerName,
    // required this.shippingIsBilling,
    // required this.companyName,
    // required this.shippingTitle,
    // required this.allowChannelOrderSync,
    // required this.uibTooltipText,
    // required this.apiOrderId,
    // required this.allowMultiship,
    // required this.otherSubOrders,
    //
    // required this.internationalB2B,
    // required this.fbaOrder,
    // required this.customClearanceMode,
    // required this.isOrderVerified,
    // required this.extraInfo,
    // required this.packageList,
    // required this.dup,
    // required this.isBlackboxSeller,
    // required this.shippingMethod,
    // required this.refundDetail,
    // required this.pickupAddress,
    // required this.ewayBillNumber,
    // required this.ewayBillUrl,
    // required this.ewayRequired,
    // required this.irnNo,
    // required this.engage,
    // required this.sellerCanEdit,
    // required this.sellerCanCancell,
    // required this.isPostShipStatus,
    // required this.orderTag,
    // required this.internationalOrderTag,
    // required this.qcStatus,
    // required this.onHoldReason,
    // required this.onHoldDocuments,
    // required this.qcReason,
    // required this.qcImage,
    // required this.productQc,
    // required this.courierQcImage,
    // required this.sellerRequest,
    // required this.changePaymentMode,
    // required this.etdDate,
    // required this.outForDeliveryDate,
    // required this.deliveredDate,
    // required this.remittanceDate,
    // required this.remittanceUtr,
    // required this.remittanceStatus,
    // required this.shippingBill,
    // required this.quickPick,
    // required this.shippingBillNumber,
    // required this.comment,
    // required this.excData,
    // required this.exchangeAwb,
    // required this.exchangeStatus,
    // required this.rtoPrediction,
    // required this.marketplaceId,
    // required this.marketplaceName,
    // required this.canEditDimension,
    // required this.partialCodValue,
    // required this.partialCodCollected,
    // required this.insuranceExcluded,
    // required this.clusterCode,
    // required this.transactionDetail,
    // required this.fulfillmentTat,
    // required this.wmsFulfillmentTatDatetime,
    // required this.fulfillmentStatus,
    // required this.qcBadImages,
    // required this.putawayReturnVideo,
    // required this.fulfillmentDetails,
    // required this.sender,
    // required this.commission,
    // required this.receiver,
    // // required this.couponIsVisible,
    // // required this.coupons,
  });

  factory DataData.fromJson(Map<String, dynamic> json) => DataData(

    products: List<Product>.from(json["products"].map((x) => Product.fromJson(x))),
    others: Others.fromJson(json["others"]),
    shipments: Shipments.fromJson(json["shipments"]),

    // id: json["id"],
    // channelId: json["channel_id"],
    // lastMileAwb: json["last_mile_awb"],
    // lastMileAwbTrackUrl: json["last_mile_awb_track_url"],
    // lastMileCourierName: json["last_mile_courier_name"],
    // channelName: json["channel_name"],
    // baseChannelCode: json["base_channel_code"],
    // isInternational: json["is_international"],
    // isDocument: json["is_document"],
    // channelOrderId: json["channel_order_id"],
    // customerName: json["customer_name"],
    // customerEmail: json["customer_email"],
    // customerPhone: json["customer_phone"],
    // customerAddress: json["customer_address"],
    // customerAddress2: json["customer_address_2"],
    // customerCity: json["customer_city"],
    // rtoRisk: json["rto_risk"],
    // addressRisk: json["address_risk"],
    // orderRisk: json["order_risk"],
    // addressScore: json["address_score"],
    // addressCategory: json["address_category"],
    // rtoShow: json["rto_show"],
    // customerState: json["customer_state"],
    // customerPincode: json["customer_pincode"],
    // customerCountry: json["customer_country"],
    // pickupCode: json["pickup_code"],
    // pickupLocation: json["pickup_location"].toString(),
    // // pickupLocationId: json["pickup_location_id"],
    // // pickupId: json["pickup_id"].toString(),
    // shipType: json["ship_type"],
    // courierMode: json["courier_mode"],
    // currency: json["currency"],
    // countryCode: json["country_code"],
    // exchangeRateUsd: json["exchange_rate_usd"],
    // exchangeRateInr: json["exchange_rate_inr"],
    // stateCode: json["state_code"],
    // paymentStatus: json["payment_status"],
    // deliveryCode: json["delivery_code"],
    // total: json["total"],
    // totalInr: json["total_inr"],
    // totalUsd: json["total_usd"],
    // netTotal: json["net_total"],
    // otherCharges: json["other_charges"],
    // otherDiscounts: json["other_discounts"],
    // giftwrapCharges: json["giftwrap_charges"],
    // expedited: json["expedited"],
    // sla: json["sla"],
    // cod: json["cod"],
    // tax: json["tax"],
    // totalKeralaCess: json["total_kerala_cess"],
    // discount: json["discount"],
    // status: json["status"],
    // subStatus: json["sub_status"],
    // statusCode: json["status_code"],
    // masterStatus: json["master_status"],
    // paymentMethod: json["payment_method"],
    // codRecievedHoverText: json["cod_recieved_hover_text"],
    // purposeOfShipment: json["purpose_of_shipment"],
    // channelCreatedAt: json["channel_created_at"],
    // createdAt: json["created_at"],
    // orderDate: json["order_date"],
    // updatedAt: json["updated_at"],
    //
    // invoiceNo: json["invoice_no"],
    // invoiceDate: DateTime.parse(json["invoice_date"]),
    //
    // awbData: AwbData.fromJson(json["awb_data"]),
    // orderInsurance: OrderInsurance.fromJson(json["order_insurance"]),
    // returnPickupData: json["return_pickup_data"],
    // companyLogo: json["company_logo"],
    // allowReturn: json["allow_return"],
    // isReturn: json["is_return"],
    // isIncomplete: json["is_incomplete"],
    // errors: List<dynamic>.from(json["errors"].map((x) => x)),
    // paymentCode: json["payment_code"],
    // billingCity: json["billing_city"],
    // billingName: json["billing_name"],
    // billingEmail: json["billing_email"],
    // billingPhone: json["billing_phone"],
    // billingAlternatePhone: json["billing_alternate_phone"],
    // billingStateName: json["billing_state_name"],
    // billingAddress: json["billing_address"],
    // billingCountryName: json["billing_country_name"],
    // billingPincode: json["billing_pincode"],
    // billingAddress2: json["billing_address_2"],
    // billingMobileCountryCode: json["billing_mobile_country_code"],
    // isdCode: json["isd_code"],
    // billingStateId: json["billing_state_id"],
    // billingCountryId: json["billing_country_id"],
    // freightDescription: json["freight_description"],
    // resellerName: json["reseller_name"],
    // shippingIsBilling: json["shipping_is_billing"],
    // companyName: json["company_name"],
    // shippingTitle: json["shipping_title"],
    // allowChannelOrderSync: json["allow_channel_order_sync"],
    // uibTooltipText: json["uib-tooltip-text"],
    // apiOrderId: json["api_order_id"],
    // allowMultiship: json["allow_multiship"],
    // otherSubOrders: List<dynamic>.from(json["other_sub_orders"].map((x) => x)),
    //
    // internationalB2B: json["international_b2b"],
    // fbaOrder: json["fba_order"],
    // customClearanceMode: json["custom_clearance_mode"],
    // isOrderVerified: json["is_order_verified"],
    // extraInfo: ExtraInfo.fromJson(json["extra_info"]),
    // packageList: PackageList.fromJson(json["package_list"]),
    // dup: json["dup"],
    // isBlackboxSeller: json["is_blackbox_seller"],
    // shippingMethod: json["shipping_method"],
    // refundDetail: List<dynamic>.from(json["refund_detail"].map((x) => x)),
    // pickupAddress: PickupAddress.fromJson(json["pickup_address"]),
    // ewayBillNumber: json["eway_bill_number"],
    // ewayBillUrl: json["eway_bill_url"],
    // ewayRequired: json["eway_required"],
    // irnNo: json["irn_no"],
    // engage: json["engage"],
    // sellerCanEdit: json["seller_can_edit"],
    // sellerCanCancell: json["seller_can_cancell"],
    // isPostShipStatus: json["is_post_ship_status"],
    // orderTag: json["order_tag"],
    // internationalOrderTag: json["international_order_tag"],
    // qcStatus: json["qc_status"],
    // onHoldReason: json["on_hold_reason"],
    // onHoldDocuments: List<dynamic>.from(json["on_hold_documents"].map((x) => x)),
    // qcReason: json["qc_reason"],
    // qcImage: json["qc_image"],
    // productQc: List<dynamic>.from(json["product_qc"].map((x) => x)),
    // courierQcImage: List<dynamic>.from(json["courier_qc_image"].map((x) => x)),
    // sellerRequest: json["seller_request"],
    // changePaymentMode: json["change_payment_mode"],
    // etdDate: json["etd_date"],
    // outForDeliveryDate: json["out_for_delivery_date"],
    // deliveredDate: json["delivered_date"],
    // remittanceDate: json["remittance_date"],
    // remittanceUtr: json["remittance_utr"],
    // remittanceStatus: json["remittance_status"],
    // shippingBill: json["shipping_bill"],
    // quickPick: json["quick_pick"],
    // shippingBillNumber: json["shipping_bill_number"],
    // comment: json["comment"],
    // excData: List<dynamic>.from(json["exc_data"].map((x) => x)),
    // exchangeAwb: json["exchange_awb"],
    // exchangeStatus: json["exchange_status"],
    // rtoPrediction: json["rto_prediction"],
    // marketplaceId: json["marketplace_id"],
    // marketplaceName: json["marketplace_name"],
    // canEditDimension: json["can_edit_dimension"],
    // partialCodValue: json["partial_cod_value"],
    // partialCodCollected: json["partial_cod_collected"],
    // insuranceExcluded: json["insurance_excluded"],
    // clusterCode: json["cluster_code"],
    // transactionDetail: TransactionDetail.fromJson(json["transaction_detail"]),
    // fulfillmentTat: json["fulfillment_tat"],
    // wmsFulfillmentTatDatetime: json["wms_fulfillment_tat_datetime"],
    // fulfillmentStatus: json["fulfillment_status"],
    // qcBadImages: json["qc_bad_images"],
    // putawayReturnVideo: json["putaway_return_video"],
    // fulfillmentDetails: FulfillmentDetails.fromJson(json["fulfillment_details"]),
    // sender: List<dynamic>.from(json["sender"].map((x) => x)),
    // commission: json["commission"],
    // receiver: List<dynamic>.from(json["receiver"].map((x) => x)),
    // // couponIsVisible: json["coupon_is_visible"],
    // // coupons: json["coupons"],
  );

  Map<String, dynamic> toJson() => {
    "products": List<dynamic>.from(products.map((x) => x.toJson())),
    "shipments": shipments.toJson(),
    "others": others.toJson(),

    // "id": id,
    // "channel_id": channelId,
    // "last_mile_awb": lastMileAwb,
    // "last_mile_awb_track_url": lastMileAwbTrackUrl,
    // "last_mile_courier_name": lastMileCourierName,
    // "channel_name": channelName,
    // "base_channel_code": baseChannelCode,
    // "is_international": isInternational,
    // "is_document": isDocument,
    // "channel_order_id": channelOrderId,
    // "customer_name": customerName,
    // "customer_email": customerEmail,
    // "customer_phone": customerPhone,
    // "customer_address": customerAddress,
    // "customer_address_2": customerAddress2,
    // "customer_city": customerCity,
    // "rto_risk": rtoRisk,
    // "address_risk": addressRisk,
    // "order_risk": orderRisk,
    // "address_score": addressScore,
    // "address_category": addressCategory,
    // "rto_show": rtoShow,
    // "customer_state": customerState,
    // "customer_pincode": customerPincode,
    // "customer_country": customerCountry,
    // "pickup_code": pickupCode,
    // "pickup_location": pickupLocation,
    // // "pickup_location_id": pickupLocationId,
    // // "pickup_id": pickupId,
    // "ship_type": shipType,
    // "courier_mode": courierMode,
    // "currency": currency,
    // "country_code": countryCode,
    // "exchange_rate_usd": exchangeRateUsd,
    // "exchange_rate_inr": exchangeRateInr,
    // "state_code": stateCode,
    // "payment_status": paymentStatus,
    // "delivery_code": deliveryCode,
    // "total": total,
    // "total_inr": totalInr,
    // "total_usd": totalUsd,
    // "net_total": netTotal,
    // "other_charges": otherCharges,
    // "other_discounts": otherDiscounts,
    // "giftwrap_charges": giftwrapCharges,
    // "expedited": expedited,
    // "sla": sla,
    // "cod": cod,
    // "tax": tax,
    // "total_kerala_cess": totalKeralaCess,
    // "discount": discount,
    // "status": status,
    // "sub_status": subStatus,
    // "status_code": statusCode,
    // "master_status": masterStatus,
    // "payment_method": paymentMethod,
    // "cod_recieved_hover_text": codRecievedHoverText,
    // "purpose_of_shipment": purposeOfShipment,
    // "channel_created_at": channelCreatedAt,
    // "created_at": createdAt,
    // "order_date": orderDate,
    // "updated_at": updatedAt,
    //
    // "invoice_no": invoiceNo,
    // "invoice_date": invoiceDate.toIso8601String(),
    //
    // "awb_data": awbData.toJson(),
    // "order_insurance": orderInsurance.toJson(),
    // "return_pickup_data": returnPickupData,
    // "company_logo": companyLogo,
    // "allow_return": allowReturn,
    // "is_return": isReturn,
    // "is_incomplete": isIncomplete,
    // "errors": List<dynamic>.from(errors.map((x) => x)),
    // "payment_code": paymentCode,
    // "billing_city": billingCity,
    // "billing_name": billingName,
    // "billing_email": billingEmail,
    // "billing_phone": billingPhone,
    // "billing_alternate_phone": billingAlternatePhone,
    // "billing_state_name": billingStateName,
    // "billing_address": billingAddress,
    // "billing_country_name": billingCountryName,
    // "billing_pincode": billingPincode,
    // "billing_address_2": billingAddress2,
    // "billing_mobile_country_code": billingMobileCountryCode,
    // "isd_code": isdCode,
    // "billing_state_id": billingStateId,
    // "billing_country_id": billingCountryId,
    // "freight_description": freightDescription,
    // "reseller_name": resellerName,
    // "shipping_is_billing": shippingIsBilling,
    // "company_name": companyName,
    // "shipping_title": shippingTitle,
    // "allow_channel_order_sync": allowChannelOrderSync,
    // "uib-tooltip-text": uibTooltipText,
    // "api_order_id": apiOrderId,
    // "allow_multiship": allowMultiship,
    // "other_sub_orders": List<dynamic>.from(otherSubOrders.map((x) => x)),
    //
    // "international_b2b": internationalB2B,
    // "fba_order": fbaOrder,
    // "custom_clearance_mode": customClearanceMode,
    // "is_order_verified": isOrderVerified,
    // "extra_info": extraInfo.toJson(),
    // "package_list": packageList.toJson(),
    // "dup": dup,
    // "is_blackbox_seller": isBlackboxSeller,
    // "shipping_method": shippingMethod,
    // "refund_detail": List<dynamic>.from(refundDetail.map((x) => x)),
    // "pickup_address": pickupAddress.toJson(),
    // "eway_bill_number": ewayBillNumber,
    // "eway_bill_url": ewayBillUrl,
    // "eway_required": ewayRequired,
    // "irn_no": irnNo,
    // "engage": engage,
    // "seller_can_edit": sellerCanEdit,
    // "seller_can_cancell": sellerCanCancell,
    // "is_post_ship_status": isPostShipStatus,
    // "order_tag": orderTag,
    // "international_order_tag": internationalOrderTag,
    // "qc_status": qcStatus,
    // "on_hold_reason": onHoldReason,
    // "on_hold_documents": List<dynamic>.from(onHoldDocuments.map((x) => x)),
    // "qc_reason": qcReason,
    // "qc_image": qcImage,
    // "product_qc": List<dynamic>.from(productQc.map((x) => x)),
    // "courier_qc_image": List<dynamic>.from(courierQcImage.map((x) => x)),
    // "seller_request": sellerRequest,
    // "change_payment_mode": changePaymentMode,
    // "etd_date": etdDate,
    // "out_for_delivery_date": outForDeliveryDate,
    // "delivered_date": deliveredDate,
    // "remittance_date": remittanceDate,
    // "remittance_utr": remittanceUtr,
    // "remittance_status": remittanceStatus,
    // "shipping_bill": shippingBill,
    // "quick_pick": quickPick,
    // "shipping_bill_number": shippingBillNumber,
    // "comment": comment,
    // "exc_data": List<dynamic>.from(excData.map((x) => x)),
    // "exchange_awb": exchangeAwb,
    // "exchange_status": exchangeStatus,
    // "rto_prediction": rtoPrediction,
    // "marketplace_id": marketplaceId,
    // "marketplace_name": marketplaceName,
    // "can_edit_dimension": canEditDimension,
    // "partial_cod_value": partialCodValue,
    // "partial_cod_collected": partialCodCollected,
    // "insurance_excluded": insuranceExcluded,
    // "cluster_code": clusterCode,
    // "transaction_detail": transactionDetail.toJson(),
    // "fulfillment_tat": fulfillmentTat,
    // "wms_fulfillment_tat_datetime": wmsFulfillmentTatDatetime,
    // "fulfillment_status": fulfillmentStatus,
    // "qc_bad_images": qcBadImages,
    // "putaway_return_video": putawayReturnVideo,
    // "fulfillment_details": fulfillmentDetails.toJson(),
    // "sender": List<dynamic>.from(sender.map((x) => x)),
    // "commission": commission,
    // "receiver": List<dynamic>.from(receiver.map((x) => x)),
    // // "coupon_is_visible": couponIsVisible,
    // // "coupons": coupons,
  };
}

// class AwbData {
//   String awb;
//   int appliedWeight;
//   String chargedWeight;
//   String billedWeight;
//   String routingCode;
//   String rtoRoutingCode;
//   Charges charges;
//
//   AwbData({
//     required this.awb,
//     required this.appliedWeight,
//     required this.chargedWeight,
//     required this.billedWeight,
//     required this.routingCode,
//     required this.rtoRoutingCode,
//     required this.charges,
//   });
//
//   factory AwbData.fromJson(Map<String, dynamic> json) => AwbData(
//     awb: json["awb"],
//     appliedWeight: json["applied_weight"],
//     chargedWeight: json["charged_weight"],
//     billedWeight: json["billed_weight"],
//     routingCode: json["routing_code"],
//     rtoRoutingCode: json["rto_routing_code"],
//     charges: Charges.fromJson(json["charges"]),
//   );
//
//   Map<String, dynamic> toJson() => {
//     "awb": awb,
//     "applied_weight": appliedWeight,
//     "charged_weight": chargedWeight,
//     "billed_weight": billedWeight,
//     "routing_code": routingCode,
//     "rto_routing_code": rtoRoutingCode,
//     "charges": charges.toJson(),
//   };
// }

// class Charges {
//   String zone;
//   String codCharges;
//   String appliedWeightAmount;
//   String freightCharges;
//   String appliedWeight;
//   String chargedWeight;
//   String chargedWeightAmount;
//   String chargedWeightAmountRto;
//   String appliedWeightAmountRto;
//   String billingAmount;
//   String serviceTypeId;
//
//   Charges({
//     required this.zone,
//     required this.codCharges,
//     required this.appliedWeightAmount,
//     required this.freightCharges,
//     required this.appliedWeight,
//     required this.chargedWeight,
//     required this.chargedWeightAmount,
//     required this.chargedWeightAmountRto,
//     required this.appliedWeightAmountRto,
//     required this.billingAmount,
//     required this.serviceTypeId,
//   });
//
//   factory Charges.fromJson(Map<String, dynamic> json) => Charges(
//     zone: json["zone"],
//     codCharges: json["cod_charges"],
//     appliedWeightAmount: json["applied_weight_amount"],
//     freightCharges: json["freight_charges"],
//     appliedWeight: json["applied_weight"],
//     chargedWeight: json["charged_weight"],
//     chargedWeightAmount: json["charged_weight_amount"],
//     chargedWeightAmountRto: json["charged_weight_amount_rto"],
//     appliedWeightAmountRto: json["applied_weight_amount_rto"],
//     billingAmount: json["billing_amount"],
//     serviceTypeId: json["service_type_id"],
//   );
//
//   Map<String, dynamic> toJson() => {
//     "zone": zone,
//     "cod_charges": codCharges,
//     "applied_weight_amount": appliedWeightAmount,
//     "freight_charges": freightCharges,
//     "applied_weight": appliedWeight,
//     "charged_weight": chargedWeight,
//     "charged_weight_amount": chargedWeightAmount,
//     "charged_weight_amount_rto": chargedWeightAmountRto,
//     "applied_weight_amount_rto": appliedWeightAmountRto,
//     "billing_amount": billingAmount,
//     "service_type_id": serviceTypeId,
//   };
// }
//
// class ExtraInfo {
//   String addressCategory;
//   String addressRisk;
//   String addressScore;
//   bool appliedSrChallan;
//   String buyerDndStatus;
//   bool insuraceOptedAtOrderCreation;
//   InsuranceConfigSnapshot insuranceConfigSnapshot;
//   int isDocument;
//   int isPromiseAssured;
//   OrderMetadata orderMetadata;
//   String orderRisk;
//   String orderRiskTags;
//   String orderType;
//   bool otherCourierDgStatus;
//   String rtoPredEnable;
//   String rtoReason;
//   String rtoReasonCode;
//   String rtoRisk;
//
//   ExtraInfo({
//     required this.addressCategory,
//     required this.addressRisk,
//     required this.addressScore,
//     required this.appliedSrChallan,
//     required this.buyerDndStatus,
//     required this.insuraceOptedAtOrderCreation,
//     required this.insuranceConfigSnapshot,
//     required this.isDocument,
//     required this.isPromiseAssured,
//     required this.orderMetadata,
//     required this.orderRisk,
//     required this.orderRiskTags,
//     required this.orderType,
//     required this.otherCourierDgStatus,
//     required this.rtoPredEnable,
//     required this.rtoReason,
//     required this.rtoReasonCode,
//     required this.rtoRisk,
//   });
//
//   factory ExtraInfo.fromJson(Map<String, dynamic> json) => ExtraInfo(
//     addressCategory: json["address_category"],
//     addressRisk: json["address_risk"],
//     addressScore: json["address_score"],
//     appliedSrChallan: json["applied_sr_challan"],
//     buyerDndStatus: json["buyer_dnd_status"],
//     insuraceOptedAtOrderCreation: json["insurace_opted_at_order_creation"],
//     insuranceConfigSnapshot: InsuranceConfigSnapshot.fromJson(json["insurance_config_snapshot"]),
//     isDocument: json["is_document"],
//     isPromiseAssured: json["is_promise_assured"],
//     orderMetadata: OrderMetadata.fromJson(json["order_metadata"]),
//     orderRisk: json["order_risk"],
//     orderRiskTags: json["order_risk_tags"],
//     orderType: json["order_type"],
//     otherCourierDgStatus: json["other_courier_dg_status"],
//     rtoPredEnable: json["rto_pred_enable"],
//     rtoReason: json["rto_reason"],
//     rtoReasonCode: json["rto_reason_code"],
//     rtoRisk: json["rto_risk"],
//   );
//
//   Map<String, dynamic> toJson() => {
//     "address_category": addressCategory,
//     "address_risk": addressRisk,
//     "address_score": addressScore,
//     "applied_sr_challan": appliedSrChallan,
//     "buyer_dnd_status": buyerDndStatus,
//     "insurace_opted_at_order_creation": insuraceOptedAtOrderCreation,
//     "insurance_config_snapshot": insuranceConfigSnapshot.toJson(),
//     "is_document": isDocument,
//     "is_promise_assured": isPromiseAssured,
//     "order_metadata": orderMetadata.toJson(),
//     "order_risk": orderRisk,
//     "order_risk_tags": orderRiskTags,
//     "order_type": orderType,
//     "other_courier_dg_status": otherCourierDgStatus,
//     "rto_pred_enable": rtoPredEnable,
//     "rto_reason": rtoReason,
//     "rto_reason_code": rtoReasonCode,
//     "rto_risk": rtoRisk,
//   };
// }
//
// class InsuranceConfigSnapshot {
//   int configOverwriteBySeller;
//   CourierConfig courierConfig;
//   int finalMaximumInsuranceLiability;
//   int finalMinimumInsuranceThreshold;
//   SellerConfig sellerConfig;
//   TierConfig tierConfig;
//
//   InsuranceConfigSnapshot({
//     required this.configOverwriteBySeller,
//     required this.courierConfig,
//     required this.finalMaximumInsuranceLiability,
//     required this.finalMinimumInsuranceThreshold,
//     required this.sellerConfig,
//     required this.tierConfig,
//   });
//
//   factory InsuranceConfigSnapshot.fromJson(Map<String, dynamic> json) => InsuranceConfigSnapshot(
//     configOverwriteBySeller: json["config_overwrite_by_seller"],
//     courierConfig: CourierConfig.fromJson(json["courier_config"]),
//     finalMaximumInsuranceLiability: json["final_maximum_insurance_liability"],
//     finalMinimumInsuranceThreshold: json["final_minimum_insurance_threshold"],
//     sellerConfig: SellerConfig.fromJson(json["seller_config"]),
//     tierConfig: TierConfig.fromJson(json["tier_config"]),
//   );
//
//   Map<String, dynamic> toJson() => {
//     "config_overwrite_by_seller": configOverwriteBySeller,
//     "courier_config": courierConfig.toJson(),
//     "final_maximum_insurance_liability": finalMaximumInsuranceLiability,
//     "final_minimum_insurance_threshold": finalMinimumInsuranceThreshold,
//     "seller_config": sellerConfig.toJson(),
//     "tier_config": tierConfig.toJson(),
//   };
// }
//
// class CourierConfig {
//   int courierId;
//   String courierName;
//   int maximumInsuranceLiability;
//   int secureShipmentDisabled;
//
//   CourierConfig({
//     required this.courierId,
//     required this.courierName,
//     required this.maximumInsuranceLiability,
//     required this.secureShipmentDisabled,
//   });
//
//   factory CourierConfig.fromJson(Map<String, dynamic> json) => CourierConfig(
//     courierId: json["courier_id"],
//     courierName: json["courier_name"],
//     maximumInsuranceLiability: json["maximum_insurance_liability"],
//     secureShipmentDisabled: json["secure_shipment_disabled"],
//   );
//
//   Map<String, dynamic> toJson() => {
//     "courier_id": courierId,
//     "courier_name": courierName,
//     "maximum_insurance_liability": maximumInsuranceLiability,
//     "secure_shipment_disabled": secureShipmentDisabled,
//   };
// }
//
// class SellerConfig {
//   int insuranceConfigSet;
//   int maximumInsuranceLiability;
//   int minimumInsuranceThreshold;
//   int returnClaimPercent;
//   int rtoClaimPercent;
//   int secureShipmentDisabled;
//
//   SellerConfig({
//     required this.insuranceConfigSet,
//     required this.maximumInsuranceLiability,
//     required this.minimumInsuranceThreshold,
//     required this.returnClaimPercent,
//     required this.rtoClaimPercent,
//     required this.secureShipmentDisabled,
//   });
//
//   factory SellerConfig.fromJson(Map<String, dynamic> json) => SellerConfig(
//     insuranceConfigSet: json["insurance_config_set"],
//     maximumInsuranceLiability: json["maximum_insurance_liability"],
//     minimumInsuranceThreshold: json["minimum_insurance_threshold"],
//     returnClaimPercent: json["return_claim_percent"],
//     rtoClaimPercent: json["rto_claim_percent"],
//     secureShipmentDisabled: json["secure_shipment_disabled"],
//   );
//
//   Map<String, dynamic> toJson() => {
//     "insurance_config_set": insuranceConfigSet,
//     "maximum_insurance_liability": maximumInsuranceLiability,
//     "minimum_insurance_threshold": minimumInsuranceThreshold,
//     "return_claim_percent": returnClaimPercent,
//     "rto_claim_percent": rtoClaimPercent,
//     "secure_shipment_disabled": secureShipmentDisabled,
//   };
// }
//
// class TierConfig {
//   int maximumInsuranceLiability;
//   int minimumInsuranceThreshold;
//
//   TierConfig({
//     required this.maximumInsuranceLiability,
//     required this.minimumInsuranceThreshold,
//   });
//
//   factory TierConfig.fromJson(Map<String, dynamic> json) => TierConfig(
//     maximumInsuranceLiability: json["maximum_insurance_liability"],
//     minimumInsuranceThreshold: json["minimum_insurance_threshold"],
//   );
//
//   Map<String, dynamic> toJson() => {
//     "maximum_insurance_liability": maximumInsuranceLiability,
//     "minimum_insurance_threshold": minimumInsuranceThreshold,
//   };
// }
//
// class OrderMetadata {
//   String clientIp;
//   bool device;
//   bool isInsuranceOpt;
//   String platform;
//   String requestType;
//   String type;
//
//   OrderMetadata({
//     required this.clientIp,
//     required this.device,
//     required this.isInsuranceOpt,
//     required this.platform,
//     required this.requestType,
//     required this.type,
//   });
//
//   factory OrderMetadata.fromJson(Map<String, dynamic> json) => OrderMetadata(
//     clientIp: json["client_ip"],
//     device: json["device"],
//     isInsuranceOpt: json["is_insurance_opt"],
//     platform: json["platform"],
//     requestType: json["request_type"],
//     type: json["type"],
//   );
//
//   Map<String, dynamic> toJson() => {
//     "client_ip": clientIp,
//     "device": device,
//     "is_insurance_opt": isInsuranceOpt,
//     "platform": platform,
//     "request_type": requestType,
//     "type": type,
//   };
// }
//
// class FulfillmentDetails {
//   String srfPackagingMaterial;
//   String srfAdditionalMaterial;
//
//   FulfillmentDetails({
//     required this.srfPackagingMaterial,
//     required this.srfAdditionalMaterial,
//   });
//
//   factory FulfillmentDetails.fromJson(Map<String, dynamic> json) => FulfillmentDetails(
//     srfPackagingMaterial: json["srf_packaging_material"],
//     srfAdditionalMaterial: json["srf_additional_material"],
//   );
//
//   Map<String, dynamic> toJson() => {
//     "srf_packaging_material": srfPackagingMaterial,
//     "srf_additional_material": srfAdditionalMaterial,
//   };
// }
//
// class OrderInsurance {
//   String insuranceStatus;
//   String policyNo;
//   bool claimEnable;
//
//   OrderInsurance({
//     required this.insuranceStatus,
//     required this.policyNo,
//     required this.claimEnable,
//   });
//
//   factory OrderInsurance.fromJson(Map<String, dynamic> json) => OrderInsurance(
//     insuranceStatus: json["insurance_status"],
//     policyNo: json["policy_no"],
//     claimEnable: json["claim_enable"],
//   );
//
//   Map<String, dynamic> toJson() => {
//     "insurance_status": insuranceStatus,
//     "policy_no": policyNo,
//     "claim_enable": claimEnable,
//   };
// }

class Others {
  String? billingAddress;
  String? billingAddress2;
  String? billingName;
  String? billingPhone;

  // String billingAlternatePhone;
  // String billingCity;
  // String billingCountry;
  // String billingEmail;
  // String billingIsdCode;
  //
  // String billingPincode;
  // String billingState;
  // dynamic buyerPsid;
  // int cargoxDeminimis;
  // dynamic clientId;
  // dynamic companyName;
  // dynamic currencyCode;
  // String customClearanceMode;
  // dynamic customerGstin;
  // String customerIsdCode;
  // String dimensions;
  // String ewayBillNumber;
  // String fbaAddressId;
  // String fbaOrder;
  // dynamic invoiceAmount;
  // String invoiceBilligName;
  // dynamic invoiceDate;
  // dynamic invoiceNumber;
  // String isB2BInternational;
  // int isHeavy;
  // int isOrderVerified;
  // int isPalletisation;
  // int isSelfDrop;
  // String mpsData;
  // // List<OrderItem> orderItems;
  // String orderVerifiedAt;
  // int packageCount;
  // dynamic packagingUnitDetails;
  // int quantity;
  // dynamic resellerName;
  // bool selfShip;
  // dynamic shipDate;
  // int shippingCharges;
  // String shippingServiceType;
  // String sourceName;
  // String storeRushPromiseSla;
  // String transactionDateTime;
  // String transactionId;
  // dynamic vendorCode;
  // dynamic vendorId;
  // String weight;

  Others({
     this.billingAddress,
     this.billingAddress2,
     this.billingName,
     this.billingPhone,

    // required this.billingAlternatePhone,
    // required this.billingCity,
    // required this.billingCountry,
    // required this.billingEmail,
    // required this.billingIsdCode,
    //
    // required this.billingPincode,
    // required this.billingState,
    // required this.buyerPsid,
    // required this.cargoxDeminimis,
    // required this.clientId,
    // required this.companyName,
    // required this.currencyCode,
    // required this.customClearanceMode,
    // required this.customerGstin,
    // required this.customerIsdCode,
    // required this.dimensions,
    // required this.ewayBillNumber,
    // required this.fbaAddressId,
    // required this.fbaOrder,
    // required this.invoiceAmount,
    // required this.invoiceBilligName,
    // required this.invoiceDate,
    // required this.invoiceNumber,
    // required this.isB2BInternational,
    // required this.isHeavy,
    // required this.isOrderVerified,
    // required this.isPalletisation,
    // required this.isSelfDrop,
    // required this.mpsData,
    // // required this.orderItems,
    // required this.orderVerifiedAt,
    // required this.packageCount,
    // required this.packagingUnitDetails,
    // required this.quantity,
    // required this.resellerName,
    // required this.selfShip,
    // required this.shipDate,
    // required this.shippingCharges,
    // required this.shippingServiceType,
    // required this.sourceName,
    // required this.storeRushPromiseSla,
    // required this.transactionDateTime,
    // required this.transactionId,
    // required this.vendorCode,
    // required this.vendorId,
    // required this.weight,
  });

  factory Others.fromJson(Map<String, dynamic> json) => Others(
    billingAddress: json["billing_address"].toString(),
    billingAddress2: json["billing_address_2"].toString(),
    billingName: json["billing_name"].toString(),
    billingPhone: json["billing_phone"].toString(),

    // billingAlternatePhone: json["billing_alternate_phone"],
    // billingCity: json["billing_city"],
    // billingCountry: json["billing_country"],
    // billingEmail: json["billing_email"],
    // billingIsdCode: json["billing_isd_code"],
    //
    // billingPincode: json["billing_pincode"],
    // billingState: json["billing_state"],
    // buyerPsid: json["buyer_psid"],
    // cargoxDeminimis: json["cargox_deminimis"],
    // clientId: json["client_id"],
    // companyName: json["company_name"],
    // currencyCode: json["currency_code"],
    // customClearanceMode: json["custom_clearance_mode"],
    // customerGstin: json["customer_gstin"],
    // customerIsdCode: json["customer_isd_code"],
    // dimensions: json["dimensions"],
    // ewayBillNumber: json["eway_bill_number"],
    // fbaAddressId: json["fba_address_id"],
    // fbaOrder: json["fba_order"],
    // invoiceAmount: json["invoice_amount"],
    // invoiceBilligName: json["invoice_billig_name"],
    // invoiceDate: json["invoice_date"],
    // invoiceNumber: json["invoice_number"],
    // isB2BInternational: json["is_b2b_international"],
    // isHeavy: json["is_heavy"],
    // isOrderVerified: json["is_order_verified"],
    // isPalletisation: json["is_palletisation"],
    // isSelfDrop: json["is_self_drop"],
    // mpsData: json["mps_data"],
    // // orderItems: List<OrderItem>.from(json["order_items"].map((x) => OrderItem.fromJson(x))),
    // orderVerifiedAt: json["order_verified_at"],
    // packageCount: json["package_count"],
    // packagingUnitDetails: json["packaging_unit_details"],
    // quantity: json["quantity"],
    // resellerName: json["reseller_name"],
    // selfShip: json["self_ship"],
    // shipDate: json["ship_date"],
    // shippingCharges: json["shipping_charges"],
    // shippingServiceType: json["shipping_service_type"],
    // sourceName: json["source_name"],
    // storeRushPromiseSla: json["store_rush_promise_sla"],
    // transactionDateTime: json["transaction_date_time"],
    // transactionId: json["transaction_id"],
    // vendorCode: json["vendor_code"],
    // vendorId: json["vendor_id"],
    // weight: json["weight"],
  );

  Map<String, dynamic> toJson() => {
    "billing_address": billingAddress,
    "billing_address_2": billingAddress2,
    "billing_name": billingName,
    "billing_phone": billingPhone,

    // "billing_alternate_phone": billingAlternatePhone,
    // "billing_city": billingCity,
    // "billing_country": billingCountry,
    // "billing_email": billingEmail,
    // "billing_isd_code": billingIsdCode,
    //
    // "billing_pincode": billingPincode,
    // "billing_state": billingState,
    // "buyer_psid": buyerPsid,
    // "cargox_deminimis": cargoxDeminimis,
    // "client_id": clientId,
    // "company_name": companyName,
    // "currency_code": currencyCode,
    // "custom_clearance_mode": customClearanceMode,
    // "customer_gstin": customerGstin,
    // "customer_isd_code": customerIsdCode,
    // "dimensions": dimensions,
    // "eway_bill_number": ewayBillNumber,
    // "fba_address_id": fbaAddressId,
    // "fba_order": fbaOrder,
    // "invoice_amount": invoiceAmount,
    // "invoice_billig_name": invoiceBilligName,
    // "invoice_date": invoiceDate,
    // "invoice_number": invoiceNumber,
    // "is_b2b_international": isB2BInternational,
    // "is_heavy": isHeavy,
    // "is_order_verified": isOrderVerified,
    // "is_palletisation": isPalletisation,
    // "is_self_drop": isSelfDrop,
    // "mps_data": mpsData,
    // // "order_items": List<dynamic>.from(orderItems.map((x) => x.toJson())),
    // "order_verified_at": orderVerifiedAt,
    // "package_count": packageCount,
    // "packaging_unit_details": packagingUnitDetails,
    // "quantity": quantity,
    // "reseller_name": resellerName,
    // "self_ship": selfShip,
    // "ship_date": shipDate,
    // "shipping_charges": shippingCharges,
    // "shipping_service_type": shippingServiceType,
    // "source_name": sourceName,
    // "store_rush_promise_sla": storeRushPromiseSla,
    // "transaction_date_time": transactionDateTime,
    // "transaction_id": transactionId,
    // "vendor_code": vendorCode,
    // "vendor_id": vendorId,
    // "weight": weight,
  };
}

// class OrderItem {
//   String discount;
//   String hsn;
//   String name;
//   int sellingPrice;
//   String sku;
//   String tax;
//   int units;
//
//   OrderItem({
//     required this.discount,
//     required this.hsn,
//     required this.name,
//     required this.sellingPrice,
//     required this.sku,
//     required this.tax,
//     required this.units,
//   });
//
//   factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
//     discount: json["discount"],
//     hsn: json["hsn"],
//     name: json["name"],
//     sellingPrice: json["selling_price"],
//     sku: json["sku"],
//     tax: json["tax"],
//     units: json["units"],
//   );
//
//   Map<String, dynamic> toJson() => {
//     "discount": discount,
//     "hsn": hsn,
//     "name": name,
//     "selling_price": sellingPrice,
//     "sku": sku,
//     "tax": tax,
//     "units": units,
//   };
// }
//
// class PackageList {
//   String packages;
//   bool selected;
//   bool selectItem;
//   List<dynamic> allPackages;
//
//   PackageList({
//     required this.packages,
//     required this.selected,
//     required this.selectItem,
//     required this.allPackages,
//   });
//
//   factory PackageList.fromJson(Map<String, dynamic> json) => PackageList(
//     packages: json["packages"],
//     selected: json["selected"],
//     selectItem: json["select_item"],
//     allPackages: List<dynamic>.from(json["all_packages"].map((x) => x)),
//   );
//
//   Map<String, dynamic> toJson() => {
//     "packages": packages,
//     "selected": selected,
//     "select_item": selectItem,
//     "all_packages": List<dynamic>.from(allPackages.map((x) => x)),
//   };
// }
//
// class PickupAddress {
//   int id;
//   String pinCode;
//   String pickupCode;
//   String name;
//   String phone;
//   int phoneVerified;
//   String address;
//   String address2;
//   String city;
//   String state;
//   String country;
//   String email;
//   String lat;
//   String long;
//   int pickupAddressNew;
//
//   PickupAddress({
//     required this.id,
//     required this.pinCode,
//     required this.pickupCode,
//     required this.name,
//     required this.phone,
//     required this.phoneVerified,
//     required this.address,
//     required this.address2,
//     required this.city,
//     required this.state,
//     required this.country,
//     required this.email,
//     required this.lat,
//     required this.long,
//     required this.pickupAddressNew,
//   });
//
//   factory PickupAddress.fromJson(Map<String, dynamic> json) => PickupAddress(
//     id: json["id"],
//     pinCode: json["pin_code"],
//     pickupCode: json["pickup_code"],
//     name: json["name"],
//     phone: json["phone"],
//     phoneVerified: json["phone_verified"],
//     address: json["address"],
//     address2: json["address_2"],
//     city: json["city"],
//     state: json["state"],
//     country: json["country"],
//     email: json["email"],
//     lat: json["lat"],
//     long: json["long"],
//     pickupAddressNew: json["new"],
//   );
//
//   Map<String, dynamic> toJson() => {
//     "id": id,
//     "pin_code": pinCode,
//     "pickup_code": pickupCode,
//     "name": name,
//     "phone": phone,
//     "phone_verified": phoneVerified,
//     "address": address,
//     "address_2": address2,
//     "city": city,
//     "state": state,
//     "country": country,
//     "email": email,
//     "lat": lat,
//     "long": long,
//     "new": pickupAddressNew,
//   };
// }

class Product {
  // int id;
  int? orderId;
  String? description;
  // int productId;
  // String name;
  // String sku;
  //
  // String channelOrderProductId;
  // String channelSku;
  // String hsn;
  // dynamic model;
  // dynamic manufacturer;
  // dynamic brand;
  // dynamic color;
  // dynamic size;
  // String customField;
  // String customFieldValue;
  // String customFieldValueString;
  // int weight;
  // String dimensions;
  // int price;
  // int cost;
  // int mrp;
  // int quantity;
  // int returnableQuantity;
  // int tax;
  // int status;
  // int netTotal;
  // int discount;
  // List<dynamic> productOptions;
  // int sellingPrice;
  // int taxPercentage;
  // int discountIncludingTax;
  // String channelCategory;
  // String packagingMaterial;
  // String additionalMaterial;
  // String isFreeProduct;
  // String package;
  // String packageHeight;
  // String packageLength;
  // String packageWeight;
  // String packageWidth;

  Product({
    // required this.id,
     this.orderId,
     this.description,

    // required this.productId,
    // required this.name,
    // required this.sku,
    //
    // required this.channelOrderProductId,
    // required this.channelSku,
    // required this.hsn,
    // required this.model,
    // required this.manufacturer,
    // required this.brand,
    // required this.color,
    // required this.size,
    // required this.customField,
    // required this.customFieldValue,
    // required this.customFieldValueString,
    // required this.weight,
    // required this.dimensions,
    // required this.price,
    // required this.cost,
    // required this.mrp,
    // required this.quantity,
    // required this.returnableQuantity,
    // required this.tax,
    // required this.status,
    // required this.netTotal,
    // required this.discount,
    // required this.productOptions,
    // required this.sellingPrice,
    // required this.taxPercentage,
    // required this.discountIncludingTax,
    // required this.channelCategory,
    // required this.packagingMaterial,
    // required this.additionalMaterial,
    // required this.isFreeProduct,
    // required this.package,
    // required this.packageHeight,
    // required this.packageLength,
    // required this.packageWeight,
    // required this.packageWidth,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    // id: json["id"],
    orderId: json["order_id"],
    description: json["description"].toString(),

    // productId: json["product_id"],
    // name: json["name"],
    // sku: json["sku"],
    //
    // channelOrderProductId: json["channel_order_product_id"],
    // channelSku: json["channel_sku"],
    // hsn: json["hsn"],
    // model: json["model"],
    // manufacturer: json["manufacturer"],
    // brand: json["brand"],
    // color: json["color"],
    // size: json["size"],
    // customField: json["custom_field"],
    // customFieldValue: json["custom_field_value"],
    // customFieldValueString: json["custom_field_value_string"],
    // weight: json["weight"],
    // dimensions: json["dimensions"],
    // price: json["price"],
    // cost: json["cost"],
    // mrp: json["mrp"],
    // quantity: json["quantity"],
    // returnableQuantity: json["returnable_quantity"],
    // tax: json["tax"],
    // status: json["status"],
    // netTotal: json["net_total"],
    // discount: json["discount"],
    // productOptions: List<dynamic>.from(json["product_options"].map((x) => x)),
    // sellingPrice: json["selling_price"],
    // taxPercentage: json["tax_percentage"],
    // discountIncludingTax: json["discount_including_tax"],
    // channelCategory: json["channel_category"],
    // packagingMaterial: json["packaging_material"],
    // additionalMaterial: json["additional_material"],
    // isFreeProduct: json["is_free_product"],
    // package: json["package"],
    // packageHeight: json["package_height"],
    // packageLength: json["package_length"],
    // packageWeight: json["package_weight"],
    // packageWidth: json["package_width"],
  );

  Map<String, dynamic> toJson() => {
    // "id": id,
    "order_id": orderId,
    "description": description,

    // "product_id": productId,
    // "name": name,
    // "sku": sku,
    // "description": description,
    // "channel_order_product_id": channelOrderProductId,
    // "channel_sku": channelSku,
    // "hsn": hsn,
    // "model": model,
    // "manufacturer": manufacturer,
    // "brand": brand,
    // "color": color,
    // "size": size,
    // "custom_field": customField,
    // "custom_field_value": customFieldValue,
    // "custom_field_value_string": customFieldValueString,
    // "weight": weight,
    // "dimensions": dimensions,
    // "price": price,
    // "cost": cost,
    // "mrp": mrp,
    // "quantity": quantity,
    // "returnable_quantity": returnableQuantity,
    // "tax": tax,
    // "status": status,
    // "net_total": netTotal,
    // "discount": discount,
    // "product_options": List<dynamic>.from(productOptions.map((x) => x)),
    // "selling_price": sellingPrice,
    // "tax_percentage": taxPercentage,
    // "discount_including_tax": discountIncludingTax,
    // "channel_category": channelCategory,
    // "packaging_material": packagingMaterial,
    // "additional_material": additionalMaterial,
    // "is_free_product": isFreeProduct,
    // "package": package,
    // "package_height": packageHeight,
    // "package_length": packageLength,
    // "package_weight": packageWeight,
    // "package_width": packageWidth,
  };
}

class Shipments {

  String? awb;
  int? quantity;
  String? courier;
  String? manifestId;

  // int id;
  // int orderId;
  // int channelId;
  // String code;
  // String cost;
  // String tax;
  //
  // dynamic lastMileAwb;
  // String rtoAwb;
  // DateTime awbAssignDate;
  // String etd;
  // String deliveredDate;
  //
  // String codCharges;
  // int weight;
  // double volumetricWeight;
  // String dimensions;
  // String comment;
  //
  // int courierId;
  //
  // bool manifestEscalate;
  // String status;
  // String isdCode;
  // String createdAt;
  // String updatedAt;
  // dynamic pod;
  // String ewayBillNumber;
  // dynamic ewayBillDate;
  // int length;
  // int breadth;
  // int height;
  // String rtoInitiatedDate;
  // String rtoDeliveredDate;
  // String? shippedDate;
  // String packageImages;
  // bool isRto;
  // bool ewayRequired;
  // String invoiceLink;
  // int isDarkstoreCourier;
  // String courierCustomRule;
  // bool isSingleShipment;
  // String pickupScheduledDate;
  // dynamic orderProductId;
  // dynamic number;
  // dynamic name;
  // dynamic orderItemId;

  Shipments({

    required this.awb,
    required this.quantity,
    required this.courier,
    required this.manifestId,

    // required this.id,
    // required this.orderId,
    // required this.channelId,
    // required this.code,
    // required this.cost,
    // required this.tax,
    //
    // required this.lastMileAwb,
    // required this.rtoAwb,
    // required this.awbAssignDate,
    // required this.etd,
    // required this.deliveredDate,
    //
    // required this.codCharges,
    // required this.weight,
    // required this.volumetricWeight,
    // required this.dimensions,
    // required this.comment,
    //
    // required this.courierId,
    //
    // required this.manifestEscalate,
    // required this.status,
    // required this.isdCode,
    // required this.createdAt,
    // required this.updatedAt,
    // required this.pod,
    // required this.ewayBillNumber,
    // required this.ewayBillDate,
    // required this.length,
    // required this.breadth,
    // required this.height,
    // required this.rtoInitiatedDate,
    // required this.rtoDeliveredDate,
    // required this.shippedDate,
    // required this.packageImages,
    // required this.isRto,
    // required this.ewayRequired,
    // required this.invoiceLink,
    // required this.isDarkstoreCourier,
    // required this.courierCustomRule,
    // required this.isSingleShipment,
    // required this.pickupScheduledDate,
    // required this.orderProductId,
    // required this.number,
    // required this.name,
    // required this.orderItemId,
  });

  factory Shipments.fromJson(Map<String, dynamic> json) => Shipments(
    awb: json["awb"].toString(),
    quantity: json["quantity"],
    courier: json["courier"].toString(),
    manifestId: json["manifest_id"].toString(),

    // id: json["id"],
    // orderId: json["order_id"],
    // channelId: json["channel_id"],
    // code: json["code"],
    // cost: json["cost"],
    // tax: json["tax"],
    //
    // lastMileAwb: json["last_mile_awb"],
    // rtoAwb: json["rto_awb"],
    // awbAssignDate: DateTime.parse(json["awb_assign_date"]),
    // etd: json["etd"],
    // deliveredDate: json["delivered_date"],
    //
    // codCharges: json["cod_charges"],
    // weight: json["weight"],
    // volumetricWeight: json["volumetric_weight"]?.toDouble(),
    // dimensions: json["dimensions"],
    // comment: json["comment"],
    //
    // courierId: json["courier_id"],
    //
    // manifestEscalate: json["manifest_escalate"],
    // status: json["status"],
    // isdCode: json["isd_code"],
    // createdAt: json["created_at"],
    // updatedAt: json["updated_at"],
    // pod: json["pod"],
    // ewayBillNumber: json["eway_bill_number"],
    // ewayBillDate: json["eway_bill_date"],
    // length: json["length"],
    // breadth: json["breadth"],
    // height: json["height"],
    // rtoInitiatedDate: json["rto_initiated_date"],
    // rtoDeliveredDate: json["rto_delivered_date"],
    // shippedDate: json["shipped_date"].toString(),
    // packageImages: json["package_images"],
    // isRto: json["is_rto"],
    // ewayRequired: json["eway_required"],
    // invoiceLink: json["invoice_link"],
    // isDarkstoreCourier: json["is_darkstore_courier"],
    // courierCustomRule: json["courier_custom_rule"],
    // isSingleShipment: json["is_single_shipment"],
    // pickupScheduledDate: json["pickup_scheduled_date"],
    // orderProductId: json["order_product_id"],
    // number: json["number"],
    // name: json["name"],
    // orderItemId: json["order_item_id"],
  );

  Map<String, dynamic> toJson() => {
    "awb": awb,
    "quantity": quantity,
    "courier": courier,
    "manifest_id": manifestId,

    // "id": id,
    // "order_id": orderId,
    // "channel_id": channelId,
    // "code": code,
    // "cost": cost,
    // "tax": tax,
    //
    // "last_mile_awb": lastMileAwb,
    // "rto_awb": rtoAwb,
    // "awb_assign_date": awbAssignDate.toIso8601String(),
    // "etd": etd,
    // "delivered_date": deliveredDate,
    //
    // "cod_charges": codCharges,
    // "weight": weight,
    // "volumetric_weight": volumetricWeight,
    // "dimensions": dimensions,
    // "comment": comment,
    //
    // "courier_id": courierId,
    //
    // "manifest_escalate": manifestEscalate,
    // "status": status,
    // "isd_code": isdCode,
    // "created_at": createdAt,
    // "updated_at": updatedAt,
    // "pod": pod,
    // "eway_bill_number": ewayBillNumber,
    // "eway_bill_date": ewayBillDate,
    // "length": length,
    // "breadth": breadth,
    // "height": height,
    // "rto_initiated_date": rtoInitiatedDate,
    // "rto_delivered_date": rtoDeliveredDate,
    // "shipped_date": shippedDate,
    // "package_images": packageImages,
    // "is_rto": isRto,
    // "eway_required": ewayRequired,
    // "invoice_link": invoiceLink,
    // "is_darkstore_courier": isDarkstoreCourier,
    // "courier_custom_rule": courierCustomRule,
    // "is_single_shipment": isSingleShipment,
    // "pickup_scheduled_date": pickupScheduledDate,
    // "order_product_id": orderProductId,
    // "number": number,
    // "name": name,
    // "order_item_id": orderItemId,
  };
}

// class TransactionDetail {
//   dynamic transactionId;
//   dynamic transactionDateTime;
//
//   TransactionDetail({
//     required this.transactionId,
//     required this.transactionDateTime,
//   });
//
//   factory TransactionDetail.fromJson(Map<String, dynamic> json) => TransactionDetail(
//     transactionId: json["transaction_id"],
//     transactionDateTime: json["transaction_date_time"],
//   );
//
//   Map<String, dynamic> toJson() => {
//     "transaction_id": transactionId,
//     "transaction_date_time": transactionDateTime,
//   };
// }
