import 'package:flutter/material.dart';

import 'gwc_apis.dart';

class ShippingMemberStorage {
  static const String adminEmail = "hanita@gmail.com";
  static const String ajayEmail = "ajay@fembuddy.com";
  static const String debugAdminEmail = "vilayat@fembuddy.com";

  // Debug print
  static void logDebug(String message) {
    debugPrint("ShippingMemberStorage: $message");
  }

  static bool get isAnitaUser =>
      GwcApi.preferences?.getString(shippingIsAdmin) == "4";

  static bool get isAjayUser =>
      GwcApi.preferences?.getString(shippingIsAdmin) == "5";

  static bool get isAdminUser =>
      GwcApi.preferences?.getString(shippingIsAdmin) == "1";

  static bool get isDivyaUser =>
      GwcApi.preferences?.getString(shippingIsAdmin) == "6";

  static bool get isOtherUser =>
      GwcApi.preferences?.getString(shippingIsAdmin) == "3";

  static bool get isProductionProductsUser =>
      GwcApi.preferences?.getString(shippingIsAdmin) == "7";

  static bool get canShowExtraMenus => isAdminUser || isAjayUser || isOtherUser;

  /// Order Summary visibility
  static bool get canSeeOrderSummary => isShowPriceUser;

  // static bool get canSeeOrderSummary =>
  //     isShowPriceUser || isAnitaUser;

  /// Additional Order Price Details
  static bool get isShowPriceUser =>
      GwcApi.preferences?.getString(shippingIsAdmin) == "2";

  static int get doctorAdminValue {
    final val = GwcApi.preferences?.getString(shippingIsAdmin);
    return int.tryParse(val ?? "") ?? 0;
  }

  static bool get canSeeStockApproval =>
      doctorAdminValue == 1 ||
      doctorAdminValue == 2 ||
      doctorAdminValue == 3 ||
      doctorAdminValue == 5 || doctorAdminValue == 7;

  /// Order Search Screen show phone and email
  static bool get canSeePhoneEmail =>
      doctorAdminValue == 2 || doctorAdminValue == 4 || doctorAdminValue == 6;

  static bool get showOnlyFirstThreeTabs => doctorAdminValue == 5;

  static bool get showAllFiveTabs =>
      doctorAdminValue == 1 || doctorAdminValue == 3;

  static bool get hideApprovalButtons => doctorAdminValue == 3;

  static const String shippingMemberId = "shippingMemberId";
  static const String shippingMemberName = "shippingMemberName";
  static const String shippingMemberEmail = "shippingMemberEmail";
  static const String shippingMemberAddress = "shippingMemberAddress";
  static const String shippingMemberProfile = "shippingMemberProfile";
  static const String shippingMemberPhone = "shippingMemberPhone";
  static const String shippingIsAdmin = "shippingIsAdmin";

  static const String userDetails = "userDetails";
}
