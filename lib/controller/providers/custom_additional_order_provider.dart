import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../common_widget/button/button_widget.dart';
import '../../dashboard_screen.dart';
import '../model/custom_order_model/get_custom_order_model.dart';
import '../../utils/gwc_apis.dart';
import '../../utils/network_service.dart';
import '../model/error_model.dart';
import '../model/send_shipping_model.dart';
import '../model/shiprocket_auth_model/service_ability_model.dart';

enum LoadingType { orderList, packing }

class CustomAdditionalOrdersProvider extends ChangeNotifier {
  bool isLoading = false;
  bool isPacking = false;

  final weightController = TextEditingController();
  final lengthController = TextEditingController();
  final breadthController = TextEditingController();
  final heightController = TextEditingController();

  void _setLoading(bool value, LoadingType type) {
    if (type == LoadingType.orderList) isLoading = value;
    if (type == LoadingType.packing) isPacking = value;
    notifyListeners();
  }

  List<CustomOrder> pending = [];
  List<CustomOrder> packed = [];
  List<CustomOrder> dispatched = [];
  List<CustomOrder> orders = [];
  List<CustomOrder> delivered = [];
  List<CustomOrder> canceled = [];

  int pendingListCount = 0;
  int packedListCount = 0;
  int dispatchedListCount = 0;
  int ordersCompleteListCount = 0;
  int deliveredListCount = 0;
  int canceledListCount = 0;

  Future<void> getShipmentList() async {
    _setLoading(true, LoadingType.orderList);

    final data =
        await NetworkService.get(GwcApi.getCustomAdditionalOrderApiUrl);
    final getCustomAdditionalOrderModel =
        GetCustomAdditionalOrderModel.fromJson(data);

    pending.clear();
    packed.clear();
    orders.clear();
    dispatched.clear();
    delivered.clear();
    canceled.clear();

    getCustomAdditionalOrderModel.data?.forEach((e) {
      if (e.additionalOrderDetails == null) {
        pending.add(e);
      } else if (e.additionalOrderDetails?.status == "NEW" ||
          e.additionalOrderDetails?.status == "OUT FOR PICKUP" ||
          e.additionalOrderDetails?.status == "PICKUP EXCEPTION" ||
          e.additionalOrderDetails?.status == "PICKUP RESCHEDULED" ||
          e.additionalOrderDetails?.status == "PICKUP SCHEDULED") {
        packed.add(e);
      } else if (e.additionalOrderDetails?.status == "DELIVERED") {
        delivered.add(e);
      } else if (e.additionalOrderDetails?.status == "CANCELLED") {
        canceled.add(e);
      } else {
        dispatched.add(e);
      }
    });

    pendingListCount = pending.length;
    packedListCount = packed.length;
    dispatchedListCount = dispatched.length;
    ordersCompleteListCount = orders.length;
    deliveredListCount = delivered.length;
    canceledListCount = canceled.length;
    debugPrint("Count = ${pendingListCount + packedListCount}");

    _setLoading(false, LoadingType.orderList);
  }

  void removeFromPending(int id) {
    pending.removeWhere((order) => order.id == id);
    pendingListCount = pending.length;
    notifyListeners();
  }

  /// Send Status → filter courier companies and call pickupGenerateStatus
  Future<void> sendStatus(
      BuildContext context,
      String id,
      String pinCode, {
        bool isDialog = false,
      }) async {
    _setLoading(true, LoadingType.packing);
    debugPrint("---------Send Status---------");

    try {
      final body = {
        "pickup_postcode": "560092",
        "delivery_postcode": pinCode,
        "weight": weightController.text,
        "cod": "0"
      };

      final data = await NetworkService.post(
        GwcApi.serviceAvailabilityApiUrl,
        body,
      );

      if (data["status"] == 200) {
        final model = GetServiceAbilityModel.fromJson(data);

        /* 2️⃣  filter couriers */
        final couriers = (model.data?.data?.availableCourierCompanies ?? [])
            .where((c) {
          final n = (c.courierName ?? '').toLowerCase();
          return n.contains('amazon') || n.contains('blue dart');
        })
            .toList();

        if (couriers.isNotEmpty) {
          for (final c in couriers) {
            debugPrint("Courier Name : ${c.courierName}");
          }
          await pickupGenerateStatus(
            context,
            couriers,
            id,
            isDialog,
          );
        } else {
          _setLoading(false, LoadingType.packing);
          showErrorDialog(context, "Error",
              "No Amazon and Blue Dart courier found for this order");
        }
      } else {
        _setLoading(false, LoadingType.packing);
        showErrorDialog(
            context, "Error", data["message"] ?? "Something went wrong");
      }
    } catch (e) {
      _setLoading(false, LoadingType.packing);
      showErrorDialog(context, "Error", e.toString());
    }
  }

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

      Map<String, dynamic> bodyParam = {
        'weight': weightController.text.toString(),
        'length': lengthController.text.toString() ?? '',
        'breadth': breadthController.text.toString() ?? '',
        'height': heightController.text.toString() ?? '',
        'courier_id': c.courierCompanyId ?? '',
        'cashfree_custom_id': id,
      };

      final result = await NetworkService.post(
        GwcApi.customPackedStatusApiUrl,
        bodyParam,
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
              const DashboardScreen(index: 2, tapIndex: 1),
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

  // Future<void> pickupGenerateStatus(
  //     BuildContext context,
  //     List<AvailableCourierCompany> courierItems,
  //     String id,
  //     bool isDialog,
  //    ) async {
  //   _setLoading(true, LoadingType.packing);
  //   debugPrint("---------Send Shipping Status---------");
  //
  //   for (var courier in courierItems) {
  //     Map<String, dynamic> bodyParam = {
  //       'weight': weightController.text.toString(),
  //       'length': lengthController.text.toString() ?? '',
  //       'breadth': breadthController.text.toString() ?? '',
  //       'height': heightController.text.toString() ?? '',
  //       'courier_id': courier.courierCompanyId ?? '',
  //       'cashfree_custom_id': id,
  //     };
  //
  //     final result = await NetworkService.post(
  //       GwcApi.customPackedStatusApiUrl,
  //       bodyParam,
  //     );
  //
  //     if (result['status'] == 200) {
  //       // Clear input fields
  //       weightController.clear();
  //       lengthController.clear();
  //       breadthController.clear();
  //       heightController.clear();
  //
  //       _setLoading(false, LoadingType.packing);
  //
  //       final model = SendShippingStatusModel.fromJson(result);
  //
  //       if (isDialog) {
  //         removeFromPending(int.parse(id));
  //         Navigator.pop(context); // close only once
  //       } else {
  //         Navigator.of(context).pushReplacement(
  //           MaterialPageRoute(
  //             builder: (context) => const DashboardScreen(index: 2, tapIndex: 1),
  //           ),
  //         );
  //       }
  //
  //       GwcApi().showSnackBar(context, model.data ?? '', isError: false);
  //     } else {
  //       _setLoading(false, LoadingType.packing);
  //       GwcApi().showSnackBar(
  //           context, result["message"] ?? "Error", isError: true);
  //     }
  //   }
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
                    const DashboardScreen(index: 2, tapIndex: 1),
                  ),
                );
              } else {
                Navigator.pop(context);
              }
            },
            isLoading: false,
            // buttonWidth: 100,
            radius: 8,
          ),
        ],
      ),
    );
  }

}
