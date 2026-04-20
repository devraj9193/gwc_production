import 'package:flutter/material.dart';
import 'package:gwc_shipping_web/utils/opacity_to_alpha.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'constants.dart';

class GwcApi {
  static String shipRocketLoginApiUrl =
      "https://apiv2.shiprocket.in/v1/external/auth/login";

  // static String shipRocketOrderDetailsApiUrl = "https://apiv2.shiprocket.in/v1/external/orders/show/";

  // static String shippingTrackingsApiUrl =
  //     "https://apiv2.shiprocket.in/v1/external/courier/track/awb";

  static String shippingTrackingApiUrl =
      "$baseUrl/api/getData/shiprocket_tracking";

  static String shipRocketOrderDetailsApiUrl =
      "$baseUrl/api/getshippingData/getShiprocketOrderDetails/";

  // static String shipRocketOrderListApiUrl = "https://apiv2.shiprocket.in/v1/external/orders?per_page=100&channel_id=5370482";
  //
  // static String getLabelApiUrl = "https://apiv2.shiprocket.in/v1/external/courier/generate/label";
  //
  // static String updateOrderApiUrl = "https://apiv2.shiprocket.in/v1/external/orders/update/adhoc";
  //
  // static String serviceAvailabilityApiUrl = "https://apiv2.shiprocket.in/v1/external/courier/serviceability/";
  //
  // static String assignCourierApiUrl = "https://apiv2.shiprocket.in/v1/external/courier/assign/awb";
  //
  // static String pickupGenerateApiUrl = "https://apiv2.shiprocket.in/v1/external/courier/generate/pickup";

  static String walletBalanceApiUrl =
      "$baseUrl/api/shippingUpdateData/getShiprocketWalletBalance";

  static String shipRocketOrderListApiUrl =
      "$baseUrl/api/shippingUpdateData/getShiprocketChannelOrder";

  static String getLabelApiUrl =
      "$baseUrl/api/shippingUpdateData/getShiprocketGenerateLabel";

  static String updateOrderApiUrl =
      "https://apiv2.shiprocket.in/v1/external/orders/update/adhoc";

  static String serviceAvailabilityApiUrl =
      "$baseUrl/api/shippingUpdateData/getShiprocketCourierServiceability";

  static String assignCourierApiUrl =
      "$baseUrl/api/shippingUpdateData/getShiprocketAssignAWB";

  static String pickupGenerateApiUrl =
      "$baseUrl/api/shippingUpdateData/getShiprocketPickUpRequest";

  static String loginApiUrl = "$baseUrl/api/login";

  static String logoutApiUrl = "$baseUrl/api/logout";

  static String pendingUserListApiUrl =
      "$baseUrl/api/getshippingData/shipping_customer_list";

  static String ordersListApiUrl =
      "$baseUrl/api/getshippingData/shipping_customer_list?page=";

  static String userOrderDetailsApiUrl =
      "$baseUrl/api/getshippingData/warehouseOrders";

  static String userOrderDetailsOldApiUrl =
      "$baseUrl/api/getshippingData/customer_order_details";

  static String shippingUpdateStatus =
      "$baseUrl/api/shippingUpdateData/update_status";

  static String packedDetailsApiUrl =
      "$baseUrl/api/shippingUpdateData/postWarehouseItemVerify";

  static String packedGetOtherDetailsApiUrl =
      "$baseUrl/api/getshippingData/getMiscellaneous_QA";

  static String packedOtherDetailsApiUrl =
      "$baseUrl/api/shippingUpdateData/post_Miscellaneous_QA";

  static String sendDispatchApiUrl =
      "$baseUrl/api/shippingUpdateData/postReadyToDispatch";

  static String notificationListUrl = "$baseUrl/api/getData/notification_list";

  static String getUserProfileApiUrl = "$baseUrl/api/user";

  static String submitDeliveryUpdateApiUrl =
      "$baseUrl/api/shippingUpdateData/postShipmentDeliveryData";

  static String getDeliveryUpdateApiUrl =
      "$baseUrl/api/getshippingData/getShipmentDeliveryData/";

  static String getUploadFilesApiUrl = "$baseUrl/api/getData/getPackagePics";

  static String submitUploadFilesApiUrl =
      "$baseUrl/api/submitForm/postPackagePics";

  static String getAdditionalOrderApiUrl =
      "$baseUrl/api/getshippingData/getAdditionalOrders";

  static String submitAdditionalOrdersNotesApiUrl =
      "$baseUrl/api/shippingUpdateData/saveRazorpayAdditionalOrdersNotes";


  static String packedStatusApiUrl =
      "$baseUrl/api/shippingUpdateData/postAdditionalOrders";

  static String additionalUploadImageApiUrl =
      "$baseUrl/api/shippingUpdateData/postRazorpayAdditionalOrderPackageImage";

  static String getCustomAdditionalOrderApiUrl =
      "$baseUrl/api/getshippingData/getCustomAdditionalOrders";

  static String customPackedStatusApiUrl =
      "$baseUrl/api/shippingUpdateData/postCustomAdditionalOrders";

  static String getCustomOrdersTempApiUrl =
      "$baseUrl/api/getshippingData/getCustomOrderTemp";

  static String submitCustomOrdersTempNotesApiUrl =
      "$baseUrl/api/shippingUpdateData/saveCustomOrderTempNotes";

  static String updatePinCodeApiUrl =
      "$baseUrl/api/shippingUpdateData/updateCustomOrderTempPincode";

  static String getCustomOrdersRepeatUserApiUrl =
      "$baseUrl/api/getshippingData/getCustomOrderTempExcluded";

  static String getCustomPreviousOrderApiUrl =
      "$baseUrl/api/shippingUpdateData/getCustomOrderTempByPhone";

  static String submitCustomOrdersTemp =
      "$baseUrl/api/shippingUpdateData/postCourierOrderTemp";

  static String updateCustomOrdersTemp =
      "$baseUrl/api/shippingUpdateData/updateCustomOrderTemp";

  static String getRepeatAnalysisProductsApiUrl =
      "$baseUrl/api/getshippingData/getCustomSpecificProductsRepeatData";

  static String getPOListApiUrl = "$baseUrl/api/getshippingData/getPOList";

  static String getVendorListApiUrl =
      "$baseUrl/api/getshippingData/getVendorsList";

  static String getItemsListApiUrl =
      "$baseUrl/api/getshippingData/getRawMaterialList/";

  static String getVendorRawMaterialListApiUrl =
      "$baseUrl/api/getshippingData/getVendorRawMaterialList/";

  static String submitPOApiUrl = "$baseUrl/api/shippingUpdateData/postVendorPO";

  static String getRawMaterialApiUrl =
      "$baseUrl/api/getshippingData/getRawMaterial";

  static String getUserLeavesApiUrl =
      "$baseUrl/api/getshippingData/getApprovedLeaves/";

  static String submitLeaveRequestApiUrl =
      "$baseUrl/api/shippingUpdateData/postLeaveRequest";

  static String cashFreeOrderStatusApiUrl =
      "$baseUrl/api/getshippingData/getCashfreeOrderDetails/";

  static String pinCodeApiUrl = "$baseUrl/api/getData/pincode/";

  static String awbDetailsApiUrl =
      "$baseUrl/api/shippingUpdateData/updateAwbDetails";

  static String oopsMessage = "OOps ! Something went wrong.";
  static const String isLogin = "login";

  static String shipRocketEmail = "disoltech22@gmail.com";
  static String shipRocketPassword = "adithya7224";

  static String uvDeskAccessToken =
      "HBTCAEHAAAOTTVECVMNJGLWYVXVN3GBJUR0XVZNOJTO4N1Y4LD7LT3LE4PVONODF";

  static SharedPreferences? preferences;
  static Future<String?> getDeviceId() async {
    return null;

    //   // String? deviceId = await PlatformDeviceId.getDeviceId;
    //   return deviceId;
  }

  OverlayEntry? _overlayEntry;

  void showSnackBar(
      BuildContext context,
      String message, {
        bool isError = false,
        bool isTopRight = false,
      }) {
    _overlayEntry?.remove();
    _overlayEntry = null;

    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: isTopRight ? 20 : null,
        bottom: isTopRight ? null : 40,
        right: 20,
        left: isTopRight ? null : 20,
        child: Material(
          color: Colors.transparent,
          child: Container(
            constraints: isTopRight
                ? const BoxConstraints(maxWidth: 300) // 🔥 only for top-right
                : null, // 🔥 full width for bottom
            width: isTopRight ? null : double.infinity, // 🔥 stretch full width
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isError ? gSecondaryColor : gPrimaryColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: SelectableText(
              message,
              style: const TextStyle(color: gWhiteColor, fontSize: 16),
            ),
          ),
        ),
      ),
    );

    Overlay.of(context, rootOverlay: true).insert(_overlayEntry!);

    Future.delayed(const Duration(seconds: 3)).then((_) {
      _overlayEntry?.remove();
      _overlayEntry = null;
    });
  }
}
