import 'package:flutter/material.dart';
import '../../dashboard_screen.dart';
import '../../utils/gwc_apis.dart';
import '../../utils/network_service.dart';
import '../model/send_shipping_model.dart';
import '../model/shipping_orders_model/order_lists_model.dart';
import '../model/shipping_product_model/get_other_packed_model.dart';
import '../model/shipping_product_model/shipping_product_model.dart';

enum LoadingType {
  orderList,
  deliveredList,
  items,
  packing,
  getQA,
  submitQA,
  submitQAMiscellaneous
}

class OrderListsProvider extends ChangeNotifier {
  bool isListLoading = false;
  bool isItemLoading = false;
  bool isPacking = false;
  bool isGetQA = false;
  bool isSubmitQA = false;
  bool isSubmitQAMiscellaneous = false;

  int pendingListCount = 0, pausedListCount = 0, packedListCount = 0;
  int rtoListCount = 0, dispatchedListCount = 0;
  int ordersCompleteListCount = 0, deliveredListCount = 0;
  int ordersAndDeliveredListCount = 0;

  int pendingPage = 1;
  int pausedPage = 1;
  int packedPage = 1;
  int deliveredPage = 1;

  // ✅ Total pages (from API)
  int pendingTotalPages = 1;
  int pausedTotalPages = 1;
  int packedTotalPages = 1;
  int deliveredTotalPages = 1;

  List<PendingList> pending = [],
      paused = [],
      dispatch = [],
      inTransit = [],
      rto = [];
  List<Map<String, dynamic>> combinedDeliveredAndOrders = [];

  dynamic selectedItem;

  void setSelectedItem({
    required String id,
    required String tabIndex,
  }) {
    try {
      if (tabIndex == '5') {
        // ✅ DELIVERED TAB
        selectedItem = combinedDeliveredAndOrders.firstWhere(
              (e) => e['patient']?.id?.toString() == id,
        );
      } else {
        // ✅ OTHER TABS
        selectedItem = pending
            .cast<dynamic>()
            .followedBy(paused)
            .followedBy(dispatch)
            .followedBy(inTransit)
            .followedBy(rto)
            .firstWhere((e) => e.id.toString() == id);
      }
    } catch (e) {
      debugPrint("❌ setSelectedItem failed for id=$id tab=$tabIndex");
      selectedItem = null;
    }

    notifyListeners();
  }

  void restoreSelectedItem({
    required String id,
    required String tabIndex,
  }) {
    try {
      if (tabIndex == '5') {
        selectedItem = combinedDeliveredAndOrders.firstWhere(
              (e) => e['patient']?.id?.toString() == id,
        );
      } else {
        selectedItem = pending
            .cast<dynamic>()
            .followedBy(paused)
            .followedBy(dispatch)
            .followedBy(inTransit)
            .followedBy(rto)
            .firstWhere((e) => e.id.toString() == id);
      }
    } catch (_) {
      selectedItem = null;
    }

    notifyListeners();
  }

  Future<void> getShipmentList(int page) async {
    _setLoading(true, LoadingType.orderList);

    try {
      final json = await NetworkService.get("${GwcApi.ordersListApiUrl}$page");
      final model = OrdersListModel.fromJson(json);

      if (model.status == 200) {
        clearAllLists();

        pending = model.data?.pending?.data ?? [];
        paused = model.data?.paused?.data ?? [];
        pendingListCount = pending.length;
        pausedListCount = paused.length;
        notifyListeners(); // 🔹 Early notify for instant UI update

        // Split heavy computation into async microtasks
        await Future.delayed(Duration.zero, () {
          for (final user in model.data?.packed?.data ?? []) {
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

          for (var e in model.data?.delivered?.data ?? []) {
            if (e.orders?.isNotEmpty == true &&
                e.orders!.first.status == "RTO DELIVERED") {
              rto.add(e);
            }
          }

          for (var e in model.data?.orders?.data ?? []) {
            if (e.status == "RTO DELIVERED") {
              rto.add(e);
            }
          }

          rtoListCount = rto.length;
          dispatchedListCount = inTransit.length;
          packedListCount = dispatch.length;
        });

        deliveredListCount = int.tryParse(model.data?.delivered?.total ?? '') ?? 1;
        ordersCompleteListCount = int.tryParse(model.data?.orders?.total ?? '') ?? 1;

        ordersAndDeliveredListCount = deliveredListCount + ordersCompleteListCount;

        notifyListeners(); // 🔹 Final notify after full list build
      }
    } catch (e) {
      debugPrint("getShipmentList error: $e");
    }

    _setLoading(false, LoadingType.orderList);
  }

  // =============================
  // 🚀 DELIVERED + ORDERS
  // =============================

  bool isDelivered = false;

  Future<void> fetchDeliveredAndOrders(int page) async {
    _setLoading(true, LoadingType.deliveredList);

    try {
      // ✅ Clear only for first page
      if (page == 1) {
        combinedDeliveredAndOrders.clear();
      }

      final json =
      await NetworkService.get("${GwcApi.ordersListApiUrl}&page=$page");

      if (json["status"] == 200) {
        final model = OrdersListModel.fromJson(json);

        final List<Map<String, dynamic>> tempList = [];

        // ======================
        // ✅ DELIVERED LIST
        // ======================
        for (final e in model.data?.delivered?.data ?? []) {
          if (e.orders != null &&
              e.orders!.isNotEmpty &&
              e.orders!.first.shippingId != null &&
              e.orders!.first.shippingId!.isNotEmpty &&
              e.patient != null &&
              e.patient!.id != null) {
            tempList.add({
              "patient": e.patient, // Patient model
              "orders": e.orders, // List<Orders>
              "isManifestSubmitted": e.isManifestSubmitted,
              "isJain": e.isJain,
              "isRepeat": e.isRepeat,
              "userLabelId": e.userLabelId,
            });
          }
        }

        // ======================
        // ✅ ORDERS LIST
        // ======================
        for (final e in model.data?.orders?.data ?? []) {
          final patient = e.teamPatients?.patient;

          if (e.shippingId != null &&
              e.shippingId!.isNotEmpty &&
              patient != null &&
              patient.id != null) {
            tempList.add({
              "patient": patient, // Patient model
              "orders": [e], // wrap single order
              "isManifestSubmitted": e.isManifestSubmitted,
              "isJain": e.teamPatients?.isJain,
              "isRepeat": e.teamPatients?.isRepeat,
              "userLabelId": e.teamPatients?.userLabelId,
            });
          }
        }

        // ✅ Append (pagination-safe)
        combinedDeliveredAndOrders.addAll(tempList);

        // ======================
        // ✅ SAFE PAGINATION
        // ======================
        deliveredPage = int.tryParse(
          model.data?.orders?.currentPage ??
              model.data?.delivered?.currentPage ??
              "1",
        ) ??
            1;

        deliveredTotalPages = int.tryParse(
          model.data?.orders?.lastPage ??
              model.data?.delivered?.lastPage ??
              "1",
        ) ??
            1;
      }
    } catch (e, st) {
      debugPrint("❌ fetchDeliveredAndOrders error: $e\n$st");
    }

    _setLoading(false, LoadingType.deliveredList);
  }

  // Future<void> getShipmentList() async {
  //   _setLoading(true, LoadingType.orderList);
  //
  //   final json = await NetworkService.get(GwcApi.pendingUserListApiUrl);
  //   final model = ShippingOrdersModel.fromJson(json);
  //
  //   if (model.status == 200) {
  //     clearAllLists();
  //
  //     pending = model.data?.pending ?? [];
  //     paused = model.data?.paused ?? [];
  //
  //     // ► Categorize packed users
  //     for (final user in model.data?.packed ?? []) {
  //       final status = user.orders?.isNotEmpty == true
  //           ? user.orders!.first.status ?? ''
  //           : '';
  //
  //       switch (status) {
  //         case 'NEW':
  //         case 'OUT FOR PICKUP':
  //         case 'PICKUP EXCEPTION':
  //         case 'PICKUP SCHEDULED':
  //         case '':
  //           dispatch.add(user); // packed to be dispatched
  //           break;
  //
  //         case 'RTO DELIVERED':
  //           rto.add(user); // RTO cases from packed
  //           break;
  //
  //         case 'DELIVERED':
  //           break; // skip
  //
  //         default:
  //           inTransit.add(user); // everything else = in transit
  //       }
  //     }
  //
  //     // ► Add RTO from delivered list
  //     for (var e in model.data?.delivered ?? []) {
  //       if (e.orders?.isNotEmpty == true &&
  //           e.orders!.first.status == "RTO DELIVERED") {
  //         rto.add(e);
  //       }
  //     }
  //
  //     // ► Add RTO from orders list
  //     for (var e in model.data?.orders ?? []) {
  //       if (e.status == "RTO DELIVERED") {
  //         rto.add(e);
  //       }
  //     }
  //
  //     // ► Combine Delivered + Orders with enriched structure
  //     combinedDeliveredAndOrders = [
  //       ...(model.data?.delivered ?? []).map((e) => {
  //         "patient": e.patient ?? {},
  //         "csDetails": e.csDetails ?? {},
  //         "appointments": e.appointments ?? {},
  //         "orders": e.orders ?? [],
  //         "isManifestSubmitted": e.isManifestSubmitted,
  //         "isJain": e.isJain,
  //         "isRepeat": e.isRepeat,
  //         "userLabelId": e.userLabelId,
  //       }),
  //       ...(model.data?.orders ?? []).map((e) => {
  //         "patient": e.teamPatients?.patient ?? {},
  //         "csDetails": e.teamPatients?.csDetails ?? {},
  //         "appointments": e.teamPatients?.appointments ?? {},
  //         "orders": [e], // FIX: wrap the current order
  //         "isManifestSubmitted": e.isManifestSubmitted,
  //         "isJain": e.teamPatients?.isJain,
  //         "isRepeat": e.teamPatients?.isRepeat,
  //         "userLabelId": e.teamPatients?.userLabelId,
  //       }),
  //     ];
  //
  //     // ► Count updates
  //     pendingListCount = pending.length;
  //     pausedListCount = paused.length;
  //     packedListCount = dispatch.length;
  //     rtoListCount = rto.length;
  //     dispatchedListCount = inTransit.length;
  //     ordersCompleteListCount = model.data?.orders?.length ?? 0;
  //     deliveredListCount = model.data?.delivered?.length ?? 0;
  //     ordersAndDeliveredListCount = combinedDeliveredAndOrders.length;
  //   }
  //
  //   _setLoading(false, LoadingType.orderList);
  // }

  void clearAllLists() {
    dispatch.clear();
    rto.clear();
    inTransit.clear();
    combinedDeliveredAndOrders.clear();
    pending.clear();
    paused.clear();
  }

  void removeFromPending(int id) {
    pending.removeWhere((order) => order.id == id);
    pendingListCount = pending.length;
    notifyListeners();
  }

  // Orders? selectedOrder;
  //
  // void setSelectedOrder(Orders order) {
  //   selectedOrder = order;
  //   notifyListeners();
  // }
  //
  // void clearSelectedOrder() {
  //   selectedOrder = null;
  // }

  /// Inputs
  final weightController = TextEditingController(text: "2.625");
  final lengthController = TextEditingController(text: "20");
  final breadthController = TextEditingController(text: "30");
  final heightController = TextEditingController(text: "15");

  List<Item> shoppingList = [], mlShoppingList = [], otherShoppingList = [];
  List<ShippingProductList> shippingProductList = [];

  int nosValue = 0, nosAdd = 0, sum = 0, mlNoOfItems = 0, otherNoOfItems = 0;
  double totalWeight = 0;

  int shoppingTapLength = 0;
  TabController? tabController;

  /// Call this method in `initState` with TickerProvider `this`
  Future<void> getShippingItems(String userId, TickerProvider ticker) async {
    _setLoading(true, LoadingType.items);

    try {
      final result =
          await NetworkService.get("${GwcApi.userOrderDetailsApiUrl}/$userId");

      if (result != null && result['status'] == 200) {
        final model = ShippingProductModel.fromJson(result);
        shippingProductList = model.data?.shippingProductList ?? [];
        shoppingTapLength = shippingProductList.length;

        // Dispose old controller
        disposeTabController();

        if (shoppingTapLength > 0) {
          tabController =
              TabController(length: shoppingTapLength, vsync: ticker);

          // ✅ Reset values
          shoppingList.clear();
          mlShoppingList.clear();
          otherShoppingList.clear();
          nosAdd = nosValue = sum = mlNoOfItems = otherNoOfItems = 0;
          totalWeight = 0;

          // ✅ Process only if shippingProductList is not empty
          for (var map in shippingProductList) {
            shoppingList.addAll(map.items ?? []);
          }

          for (var e in shoppingList) {
            final unit = e.unit?.toLowerCase() ?? '';
            final weightStr = e.totalWeight ?? '0';
            final weight = int.tryParse(weightStr) ?? 0;

            if (unit == "ml") {
              mlShoppingList.add(e);
              mlNoOfItems = mlShoppingList.length * 10;
            } else {
              otherShoppingList.add(e);
              otherNoOfItems = otherShoppingList.length * 8;
            }

            if (unit == "nos.") {
              nosAdd += weight;
              nosValue = nosAdd * 10;
            }

            if (unit == "g" || unit == "ml") {
              sum += weight;
            }
          }

          final total =
              nosValue + sum + 110 + 30 + mlNoOfItems + otherNoOfItems;
          totalWeight = total / 1000;
          weightController.text = totalWeight.toStringAsFixed(3);

          lengthController.text =
              breadthController.text = heightController.text = "21";
        } else {
          debugPrint("⚠️ shippingProductList is empty. Skipping calculations.");
        }
      } else {
        debugPrint("❌ Failed to fetch Shipping Items. Response: $result");
      }
    } catch (e, st) {
      debugPrint("❌ Exception in getShippingItems: $e\n$st");
    }

    _setLoading(false, LoadingType.items);
  }

  Future<void> getOldShippingItems(String userId, TickerProvider ticker) async {
    _setLoading(true, LoadingType.items);

    try {
      final result = await NetworkService.get(
          "${GwcApi.userOrderDetailsOldApiUrl}/$userId");

      if (result != null && result['status'] == 200) {
        final model = ShippingProductModel.fromJson(result);
        shippingProductList = model.data?.shippingProductList ?? [];
        shoppingTapLength = shippingProductList.length;

        // Dispose old controller
        disposeTabController();

        if (shoppingTapLength > 0) {
          tabController =
              TabController(length: shoppingTapLength, vsync: ticker);

          // ✅ Reset values
          shoppingList.clear();
          mlShoppingList.clear();
          otherShoppingList.clear();
          nosAdd = nosValue = sum = mlNoOfItems = otherNoOfItems = 0;
          totalWeight = 0;

          // ✅ Process only if shippingProductList is not empty
          for (var map in shippingProductList) {
            shoppingList.addAll(map.items ?? []);
          }

          for (var e in shoppingList) {
            final unit = e.unit?.toLowerCase() ?? '';
            final weightStr = e.totalWeight ?? '0';
            final weight = int.tryParse(weightStr) ?? 0;

            if (unit == "ml") {
              mlShoppingList.add(e);
              mlNoOfItems = mlShoppingList.length * 10;
            } else {
              otherShoppingList.add(e);
              otherNoOfItems = otherShoppingList.length * 8;
            }

            if (unit == "nos.") {
              nosAdd += weight;
              nosValue = nosAdd * 10;
            }

            if (unit == "g" || unit == "ml") {
              sum += weight;
            }
          }

          final total =
              nosValue + sum + 110 + 30 + mlNoOfItems + otherNoOfItems;
          totalWeight = total / 1000;
          weightController.text = totalWeight.toStringAsFixed(3);

          lengthController.text =
              breadthController.text = heightController.text = "21";
        } else {
          debugPrint("⚠️ shippingProductList is empty. Skipping calculations.");
        }
      } else {
        debugPrint("❌ Failed to fetch Shipping Items. Response: $result");
      }
    } catch (e, st) {
      debugPrint("❌ Exception in getShippingItems: $e\n$st");
    }

    _setLoading(false, LoadingType.items);
  }

  void disposeTabController() {
    tabController?.dispose();
    tabController = null;
  }

  /// packed func for pending and paused

  String? packingItemId;

  Future<void> packOrder({
    required BuildContext context,
    required String id,
    required String status,
    required String reason,
    required String userId,
    required String pinCode,
    required double weight,
    required String length,
    required String breadth,
    required String height,
    bool isDialog = false,
  }) async {
    _setLoading(true, LoadingType.packing, itemId: id);

    try {
      final result = await NetworkService.post(
        "${GwcApi.shippingUpdateStatus}/$userId",
        {
          'status': status,
          'reason': reason,
          'weight': weight,
          'length': length,
          'breadth': breadth,
          'height': height,
        },
      );

      final model = SendShippingStatusModel.fromJson(result);
      if (model.status == "200") {
        GwcApi().showSnackBar(context, model.data ?? '', isError: false);
        if (isDialog) {
          removeFromPending(int.parse(id));
          Navigator.pop(context);
        } else {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) =>
                  const DashboardScreen(index: 0, tapIndex: 2),
            ),
          );
        }
      } else {
        GwcApi().showSnackBar(context, model.message ?? '', isError: true);
      }
    } catch (e) {
      GwcApi().showSnackBar(context, e.toString(), isError: true);
    }

    _setLoading(false, LoadingType.packing);
  }

  /// get QA
  GetOtherPacked? getOtherPacked;

  Future<void> fetchQA(String patientId) async {
    _setLoading(true, LoadingType.getQA);

    try {
      final result = await NetworkService.get(
        "${GwcApi.packedGetOtherDetailsApiUrl}/$patientId",
      );
      if (result != null && result['status'] == 200) {
        final model = GetOtherPackedModel.fromJson(result);
        getOtherPacked = model.data;
        debugPrint("QA fetched successfully ✅");
      } else {
        debugPrint("Failed to fetch QA. Response: $result");
      }
    } catch (e, st) {
      debugPrint("❌ Exception in fetchQA: $e\n$st");
    } finally {
      _setLoading(false, LoadingType.getQA);
    }
  }

  void _setLoading(bool value, LoadingType type, {String? itemId}) {
    switch (type) {
      case LoadingType.orderList:
        isListLoading = value;
        break;
      case LoadingType.deliveredList:
        isDelivered = value;
        break;
      case LoadingType.items:
        isItemLoading = value;
        break;
      case LoadingType.packing:
        isPacking = value;
        packingItemId = value ? itemId : null;
        break;
      case LoadingType.getQA:
        isGetQA = value;
        break;
      case LoadingType.submitQA:
        isSubmitQA = value;
        break;
      case LoadingType.submitQAMiscellaneous:
        isSubmitQAMiscellaneous = value;
        break;
    }
    notifyListeners();
  }
}
