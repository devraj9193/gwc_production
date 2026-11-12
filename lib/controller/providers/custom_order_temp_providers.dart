import 'dart:convert';
import 'dart:developer';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import '../../common_widget/button/pack_response_dialog.dart';
import '../../dashboard_screen.dart';
import '../../routes/app_router.dart';
import '../../screens/custom_orders_temp/widgets/weight_calculation_data.dart';
import '../../utils/common_utils.dart';
import '../../utils/gwc_apis.dart';
import '../../utils/navigation_helper.dart';
import '../../utils/network_service.dart';
import '../../widgets/iamge_picker_widget/multipart_file_helper.dart';
import '../model/custom_orders_temp_models/get_custom_orders_temp_model.dart';
import '../model/custom_orders_temp_models/get_upload_photos_model.dart';
import '../model/custom_orders_temp_models/previous_order_model.dart';
import '../model/custom_orders_temp_models/submit_custom_order_temp_model.dart';
import '../model/shiprocket_auth_model/service_ability_model.dart';

enum LoadingType {
  getShippingOrder,
  getUnApprovedOrder,
  getPreviousOrder,
  getCourier,
  updateOrder,
  updateNotes,
  updatePinCode,
  getUploadedPhotos,
  addUploadPhotos,
  uploadPdf,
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

  /// ERROR
  void handleError(BuildContext context, Object error) {
    GwcApi().showSnackBar(context, "$error", isError: true);
  }

  final weightController = TextEditingController();
  final lengthController = TextEditingController();
  final breadthController = TextEditingController();
  final heightController = TextEditingController();

  List<CustomOrdersTempList> customData = [];

  List<CustomOrdersTempList> pending = [];
  List<CustomOrdersTempList> packed = [];
  List<CustomOrdersTempList> manuallyAssigned = [];
  List<CustomOrdersTempList> dispatched = [];
  List<CustomOrdersTempList> rto = [];
  List<CustomOrdersTempList> delivered = [];
  List<CustomOrdersTempList> unDelivered = [];
  List<CustomOrdersTempList> unApproved = [];
  List<CustomOrdersTempList> incorrectUsers = [];
  List<CustomOrdersTempList> incorrectPacked = [];
  List<CustomOrdersTempList> resendOrder = [];

  /// 🔑 Selected order (navigation + refresh safe)
  CustomOrdersTempList? selectedOrder;

  /// 🚚 Fetch and categorize orders
  Future<void> fetchOrdersList() async {
    setLoading(true, LoadingType.getShippingOrder);

    /// ✅ CLEAR FIRST (IMPORTANT)
    clearAllLists();

    try {
      final data = await NetworkService.get(GwcApi.getCustomOrdersTempApiUrl,
          showResponse: false);

      final model = GetCustomOrdersTempModel.fromJson(data);

      if (model.success == true) {
        customData = model.data ?? [];

        for (final order in customData) {
          final status = (order.status ?? '').trim().toUpperCase();
          final notes = (order.notes ?? '').trim();

          // 🚚 Manually Assigned Packed Orders
          if (notes.isNotEmpty &&
              notes.toLowerCase().contains('manually assigned') &&
              (status == "1" || _isPackedStatus(status))) {
            manuallyAssigned.add(order);
            continue;
          }

          if (notes.isNotEmpty &&
              notes.toLowerCase().contains('resend order')) {
            resendOrder.add(order);
            continue;
          }

          // 🔴 Incorrect Users
          // Notes exists + status is empty / NULL
          if (notes.isNotEmpty && notes.toLowerCase() != 'null') {
            if (status == 'NULL' || status.isEmpty) {
              incorrectUsers.add(order);
              continue;
            }

            // 🔴 Incorrect Packed
            // Notes exists + ONLY status == 1
            if (status == '1') {
              incorrectPacked.add(order);
              continue;
            }
          }

          // 📦 Normal Packed
          if (status == "1" || _isPackedStatus(status)) {
            packed.add(order);
            continue;
          }

          // ⏳ Pending
          if (status.isEmpty || status == 'NULL') {
            pending.add(order);
            continue;
          }

          // 🚚 Delivered
          if (status == "DELIVERED") {
            delivered.add(order);
            continue;
          }

          // 🚫 Undelivered
          if (status == "UNDELIVERED") {
            unDelivered.add(order);
            continue;
          }

          // 🔄 RTO
          if (status.contains("RTO")) {
            rto.add(order);
            continue;
          }

          // 🚚 Dispatched
          dispatched.add(order);
        }

        // for (final order in customData) {
        //   final status = (order.status ?? '').trim().toUpperCase();
        //   final notes = (order.notes ?? '').trim();
        //
        //   // 🚚 Manually Assigned Packed Orders
        //   if (notes.isNotEmpty &&
        //       notes.toLowerCase().contains('manually assigned') &&
        //       (status == "1" || _isPackedStatus(status))) {
        //     manuallyAssigned.add(order);
        //     continue;
        //   }
        //
        //   // 🔴 Incorrect Users / Incorrect Packed
        //   if (notes.isNotEmpty && notes.toLowerCase() != 'null') {
        //     if (status == 'NULL' || status.isEmpty) {
        //       incorrectUsers.add(order);
        //     } else {
        //       incorrectPacked.add(order);
        //     }
        //
        //     continue;
        //   }
        //
        //   // 🔴 Incorrect Users / Incorrect Packed
        //   // if (notes.isNotEmpty && notes.toLowerCase() != 'null') {
        //   //   // ❌ Incorrect Users
        //   //   if (status == 'NULL' || status.isEmpty) {
        //   //     incorrectUsers.add(order);
        //   //     continue;
        //   //   }
        //   //
        //   //   // 📦 Incorrect Packed
        //   //   // ONLY notes not empty + status == 1
        //   //   if (status == '1') {
        //   //     incorrectPacked.add(order);
        //   //     continue;
        //   //   }
        //   // }
        //
        //   // 📦 Normal Packed
        //   if (status == "1" || _isPackedStatus(status)) {
        //     packed.add(order);
        //     continue;
        //   }
        //
        //   /// ✅ Pending (empty status)
        //   if (status.isEmpty || status == 'NULL') {
        //     pending.add(order);
        //     continue; // Skip to next order
        //   }
        //
        //   /// ✅ Packed (only these statuses)
        //   if (status == "1" || _isPackedStatus(status)) {
        //     packed.add(order);
        //     continue; // Skip to next order
        //   }
        //
        //   /// ✅ Delivered
        //   if (status == "DELIVERED") {
        //     delivered.add(order);
        //     continue; // Skip to next order
        //   }
        //
        //   /// ✅ Undelivered
        //   if (status == "UNDELIVERED") {
        //     unDelivered.add(order);
        //     continue; // Skip to next order
        //   }
        //
        //   /// ✅ RTO
        //   if (status.contains("RTO")) {
        //     rto.add(order);
        //     continue; // Skip to next order
        //   }
        //
        //   /// ✅ Dispatched (default fallback)
        //   dispatched.add(order);
        // }
      }
    } catch (e) {
      debugPrint("fetchOrdersList error: $e");
    } finally {
      setLoading(false, LoadingType.getShippingOrder);
    }
  }

  Future<void> fetchUnApproved() async {
    setLoading(true, LoadingType.getUnApprovedOrder);

    unApproved.clear();

    try {
      final data =
          await NetworkService.get(GwcApi.getCustomUnApprovedOrderApiUrl);

      debugPrint('========== UNAPPROVED API DEBUG ==========');
      debugPrint('API URL: ${GwcApi.getCustomUnApprovedOrderApiUrl}');
      debugPrint('Response type: ${data.runtimeType}');
      debugPrint('Raw response: $data');

      if (data is Map) {
        debugPrint('Response keys: ${data.keys.toList()}');
        debugPrint('success value: ${data['success']}');
        debugPrint('success type: ${data['success'].runtimeType}');
        debugPrint('data field: ${data['data']}');
        debugPrint('data field type: ${data['data'].runtimeType}');

        if (data['success'] == true) {
          final model = GetCustomOrdersTempModel.fromJson(
            Map<String, dynamic>.from(data),
          );

          unApproved = model.data ?? [];
        }
      }

      debugPrint('Parsed UnApproved length: ${unApproved.length}');
      debugPrint('==========================================');
    } catch (e, stackTrace) {
      debugPrint('fetchUnApproved error: $e');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      setLoading(false, LoadingType.getUnApprovedOrder);
    }
  }

  // ==========================================================
  // ORDER SUMMARY
  // ==========================================================

  DateTime? _parseOrderDate(String? value) {
    if (value == null || value.isEmpty || value == "null") {
      return null;
    }

    try {
      return DateTime.parse(value).toLocal();
    } catch (_) {
      return null;
    }
  }

  /// DAY WISE SUMMARY
  List<DailyOrderSummary> getMonthlyOrderSummary(DateTime month) {
    final Map<String, DailyOrderSummary> grouped = {};

    for (final order in customData) {
      final date = _parseOrderDate(order.createdAt);

      if (date == null) continue;

      if (date.year != month.year || date.month != month.month) {
        continue;
      }

      final key =
          "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";

      final summary = grouped.putIfAbsent(
        key,
        () => DailyOrderSummary(
          date: DateTime(
            date.year,
            date.month,
            date.day,
          ),
        ),
      );

      // One CustomOrdersTempList = one order
      summary.orderCount++;

      // Custom order is one item/order
      summary.totalQuantity++;

      // Use adjusted price when available,
      // otherwise use normal price.
      final amount = double.tryParse(
            order.adjustedPrice ?? '',
          ) ??
          double.tryParse(
            order.price ?? '',
          ) ??
          0;

      summary.totalAmount += amount;
    }

    final result = grouped.values.toList();

    result.sort(
      (a, b) => b.date.compareTo(a.date),
    );

    return result;
  }

  /// ==========================================================
  /// YEAR WISE SUMMARY
  /// ==========================================================
  List<MonthlyOrderSummary> getYearlyOrderSummary(int year) {
    final Map<int, MonthlyOrderSummary> grouped = {};

    for (final order in customData) {
      final date = _parseOrderDate(order.createdAt);

      if (date == null || date.year != year) {
        continue;
      }

      final summary = grouped.putIfAbsent(
        date.month,
        () => MonthlyOrderSummary(
          month: DateTime(year, date.month),
        ),
      );

      // One custom order = one order
      summary.orderCount++;

      // One custom order = one item
      summary.totalQuantity++;

      // Adjusted price first, normal price fallback
      final amount = double.tryParse(
            order.adjustedPrice ?? '',
          ) ??
          double.tryParse(
            order.price ?? '',
          ) ??
          0;

      summary.totalAmount += amount;
    }

    final result = grouped.values.toList();

    result.sort(
      (a, b) => a.month.compareTo(b.month),
    );

    return result;
  }

  /// ITEM WISE SUMMARY FOR A PARTICULAR DATE
  List<ItemOrderSummary> getItemSummaryForDate(DateTime selectedDate) {
    final Map<String, ItemOrderSummary> grouped = {};

    for (final order in customData) {
      final date = _parseOrderDate(order.createdAt);

      if (date == null) continue;

      if (date.year != selectedDate.year ||
          date.month != selectedDate.month ||
          date.day != selectedDate.day) {
        continue;
      }

      final itemName = (order.itemName ?? 'Unknown Item').trim();

      final key = itemName.isEmpty ? 'Unknown Item' : itemName;

      final item = grouped.putIfAbsent(
        key,
        () => ItemOrderSummary(
          itemName: key,
        ),
      );

      // One custom order = one item
      item.quantity++;

      final amount = double.tryParse(
            order.adjustedPrice ?? '',
          ) ??
          double.tryParse(
            order.price ?? '',
          ) ??
          0;

      item.totalAmount += amount;
    }

    final result = grouped.values.toList();

    result.sort(
      (a, b) => b.totalAmount.compareTo(a.totalAmount),
    );

    return result;
  }

  // ==========================================================
  // PRODUCT WISE SUMMARY
  // ==========================================================

  /// PRODUCT WISE SUMMARY FOR SELECTED MONTH
  List<ProductOrderSummary> getMonthlyProductSummary(DateTime month) {
    final Map<String, ProductOrderSummary> grouped = {};

    for (final order in customData) {
      final date = _parseOrderDate(order.createdAt);

      if (date == null) continue;

      // Only selected month
      if (date.year != month.year || date.month != month.month) {
        continue;
      }

      final itemName = (order.itemName ?? 'Unknown Item').trim();

      if (itemName.isEmpty) continue;

      /*
     * CustomOrdersTempList has itemOptions.
     *
     * We keep it as the flavor/details value because
     * Custom Orders does not have a separate flavorName field.
     */
      final flavorName = (order.itemOptions == null ||
              order.itemOptions!.isEmpty ||
              order.itemOptions == 'null')
          ? null
          : order.itemOptions;

      final key = flavorName == null || flavorName.isEmpty
          ? itemName
          : '$itemName|$flavorName';

      final product = grouped.putIfAbsent(
        key,
        () => ProductOrderSummary(
          itemName: itemName,
          flavorName: flavorName,
        ),
      );

      // One CustomOrdersTempList = one quantity
      product.totalQuantity++;

      final amount = double.tryParse(
            order.adjustedPrice ?? '',
          ) ??
          double.tryParse(
            order.price ?? '',
          ) ??
          0;

      product.totalAmount += amount;
    }

    final result = grouped.values.toList();

    // Highest quantity first
    result.sort(
      (a, b) => b.totalQuantity.compareTo(a.totalQuantity),
    );

    return result;
  }

  /// DAILY BREAKDOWN FOR A PRODUCT
  List<ProductDailySummary> getProductDailySummary(
    DateTime month,
    String itemName,
    String? flavorName,
  ) {
    final Map<String, ProductDailySummary> grouped = {};

    for (final order in customData) {
      final date = _parseOrderDate(order.createdAt);

      if (date == null) continue;

      // Selected month
      if (date.year != month.year || date.month != month.month) {
        continue;
      }

      // Product match
      final orderItemName = (order.itemName ?? 'Unknown Item').trim();

      if (orderItemName != itemName) {
        continue;
      }

      // Same itemOptions/flavor
      final orderFlavorName = (order.itemOptions == null ||
              order.itemOptions!.isEmpty ||
              order.itemOptions == 'null')
          ? null
          : order.itemOptions;

      if (orderFlavorName != flavorName) {
        continue;
      }

      final key =
          "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";

      final daily = grouped.putIfAbsent(
        key,
        () => ProductDailySummary(
          date: DateTime(
            date.year,
            date.month,
            date.day,
          ),
        ),
      );

      // One custom order = one quantity
      daily.quantity++;

      final amount = double.tryParse(
            order.adjustedPrice ?? '',
          ) ??
          double.tryParse(
            order.price ?? '',
          ) ??
          0;

      daily.totalAmount += amount;
    }

    final result = grouped.values.toList();

    result.sort(
      (a, b) => a.date.compareTo(b.date),
    );

    return result;
  }

  /* ------------------------------------------------------------------
   * SELECTION + REFRESH RESTORE (🔥 MOST IMPORTANT PART)
   * ----------------------------------------------------------------*/
  CustomOrdersTempList? getOrderById(String id) {
    for (final item in customData) {
      if (item.id.toString() == id) return item;
    }
    return null;
  }

  List<PreviousOrders> previousOrders = [];

  Future<void> fetchPreviousOrder(
      {required BuildContext context, required String phone}) async {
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
    manuallyAssigned.clear();
    dispatched.clear();
    rto.clear();
    delivered.clear();
    unDelivered.clear();
    incorrectUsers.clear();
    incorrectPacked.clear();
    resendOrder.clear();
  }

  bool _isPackedStatus(String status) {
    const packedStatuses = {
      "NEW",
      "OUT FOR PICKUP",
      "PICKUP EXCEPTION",
      "PICKUP RESCHEDULED",
      "PICKUP SCHEDULED",
      // "PENDING"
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
    final n = name.toLowerCase().trim();

    return n.contains('xpressbees advantage') ||
        n.contains('amazon') ||
        n.contains('delhivery') ||
        n.contains('blue dart') ||
        n.contains('xpressbees');
  }

  String? _getCourierId(ServiceAbility? serviceAbility) {
    if (serviceAbility == null) {
      return null;
    }

    // 1. First priority: recommended courier ID
    final recommendedId =
        serviceAbility.recommendedCourierCompanyId?.toString().trim();

    if (recommendedId != null &&
        recommendedId.isNotEmpty &&
        recommendedId != 'null') {
      debugPrint("Using recommended courier ID: $recommendedId");
      return recommendedId;
    }

    // 2. Get all available courier partners
    final couriers = serviceAbility.availableCourierCompanies;

    if (couriers.isEmpty) {
      debugPrint("No available courier partners found.");
      return null;
    }

    // 3. Check couriers one by one
    for (int i = 0; i < couriers.length; i++) {
      final courier = couriers[i];

      final courierName = (courier.courierName ?? '').trim();
      final courierNameLower = courierName.toLowerCase();

      final courierId = courier.courierCompanyId?.toString().trim();

      debugPrint(
        "Checking courier [${i + 1}/${couriers.length}]: "
        "$courierName | ID: $courierId",
      );

      // 🚫 Skip AIR courier and check next partner
      if (courierNameLower.contains('air')) {
        debugPrint(
          "Skipping AIR courier: $courierName",
        );
        continue;
      }

      // 🚫 Skip if not one of our preferred couriers
      if (!_isPreferredCourier(courierName)) {
        debugPrint(
          "Skipping non-preferred courier: $courierName",
        );
        continue;
      }

      // 🚫 Skip invalid courier ID
      if (courierId == null || courierId.isEmpty || courierId == 'null') {
        debugPrint(
          "Skipping courier with invalid ID: $courierName",
        );
        continue;
      }

      // ✅ First valid preferred non-AIR courier
      debugPrint(
        "Selected courier: $courierName | ID: $courierId",
      );

      return courierId;
    }

    // ❌ Nothing suitable found
    debugPrint(
      "No eligible preferred non-AIR courier found.",
    );

    return null;
  }

  Future<void> sendStatus(
      BuildContext context, String razorpayId, String pinCode,
      {bool isDialog = false}) async {
    setLoading(true, LoadingType.getCourier);

    try {
      // ==========================================================
      // 1️⃣ VALIDATE PACKAGE DETAILS
      // ==========================================================

      final weight = weightController.text.trim();
      final length = lengthController.text.trim();
      final breadth = breadthController.text.trim();
      final height = heightController.text.trim();

      debugPrint("==========================================");
      debugPrint("📦 PACKAGE DETAILS");
      debugPrint("Weight  : $weight");
      debugPrint("Length  : $length");
      debugPrint("Breadth : $breadth");
      debugPrint("Height  : $height");
      debugPrint("==========================================");

      if (weight.isEmpty ||
          length.isEmpty ||
          breadth.isEmpty ||
          height.isEmpty) {
        DialogHelper.showErrorDialog(
          context,
          "Error",
          "Please enter weight and package dimensions.",
        );
        return;
      }

      // ==========================================================
      // 2️⃣ CHECK COURIER AVAILABILITY
      // ==========================================================

      final response = await NetworkService.post(
        GwcApi.serviceAvailabilityApiUrl,
        {
          "pickup_postcode": "560092",
          "delivery_postcode": pinCode,
          "weight": weight,
          "cod": "0",
        },
      );

      final availability = GetServiceAbilityModel.fromJson(response);

      if (availability.status == 422) {
        DialogHelper.showErrorDialog(
          context,
          "Error",
          "Invalid Delivery Pincode",
        );
        return;
      }

      if (availability.status != 200) {
        DialogHelper.showErrorDialog(
          context,
          "Error",
          availability.message ?? '',
        );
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

      // ==========================================================
      // 3️⃣ GET COURIER ID
      // ==========================================================

      final serviceAbility = availability.data?.data;

      final courierId = _getCourierId(serviceAbility);

      if (courierId == null || courierId.isEmpty || courierId == 'null') {
        DialogHelper.showErrorDialog(
          context,
          "Courier Not Available",
          "No eligible courier partner found. Please check the "
              "available courier partners and try again.",
        );
        return;
      }

      debugPrint("SELECTED COURIER ID: $courierId");

      await _generatePickup(context, courierId, razorpayId, isDialog);
    } catch (e, st) {
      log(
        'sendStatus error',
        error: e,
        stackTrace: st,
      );

      DialogHelper.showErrorDialog(context, "Error", e.toString());
    } finally {
      setLoading(false, LoadingType.getCourier);
    }
  }

  /// 📦 Generate courier pickup
  Future<void> _generatePickup(
    BuildContext context,
    String courierId,
    String razorpayId,
    bool closeDialogFirst,
  ) async {
    final weight = weightController.text.trim();
    final length = lengthController.text.trim();
    final breadth = breadthController.text.trim();
    final height = heightController.text.trim();

    final body = <String, dynamic>{
      "weight": weight,
      "length": length,
      "breadth": breadth,
      "height": height,
      "courier_id": courierId,
      "custom_order_temp_id": razorpayId,
    };

    debugPrint("==========================================");
    debugPrint("SUBMIT COURIER");
    debugPrint("Weight  : $weight");
    debugPrint("Length  : $length");
    debugPrint("Breadth : $breadth");
    debugPrint("Height  : $height");
    debugPrint("Courier : $courierId");
    debugPrint("Order   : $razorpayId");
    debugPrint("BODY    : $body");
    debugPrint("==========================================");

    try {
      // 1. Submit courier order
      final response = await NetworkService.post(
        GwcApi.submitCustomOrdersTemp,
        body,
      );

      debugPrint("COURIER RESPONSE TYPE: ${response.runtimeType}");
      debugPrint("COURIER RESPONSE: $response");

      // 2. Parse response
      final model = SubmitCustomOrdersTempModel.fromJson(response);

      if (model.success != true) {
        debugPrint("Courier submission failed: ${model.message}");

        if (context.mounted) {
          GwcApi().showSnackBar(
            context,
            model.message ?? "Courier submission failed.",
            isError: true,
            isTopRight: true,
          );
        }
        return;
      }

      // 3. Extract payload safely
      final payload = model.data?.payload;

      if (payload == null) {
        debugPrint("Courier order succeeded, but payload is missing.");

        if (context.mounted) {
          GwcApi().showSnackBar(
            context,
            "Courier order created, but shipment details are missing.",
            isError: true,
            isTopRight: true,
          );
        }
        return;
      }

      // shipment_id is an integer in the API response.
      final dynamic rawShipmentId = payload.shipmentId;
      final String shipmentId = rawShipmentId?.toString().trim() ?? '';

      final String labelUrl = payload.labelUrl?.toString().trim() ?? '';

      debugPrint("SHIPMENT ID: $shipmentId");
      debugPrint("LABEL URL: $labelUrl");
      // debugPrint("AWB CODE: ${payload.awbCode}");
      debugPrint("COURIER NAME: ${payload.courierName}");

      // 4. Clear package fields after successful API submission
      _clearControllers();

      // 5. Close dialog or return to dashboard
      if (closeDialogFirst) {
        if (context.mounted) {
          Navigator.of(context, rootNavigator: true).pop();
        }

        final int? orderId = int.tryParse(razorpayId);

        if (orderId != null) {
          removeFromPending(orderId);
        }
      } else {
        if (context.mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => const DashboardScreen(index: 2, tapIndex: 1),
            ),
          );
        }
      }

      // 6. Navigate to label page when the URL and shipment ID are valid
      final parsedLabelUri = Uri.tryParse(labelUrl);

      final bool validLabelUrl = parsedLabelUri != null &&
          (parsedLabelUri.scheme == 'https' ||
              parsedLabelUri.scheme == 'http') &&
          parsedLabelUri.host.isNotEmpty;

      if (shipmentId.isNotEmpty &&
          shipmentId != 'null' &&
          validLabelUrl &&
          context.mounted) {
        final uri = Uri(
          path: '/all_orders_label',
          queryParameters: {
            'shipmentId': shipmentId,
            'title': 'Label',
            'tabIndex': '0',
            'from': 'custom',
          },
        );

        NavigationHelper.goReplace(
          context,
          uri.toString(),
        );
      } else {
        debugPrint(
          "Label navigation skipped. "
          "Shipment ID: $shipmentId, Valid label URL: $validLabelUrl",
        );
      }

      // 7. Show success message
      if (context.mounted) {
        GwcApi().showSnackBar(
          context,
          model.message ?? "Courier order created successfully!",
          isError: false,
          isTopRight: true,
        );
      }
    } catch (e, stackTrace) {
      log(
        '_generatePickup error',
        error: e,
        stackTrace: stackTrace,
      );

      if (context.mounted) {
        GwcApi().showSnackBar(
          context,
          "Courier response processing failed: $e",
          isError: true,
          isTopRight: true,
        );
      }
    } finally {
      // Reset loading state
      setLoading(false, LoadingType.getCourier);
    }
  }

  // 📦 Generate courier pickup
  // int _courierPriority(String name) {
  //   final n = name.toLowerCase();
  //
  //   if (n.contains('xpressbees advantage')) return 1;
  //   if (n.contains('amazon')) return 2;
  //   if (n.contains('delhivery')) return 3;
  //   if (n.contains('blue dart')) return 4;
  //
  //   return 999;
  // }

  // bool _isPreferredCourier(String name) {
  //   final n = name.toLowerCase();
  //   return n.contains('delhivery') ||
  //       n.contains('amazon') ||
  //       n.contains('blue dart');
  // }
  //
  // int _courierPriority(String name) {
  //   final n = name.toLowerCase();
  //
  //   if (n.contains('delhivery')) return 1;
  //   if (n.contains('amazon')) return 2;
  //   if (n.contains('blue dart')) return 3;
  //
  //   return 999;
  // }

  // Future<void> sendStatus(
  //   BuildContext context,
  //   String razorpayId,
  //   String pinCode, {
  //   bool isDialog = false,
  // }) async {
  //   setLoading(true, LoadingType.getCourier);
  //   try {
  //     final response = await NetworkService.post(
  //       GwcApi.serviceAvailabilityApiUrl,
  //       {
  //         "pickup_postcode": "560092",
  //         "delivery_postcode": pinCode,
  //         "weight": weightController.text,
  //         "cod": "0",
  //       },
  //     );
  //
  //     final availability = GetServiceAbilityModel.fromJson(response);
  //
  //     if (availability.status == 422) {
  //       DialogHelper.showErrorDialog(
  //           context, "Error", "Invalid Delivery Pincode");
  //       return;
  //     }
  //
  //     if (availability.status != 200) {
  //       DialogHelper.showErrorDialog(
  //           context, "Error", availability.message ?? '');
  //       return;
  //     }
  //
  //     if (availability.data?.status == "404") {
  //       DialogHelper.showErrorDialog(
  //         context,
  //         "Invalid Pincode",
  //         availability.data?.message ?? "Invalid delivery pin code",
  //       );
  //       return;
  //     }
  //
  //     if (availability.data?.status != "200") {
  //       DialogHelper.showErrorDialog(
  //         context,
  //         "Error",
  //         "Courier service not available.",
  //       );
  //       return;
  //     }
  //
  //     // ✅ filter and sort by priority
  //     final couriers = (availability.data?.data?.availableCourierCompanies ??
  //             [])
  //         .where((c) => _isPreferredCourier(c.courierName ?? ''))
  //         .toList()
  //       ..sort((a, b) => _courierPriority(a.courierName ?? '')
  //           .compareTo(_courierPriority(b.courierName ?? '')));
  //
  //     if (couriers.isEmpty) {
  //       DialogHelper.showErrorDialog(
  //           context, "Error", "No suitable courier found.");
  //       return;
  //     }
  //
  //     await _generatePickup(context, couriers, razorpayId, isDialog);
  //   } catch (e, st) {
  //     log('sendStatus error', error: e, stackTrace: st);
  //     DialogHelper.showErrorDialog(context, "Error", e.toString());
  //   } finally {
  //     setLoading(false, LoadingType.getCourier);
  //   }
  // }

  // Future<void> _generatePickup(
  //   BuildContext context,
  //   List<AvailableCourierCompany> couriers,
  //   String razorpayId,
  //   bool closeDialogFirst,
  // ) async {
  //   for (final courier in couriers) {
  //     /// 🚫 Safety: stop if already completed
  //     if (!isLoading(LoadingType.getCourier)) return;
  //
  //     final body = {
  //       "weight": weightController.text,
  //       "length": lengthController.text,
  //       "breadth": breadthController.text,
  //       "height": heightController.text,
  //       "courier_id": courier.courierCompanyId ?? '',
  //       "custom_order_temp_id": razorpayId,
  //     };
  //
  //     try {
  //       final response =
  //           await NetworkService.post(GwcApi.submitCustomOrdersTemp, body);
  //
  //       final model = SubmitCustomOrdersTempModel.fromJson(response);
  //
  //       if (model.success == true) {
  //         /// ✅ STOP further execution immediately
  //         setLoading(false, LoadingType.getCourier);
  //
  //         _clearControllers();
  //
  //         if (closeDialogFirst) {
  //           Navigator.of(context, rootNavigator: true).pop();
  //           removeFromPending(int.parse(razorpayId));
  //         } else {
  //           Navigator.of(context).pushReplacement(
  //             MaterialPageRoute(
  //               builder: (_) => const DashboardScreen(index: 2, tapIndex: 1),
  //             ),
  //           );
  //         }
  //
  //         final labelUrl = model.data?.payload?.labelUrl;
  //
  //         if (labelUrl != null && labelUrl.isNotEmpty) {
  //           final uri = Uri(
  //             path: '/labels',
  //             queryParameters: {
  //               'label': labelUrl,
  //               'title': 'Shipping Label',
  //               'courierName': model.data?.payload?.courierName ?? '',
  //               'from': "custom",
  //               'tabIndex': '0',
  //             },
  //           ).toString();
  //
  //           NavigationHelper.goReplace(context, uri);
  //         }
  //
  //         GwcApi().showSnackBar(
  //           context,
  //           model.message ?? 'Success',
  //           isError: false,
  //           isTopRight: true,
  //         );
  //
  //         return; // 🔥 VERY IMPORTANT (stop loop)
  //       }
  //
  //       debugPrint("❌ ${courier.courierName} failed, trying next...");
  //     } catch (e) {
  //       debugPrint("⚠️ ${courier.courierName} error, trying next...");
  //     }
  //   }
  //
  //   /// ❌ All failed
  //   setLoading(false, LoadingType.getCourier);
  //
  //   GwcApi().showSnackBar(
  //     context,
  //     "All courier attempts failed. Try again later.",
  //     isError: true,
  //   );
  // }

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
            index: tabIndex, tabMap: customTabs, defaultTab: 'orders');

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
    bool invalidUsers = false,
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
        if (invalidUsers) {
          final notesPayload = {
            "id": details["id"] ?? "",
            "notes": "",
          };

          await updateNotes(
            context: context,
            details: notesPayload,
            tabIndex: tabIndex,
            from: from,
          );

          return;
        }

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

  /// UPLOAD PACKAGE PHOTOS
  List<UploadedPhotos> getUploadedPhotos = [];

  Future<void> fetchUploadedPhotos(BuildContext context, String id) async {
    setLoading(true, LoadingType.getUploadedPhotos);

    try {
      final data = await NetworkService.get(GwcApi.getUploadedPhotosApiUrl(id));

      if (data["status"] == true) {
        final model = GetUploadPhotosModel.fromJson(data);

        getUploadedPhotos = model.data ?? [];
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Fetch Leave Error: $e");
    } finally {
      setLoading(false, LoadingType.getUploadedPhotos);
    }
  }

  /// Add Daily Checks
  List<PlatformFile> selectedFiles = [];

  void setSelectedFiles(List<PlatformFile> files) {
    selectedFiles = files;
    notifyListeners();
  }

  void removeFile(int index) {
    selectedFiles.removeAt(index);
    notifyListeners();
  }

  bool validate(BuildContext context) {
    if (selectedFiles.isEmpty) {
      handleError(context, "Please upload at least one image");
      return false;
    }

    return true;
  }

  Future<void> addUploadPhotos(BuildContext context, String id) async {
    setLoading(true, LoadingType.addUploadPhotos);

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse(GwcApi.submitUploadPhotosApiUrl),
      );

      final token = NetworkService.getHeaderToken();
      if (token != null) {
        request.headers['Authorization'] = token;
      }
      request.headers['Accept'] = 'application/json';

      request.fields['order_id'] = id;

      await MultipartFileHelper.addFiles(
        request: request,
        fieldName: 'images[]',
        files: selectedFiles,
      );

      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed)
          .timeout(const Duration(seconds: 60));

      debugPrint("STATUS CODE: ${response.statusCode}");
      debugPrint("BODY: ${response.body}");

      String message = 'Something went wrong';

      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic> && decoded['message'] != null) {
          message = decoded['message'].toString();
        }
      } catch (_) {
        if (response.body.isNotEmpty) {
          message = response.body;
        }
      }

      final lower = message.toLowerCase();

      if (lower.contains('array_merge')) {
        message = 'Already uploaded image';
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        GwcApi().showSnackBar(context, message);
        await fetchUploadedPhotos(context, id);
        clearFields();
        notifyListeners();
        return;
      }
      handleError(context, message);
    } catch (e) {
      handleError(context, "Upload failed: $e");
    } finally {
      setLoading(false, LoadingType.addUploadPhotos);
    }
  }

  /// Clear all input fields (optional helper)
  void clearFields() {
    selectedFiles.clear();
    notifyListeners();
  }

  PlatformFile? selectedPdf;

  void setSelectedPdf(PlatformFile? file) {
    selectedPdf = file;
    notifyListeners();
  }

  void clearSelectedPdf() {
    selectedPdf = null;
    notifyListeners();
  }

  Future<void> manualAssignCustomOrder({
    required BuildContext context,
    required String orderId,
    required String awbNumber,
    required String courierPartner,
    required String notes,
    required String tabIndex,
  }) async {
    if (selectedPdf == null) {
      handleError(context, "Please select a PDF label");
      return;
    }

    final pdf = selectedPdf!;

    if (pdf.bytes == null || pdf.bytes!.isEmpty) {
      handleError(context, "Unable to read selected PDF");
      return;
    }

    setLoading(true, LoadingType.uploadPdf);

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse(GwcApi.manualAssignCustomOrderApiUrl),
      );

      final token = NetworkService.getHeaderToken();

      if (token != null && token.trim().isNotEmpty) {
        request.headers['Authorization'] = token;
      }

      request.headers['Accept'] = 'application/json';

      // Text fields
      request.fields['order_id'] = orderId.trim();
      request.fields['awb_number'] = awbNumber.trim();
      request.fields['courier_partner'] = courierPartner.trim();
      request.fields['notes'] = notes.trim();

      // PDF label
      request.files.add(
        http.MultipartFile.fromBytes(
          'label',
          pdf.bytes!,
          filename: pdf.name,
        ),
      );

      debugPrint("======================================");
      debugPrint("MANUAL ASSIGN CUSTOM ORDER");
      debugPrint("Order ID   : $orderId");
      debugPrint("AWB Number : $awbNumber");
      debugPrint("Courier    : $courierPartner");
      debugPrint("Notes      : $notes");
      debugPrint("PDF        : ${pdf.name}");
      debugPrint("======================================");

      final streamed = await request.send().timeout(
            const Duration(seconds: 60),
          );

      final response = await http.Response.fromStream(streamed);

      debugPrint("STATUS CODE : ${response.statusCode}");
      debugPrint("RESPONSE    : ${response.body}");

      // Decode response only once
      dynamic decoded;

      try {
        decoded = jsonDecode(response.body);
      } catch (e) {
        debugPrint("JSON decode error: $e");
      }

      final Map<String, dynamic>? responseData =
          decoded is Map<String, dynamic> ? decoded : null;

      final message =
          responseData?['message']?.toString() ?? "Something went wrong";

      final isSuccess =
          (response.statusCode == 200 || response.statusCode == 201) &&
              responseData?['status'] == true;

      if (!isSuccess) {
        if (context.mounted) {
          handleError(context, message);
        }
        return;
      }

      // Extract returned data safely
      final data = responseData?['data'];

      final Map<String, dynamic>? orderData =
          data is Map<String, dynamic> ? data : null;

      final labelUrl = orderData?['label_url']?.toString().trim() ?? '';
      final returnedCourier =
          orderData?['courier_partner']?.toString().trim() ?? '';

      // Clear selected PDF after successful assignment
      clearSelectedPdf();

      if (!context.mounted) return;

      // Close the assignment popup
      Navigator.of(context, rootNavigator: true).pop();

      // Show success message
      GwcApi().showSnackBar(
        context,
        message,
        isError: false,
        isTopRight: true,
      );

      // Navigate to the label page only when the URL is valid
      final parsedLabelUri = Uri.tryParse(labelUrl);

      if (labelUrl.isNotEmpty &&
          parsedLabelUri != null &&
          (parsedLabelUri.scheme == 'https' ||
              parsedLabelUri.scheme == 'http') &&
          parsedLabelUri.host.isNotEmpty) {
        if (await canLaunchUrl(Uri.parse(labelUrl))) {
          launch(labelUrl);
        } else {
          // can't launch url, there is some error
          throw "Could not launch $labelUrl";
        }

        // final uri = Uri(
        //   path: '/labels',
        //   queryParameters: {
        //     'label': labelUrl,
        //     'title': 'Shipping Label',
        //     'courierName': returnedCourier.isNotEmpty
        //         ? returnedCourier
        //         : courierPartner.trim(),
        //     'from': 'custom',
        //     'tabIndex': '0',
        //   },
        // ).toString();
        //
        // NavigationHelper.goReplace(context, uri);
      } else {
        debugPrint("Label URL missing or invalid: $labelUrl");
      }
    } catch (e, st) {
      log(
        'manualAssignCustomOrder error',
        error: e,
        stackTrace: st,
      );

      if (context.mounted) {
        handleError(context, "Upload failed. Please try again.");
      }
    } finally {
      setLoading(false, LoadingType.uploadPdf);
    }
  }
}

class DailyOrderSummary {
  final DateTime date;
  int orderCount;
  double totalAmount;
  int totalQuantity;

  DailyOrderSummary({
    required this.date,
    this.orderCount = 0,
    this.totalAmount = 0,
    this.totalQuantity = 0,
  });
}

class ItemOrderSummary {
  final String itemName;
  final String? flavorName;
  int quantity;
  double totalAmount;

  ItemOrderSummary({
    required this.itemName,
    this.flavorName,
    this.quantity = 0,
    this.totalAmount = 0,
  });
}

class ProductOrderSummary {
  final String itemName;
  final String? flavorName;
  int totalQuantity;
  double totalAmount;

  ProductOrderSummary({
    required this.itemName,
    this.flavorName,
    this.totalQuantity = 0,
    this.totalAmount = 0,
  });
}

class ProductDailySummary {
  final DateTime date;
  int quantity;
  double totalAmount;

  ProductDailySummary({
    required this.date,
    this.quantity = 0,
    this.totalAmount = 0,
  });
}

class MonthlyOrderSummary {
  final DateTime month;
  int orderCount;
  double totalAmount;
  int totalQuantity;

  MonthlyOrderSummary({
    required this.month,
    this.orderCount = 0,
    this.totalAmount = 0,
    this.totalQuantity = 0,
  });
}
