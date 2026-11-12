import 'dart:convert';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../dashboard_screen.dart';
import '../../utils/gwc_apis.dart';
import '../../utils/network_service.dart';
import '../model/send_shipping_model.dart';
import '../model/shipping_orders_model/order_lists_model.dart';
import '../model/shipping_orders_model/program_orders_delivered_list_model.dart';
import '../model/shipping_product_model/shipping_product_model.dart';
import '../model/upload_files_model/get_uploaded_files_model.dart';
import '../model/upload_files_model/submit_upload_files_model.dart';

enum ProgramLoadingType {
  orders,
  deliveryOrders,
  searchDeliveredList,
  orderedItems,
  orderPack,
  orderItemsOldApi,
  orderedGetUpload,
  orderedSubmitUpload,
}

class OrderListsProvider extends ChangeNotifier {
  // ==========================================================
  // 🔵 LOADING STATES
  // ==========================================================
  final Set<ProgramLoadingType> _loadingTypes = {};

  bool isLoading(ProgramLoadingType type) => _loadingTypes.contains(type);

  void setLoading(ProgramLoadingType type, bool value) {
    value ? _loadingTypes.add(type) : _loadingTypes.remove(type);
    notifyListeners();
  }

  // ==========================================================
  // 🔵 PAGINATION
  // ==========================================================
  int deliveredPage = 1;
  int deliveredTotalPages = 1;

  // ==========================================================
  // 🔵 LIST DATA
  // ==========================================================
  List<PendingList> pending = [];
  List<PendingList> paused = [];
  List<PendingList> dispatch = [];
  List<PendingList> inTransit = [];
  List<PendingList> rto = [];

  List<Map<String, dynamic>> combinedDeliveredAndOrders = [];
  int ordersAndDeliveredListCount = 0;

  dynamic selectedItem;

  // ==========================================================
  // 🔵 SELECTED ITEM
  // ==========================================================
  void setSelectedItem({required String id, required String tabIndex}) {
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
    } catch (e) {
      debugPrint("❌ setSelectedItem failed for id=$id tab=$tabIndex");
      selectedItem = null;
    }

    notifyListeners();
  }

  void restoreSelectedItem({required String id, required String tabIndex}) {
    try {
      if (tabIndex == '5') {
        selectedItem = combinedDeliveredAndOrders
            .firstWhere((e) => e['patient']?.id?.toString() == id);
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

  // ==========================================================
  // 🚀 SHIPMENT LIST
  // ==========================================================
  Future<void> getShipmentList(int page) async {
    setLoading(ProgramLoadingType.orders, true);

    try {
      final json = await NetworkService.get("${GwcApi.ordersListApiUrl}$page");
      final model = OrdersListModel.fromJson(json);

      if (model.status == 200) {
        clearAllLists();

        pending = model.data?.pending?.data ?? [];
        paused = model.data?.paused?.data ?? [];

        for (final user in model.data?.packed?.data ?? []) {
          final status = user.orders?.isNotEmpty == true
              ? user.orders!.first.status ?? ''
              : '';

          switch (status) {
            case 'NEW':
            case 'OUT FOR PICKUP':
            case 'PICKUP EXCEPTION':
            case 'PICKUP SCHEDULED':
            case 'PENDING':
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

        int deliveredListCount =
            int.tryParse(model.data?.delivered?.total ?? '') ?? 1;

        int ordersCompleteListCount =
            int.tryParse(model.data?.orders?.total ?? '') ?? 1;

        ordersAndDeliveredListCount =
            deliveredListCount + ordersCompleteListCount;

        notifyListeners();
      }
    } catch (e) {
      debugPrint("getShipmentList error: $e");
    } finally {
      setLoading(ProgramLoadingType.orders, false);
    }
  }

  // ==========================================================
  // 🚀 DELIVERED + ORDERS LIST
  // ==========================================================
  Future<void> fetchDeliveredAndOrders(int page) async {
    setLoading(ProgramLoadingType.deliveryOrders, true);

    try {
      if (page == 1) {
        combinedDeliveredAndOrders.clear();
      }

      final json =
          await NetworkService.get("${GwcApi.ordersListApiUrl}&page=$page");

      final model = OrdersListModel.fromJson(json);

      if (json["status"] == 200) {
        final List<Map<String, dynamic>> tempList = [];

        for (final e in model.data?.delivered?.data ?? []) {
          if (e.orders != null &&
              e.orders!.isNotEmpty &&
              e.orders!.first.shippingId != null &&
              e.orders!.first.shippingId!.isNotEmpty &&
              e.patient != null &&
              e.patient!.id != null) {
            tempList.add({
              "patient": e.patient,
              "orders": e.orders,
              "isManifestSubmitted": e.isManifestSubmitted,
              "isJain": e.isJain,
              "isRepeat": e.isRepeat,
              "userLabelId": e.userLabelId,
            });
          }
        }

        for (final e in model.data?.orders?.data ?? []) {
          final patient = e.teamPatients?.patient;

          if (e.shippingId != null &&
              e.shippingId!.isNotEmpty &&
              patient != null &&
              patient.id != null) {
            tempList.add({
              "patient": patient,
              "orders": [e],
              "isManifestSubmitted": e.isManifestSubmitted,
              "isJain": e.teamPatients?.isJain,
              "isRepeat": e.teamPatients?.isRepeat,
              "userLabelId": e.teamPatients?.userLabelId,
            });
          }
        }

        combinedDeliveredAndOrders.addAll(tempList);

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
    } finally {
      setLoading(ProgramLoadingType.deliveryOrders, false);
    }
  }

  List<DeliveredList> deliveredList = [];

  Future<void> fetchSearchDeliveredList(String query) async {
    setLoading(ProgramLoadingType.searchDeliveredList, true);

    try {
      final json =
          await NetworkService.get(GwcApi.programOrdersDeliveredListApiUrl(query));

      if (json["status"] == 200) {
        final model = SearchDeliveredListModel.fromJson(json);

        deliveredList = model.data ?? [];
      }
    } catch (e, st) {
      debugPrint("❌ fetchDeliveredList error: $e\n$st");
    } finally {
      setLoading(ProgramLoadingType.searchDeliveredList, false);
    }
  }

  // ==========================================================
  // 🔵 HELPERS
  // ==========================================================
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
    notifyListeners();
  }

  // ==========================================================
  // 🔵 ORDER ITEMS
  // ==========================================================
  Future<void> getShippingItems(String userId, TickerProvider ticker) async {
    setLoading(ProgramLoadingType.orderedItems, true);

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
    } finally {
      setLoading(ProgramLoadingType.orderedItems, false);
    }
  }

  // ==========================================================
  // 🔵 ORDER ITEMS (OLD API)
  // ==========================================================
  Future<void> getOldShippingItems(String userId, TickerProvider ticker) async {
    setLoading(ProgramLoadingType.orderItemsOldApi, true);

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
    } finally {
      setLoading(ProgramLoadingType.orderItemsOldApi, false);
    }
  }

  // ==========================================================
  // 🔵 GET FILES
  // ==========================================================
  List<UploadedFiles> uploadFilesList = [];
  List<UploadedFiles> beforeList = [];
  List<UploadedFiles> afterList = [];

  Future<void> getOrderFiles(String userId) async {
    setLoading(ProgramLoadingType.orderedGetUpload, true);

    /// ✅ CLEAR OLD USER DATA IMMEDIATELY
    uploadFilesList.clear();
    beforeList.clear();
    afterList.clear();
    notifyListeners(); // ⭐ important to refresh UI

    try {
      final data =
          await NetworkService.get("${GwcApi.getUploadFilesApiUrl}/$userId");

      final model = GetUploadedFilesModel.fromJson(data);

      if (model.status == 200) {
        uploadFilesList = model.data ?? [];

        for (var file in uploadFilesList) {
          if (file.type == "before") {
            beforeList.add(file);
          } else {
            afterList.add(file);
          }
        }

        notifyListeners(); // ⭐ update after new data
      } else {
        debugPrint("Upload file error");
      }
    } catch (e, st) {
      debugPrint("❌ Exception in getShippingItems: $e\n$st");
    } finally {
      setLoading(ProgramLoadingType.orderedGetUpload, false);
    }
  }

  // ==========================================================
  // 📂 UPLOAD FILES (CAMERA + FILE PICKER)
  // ==========================================================

  final List<PlatformFile> _medicalRecords = [];

  List<PlatformFile> get medicalRecords => List.unmodifiable(_medicalRecords);

  final ImagePicker _picker = ImagePicker();

// ==========================================================
// 📸 CAMERA PICK
// ==========================================================
  Future<void> pickFromCamera({bool allowSingle = false}) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85, // optional compression
      );

      if (image == null) return;

      Uint8List bytes = await image.readAsBytes();

      final file = PlatformFile(
        name: image.name,
        bytes: bytes,
        size: bytes.length,
        path: image.path,
      );

      if (allowSingle) {
        _medicalRecords
          ..clear()
          ..add(file);
      } else {
        _medicalRecords.add(file);
      }

      notifyListeners();
    } catch (e) {
      debugPrint("Camera pick failed: $e");
    }
  }

// ==========================================================
// 🖼️ IMAGE PICKER (GALLERY / WEB)
// ==========================================================
  Future<void> pickFiles({bool allowSingle = false}) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowMultiple: !allowSingle,
        withData: true, // ⭐ required for web
        allowedExtensions: ['png', 'jpg', 'jpeg'], // ✅ PDF REMOVED
      );

      if (result == null || result.files.isEmpty) return;

      if (allowSingle) {
        _medicalRecords
          ..clear()
          ..add(result.files.first);
      } else {
        _medicalRecords.addAll(result.files);
      }

      notifyListeners();
    } catch (e) {
      debugPrint("Image pick failed: $e");
    }
  }

  // ==========================================================
  // ❌ REMOVE FILE
  // ==========================================================
  void removeMedicalRecordAt(int index) {
    if (index >= 0 && index < _medicalRecords.length) {
      _medicalRecords.removeAt(index);
      notifyListeners();
    }
  }

  // ==========================================================
  // 🧹 CLEAR FILES
  // ==========================================================
  void clearAllMedicalRecords() {
    _medicalRecords.clear();
    notifyListeners();
  }

  String selectedStatus = "";

  void setSelectedStatus(String value) {
    selectedStatus = value;
    notifyListeners();
  }

  void clearSelectedStatus() {
    selectedStatus = "";
    notifyListeners();
  }

  Future<void> submitUploadFiles({
    required BuildContext context,
    required String userId,
    required String type,
    required String orderId,
    bool fromAdditional = false,
  }) async {
    setLoading(ProgramLoadingType.orderedSubmitUpload, true);

    final Map<String, String> form = fromAdditional
        ? {
            'order_id': orderId,
          }
        : {
            'user_id': userId,
            'type': type,
            'order_id': orderId,
          };

    final String path = fromAdditional
        ? GwcApi.additionalUploadImageApiUrl
        : GwcApi.submitUploadFilesApiUrl; // ✅ CHANGE TO YOUR ACTUAL API

    try {
      var request = http.MultipartRequest('POST', Uri.parse(path));
      final token = NetworkService.getHeaderToken();
      final headers = {
        if (token != null) "Authorization": token,
        'Accept': 'application/json',
      };

      for (var element in _medicalRecords) {
        if (element.bytes == null) continue;

        request.files.add(
          http.MultipartFile.fromBytes(
            fromAdditional ? 'package_image' : 'files[]',
            element.bytes!,
            filename: element.name,
          ),
        );
      }

      request.headers.addAll(headers);
      request.fields.addAll(form);

      var response = await http.Response.fromStream(await request.send())
          .timeout(const Duration(seconds: 50));

      final res = jsonDecode(response.body);

      if (res['status'].toString() == '200') {
        final result = SubmitUploadFilesModel.fromJson(res);
        GwcApi().showSnackBar(context, result.errorMsg, isError: false);

        clearAllMedicalRecords();
        clearSelectedStatus();

        uploadFilesList.clear();
        beforeList.clear();
        afterList.clear();
        notifyListeners();

        await getOrderFiles(userId);
      } else if (response.statusCode == 500) {
        GwcApi().showSnackBar(context, res["message"] ?? "Server Error",
            isError: true);
      } else {
        GwcApi()
            .showSnackBar(context, res["message"] ?? "Error", isError: true);
      }
    } catch (e) {
      GwcApi().showSnackBar(context, "Upload failed: $e", isError: true);
    } finally {
      setLoading(ProgramLoadingType.orderedSubmitUpload, false);
    }
  }

  // ==========================================================
  // 🔵 INPUT CONTROLLERS
  // ==========================================================
  final weightController = TextEditingController(text: "2.625");
  final lengthController = TextEditingController(text: "20");
  final breadthController = TextEditingController(text: "30");
  final heightController = TextEditingController(text: "15");

  List<Item> shoppingList = [];
  List<Item> mlShoppingList = [];
  List<Item> otherShoppingList = [];

  List<ShippingProductList> shippingProductList = [];

  int nosValue = 0;
  int nosAdd = 0;
  int sum = 0;
  int mlNoOfItems = 0;
  int otherNoOfItems = 0;

  double totalWeight = 0;

  int shoppingTapLength = 0;
  TabController? tabController;

  void disposeTabController() {
    tabController?.dispose();
    tabController = null;
  }

  // ==========================================================
  // 🚀 PACK ORDER
  // ==========================================================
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
    setLoading(ProgramLoadingType.orderPack, true);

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
    } finally {
      setLoading(ProgramLoadingType.orderPack, false);
    }
  }
}
