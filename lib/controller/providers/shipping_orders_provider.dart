import 'package:flutter/material.dart';
import '../../dashboard_screen.dart';
import '../../utils/gwc_apis.dart';
import '../../utils/network_service.dart';
import '../model/send_shipping_model.dart';
import '../model/shipping_orders_model/packed_list_model.dart';
import '../model/shipping_orders_model/pending_list_model.dart';
import '../model/shipping_orders_model/shipping_orders_model.dart';
import '../model/shipping_product_model/get_other_packed_model.dart';
import '../model/shipping_product_model/shipping_product_model.dart';

enum LoadingType { orderList, items, packing, getQA, submitQA, submitQAMiscellaneous}

class ShippingOrdersProvider extends ChangeNotifier {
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

  List<Pending> pending = [], paused = [];
  List<Packed> dispatch = [], inTransit = [];
  List rto = [];
  List<Map<String, dynamic>> combinedDeliveredAndOrders = [];

  Future<void> getShipmentList() async {
    _setLoading(true, LoadingType.orderList);

    try {
      final json = await NetworkService.get(GwcApi.pendingUserListApiUrl);
      final model = ShippingOrdersModel.fromJson(json);

      if (model.status == 200) {
        clearAllLists();

        pending = model.data?.pending ?? [];
        paused = model.data?.paused ?? [];
        pendingListCount = pending.length;
        pausedListCount = paused.length;
        notifyListeners(); // 🔹 Early notify for instant UI update

        // Split heavy computation into async microtasks
        await Future.delayed(Duration.zero, () {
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

          rtoListCount = rto.length;
          dispatchedListCount = inTransit.length;
          packedListCount = dispatch.length;
        });

        await Future.delayed(Duration.zero, () {
          combinedDeliveredAndOrders = [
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
              "orders": [e],
              "isManifestSubmitted": e.isManifestSubmitted,
              "isJain": e.teamPatients?.isJain,
              "isRepeat": e.teamPatients?.isRepeat,
              "userLabelId": e.teamPatients?.userLabelId,
            }),
          ];

          deliveredListCount = model.data?.delivered?.length ?? 0;
          ordersCompleteListCount = model.data?.orders?.length ?? 0;
          ordersAndDeliveredListCount = combinedDeliveredAndOrders.length;
        });

        notifyListeners(); // 🔹 Final notify after full list build
      }
    } catch (e) {
      debugPrint("getShipmentList error: $e");
    }

    _setLoading(false, LoadingType.orderList);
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
          tabController = TabController(length: shoppingTapLength, vsync: ticker);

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

          final total = nosValue + sum + 110 + 30 + mlNoOfItems + otherNoOfItems;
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
      final result =
      await NetworkService.get("${GwcApi.userOrderDetailsOldApiUrl}/$userId");

      if (result != null && result['status'] == 200) {
        final model = ShippingProductModel.fromJson(result);
        shippingProductList = model.data?.shippingProductList ?? [];
        shoppingTapLength = shippingProductList.length;

        // Dispose old controller
        disposeTabController();

        if (shoppingTapLength > 0) {
          tabController = TabController(length: shoppingTapLength, vsync: ticker);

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

          final total = nosValue + sum + 110 + 30 + mlNoOfItems + otherNoOfItems;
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
        }else{
          Navigator.of(context).pushReplacement( 
            MaterialPageRoute(
              builder: (context) => const DashboardScreen(index: 0, tapIndex: 2),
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

  void _setLoading(bool value, LoadingType type,{String? itemId}) {
    switch (type) {
      case LoadingType.orderList:
        isListLoading = value;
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

// class ShippingOrdersProvider extends ChangeNotifier {
//
//   bool isListLoading = false;
//
//   int pendingListCount = 0;
//   int pausedListCount = 0;
//   int packedListCount = 0;
//   int rtoListCount = 0;
//   int dispatchedListCount = 0;
//   int ordersCompleteListCount = 0;
//   int deliveredListCount = 0;
//   int ordersAndDeliveredListCount = 0;
//
//   PendingUserList? pendingUserList;
//
//   List<Pending> pending = [];
//   List<Pending> paused = [];
//   List<Approved> dispatch = [];
//   List rto = [];
//   List<Approved> inTransit = [];
//
//   List<Map<String, dynamic>> combinedDeliveredAndOrders = [];
//
//   void _setLoading(bool value, LoadingType type) {
//     if (type == LoadingType.orderList) isListLoading = value;
//     if (type == LoadingType.items) isItemLoading = value;
//     if (type == LoadingType.packing) isPacking = value;
//     notifyListeners();
//   }
//
//   Future<void> getShipmentList() async {
//     isListLoading = true;
//     notifyListeners();
//
//     final json = await NetworkService.get(GwcApi.pendingUserListApiUrl);
//     pendingUserList = PendingUserList.fromJson(json);
//
//     dispatch.clear();
//     rto.clear();
//     inTransit.clear();
//     combinedDeliveredAndOrders.clear();
//
//     pending = pendingUserList?.data?.pending ?? [];
//     paused = pendingUserList?.data?.paused ?? [];
//
//     pendingUserList?.data?.packed.forEach((e) {
//       if (e.orders != null && e.orders!.isNotEmpty) {
//         final status = e.orders!.first.status;
//         if (status == "NEW" ||
//             status == "OUT FOR PICKUP" ||
//             status == "PICKUP EXCEPTION" ||
//             status == "PICKUP SCHEDULED") {
//           dispatch.add(e);
//         } else if (status == "RTO DELIVERED") {
//           rto.add(e);
//         } else if (status != "DELIVERED") {
//           inTransit.add(e);
//         }
//       } else {
//         dispatch.add(e);
//       }
//     });
//
//     pendingUserList?.data?.delivered.forEach((e) {
//       if (e.orders != null && e.orders!.isNotEmpty) {
//         if (e.orders!.first.status == "RTO DELIVERED") {
//           rto.add(e);
//         }
//       }
//     });
//
//     pendingUserList?.data?.orders.forEach((e) {
//       if (e.status == "RTO DELIVERED") {
//         rto.add(e);
//       }
//     });
//
//     List<Order> ordersList = pendingUserList?.data?.orders ?? [];
//     List<Approved> deliveredList = pendingUserList?.data?.delivered ?? [];
//
//     combinedDeliveredAndOrders = [
//       ...deliveredList.map((entry) {
//         return {
//           "patient": entry.patient ?? {},
//           "csDetails": entry.csDetails ?? {},
//           'appointments': entry.appointments ?? {},
//           'orders': entry.orders,
//           'isManifestSubmitted': entry.isManifestSubmitted,
//           'isJain': entry.isJain,
//           'isRepeat': entry.isRepeat,
//           'userLabelId': entry.userLabelId,
//         };
//       }),
//       ...ordersList.map((entry) {
//         final teamData = entry.teamPatients;
//         return {
//           "patient": teamData?.patient ?? {},
//           "csDetails": teamData?.csDetails ?? {},
//           'appointments': teamData?.appointments ?? {},
//           'orders': ordersList,
//           'isManifestSubmitted': entry.isManifestSubmitted,
//           'isJain': teamData?.isJain,
//           'isRepeat': teamData?.isRepeat,
//           'userLabelId': teamData?.userLabelId,
//         };
//       }),
//     ];
//
//     pendingListCount = pending.length;
//     pausedListCount = paused.length;
//     packedListCount = dispatch.length;
//     rtoListCount = rto.length;
//     dispatchedListCount = inTransit.length;
//     ordersCompleteListCount = pendingUserList?.data?.orders.length ?? 0;
//     deliveredListCount = pendingUserList?.data?.delivered.length ?? 0;
//     ordersAndDeliveredListCount = combinedDeliveredAndOrders.length;
//
//     isListLoading = false;
//     notifyListeners();
//   }
//
//   void removeFromPending(int id) {
//     pending.removeWhere((order) => order.id == id);
//     pendingListCount = pending.length;
//     notifyListeners();
//   }
//
//   /// Approved list and packed functions
//   final TextEditingController weightController =
//       TextEditingController(text: "2.625");
//   final TextEditingController lengthController =
//       TextEditingController(text: "20");
//   final TextEditingController breadthController =
//       TextEditingController(text: "30");
//   final TextEditingController heightController =
//       TextEditingController(text: "15");
//
//   /// shopping list item
//   List<Item> shoppingList = [];
//   List<Item> mlShoppingList = [];
//   List<Item> otherShoppingList = [];
//   List<ShippingProductList>? shippingProductList;
//
//   int nosValue = 0;
//   int nosAdd = 0;
//   int sum = 0;
//   int mlNoOfItems = 0;
//   int otherNoOfItems = 0;
//   double totalWeight = 0;
//   bool isItemLoading = false;
//
//   int shoppingTapLength = 0;
//   TabController? tabController;
//
//   Future<void> getShippingItems(String userId, TickerProvider ticker) async {
//     isItemLoading = true;
//     notifyListeners();
//
//     try {
//       final json =
//           await NetworkService.get("${GwcApi.userOrderDetailsApiUrl}/$userId");
//       final model = ShippingProductModel.fromJson(json);
//       final List<ShippingProductList> shippingProduct =
//           model.data?.shippingProductList ?? [];
//
//       shippingProductList = shippingProduct;
//       shoppingTapLength = shippingProductList?.length ?? 0;
//
//       // Initialize TabController here
//       tabController?.dispose(); // dispose old controller
//       if (shoppingTapLength > 0) {
//         tabController = TabController(length: shoppingTapLength, vsync: ticker);
//       }
//
//       // Clear previous data
//       shoppingList.clear();
//       mlShoppingList.clear();
//       otherShoppingList.clear();
//       nosAdd = 0;
//       nosValue = 0;
//       sum = 0;
//       mlNoOfItems = 0;
//       otherNoOfItems = 0;
//       totalWeight = 0;
//
//       for (var map in shippingProduct) {
//         shoppingList.addAll(map.items);
//       }
//
//       for (var e in shoppingList) {
//         if (e.unit == "ml") {
//           mlShoppingList.add(e);
//           mlNoOfItems = mlShoppingList.length * 10;
//         } else {
//           otherShoppingList.add(e);
//           otherNoOfItems = otherShoppingList.length * 8;
//         }
//
//         if (e.unit == "nos.") {
//           nosAdd += int.parse(e.totalWeight!);
//           nosValue = nosAdd * 10;
//         }
//
//         if (e.unit == "g" || e.unit == "ml") {
//           sum += int.parse(e.totalWeight!);
//         }
//       }
//
//       final total = nosValue + sum + 110 + 30 + mlNoOfItems + otherNoOfItems;
//       totalWeight = total / 1000;
//       weightController.text = totalWeight.toString();
//       lengthController.text = "21";
//       breadthController.text = "21";
//       heightController.text = "21";
//     } catch (e) {
//       print("Exception in getShipmentList: $e");
//     }
//
//     isItemLoading = false;
//     notifyListeners();
//   }
//
//   void disposeTabController() {
//     tabController?.dispose();
//     tabController = null;
//   }
//
//   bool isPacking = false;
//   // Future<void> packOrder({
//   //   required BuildContext context,
//   //   required String userId,
//   //   required String pincode,
//   //   required double weight,
//   //   required String length,
//   //   required String breadth,
//   //   required String height,
//   // }) async {
//   //   isPacking = true;
//   //   notifyListeners();
//   //
//   //   try {
//   //     final result = await shipRepository.serviceAvailabilityRepo(
//   //       int.parse(pincode),
//   //       weight,
//   //     );
//   //
//   //     if (result is GetServiceAbilityModel) {
//   //       final couriers = result.data?.data?.availableCourierCompanies ?? [];
//   //
//   //       // Filter couriers to exclude 'xpressbees'
//   //       final filtered = couriers.where((c) {
//   //         final name = c.courierName?.toLowerCase() ?? "";
//   //         return !name.contains("xpressbees");
//   //       }).toList();
//   //
//   //       if (filtered.isEmpty) {
//   //         _showDialog(
//   //             context, "Error", "No valid courier found for this order.");
//   //         isPacking = false;
//   //         notifyListeners();
//   //         return;
//   //       }
//   //
//   //       for (var courier in filtered) {
//   //         final shipResult = await repository.sendShippingStatusRepo(
//   //           "packed",
//   //           "",
//   //           weight.toString(),
//   //           userId,
//   //           length,
//   //           breadth,
//   //           height,
//   //           courier.courierCompanyId ?? '',
//   //         );
//   //
//   //         if (shipResult is SendShippingStatusModel) {
//   //           GwcApi()
//   //               .showSnackBar(context, shipResult.data ?? '', isError: false);
//   //           context.go('/dash?index=0&tapIndex=1');
//   //           break; // Only trigger once if success
//   //         } else if (shipResult is ErrorModel) {
//   //           GwcApi()
//   //               .showSnackBar(context, shipResult.message ?? '', isError: true);
//   //         }
//   //       }
//   //     } else if (result is ErrorModel) {
//   //       _showDialog(context, "Error", result.message ?? 'Unknown error');
//   //     }
//   //   } catch (e) {
//   //     _showDialog(context, "Error", e.toString());
//   //   }
//   //
//   //   isPacking = false;
//   //   notifyListeners();
//   // }
//
//   Future<void> packOrder({
//     required BuildContext context,
//     required String id,
//     required String status,
//     required String reason,
//     required String userId,
//     required String pinCode,
//     required double weight,
//     required String length,
//     required String breadth,
//     required String height,
//     bool isDialog = false,
//   }) async {
//     isPacking = true;
//     notifyListeners();
//
//     try {
//       Map<String, dynamic> bodyParam = {
//         'status': status,
//         'reason': reason,
//         'weight': weight,
//         'length': length,
//         'breadth': breadth,
//         'height': height,
//         // 'courier_id':courierId
//       };
//
//       final result = await NetworkService.post(
//         "${GwcApi.shippingUpdateStatus}/$userId",
//         bodyParam,
//       );
//
//       final model = SendShippingStatusModel.fromJson(result);
//
//       if (model.status == "200") {
//         GwcApi().showSnackBar(context, result.data ?? '', isError: false);
//         removeFromPending(int.parse(id));
//         if (isDialog) {
//           Navigator.pop(context); // ✅ Close dialog only if isDialog is true
//         }
//       } else if (result is ErrorModel) {
//         GwcApi().showSnackBar(context, result.message ?? '', isError: true);
//       }
//     } catch (e) {
//       _showDialog(context, "Error", e.toString());
//     }
//
//     isPacking = false;
//     notifyListeners();
//   }
//
//   void _showDialog(BuildContext context, String title, String message) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         backgroundColor: Colors.white,
//         title: Text(title),
//         content: Text(message),
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.pop(context);
//             },
//             child: const Text("OK"),
//           ),
//         ],
//       ),
//     );
//   }
// }
