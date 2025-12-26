// shipping_orders_provider.dart
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:gwc_shipping_web/utils/gwc_apis.dart';
import 'package:gwc_shipping_web/utils/network_service.dart';
import 'controller/model/shipping_orders_model/packed_list_model.dart';
import 'controller/model/shipping_orders_model/pending_list_model.dart';
import 'controller/model/shipping_orders_model/shipping_orders_model.dart';

class ShippingOrdersProvider extends ChangeNotifier {
  bool isListLoading = false;

  int pendingListCount = 0;
  int pausedListCount = 0;
  int packedListCount = 0;
  int rtoListCount = 0;
  int dispatchedListCount = 0;
  int ordersAndDeliveredListCount = 0;

  List<Pending> pending = [];
  List<Pending> paused = [];
  List<Packed> dispatch = [];
  List<Packed> inTransit = [];
  List<dynamic> rto = [];
  List<Map<String, dynamic>> combinedDeliveredAndOrders = [];

  Future<void> getShipmentList() async {
    _setLoading(true);
    final json = await NetworkService.get(GwcApi.pendingUserListApiUrl);
    final model = ShippingOrdersModel.fromJson(json);

    if (model.status == 200) {
      final result = await compute(_processData, model);

      pending = result.pending;
      paused = result.paused;
      dispatch = result.dispatch;
      inTransit = result.inTransit;
      rto = result.rto;
      combinedDeliveredAndOrders = result.combinedDeliveredAndOrders;

      // Count updates
      pendingListCount = pending.length;
      pausedListCount = paused.length;
      packedListCount = dispatch.length;
      rtoListCount = rto.length;
      dispatchedListCount = inTransit.length;
      ordersAndDeliveredListCount = combinedDeliveredAndOrders.length;
    }

    _setLoading(false);
  }

  void _setLoading(bool value) {
    isListLoading = value;
    notifyListeners();
  }
}

// Helper class for compute result
class ShippingProcessedData {
  final List<Pending> pending;
  final List<Pending> paused;
  final List<Packed> dispatch;
  final List<Packed> inTransit;
  final List<dynamic> rto;
  final List<Map<String, dynamic>> combinedDeliveredAndOrders;

  ShippingProcessedData({
    required this.pending,
    required this.paused,
    required this.dispatch,
    required this.inTransit,
    required this.rto,
    required this.combinedDeliveredAndOrders,
  });
}

// Heavy processing offloaded to isolate
ShippingProcessedData _processData(ShippingOrdersModel model) {
  List<Pending> pending = model.data?.pending ?? [];
  List<Pending> paused = model.data?.paused ?? [];
  List<Packed> dispatch = [];
  List<Packed> inTransit = [];
  List rto = [];

  for (final user in model.data?.packed ?? []) {
    final status = user.orders?.isNotEmpty == true
        ? user.orders!.first.status ?? ''
        : '';
    switch (status) {
      case 'NEW':
      case 'OUT FOR PICKUP':
      case 'PICKUP EXCEPTION':
      case 'PICKUP SCHEDULED':
      case '':
        dispatch.add(user);
        break;
      case 'RTO DELIVERED':
        rto.add(user);
        break;
      case 'DELIVERED':
        break;
      default:
        inTransit.add(user);
    }
  }

  for (var e in model.data?.delivered ?? []) {
    if (e.orders?.isNotEmpty == true &&
        e.orders!.first.status == "RTO DELIVERED") {
      rto.add(e);
    }
  }

  for (var e in model.data?.orders ?? []) {
    if (e.status == "RTO DELIVERED") {
      rto.add(e);
    }
  }

  final combinedDeliveredAndOrders = [
    ...(model.data?.delivered ?? []).map((e) => {
      "patient": e.patient ?? {},
      "csDetails": e.csDetails ?? {},
      "appointments": e.appointments ?? {},
      "orders": e.orders ?? [],
      "isManifestSubmitted": e.isManifestSubmitted,
      "isJain": e.isJain,
      "isRepeat": e.isRepeat,
      "userLabelId": e.userLabelId,
    }),
    ...(model.data?.orders ?? []).map((e) => {
      "patient": e.teamPatients?.patient ?? {},
      "csDetails": e.teamPatients?.csDetails ?? {},
      "appointments": e.teamPatients?.appointments ?? {},
      "orders": [e], // wrap single order
      "isManifestSubmitted": e.isManifestSubmitted,
      "isJain": e.teamPatients?.isJain,
      "isRepeat": e.teamPatients?.isRepeat,
      "userLabelId": e.teamPatients?.userLabelId,
    }),
  ];

  return ShippingProcessedData(
    pending: pending,
    paused: paused,
    dispatch: dispatch,
    inTransit: inTransit,
    rto: rto,
    combinedDeliveredAndOrders: combinedDeliveredAndOrders,
  );
}
