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

      pending.clear();

      final json = await NetworkService.get("${GwcApi.ordersListApiUrl}$page");
      final model = OrdersListModel.fromJson(json);

      if (model.status == 200) {
        // for (final user in model.data?.packed?.data ?? []) {
        //   final status = user.orders?.isNotEmpty == true
        //       ? user.orders!.first.status ?? ''
        //       : '';
        //
        //   switch (status) {
        //     case 'NEW':
        //     case 'OUT FOR PICKUP':
        //     case 'PICKUP EXCEPTION':
        //     case 'PICKUP SCHEDULED':
        //     case 'PENDING':
        //       pending.add(user);
        //       break;
        //   }
        // }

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
      final result =
          await NetworkService.get("${GwcApi.userOrderDetailsApiUrl}/$userId");

      if (result != null && result['status'] == 200) {
        final model = ShippingProductModel.fromJson(result);

        userProducts[int.parse(userId)] = model.data?.shippingProductList ?? [];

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
    Map<String, Map<int?, int>> itemCountMap = {};

    for (var userId in selectedUserIds) {
      final categories = userProducts[userId] ?? [];

      for (var cat in categories) {
        final catName = cat.category ?? "Others";

        categoryMap.putIfAbsent(catName, () => []);
        itemCountMap.putIfAbsent(catName, () => {});

        for (var item in cat.items ?? []) {
          // SAME AS DETAILS SCREEN
          if (item.flavours != null && item.flavours!.isNotEmpty) {
            final Map<int?, Flavours> flavourMap = {};

            debugPrint(
              "Item: ${item.name} | itemId: ${item.itemId} | weight: ${item.totalWeight}",
            );

            for (final flavour in item.flavours!) {
              final id = flavour.flavourId;
              final weight = double.tryParse(flavour.weightAllDays ?? "0") ?? 0;

              if (flavourMap.containsKey(id)) {
                final old =
                    double.tryParse(flavourMap[id]!.weightAllDays ?? "0") ?? 0;

                flavourMap[id]!.weightAllDays = (old + weight).toString();
              } else {
                flavourMap[id] = Flavours(
                  flavourId: flavour.flavourId,
                  flavourName: flavour.flavourName,
                  finalProductName: flavour.finalProductName,
                  weightAllDays: flavour.weightAllDays,
                  flavourDetails: flavour.flavourDetails,
                );
              }
            }

            for (final flavour in flavourMap.values) {
              final displayName = flavour.flavourDetails?.finalProductName ??
                  flavour.flavourName ??
                  "";

              final weight = double.tryParse(flavour.weightAllDays ?? "0") ?? 0;

              final existing = categoryMap[catName]!.where((e) {
                final name = e.name ?? "";

                return name.trim().toLowerCase() ==
                    displayName.trim().toLowerCase();
              }).toList();

              if (existing.isNotEmpty) {
                final old = existing.first;

                old.totalWeight =
                    ((double.tryParse(old.totalWeight ?? "0") ?? 0) + weight)
                        .toString();

                old.count++;
              } else {
                categoryMap[catName]!.add(
                  Item(
                    itemId: flavour.flavourId,
                    name: displayName,
                    totalWeight: flavour.weightAllDays,
                    unit: "g",
                    count: 1,
                  ),
                );
              }
            }
          } else {
            // OLD LOGIC FOR NON-FLAVOUR ITEMS

            final existing = categoryMap[catName]!
                .where((e) => e.itemId == item.itemId)
                .toList();

            if (existing.isNotEmpty) {
              final old = existing.first;

              old.totalWeight =
                  ((double.tryParse(old.totalWeight ?? "0") ?? 0) +
                          (double.tryParse(item.totalWeight ?? "0") ?? 0))
                      .toString();

              old.count++;
            } else {
              categoryMap[catName]!.add(
                Item(
                  itemId: item.itemId,
                  name: item.name,
                  totalWeight: item.totalWeight,
                  unit: item.unit,
                  count: 1,
                ),
              );
            }
          }
        }
      }
    }

    // Debug print count
    itemCountMap.forEach((cat, counts) {
      print("Category : $cat");
      counts.forEach((id, count) {
        print("ItemId : $id Count : $count");
      });
    });

    return categoryMap.entries
        .map((e) => ShippingProductList(
              category: e.key,
              items: e.value,
            ))
        .toList();
  }
}
