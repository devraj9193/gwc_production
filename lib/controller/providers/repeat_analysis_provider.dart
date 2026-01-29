import 'dart:developer';

import 'package:flutter/material.dart';
import '../../common_widget/button/pack_response_dialog.dart';
import '../../dashboard_screen.dart';
import '../../screens/ship_rocket_order_list_screens/widget/weight_calculation_data.dart';
import '../../utils/gwc_apis.dart';
import '../../utils/navigation_helper.dart';
import '../../utils/network_service.dart';
import '../model/custom_orders_temp_models/RepeatUserModel.dart';
import '../model/custom_orders_temp_models/get_custom_orders_temp_model.dart';
import '../model/custom_orders_temp_models/previous_order_model.dart';
import '../model/custom_orders_temp_models/submit_custom_order_temp_model.dart';
import '../model/repeat_analysis_model/repeat_analysis_model.dart';
import '../model/shiprocket_auth_model/service_ability_model.dart';

enum LoadingType { getRepeatUserList, getProducts }

class RepeatAnalysisProvider extends ChangeNotifier {
  bool isProductsLoading = false;
  bool isRepeatUserLoading = false;

  List<RepeatUser> repeatUsers = [];
  List<RepeatAnalysis> products = [];

  Future<void> fetchRepeatUSerList() async {
    _setLoading(true, LoadingType.getRepeatUserList);

    try {
      final data = await NetworkService.get(
        GwcApi.getCustomOrdersRepeatUserApiUrl,
      );

      final model = RepeatUserModel.fromJson(data);

      if (model.success == true && model.data != null) {
        final Map<String, RepeatUser> latestByPhone = {};

        for (final user in model.data!) {
          final phone = user.phone;
          if (phone == null || phone.isEmpty) continue;

          // If phone not exists → add
          if (!latestByPhone.containsKey(phone)) {
            latestByPhone[phone] = user;
          } else {
            // If exists → compare createdAt
            final existing = latestByPhone[phone]!;

            final newDate = DateTime.tryParse(user.createdAt ?? '');
            final oldDate = DateTime.tryParse(existing.createdAt ?? '');

            if (newDate != null &&
                (oldDate == null || newDate.isAfter(oldDate))) {
              latestByPhone[phone] = user; // ✅ keep latest
            }
          }
        }

        // ✅ Final cleaned list
        repeatUsers
          ..clear()
          ..addAll(latestByPhone.values.toList());
      }
    } catch (e) {
      debugPrint("fetchRepeatUSerList error: $e");
    } finally {
      _setLoading(false, LoadingType.getRepeatUserList);
    }
  }

  Future<void> fetchProductsList() async {
    _setLoading(true, LoadingType.getProducts);
    try {
      final data = await NetworkService.get(
        GwcApi.getRepeatAnalysisProductsApiUrl,
      );

      if (data["status"] == 200) {
        final model = RepeatAnalysisModel.fromJson(data);
        products = model.data ?? [];
      }
    } catch (e) {
      debugPrint("fetchOrdersList error: $e");
    } finally {
      _setLoading(false, LoadingType.getProducts);
    }
  }

  void _setLoading(bool value, LoadingType type) {
    if (type == LoadingType.getProducts) {
      isProductsLoading = value;
    } else if (type == LoadingType.getRepeatUserList) {
      isRepeatUserLoading = value;
    }
    notifyListeners();
  }
}
