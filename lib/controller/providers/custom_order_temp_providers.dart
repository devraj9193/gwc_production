import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:gwc_shipping_web/routes/app_router.dart';
import '../../common_widget/button/pack_response_dialog.dart';
import '../../dashboard_screen.dart';
import '../../screens/ship_rocket_order_list_screens/widget/weight_calculation_data.dart';
import '../../utils/common_utils.dart';
import '../../utils/gwc_apis.dart';
import '../../utils/navigation_helper.dart';
import '../../utils/network_service.dart';
import '../model/custom_orders_temp_models/get_custom_orders_temp_model.dart';
import '../model/custom_orders_temp_models/previous_order_model.dart';
import '../model/custom_orders_temp_models/submit_custom_order_temp_model.dart';
import '../model/shiprocket_auth_model/service_ability_model.dart';

enum LoadingType {
  getShippingOrder,
  getPreviousOrder,
  getCourier,
  updateOrder,
  updateNotes,updatePinCode,
}

class CustomOrderTempProviders extends ChangeNotifier {
  // ==========================================================
  // 🔵 LOADING STATES
  // ==========================================================
  final Set<LoadingType> _loadingTypes = {};

  bool isLoading(LoadingType type) => _loadingTypes.contains(type);

  void setLoading(
    bool value,
    LoadingType type,
  ) {
    value ? _loadingTypes.add(type) : _loadingTypes.remove(type);
    notifyListeners();
  }

  final weightController = TextEditingController();
  final lengthController = TextEditingController();
  final breadthController = TextEditingController();
  final heightController = TextEditingController();

  List<CustomOrdersTempList> customData = [];

  List<CustomOrdersTempList> pending = [];
  List<CustomOrdersTempList> packed = [];
  List<CustomOrdersTempList> dispatched = [];
  List<CustomOrdersTempList> delivered = [];
  List<CustomOrdersTempList> canceled = [];
  List<CustomOrdersTempList> incorrectUsers = [];

  /// 🚚 Fetch and categorize orders
  Future<void> fetchOrdersList() async {
    setLoading(true, LoadingType.getShippingOrder);

    /// ✅ CLEAR FIRST (IMPORTANT)
    clearAllLists();

    try {
      final data = await NetworkService.get(
        GwcApi.getCustomOrdersTempApiUrl,
      );

      final model = GetCustomOrdersTempModel.fromJson(data);

      if (model.success == true) {
        customData = model.data ?? [];

        for (final order in customData) {
          final status = (order.status ?? '').toUpperCase();
          final notes = order.notes?.trim();

          /// ✅ Incorrect Users
          if (notes != null && notes.isNotEmpty && notes != "null") {
            incorrectUsers.add(order);
          }

          /// ✅ Pending
          else if (status.isEmpty || status == 'NULL') {
            pending.add(order);
          }

          /// ✅ Packed
          else if (status == "1" || _isPackedStatus(status)) {
            packed.add(order);
          }

          /// ✅ Delivered
          else if (status == "DELIVERED") {
            delivered.add(order);
          }

          /// ✅ Cancelled
          else if (status == "CANCELLED") {
            canceled.add(order);
          }

          /// ✅ Dispatched
          else {
            dispatched.add(order);
          }
        }
      }
    } catch (e) {
      debugPrint("fetchOrdersList error: $e");
    } finally {
      setLoading(false, LoadingType.getShippingOrder);
    }
  }

  List<PreviousOrders> previousOrders = [];

  Future<void> fetchPreviousOrder({
    required BuildContext context,
    required String phone,
  }) async {
    setLoading(true, LoadingType.getPreviousOrder);

    try {
      final body = {"phone": phone};

      final data = await NetworkService.post(
        GwcApi.getCustomPreviousOrderApiUrl,
        body,
      );
      if (data['status'] == 200) {
        final model = PreviousOrderModel.fromJson(data);
        previousOrders = model.data?.orders ?? [];
      }
    } catch (e) {
      debugPrint("Error packing order: $e");
    } finally {
      setLoading(false, LoadingType.getPreviousOrder);
    }
  }

  void clearAllLists() {
    customData.clear();
    pending.clear();
    packed.clear();
    dispatched.clear();
    canceled.clear();
    delivered.clear();
    incorrectUsers.clear();
  }

  bool _isPackedStatus(String status) {
    const packedStatuses = {
      "NEW",
      "OUT FOR PICKUP",
      "PICKUP EXCEPTION",
      "PICKUP RESCHEDULED",
      "PICKUP SCHEDULED"
    };
    return packedStatuses.contains(status);
  }

  void removeFromPending(int id) {
    pending.removeWhere((o) => o.id == id);
    notifyListeners();
  }

  /// 🧠 Auto-fill based on subtotal
  void setFieldsBySubtotal(double subtotal) {
    final map = subtotalMapping[subtotal];
    if (map != null) {
      lengthController.text = map['length'].toString();
      breadthController.text = map['breadth'].toString();
      heightController.text = map['height'].toString();
      weightController.text = map['weight'].toString();
    } else {
      _clearControllers();
    }
    notifyListeners();
  }

  void _clearControllers() {
    weightController.clear();
    lengthController.clear();
    breadthController.clear();
    heightController.clear();
  }

  /// 📦 Generate courier pickup
  bool _isPreferredCourier(String name) {
    final n = name.toLowerCase();
    return n.contains('delhivery') ||
        n.contains('amazon') ||
        n.contains('blue dart');
  }

  int _courierPriority(String name) {
    final n = name.toLowerCase();

    if (n.contains('delhivery')) return 1;
    if (n.contains('amazon')) return 2;
    if (n.contains('blue dart')) return 3;

    return 999;
  }

  Future<void> sendStatus(
    BuildContext context,
    String razorpayId,
    String pinCode, {
    bool isDialog = false,
  }) async {
    setLoading(true, LoadingType.getCourier);
    try {
      final response = await NetworkService.post(
        GwcApi.serviceAvailabilityApiUrl,
        {
          "pickup_postcode": "560092",
          "delivery_postcode": pinCode,
          "weight": weightController.text,
          "cod": "0",
        },
      );

      final availability = GetServiceAbilityModel.fromJson(response);

      if (availability.status == 422) {
        DialogHelper.showErrorDialog(
            context, "Error", "Invalid Delivery Pincode");
        return;
      }

      if (availability.status != 200) {
        DialogHelper.showErrorDialog(
            context, "Error", availability.message ?? '');
        return;
      }

      if (availability.data?.status == "404") {
        DialogHelper.showErrorDialog(
          context,
          "Invalid Pincode",
          availability.data?.message ?? "Invalid delivery pin code",
        );
        return;
      }

      if (availability.data?.status != "200") {
        DialogHelper.showErrorDialog(
          context,
          "Error",
          "Courier service not available.",
        );
        return;
      }

      // ✅ filter and sort by priority
      final couriers = (availability.data?.data?.availableCourierCompanies ??
              [])
          .where((c) => _isPreferredCourier(c.courierName ?? ''))
          .toList()
        ..sort((a, b) => _courierPriority(a.courierName ?? '')
            .compareTo(_courierPriority(b.courierName ?? '')));

      if (couriers.isEmpty) {
        DialogHelper.showErrorDialog(
            context, "Error", "No suitable courier found.");
        return;
      }

      await _generatePickup(context, couriers, razorpayId, isDialog);
    } catch (e, st) {
      log('sendStatus error', error: e, stackTrace: st);
      DialogHelper.showErrorDialog(context, "Error", e.toString());
    } finally {
      setLoading(false, LoadingType.getCourier);
    }
  }

  Future<void> _generatePickup(
      BuildContext context,
      List<AvailableCourierCompany> couriers,
      String razorpayId,
      bool closeDialogFirst,
      ) async {
    for (final courier in couriers) {
      /// 🚫 Safety: stop if already completed
      if (!isLoading(LoadingType.getCourier)) return;

      final body = {
        "weight": weightController.text,
        "length": lengthController.text,
        "breadth": breadthController.text,
        "height": heightController.text,
        "courier_id": courier.courierCompanyId ?? '',
        "custom_order_temp_id": razorpayId,
      };

      try {
        final response =
        await NetworkService.post(GwcApi.submitCustomOrdersTemp, body);

        final model = SubmitCustomOrdersTempModel.fromJson(response);

        if (model.success == true) {
          /// ✅ STOP further execution immediately
          setLoading(false, LoadingType.getCourier);

          _clearControllers();

          if (closeDialogFirst) {
            Navigator.of(context, rootNavigator: true).pop();
            removeFromPending(int.parse(razorpayId));
          } else {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) =>
                const DashboardScreen(index: 2, tapIndex: 1),
              ),
            );
          }

          final labelUrl = model.data?.payload?.labelUrl;

          if (labelUrl != null && labelUrl.isNotEmpty) {
            final uri = Uri(
              path: '/labels',
              queryParameters: {
                'label': labelUrl,
                'title': 'Shipping Label',
                'courierName':
                model.data?.payload?.courierName ?? '',
                'from': "custom",
                'tabIndex': '0',
              },
            ).toString();

            NavigationHelper.goReplace(context, uri);
          }

          GwcApi().showSnackBar(
            context,
            model.message ?? 'Success',
            isError: false,
            isTopRight: true,
          );

          return; // 🔥 VERY IMPORTANT (stop loop)
        }

        debugPrint(
            "❌ ${courier.courierName} failed, trying next...");
      } catch (e) {
        debugPrint(
            "⚠️ ${courier.courierName} error, trying next...");
      }
    }

    /// ❌ All failed
    setLoading(false, LoadingType.getCourier);

    GwcApi().showSnackBar(
      context,
      "All courier attempts failed. Try again later.",
      isError: true,
    );
  }

  Future<void> updateOrder(
    BuildContext context,
    String phone,
    String awbNumber,
    String courierId,
    String tabIndex,
  ) async {
    setLoading(true, LoadingType.updateOrder);

    final body = {
      "phone": phone,
      "awb_number": awbNumber,
      "courier_partner": courierId,
    };

    try {
      final response =
          await NetworkService.post(GwcApi.updateCustomOrdersTemp, body);
      final model = SubmitCustomOrdersTempModel.fromJson(response);

      if (model.success == true) {
        final tabName = tabNameFromIndex(
          index: tabIndex,
          tabMap: customTabs,
          defaultTab: 'orders',
        );

        // ✅ CLOSE POPUP FIRST
        Navigator.of(context, rootNavigator: true).pop();

        // ✅ THEN NAVIGATE
        Future.microtask(() {
          NavigationHelper.goReplace(context, "custom/$tabName");
        });

        GwcApi().showSnackBar(
          context,
          model.message ?? 'Success',
          isError: false,
        );
      } else {
        GwcApi().showSnackBar(
          context,
          model.message ?? 'Failed',
          isError: true,
        );
      }
    } catch (e, st) {
      log('sendStatus error', error: e, stackTrace: st);
      DialogHelper.showErrorDialog(context, "Error", e.toString());
    } finally {
      setLoading(false, LoadingType.updateOrder);
    }
  }

  Future<void> updateNotes({
    required BuildContext context,
    required Map<String, String> details,
    required int tabIndex,
    required String from,
  }) async {
    setLoading(true, LoadingType.updateNotes);

    debugPrint("📦 PAYLOAD : $details");

    try {
      final res = await NetworkService.post(
        from == "additional"
            ? GwcApi.submitAdditionalOrdersNotesApiUrl
            : GwcApi.submitCustomOrdersTempNotesApiUrl,
        details,
      );

      debugPrint("📦 RESPONSE : $res");

      /// ✅ safer status check
      if (res["status"] == true || res["status"] == 200) {
        GwcApi().showSnackBar(
          context,
          res["message"] ?? "Submitted Successfully!",
        );

        switch (from.toLowerCase()) {
          case "additional":
            NavigationHelper.push(
              context,
              DashboardScreen(index: 1, tapIndex: tabIndex),
            );
            break;

          case "custom":
            NavigationHelper.push(
              context,
              DashboardScreen(index: 2, tapIndex: tabIndex),
            );
            break;
        }

        return;
      } else {
        GwcApi().showSnackBar(context, res["message"], isError: true);
      }
    } catch (e) {
      debugPrint("🔥 Error: $e");
      GwcApi().showSnackBar(context, "Error $e", isError: true);
    } finally {
      setLoading(false, LoadingType.updateNotes);
    }
  }

  Future<void> updatePinCode({
    required BuildContext context,
    required Map<String, String> details,
    required int tabIndex,
    required String from,
  }) async {
    setLoading(true, LoadingType.updatePinCode);

    debugPrint("📦 PAYLOAD : $details");

    try {
      final res = await NetworkService.post(
         GwcApi.updatePinCodeApiUrl,
        details,
      );

      debugPrint("📦 RESPONSE : $res");

      /// ✅ safer status check
      if (res["status"] == true || res["status"] == 200) {
        GwcApi().showSnackBar(
          context,
          res["message"] ?? "Submitted Successfully!",
        );

        switch (from.toLowerCase()) {
          case "additional":
            NavigationHelper.push(
              context,
              DashboardScreen(index: 1, tapIndex: tabIndex),
            );
            break;

          case "custom":
            NavigationHelper.push(
              context,
              DashboardScreen(index: 2, tapIndex: tabIndex),
            );
            break;
        }

        return;
      } else {
        GwcApi().showSnackBar(context, res["message"], isError: true);
      }
    } catch (e) {
      debugPrint("🔥 Error: $e");
      GwcApi().showSnackBar(context, "Error $e", isError: true);
    } finally {
      setLoading(false, LoadingType.updatePinCode);
    }
  }
}
