import 'package:flutter/material.dart';
import 'package:gwc_shipping_web/dashboard_screen.dart';
import 'package:provider/provider.dart';

import '../../utils/gwc_apis.dart';
import '../../utils/navigation_helper.dart';
import '../../utils/network_service.dart';
import '../model/shiprocket_auth_model/service_ability_model.dart';
import 'custom_order_temp_providers.dart';

enum LoadingType { courierPartners, updateAwb }

class AwbDetailsProvider extends ChangeNotifier {
  // ==========================================================
  // 🔵 LOADING STATES
  // ==========================================================
  final Set<LoadingType> _loadingTypes = {};

  bool isLoading(LoadingType type) => _loadingTypes.contains(type);

  void setLoading(LoadingType type, bool value) {
    value ? _loadingTypes.add(type) : _loadingTypes.remove(type);
    notifyListeners();
  }

  List<AvailableCourierCompany> couriers = [];

  Future<void> fetchCourier({
    required BuildContext context,
    required String pinCode,
    required double weight,
  }) async {
    setLoading(LoadingType.courierPartners, true);

    try {
      final body = {
        "pickup_postcode": "560092",
        "delivery_postcode": pinCode,
        "weight": weight.toString(),
        "cod": "0"
      };

      final data = await NetworkService.post(
        GwcApi.serviceAvailabilityApiUrl,
        body,
      );

      final model = GetServiceAbilityModel.fromJson(data);
      couriers = model.data?.data?.availableCourierCompanies ?? [];
    } catch (e) {
      debugPrint("Error packing order: $e");
      couriers = [];
    } finally {
      setLoading(LoadingType.courierPartners, false);
    }
  }

  Future<void> updateAwb({
    required BuildContext context,
    int? additionalId,
    required Map<String, String> details,
    required String source,  bool invalidUsers = false
  }) async {
    setLoading(LoadingType.updateAwb, true);

    final payload = details;

    debugPrint("PAYLOAD : $payload");

    try {
      final res = await NetworkService.post(
        GwcApi.awbDetailsApiUrl,
        payload,
      );

      if (res["status"] == 200) {

        if (invalidUsers) {
          final Map<String, String> notesPayload = {
            "id": source.toLowerCase() == 'additional'
                ? additionalId.toString()
                : (details["id"] ?? "").toString(),
            "notes": "",
          };

          int tabIndex = 0;

          switch (source.toLowerCase()) {
            case "order":
              tabIndex = 2;
              break;

            case "additional":
              tabIndex = 1;
              break;

            case "custom":
              tabIndex = 1;
              break;

            default:
              tabIndex = 0;
          }

          await context.read<CustomOrderTempProviders>().updateNotes(
            context: context,
            details: notesPayload,
            tabIndex: tabIndex,
            from: source,
          );

          return;
        }

        GwcApi().showSnackBar(
          context,
          res["message"] ?? "Submitted Successfully!"
        );

        switch (source.toLowerCase()) {
          case "order":
            NavigationHelper.push(context, const DashboardScreen(index: 0, tapIndex: 2));
            break;

          case "additional":
            NavigationHelper.push(context, const DashboardScreen(index: 1, tapIndex: 1));
            break;

          case "custom":
            NavigationHelper.push(context, const DashboardScreen(index: 2, tapIndex: 1));
            break;
        }

        return;
      } else {
        GwcApi().showSnackBar(context, res["message"], isError: true);
      }
    } catch (e) {
      GwcApi().showSnackBar(context, "Error $e", isError: true);
    } finally {
      setLoading(LoadingType.updateAwb, false);
    }
  }
}
