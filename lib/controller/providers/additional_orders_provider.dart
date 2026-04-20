import 'dart:developer';
import 'package:flutter/material.dart';

import '../../dashboard_screen.dart';
import '../../utils/gwc_apis.dart';
import '../../utils/network_service.dart';
import '../model/additional_order_models/get_additional_order_model.dart';
import '../model/send_shipping_model.dart';
import '../model/shiprocket_auth_model/service_ability_model.dart';
import '../../common_widget/button/pack_response_dialog.dart';

enum LoadingType { orderList, packing }

class AdditionalOrdersProvider extends ChangeNotifier {
  /* ------------------------------------------------------------------
   * STATE
   * ----------------------------------------------------------------*/
  bool isLoading = false;
  bool isPacking = false;

  final weightController = TextEditingController();
  final lengthController = TextEditingController();
  final breadthController = TextEditingController();
  final heightController = TextEditingController();

  List<AdditionalOrders> orders = [];

  List<AdditionalOrders> pending = [];
  List<AdditionalOrders> packed = [];
  List<AdditionalOrders> dispatched = [];
  List<AdditionalOrders> delivered = [];
  List<AdditionalOrders> canceled = [];

  int pendingListCount = 0;
  int packedListCount = 0;
  int dispatchedListCount = 0;
  int deliveredListCount = 0;
  int canceledListCount = 0;

  /// 🔑 Selected order (navigation + refresh safe)
  AdditionalOrders? selectedOrder;

  /* ------------------------------------------------------------------
   * INTERNAL HELPERS
   * ----------------------------------------------------------------*/
  void _setLoading(bool value, LoadingType type) {
    if (type == LoadingType.orderList) isLoading = value;
    if (type == LoadingType.packing) isPacking = value;
    notifyListeners();
  }

  /* ------------------------------------------------------------------
   * FETCH LIST (ONLY API CALL)
   * ----------------------------------------------------------------*/
  Future<void> getShipmentList() async {
    _setLoading(true, LoadingType.orderList);

    try {
      final data = await NetworkService.get(GwcApi.getAdditionalOrderApiUrl);
      final model = GetAdditionalOrderModel.fromJson(data);
      orders.clear();
      pending.clear();
      packed.clear();
      dispatched.clear();
      delivered.clear();
      canceled.clear();

      if (data['status'] == 200) {
        orders = model.data ?? [];
        for (final order in orders) {
          final status = order.additionalOrderDetails?.status;

          if (status == null) {
            pending.add(order);
          } else if ([
            "NEW",
            "OUT FOR PICKUP",
            "PICKUP EXCEPTION",
            "PICKUP RESCHEDULED",
            "PICKUP SCHEDULED",
          ].contains(status)) {
            packed.add(order);
          } else if (status == "DELIVERED") {
            delivered.add(order);
          } else if (status == "CANCELLED") {
            canceled.add(order);
          } else {
            dispatched.add(order);
          }
        }

        pendingListCount = pending.length;
        packedListCount = packed.length;
        dispatchedListCount = dispatched.length;
        deliveredListCount = delivered.length;
        canceledListCount = canceled.length;
      }
    } catch (e, st) {
      log('getShipmentList error', error: e, stackTrace: st);
    } finally {
      _setLoading(false, LoadingType.orderList);
    }
  }

  /* ------------------------------------------------------------------
   * SELECTION + REFRESH RESTORE (🔥 MOST IMPORTANT PART)
   * ----------------------------------------------------------------*/

  /// Call when clicking list item
  void setSelectedOrder(AdditionalOrders order) {
    selectedOrder = order;

    /// Persist only ID → refresh safe
    GwcApi.preferences!
        .setString('selected_additional_order_id', order.id.toString());

    notifyListeners();
  }

  /// Called from GoRoute builder (after refresh)
  AdditionalOrders? restoreSelectedOrder() {
    final id = GwcApi.preferences!.getString('selected_additional_order_id');
    if (id == null) return null;

    try {
      return _allOrders.firstWhere(
        (e) => e.id.toString() == id,
      );
    } catch (_) {
      return null;
    }
  }

  /// Merge all lists
  List<AdditionalOrders> get _allOrders => [
        ...pending,
        ...packed,
        ...dispatched,
        ...delivered,
        ...canceled,
      ];

  void removeFromPending(int id) {
    pending.removeWhere((o) => o.id == id);
    pendingListCount = pending.length;
    notifyListeners();
  }

  /* ------------------------------------------------------------------
   * PACK / SHIP FLOW
   * ----------------------------------------------------------------*/

  bool _isPreferredCourier(String name) {
    final n = name.toLowerCase();
    return n.contains('delhivery') ||
        n.contains('amazon') ||
        n.contains('blue dart') ||
        n.contains('ekart') ||
        n.contains('dtdc');
  }

  int _courierPriority(String name) {
    final n = name.toLowerCase();

    if (n.contains('delhivery')) return 1;
    if (n.contains('amazon')) return 2;
    if (n.contains('blue dart')) return 3;
    if (n.contains('ekart')) return 4;
    if (n.contains('dtdc')) return 5;

    return 999;
  }

  Future<void> sendStatus(
    BuildContext context,
    String razorpayId,
    String pinCode, {
    bool isDialog = false,
  }) async {
    _setLoading(true, LoadingType.packing);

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

      if (availability.status != 200 || availability.data?.status != "200") {
        DialogHelper.showErrorDialog(
          context,
          "Error",
          availability.data?.message ?? "Courier not available",
        );
        return;
      }

      final couriers = (availability.data?.data?.availableCourierCompanies ??
              [])
          .where((c) => _isPreferredCourier(c.courierName ?? ''))
          .toList()
        ..sort((a, b) => _courierPriority(a.courierName ?? '')
            .compareTo(_courierPriority(b.courierName ?? '')));

      if (couriers.isEmpty) {
        DialogHelper.showErrorDialog(
            context, "Error", "No suitable courier found");
        return;
      }

      await _pickupGenerateStatus(
        context,
        couriers,
        razorpayId,
        isDialog,
      );
    } catch (e, st) {
      log('sendStatus error', error: e, stackTrace: st);
      DialogHelper.showErrorDialog(context, "Error", e.toString());
    } finally {
      _setLoading(false, LoadingType.packing);
    }
  }

  Future<void> _pickupGenerateStatus(
    BuildContext context,
    List<AvailableCourierCompany> couriers,
    String id,
    bool isDialog,
  ) async {
    for (final c in couriers) {
      final body = {
        "weight": weightController.text,
        "length": lengthController.text,
        "breadth": breadthController.text,
        "height": heightController.text,
        "courier_id": c.courierCompanyId ?? '',
        "additional_razorpay_id": id,
      };

      final result = await NetworkService.post(GwcApi.packedStatusApiUrl, body);

      if (result['status'] == 200) {
        weightController.clear();
        lengthController.clear();
        breadthController.clear();
        heightController.clear();

        if (isDialog) {
          removeFromPending(int.parse(id));
          Navigator.pop(context);
        } else {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => const DashboardScreen(index: 1, tapIndex: 1),
            ),
          );
        }

        final model = SendShippingStatusModel.fromJson(result);
        GwcApi().showSnackBar(context, model.data ?? '', isError: false);
        return;
      }
    }

    GwcApi().showSnackBar(
      context,
      "All courier attempts failed",
      isError: true,
    );
  }
}
