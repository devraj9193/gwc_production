import 'package:flutter/material.dart';

import '../../utils/gwc_apis.dart';
import '../../utils/network_service.dart';
import '../model/po_item_tracking_model/po_item_tracking_model.dart';
import '../model/po_item_tracking_model/purchase_order_model.dart';

enum LoadingType { purchaseOrder, poItemTracking }

class PoItemTrackingProvider extends ChangeNotifier {
  final Set<LoadingType> _loadingTypes = {};

  bool isLoading(LoadingType type) => _loadingTypes.contains(type);

  void setLoading(LoadingType type, bool value) {
    value ? _loadingTypes.add(type) : _loadingTypes.remove(type);
    notifyListeners();
  }

  /// ERROR
  void handleError(BuildContext context, Object error) {
    GwcApi().showSnackBar(
      context,
      "Error: $error",
      isError: true,
    );
  }

  List<PurchaseOrders> purchaseOrder = [];

  PurchaseOrders? selectedPoItem;

  String? selectedPOId;
  String? selectedPONo;

  /// SELECT PO
  Future<void> selectPO(BuildContext context, String? poNo) async {
    if (poNo == null) return;

    final selected = purchaseOrder.firstWhere(
          (e) => e.pONo == poNo,
    );

    selectedPoItem = selected;
    selectedPOId = selected.id?.toString();
    selectedPONo = poNo; // 👈 IMPORTANT

    notifyListeners();

    await fetchPoTracking(context, selectedPOId);
  }

  /// FETCH PURCHASE ORDERS
  Future<void> fetchPurchaseOrder(BuildContext context,
      {required String status}) async {
    setLoading(LoadingType.purchaseOrder, true);

    try {
      final data = await NetworkService.post(
        GwcApi.getPurchaseOrderApiUrl(),
        {"status": status},
      );

      if (data["success"] == true) {
        final model = PurchaseOrderModel.fromJson(data);
        purchaseOrder = model.data ?? [];
      } else {
        purchaseOrder = [];
      }

      notifyListeners();
    } catch (e) {
      purchaseOrder = [];
      notifyListeners();
      handleError(context, "Error $e");
    } finally {
      setLoading(LoadingType.purchaseOrder, false);
    }
  }

  PoTrackingModel? poTrackingModel;

  /// FETCH PO TRACKING
  Future<void> fetchPoTracking(BuildContext context, String? poId) async {
    if (poId == null) return;

    setLoading(LoadingType.poItemTracking, true);

    try {
      final data = await NetworkService.post(
        GwcApi.poItemTrackingApiUrl(),
        {"purchase_order_id": poId},
      );

      if (data["status"] == 200) {
        final model = PoItemTrackingModel.fromJson(data);
        poTrackingModel = model.data;
      } else {
        poTrackingModel = null;
      }

      notifyListeners();
    } catch (e) {
      handleError(context, "Error $e");
    } finally {
      setLoading(LoadingType.poItemTracking, false);
    }
  }
}
