import 'dart:developer';

import 'package:flutter/material.dart';
import '../../common_widget/button/button_widget.dart';
import '../../common_widget/button/pack_response_dialog.dart';
import '../../dashboard_screen.dart';
import '../../utils/gwc_apis.dart';
import '../../utils/network_service.dart';
import '../model/additional_order_models/get_additional_order_model.dart';
import '../model/send_shipping_model.dart';
import '../model/shiprocket_auth_model/service_ability_model.dart';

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

  /* ------------------------------------------------------------------
   * INTERNAL HELPERS
   * ----------------------------------------------------------------*/
  void _setLoading(bool value, LoadingType type) {
    if (type == LoadingType.orderList) isLoading = value;
    if (type == LoadingType.packing) isPacking = value;
    notifyListeners();
  }

  /* ------------------------------------------------------------------
   * PUBLIC API – FETCH LIST
   * ----------------------------------------------------------------*/
  Future<void> getShipmentList() async {
    _setLoading(true, LoadingType.orderList);
    try {
      final data = await NetworkService.get(GwcApi.getAdditionalOrderApiUrl);
      final model = GetAdditionalOrderModel.fromJson(data);

      // clear + categorise
      pending.clear();
      packed.clear();
      dispatched.clear();
      delivered.clear();
      canceled.clear();

      for (final order in model.data ?? []) {
        final status = order.additionalOrderDetails?.status;
        if (status == null) {
          pending.add(order);
        } else if ([
          "NEW",
          "OUT FOR PICKUP",
          "PICKUP EXCEPTION",
          "PICKUP RESCHEDULED",
          "PICKUP SCHEDULED"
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
    } finally {
      _setLoading(false, LoadingType.orderList);
    }
  }

  void removeFromPending(int id) {
    pending.removeWhere((o) => o.id == id);
    pendingListCount = pending.length;
    notifyListeners();
  }

  /* ------------------------------------------------------------------
   * PUBLIC API – PACK / SHIP
   * ----------------------------------------------------------------*/

  /// Send Status → filter courier companies and call pickupGenerateStatus
  bool _isPreferredCourier(String name) {
    final n = name.toLowerCase();
    return n.contains('delhivery') ||
        n.contains('blue dart') ||
        n.contains('amazon');
  }

  int _courierPriority(String name) {
    final n = name.toLowerCase();
    if (n.contains('delhivery')) return 1;
    if (n.contains('blue dart')) return 2;
    if (n.contains('amazon')) return 3;
    return 999; // lowest priority for others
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

      await pickupGenerateStatus(context, couriers, razorpayId, isDialog);
    } catch (e, st) {
      log('sendStatus error', error: e, stackTrace: st);
      DialogHelper.showErrorDialog(context, "Error", e.toString());
    } finally {
      _setLoading(false, LoadingType.packing);
    }
  }

  // Future<void> sendStatus(
  //   BuildContext context,
  //   String razorpayId,
  //   String pinCode, {
  //   bool isDialog = false,
  // }) async {
  //   _setLoading(true, LoadingType.packing);
  //   debugPrint("---------Send Status---------");
  //
  //   try {
  //     final body = {
  //       "pickup_postcode": "560092",
  //       "delivery_postcode": pinCode,
  //       "weight": weightController.text,
  //       "cod": "0"
  //     };
  //
  //     final data = await NetworkService.post(
  //       GwcApi.serviceAvailabilityApiUrl,
  //       body,
  //     );
  //
  //     if (data["status"] == 200) {
  //       final model = GetServiceAbilityModel.fromJson(data);
  //
  //       /* 2️⃣  filter couriers */
  //       final couriers =
  //           (model.data?.data?.availableCourierCompanies ?? []).where((c) {
  //         final n = (c.courierName ?? '').toLowerCase();
  //         return n.contains('amazon') || n.contains('blue dart');
  //       }).toList();
  //
  //       if (couriers.isNotEmpty) {
  //         await pickupGenerateStatus(
  //           context,
  //           couriers,
  //           razorpayId,
  //           isDialog,
  //         );
  //       } else {
  //         _setLoading(false, LoadingType.packing);
  //         showErrorDialog(context, "Error",
  //             "No Amazon and Blue Dart courier found for this order");
  //       }
  //     } else {
  //       _setLoading(false, LoadingType.packing);
  //       showErrorDialog(
  //           context, "Error", data["message"] ?? "Something went wrong");
  //     }
  //   } catch (e) {
  //     _setLoading(false, LoadingType.packing);
  //     showErrorDialog(context, "Error", e.toString());
  //   }
  // }

  /// Pickup Generate Status → call API with selected couriers
  Future<void> pickupGenerateStatus(
    BuildContext context,
    List<AvailableCourierCompany> courierItems,
    String id,
    bool isDialog,
  ) async {
    _setLoading(true, LoadingType.packing);
    debugPrint("---------Send Shipping Status---------");

    for (var c in courierItems) {
      debugPrint("Courier Name : ${c.courierName}");
      debugPrint("Courier Id : ${c.courierCompanyId}");

      final body = {
        "weight": weightController.text,
        "length": lengthController.text,
        "breadth": breadthController.text,
        "height": heightController.text,
        "courier_id": c.courierCompanyId ?? '',
        "additional_razorpay_id": id,
      };

      debugPrint("Body : $body");

      final result = await NetworkService.post(
        GwcApi.packedStatusApiUrl,
        body,
      );

      if (result['status'] == 200) {
        // ✅ SUCCESS → stop here
        weightController.clear();
        lengthController.clear();
        breadthController.clear();
        heightController.clear();

        _setLoading(false, LoadingType.packing);

        final model = SendShippingStatusModel.fromJson(result);

        if (isDialog) {
          removeFromPending(int.parse(id));
          Navigator.pop(context); // close only once
        } else {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) =>
                  const DashboardScreen(index: 1, tapIndex: 1),
            ),
          );
        }

        GwcApi().showSnackBar(context, model.data ?? '', isError: false);

        break; // 👈 STOP after first success
      } else {
        debugPrint("Courier ${c.courierName} failed. Trying next...");
        // Continue loop to try next courier
      }
    }

    // If none succeeded
    _setLoading(false, LoadingType.packing);
  }

  // Future<void> sendStatus(
  //   BuildContext context,
  //   String razorpayId,
  //   String pinCode, {
  //   bool isDialog = false,
  // }) async {
  //   _setLoading(true, LoadingType.packing);
  //
  //   try {
  //     /* 1️⃣  service‑availability */
  //     final availabilityBody = {
  //       "pickup_postcode": "560092",
  //       "delivery_postcode": pinCode,
  //       "weight": weightController.text,
  //       "cod": "0",
  //     };
  //
  //     final availabilityJson = await NetworkService.post(
  //       GwcApi.serviceAvailabilityApiUrl,
  //       availabilityBody,
  //     );
  //     final availability = GetServiceAbilityModel.fromJson(availabilityJson);
  //
  //     if (availability.status != 200) {
  //       final err = availabilityJson as ErrorModel;
  //       DialogHelper.showErrorDialog(context, "Error", err.message!);
  //       return;
  //     }
  //
  //     /* 2️⃣  filter couriers */
  //     final couriers =
  //         (availability.data?.data?.availableCourierCompanies ?? []).where((c) {
  //       final n = (c.courierName ?? '').toLowerCase();
  //       return n.contains('amazon') || n.contains('blue dart');
  //     }).toList();
  //
  //     if (couriers.isEmpty) {
  //       DialogHelper.showErrorDialog(
  //         context,
  //         "Error",
  //         "No Amazon or Blue Dart courier found for this order.",
  //       );
  //       return;
  //     }
  //     for (final c in couriers) {
  //       debugPrint("Courier Availability : ${c.courierName}");
  //     }
  //
  //     /* 3️⃣  generate pickup (first success wins) */
  //     // await _pickupGenerateStatus(
  //     //   context: context,
  //     //   couriers: couriers,
  //     //   razorpayId: razorpayId,
  //     //   closeDialogFirst: isDialog,
  //     // );
  //   } catch (e, st) {
  //     log('sendStatus error', error: e, stackTrace: st);
  //     DialogHelper.showErrorDialog(context, "Error", e.toString());
  //   } finally {
  //     _setLoading(false, LoadingType.packing);
  //   }
  // }
  //
  // /* ------------------------------------------------------------------
  //  * INTERNAL – PICKUP GENERATION
  //  * ----------------------------------------------------------------*/
  // Future<void> _pickupGenerateStatus({
  //   required BuildContext context,
  //   required List<AvailableCourierCompany> couriers,
  //   required String razorpayId,
  //   required bool closeDialogFirst,
  // }) async {
  //   for (final c in couriers) {
  //     final body = {
  //       "weight": weightController.text,
  //       "length": lengthController.text,
  //       "breadth": breadthController.text,
  //       "height": heightController.text,
  //       "courier_id": c.courierCompanyId ?? '',
  //       "additional_razorpay_id": razorpayId,
  //     };
  //
  //     debugPrint("Pack Data: $body");
  //
  //     final raw = await NetworkService.post(GwcApi.packedStatusApiUrl, body);
  //     final model = SendShippingStatusModel.fromJson(raw);
  //
  //     if (model.status == "200") {
  //       /* ✅ SUCCESS  --------------------------------------------------*/
  //       // Clear input fields
  //       weightController.clear();
  //       lengthController.clear();
  //       breadthController.clear();
  //       heightController.clear();
  //
  //       // Close dialog OR navigate
  //       if (closeDialogFirst) {
  //         Navigator.of(context, rootNavigator: true)
  //             .pop(); // ensures dialog closed
  //         removeFromPending(int.parse(razorpayId));
  //       } else {
  //         Navigator.of(context).pushReplacement(
  //           MaterialPageRoute(
  //             builder: (_) => const DashboardScreen(index: 1, tapIndex: 1),
  //           ),
  //         );
  //       }
  //
  //       // Success toast
  //       GwcApi().showSnackBar(context, model.data ?? 'Success', isError: false);
  //       return; // stop looping — we’re done
  //     }
  //     /* ❌ FAILURE FOR THIS COURIER  ------------------------------------*/
  //     debugPrint("Courier ${c.courierName} failed, trying next...");
  //   }
  //
  //   /* ❌ ALL COURIERS FAILED --------------------------------------------*/
  //   GwcApi().showSnackBar(
  //     context,
  //     "All courier attempts failed. Please try again later.",
  //     isError: true,
  //   );
  // }

  /// Error Dialog
  void showErrorDialog(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: Text(
          message,
          style: const TextStyle(fontSize: 15),
        ),
        actions: [
          ButtonWidget(
            text: "OK",
            onPressed: () {
              if (title == "Success") {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) =>
                        const DashboardScreen(index: 1, tapIndex: 1),
                  ),
                );
              } else {
                Navigator.pop(context);
              }
            },
            isLoading: false,
            buttonWidth: 100,
            radius: 8,
          ),
        ],
      ),
    );
  }
}

// class AdditionalOrdersProvider extends ChangeNotifier {
//   bool isLoading = false;
//   bool isPacking = false;
//
//   final weightController = TextEditingController();
//   final lengthController = TextEditingController();
//   final breadthController = TextEditingController();
//   final heightController = TextEditingController();
//
//   List<AdditionalOrders> pending = [];
//   List<AdditionalOrders> packed = [];
//   List<AdditionalOrders> dispatched = [];
//   List<AdditionalOrders> orders = [];
//   List<AdditionalOrders> delivered = [];
//   List<AdditionalOrders> canceled = [];
//
//   int pendingListCount = 0;
//   int packedListCount = 0;
//   int dispatchedListCount = 0;
//   int ordersCompleteListCount = 0;
//   int deliveredListCount = 0;
//   int canceledListCount = 0;
//
//   void _setLoading(bool value, LoadingType type) {
//     if (type == LoadingType.orderList) isLoading = value;
//     if (type == LoadingType.packing) isPacking = value;
//     notifyListeners();
//   }
//
//   Future<void> getShipmentList() async {
//     _setLoading(true, LoadingType.orderList);
//
//     final data = await NetworkService.get(GwcApi.getAdditionalOrderApiUrl);
//     final model = GetAdditionalOrderModel.fromJson(data);
//
//     pending.clear();
//     packed.clear();
//     dispatched.clear();
//     delivered.clear();
//     canceled.clear();
//
//     model.data?.forEach((order) {
//       final status = order.additionalOrderDetails?.status;
//       if (status == null) {
//         pending.add(order);
//       } else if ([
//         "NEW",
//         "OUT FOR PICKUP",
//         "PICKUP EXCEPTION",
//         "PICKUP RESCHEDULED",
//         "PICKUP SCHEDULED"
//       ].contains(status)) {
//         packed.add(order);
//       } else if (status == "DELIVERED") {
//         delivered.add(order);
//       } else if (status == "CANCELLED") {
//         canceled.add(order);
//       } else {
//         dispatched.add(order);
//       }
//     });
//
//     pendingListCount = pending.length;
//     packedListCount = packed.length;
//     dispatchedListCount = dispatched.length;
//     deliveredListCount = delivered.length;
//     canceledListCount = canceled.length;
//
//     _setLoading(false, LoadingType.orderList);
//   }
//
//   void removeFromPending(int id) {
//     pending.removeWhere((order) => order.id == id);
//     pendingListCount = pending.length;
//     notifyListeners();
//   }
//
//   /* -----------------------------------------------------------
//  *  SEND STATUS  (service‑availability + conditional pickup)
//  * ----------------------------------------------------------*/
//   Future<void> sendStatus(
//       BuildContext context,
//       String id,
//       String pinCode, {
//         bool isDialog = false,
//       }) async {
//     _setLoading(true, LoadingType.packing);
//
//     try {
//       final body = {
//         "pickup_postcode": "560092",
//         "delivery_postcode": pinCode,
//         "weight": weightController.text,
//         "cod": "0",
//       };
//
//       final json = await NetworkService.post(
//         GwcApi.serviceAvailabilityApiUrl,
//         body,
//       );
//
//       final svc = GetServiceAbilityModel.fromJson(json);
//       if (svc.status != 200) {
//         final err = json as ErrorModel;
//         DialogHelper.showErrorDialog(context, "Error", err.message!);
//         return;
//       }
//
//       final couriers = (svc.data?.data?.availableCourierCompanies ?? [])
//           .where((c) {
//         final n = (c.courierName ?? '').toLowerCase();
//         return n.contains('amazon') || n.contains('blue dart');
//       })
//           .toList();
//
//       if (couriers.isEmpty) {
//         DialogHelper.showErrorDialog(context, "Error",
//             "No Amazon or Blue Dart courier found for this order.");
//         return;
//       }
//
//       /// 👇 This method handles success/failure completely
//       await _pickupGenerateStatus(
//         context: context,
//         couriers: couriers,
//         razorpayId: id,
//         closeDialogFirst: isDialog,
//       );
//     } catch (e) {
//       // ❌ Only catches *pre-pickup* level errors now
//       DialogHelper.showErrorDialog(context, "Error", e.toString());
//     } finally {
//       _setLoading(false, LoadingType.packing);
//     }
//   }
//
// /* -----------------------------------------------------------
//  *  PICK‑UP GENERATE STATUS
//  * ----------------------------------------------------------*/
//   Future<void> _pickupGenerateStatus({
//     required BuildContext context,
//     required List<AvailableCourierCompany> couriers,
//     required String razorpayId,
//     required bool closeDialogFirst,
//   }) async {
//     for (final c in couriers) {
//       final body = {
//         "weight": weightController.text,
//         "length": lengthController.text,
//         "breadth": breadthController.text,
//         "height": heightController.text,
//         "courier_id": c.courierCompanyId ?? '',
//         "additional_razorpay_id": razorpayId,
//       };
//
//       debugPrint("Pack Data: $body");
//
//       final res = await NetworkService.post(GwcApi.packedStatusApiUrl, body);
//       final status = SendShippingStatusModel.fromJson(res);
//
//       if (status.status == "200") {
//         // ✅ Clear inputs after success
//         weightController.clear();
//         lengthController.clear();
//         breadthController.clear();
//         heightController.clear();
//
//         if (closeDialogFirst) {
//           Navigator.of(context, rootNavigator: true).pop(); // ✅ Close dialog properly
//           removeFromPending(int.parse(razorpayId));
//         } else {
//           Navigator.of(context).pushReplacement(
//             MaterialPageRoute(
//               builder: (_) => const DashboardScreen(index: 1, tapIndex: 1),
//             ),
//           );
//         }
//
//         GwcApi().showSnackBar(context, res.data ?? '', isError: false);
//         return;
//       }
//
//       // ❌ this courier failed, try next
//       debugPrint("Courier ${c.courierName} failed → trying next");
//     }
//
//     // ❌ All couriers failed
//     GwcApi().showSnackBar(
//       context,
//       "All courier attempts failed. Please try again later.",
//       isError: true,
//     );
//   }
// }
