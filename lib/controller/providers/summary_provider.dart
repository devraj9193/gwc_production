import 'package:flutter/material.dart';
import '../../utils/gwc_apis.dart';
import '../../utils/network_service.dart';
import '../model/shipping_orders_model/order_lists_model.dart';
import '../model/shipping_product_model/shipping_product_model.dart';

enum LoadingType { orderList, items }

class SummaryProvider extends ChangeNotifier {
  bool isListLoading = false;
  bool isItemLoading = false;

  // Track loading state of checkboxes
  Set<int> loadingUserIds = {};

  void _setLoading(bool value, LoadingType type) {
    switch (type) {
      case LoadingType.orderList:
        isListLoading = value;
        break;
      case LoadingType.items:
        isItemLoading = value;
        break;
    }
    notifyListeners();
  }

  List<PendingList> pending = [];

  Future<void> getShipmentList(int page) async {
    _setLoading(true, LoadingType.orderList);
    try {
      final json = await NetworkService.get("${GwcApi.ordersListApiUrl}$page");
      final model = OrdersListModel.fromJson(json);

      if (model.status == 200) {
        pending = model.data?.pending?.data ?? [];
        notifyListeners();
      }
    } catch (e) {
      debugPrint("getShipmentList error: $e");
    }
    _setLoading(false, LoadingType.orderList);
  }

  // --------- SELECTION + PRODUCT FETCHING ----------

  Set<int> selectedUserIds = {};
  Map<int, List<ShippingProductList>> userProducts = {};

  // 🔥 New toggle with API + loading spinner
  Future<void> toggleSelectUser(int userId) async {

    // Start loading for this checkbox
    loadingUserIds.add(userId);
    notifyListeners();

    bool apiSuccess = false;

    try {
      // API call
      apiSuccess = await fetchUserProducts(userId.toString());
    } catch (_) {
      apiSuccess = false;
    }

    // Stop loading
    loadingUserIds.remove(userId);

    if (apiSuccess) {
      // Toggle select only after success
      if (selectedUserIds.contains(userId)) {
        selectedUserIds.remove(userId);
      } else {
        selectedUserIds.add(userId);
      }
    }

    notifyListeners();
  }

// ------------------- SELECT ALL -------------------
  Future<void> selectAll(List<PendingList> list) async {
    for (var item in list) {
      final userId = item.patient?.user?.id;
      if (userId == null) continue;

      // Only fetch if not selected already
      if (!selectedUserIds.contains(userId)) {
        loadingUserIds.add(userId);
        notifyListeners();

        bool success = await fetchUserProducts(userId.toString());

        loadingUserIds.remove(userId);
        if (success) selectedUserIds.add(userId);

        notifyListeners();
      }
    }
  }

// ------------------- UNSELECT ALL -------------------
  void unselectAll() {
    selectedUserIds.clear();
    userProducts.clear();
    notifyListeners();
  }

  // 🔥 Modified to return true/false instead of void
  Future<bool> fetchUserProducts(String userId) async {
    _setLoading(true, LoadingType.items);

    try {
      final result = await NetworkService.get(
          "${GwcApi.userOrderDetailsApiUrl}/$userId");

      if (result != null && result['status'] == 200) {
        final model = ShippingProductModel.fromJson(result);

        userProducts[int.parse(userId)] =
            model.data?.shippingProductList ?? [];

        _setLoading(false, LoadingType.items);
        return true; // success
      } else {
        debugPrint("❌ Failed to fetch Shipping Items. Response: $result");
      }
    } catch (e, st) {
      debugPrint("❌ Exception in fetchUserProducts: $e\n$st");
    }

    _setLoading(false, LoadingType.items);
    return false; // failed
  }

  // ---------- COMBINE CATEGORY WISE ----------
  List<ShippingProductList> getCombinedCategoryWiseProducts() {
    Map<String, List<Item>> categoryMap = {};

    for (var userId in selectedUserIds) {
      final categories = userProducts[userId] ?? [];

      for (var cat in categories) {
        final catName = cat.category ?? "Others";

        if (!categoryMap.containsKey(catName)) {
          categoryMap[catName] = [];
        }

        for (var item in cat.items ?? []) {
          final id = item.itemId;
          double weight = double.tryParse(item.totalWeight ?? "0") ?? 0;

          final existing =
          categoryMap[catName]!.where((e) => e.itemId == id).toList();

          if (existing.isNotEmpty) {
            final old = existing.first;
            double oldWeight =
                double.tryParse(old.totalWeight ?? "0") ?? 0;
            old.totalWeight = (oldWeight + weight).toString();
          } else {
            categoryMap[catName]!.add(Item(
              itemId: item.itemId,
              name: item.name,
              totalWeight: item.totalWeight,
              unit: item.unit,
              flavours: item.flavours,
            ));
          }
        }
      }
    }

    return categoryMap.entries
        .map((e) => ShippingProductList(category: e.key, items: e.value))
        .toList();
  }
}
