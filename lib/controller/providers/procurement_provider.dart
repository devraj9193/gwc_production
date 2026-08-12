import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;

import '../../dashboard_screen.dart';
import '../../utils/common_utils.dart';
import '../../utils/gwc_apis.dart';
import '../../utils/navigation_helper.dart';
import '../../utils/network_service.dart';
import '../../utils/shipping_member_storage.dart';
import '../../widgets/iamge_picker_widget/multipart_file_helper.dart';
import '../model/create_purchase_model/get_po_list_model.dart';
import '../model/login_model/login_model.dart';
import '../model/po_item_tracking_model/purchase_order_model.dart';
import '../model/procurement_models/dl_model.dart';
import '../model/procurement_models/get_vendor_list_model.dart';
import '../model/procurement_models/grn_model.dart';

enum LoadingType {
  purchaseRequest,
  purchaseOrder,
  dispatch,
  logisticsPartner,
  addNotes,
  changeLogisticsStatus,
  grn,
  changeGrnStatus,
  callVendor,
  createGrn,
  createLogistics,
}

class ProcurementProvider extends ChangeNotifier {
  List<String> logisticsStatus = [
    "Ready To Dispatch",
    "In Transit",
    "Delivered",
    "Partially Delivered",
    "Delayed",
    "Delivery Failed",
  ];

  List<String> grnStatus = [
    "Received",
    "Partially Received",
    // "Pending QC",
    "Rejected",
    // "Needs Clarification",
  ];

  final pref = GwcApi.preferences;
  UserDetails? userDetails;

  void loadUser() {
    final userString = pref?.getString(ShippingMemberStorage.userDetails);
    if (userString != null) {
      final userMap = jsonDecode(userString);
      userDetails = UserDetails.fromJson(userMap);
    }
  }

  ProcurementProvider() {
    loadUser();
  }

  /// ================= LOADING STATE =================
  final Set<LoadingType> _loadingTypes = {};

  bool isLoading(LoadingType type) => _loadingTypes.contains(type);

  void setLoading(LoadingType type, bool value) {
    value ? _loadingTypes.add(type) : _loadingTypes.remove(type);
    notifyListeners();
  }

  /// ERROR
  void handleError(BuildContext context, Object error) {
    GwcApi().showSnackBar(context, "Error: $error", isError: true);
  }

  /// ===================================================
  /// 🔥 COMMON STATUS SPLITTER (REUSABLE)
  /// ===================================================
  void _splitByStatus<T>({
    required Map<String, List<T>>? itemsMap,
    required String Function(T item) getStatus,
    required String Function(T item) getGroup,
    required Map<String, List<T>> targets,
  }) {
    if (itemsMap == null) return;

    for (final entry in itemsMap.entries) {
      for (final item in entry.value) {
        final status = getStatus(item).toLowerCase();
        final group = getGroup(item).toLowerCase();

        if (targets.containsKey(status)) {
          targets[status]!.add(item);
        } else if (targets.containsKey(group)) {
          targets[group]!.add(item);
        }
      }
    }
  }

  /// ===================================================
  /// PURCHASE REQUEST
  /// ===================================================
  List<POList> pending = [];
  List<POList> reviewed = [];
  List<POList> prRejected = [];
  List<POList> approved = [];
  List<POList> vendor = [];
  List<POList> paymentAwaited = [];
  List<POList> paymentDone = [];

  Future<void> fetchPoList(BuildContext context,
      {required DateTime fromDate, required DateTime toDate}) async {
    setLoading(LoadingType.purchaseRequest, true);

    try {
      final formatter = DateFormat('yyyy-MM-dd');

      final Map<String, String> details = {
        "from_date": formatter.format(fromDate),
        "to_date": formatter.format(toDate),
      };

      final data = await NetworkService.post(
        GwcApi.getPOListsApiUrl(
            formatter.format(fromDate), formatter.format(toDate)),
        details,
      );

      if (data["status"] == 200) {
        pending.clear();
        reviewed.clear();
        prRejected.clear();
        approved.clear();
        vendor.clear();
        paymentAwaited.clear();
        paymentDone.clear();

        final model = GetPOListModel.fromJson(data);

        model.data?.forEach((e) {
          switch (e.status?.toLowerCase()) {
            case "pending":
              pending.add(e);
              break;

            case "reviewed":
              reviewed.add(e);
              break;

            case "approved":
              approved.add(e);
              break;

            case "rejected":
              prRejected.add(e);
              break;
            case "to_vendor":
              vendor.add(e);
              break;

            case "payment_awaited":
              paymentAwaited.add(e);
              break;

            case "payment_done":
              paymentDone.add(e);
              break;
          }
        });

        notifyListeners();
      }
    } catch (e) {
      handleError(context, "Error $e");
    } finally {
      setLoading(LoadingType.purchaseRequest, false);
    }
  }

  List<PurchaseOrders> purchaseOrder = [];

  Future<void> fetchPurchaseOrder(BuildContext context,
      {required String status}) async {
    setLoading(LoadingType.purchaseOrder, true);

    try {
      final Map<String, String> details = {
        "status": status,
      };

      final data =
          await NetworkService.post(GwcApi.getPurchaseOrderApiUrl(), details);

      if (data["success"] == true) {
        final model = PurchaseOrderModel.fromJson(data);
        purchaseOrder = model.data ?? [];
      } else {
        purchaseOrder = [];
      }

      /// 🔥 VERY IMPORTANT
      selectedPONumber = null;

      notifyListeners();
    } catch (e) {
      purchaseOrder = [];
      selectedPONumber = null;
      notifyListeners();
      handleError(context, "Error $e");
    } finally {
      setLoading(LoadingType.purchaseOrder, false);
    }
  }

  /// ===================================================
  /// DISPATCH (DL)
  /// ===================================================
  List<DlItems> readyToDispatch = [];
  List<DlItems> inTransit = [];
  List<DlItems> delivered = [];
  List<DlItems> partiallyDelivered = [];
  List<DlItems> delayed = [];
  List<DlItems> deliveryFailed = [];

  Future<void> fetchDlList(
    BuildContext context, {
    required DateTime fromDate,
    required DateTime toDate,
  }) async {
    setLoading(LoadingType.dispatch, true);

    try {
      final formatter = DateFormat('yyyy-MM-dd');

      final response = await NetworkService.get(
        GwcApi.getDLListApiUrl(
            formatter.format(fromDate), formatter.format(toDate)),
      );

      if (response["status"] == 200) {
        readyToDispatch.clear();
        inTransit.clear();
        delivered.clear();
        partiallyDelivered.clear();
        delayed.clear();
        deliveryFailed.clear();

        final model = DlModel.fromJson(response);

        _splitByStatus<DlItems>(
          itemsMap: model.data?.items,
          getStatus: (e) => e.status ?? "",
          getGroup: (e) => e.statusGroup ?? "",
          targets: {
            "ready_to_dispatch": readyToDispatch,
            "in_transit": inTransit,
            "delivered": delivered,
            "partially_delivered": partiallyDelivered,
            "delayed": delayed,
            "delivery_failed": deliveryFailed,
          },
        );

        notifyListeners();
      }
    } catch (e) {
      handleError(context, "Error $e");
    } finally {
      setLoading(LoadingType.dispatch, false);
    }
  }

  List<CourierPartners> courierPartners = [];

  Future<void> fetchPartner(BuildContext context) async {
    setLoading(LoadingType.logisticsPartner, true);

    try {
      final data = await NetworkService.get(GwcApi.getVendorsApiUrl());

      if (data["status"] == 200) {
        final model = GetVendorsListModel.fromJson(data);

        courierPartners = model.data?.courierPartners ?? [];
      } else {
        handleError(context, data["message"]);
      }
    } catch (e) {
      handleError(context, "Error $e");
    } finally {
      setLoading(LoadingType.logisticsPartner, false);
    }
  }

  Future<void> changeLogisticsStatus(
      {required BuildContext context,
      required Map<String, String> logisticsDetails,
      required DateTime fromDate,
      required DateTime toDate}) async {
    setLoading(LoadingType.changeLogisticsStatus, true);
    debugPrint("PAYLOAD : $logisticsDetails");

    try {
      final res = await NetworkService.post(
          GwcApi.changeLogisticsStatusApiUrl(), logisticsDetails);

      debugPrint("RESPONSE : $res");

      if (res["status"] == true) {
        /// ✅ Show success message from API
        final message = res["message"] ?? "CStatus updated successfully";

        GwcApi().showSnackBar(context, message);
        NavigationHelper.pop(context);
        await fetchDlList(context, fromDate: fromDate, toDate: toDate);
      } else {
        handleError(context, res["message"] ?? "Something went wrong");
      }
    } catch (e) {
      handleError(context, "Error $e");
    } finally {
      setLoading(LoadingType.changeLogisticsStatus, false);
    }
  }

  Future<void> addNotes(
      {required BuildContext context,
      required DlItems item,
      required Map<String, String> logisticsDetails,
      List<PlatformFile>? files}) async {
    setLoading(LoadingType.addNotes, true);

    final String path = GwcApi.addNotesApiUrl();

    try {
      var request = http.MultipartRequest('POST', Uri.parse(path));

      final token = NetworkService.getHeaderToken();
      final headers = {
        if (token != null) "Authorization": token,
        'Accept': 'application/json',
      };

      request.headers.addAll(headers);

      request.fields.addAll({
        ...logisticsDetails,
        "written_by_id": userDetails!.id.toString(),
        "written_by": userDetails!.name ?? "",
      });

      if (files != null && files.isNotEmpty) {
        for (var file in files) {
          if (file.bytes == null) continue;

          request.files.add(
            http.MultipartFile.fromBytes(
              'notes_files[]',
              file.bytes!,
              filename: file.name,
            ),
          );
        }
      }

      var response = await http.Response.fromStream(await request.send())
          .timeout(const Duration(seconds: 50));

      final res = jsonDecode(response.body);

      if (res['status'] == 200) {
        /// 🔥 Convert API response to model
        final List notesJson = res["data"]?["notes"] ?? [];

        final updatedList = notesJson.map((e) => Notes.fromJson(e)).toList();

        /// 🔥 Update actual item notes
        item.notes = updatedList;

        notifyListeners();
      } else {
        handleError(context, res["message"] ?? "Error");
      }
    } catch (e) {
      handleError(context, "Upload failed: $e");
    } finally {
      setLoading(LoadingType.addNotes, false);
    }
  }

  /// ===================================================
  /// GRN
  /// ===================================================
  List<GrnItems> received = [];
  List<GrnItems> partiallyReceived = [];
  List<GrnItems> pendingQc = [];
  List<GrnItems> rejected = [];
  List<GrnItems> needsClarification = [];

  Future<void> fetchGrnList(BuildContext context,
      {required DateTime fromDate, required DateTime toDate}) async {
    setLoading(LoadingType.grn, true);

    try {
      final formatter = DateFormat('yyyy-MM-dd');

      final response = await NetworkService.get(
        GwcApi.getGRNListApiUrl(
            formatter.format(fromDate), formatter.format(toDate)),
      );

      if (response["status"] == 200) {
        received.clear();
        partiallyReceived.clear();
        pendingQc.clear();
        rejected.clear();
        needsClarification.clear();

        final model = GrnModel.fromJson(response);

        _splitByStatus<GrnItems>(
          itemsMap: model.data?.items,
          getStatus: (e) => e.status ?? "",
          getGroup: (e) => e.statusGroup ?? "",
          targets: {
            "received": received,
            "pending_qc": pendingQc,
            "partially_received": partiallyReceived,
            "rejected": rejected,
            "needs_clarification": needsClarification,
          },
        );

        notifyListeners();
      }
    } catch (e) {
      handleError(context, "Error $e");
    } finally {
      setLoading(LoadingType.grn, false);
    }
  }

  Future<void> changeGrnStatus(
      {required BuildContext context,
      required Map<String, String> grnDetails,
      required DateTime fromDate,
      required DateTime toDate}) async {
    setLoading(LoadingType.changeGrnStatus, true);
    debugPrint("PAYLOAD : $grnDetails");

    try {
      final res =
          await NetworkService.post(GwcApi.changeGrnStatusApiUrl(), grnDetails);

      debugPrint("RESPONSE : $res");

      if (res["status"] == true) {
        /// ✅ Show success message from API
        final message = res["message"] ?? "CStatus updated successfully";

        GwcApi().showSnackBar(context, message);
        NavigationHelper.pop(context);
        await fetchGrnList(context, fromDate: fromDate, toDate: toDate);
      } else {
        handleError(context, res["message"] ?? "Something went wrong");
      }
    } catch (e) {
      handleError(context, "Error $e");
    } finally {
      setLoading(LoadingType.changeGrnStatus, false);
    }
  }

  /// ===================================================
  /// Production Call Vendor
  /// ===================================================
  Future<void> callVendor(
      {required BuildContext context, required String toNUmber}) async {
    setLoading(LoadingType.callVendor, true);

    if (userDetails?.phone == null || userDetails!.phone!.isEmpty) {
      handleError(context, "User number not found");
      setLoading(LoadingType.callVendor, false);
      return;
    }

    final payload = {
      "from_number": userDetails!.phone!,
      // "to_number": "9597376878",
      "to_number": toNUmber,
    };

    debugPrint("PAYLOAD : $payload");

    try {
      final res = await NetworkService.post(GwcApi.callVendorApiUrl(), payload);

      debugPrint("RESPONSE : $res");

      if (res["status"] == 200) {
        /// ✅ Show success message from API
        final message = res["message"] ?? "Call initiated successfully";

        GwcApi().showSnackBar(context, message);

        /// ✅ If API returns additional data
        if (res["data"] != null) {
          debugPrint("Call Response Data: ${res["data"]}");
        }
      } else {
        handleError(context, res["message"] ?? "Something went wrong");
      }
    } catch (e) {
      handleError(context, "Error $e");
    } finally {
      setLoading(LoadingType.callVendor, false);
    }
  }

  /// ===================================================
  /// CREATE DISPATCH / LOGISTICS FORM STATE
  /// ===================================================
  final TextEditingController vehicleNumberController = TextEditingController();
  final TextEditingController trackingIdController = TextEditingController();

  DateTime? selectedDispatchDate;
  DateTime? selectedETDDate;

  String? selectedLogisticsPartner;
  String? selectedDispatchType;

  String? selectedPONumber;
  String? selectedPOId;

  List<RawMaterialModel> selectedDlPoItems = [];
  Map<String, TextEditingController> dispatchReceivedQtyControllers = {};

  PlatformFile? invoiceFile;
  PlatformFile? deliveryFile;
  PlatformFile? certificateFile;

  void selectPO(String? value) {
    if (value == null) return;

    String poNo = value.split("||").first;

    selectedPONumber = poNo;

    final selected = purchaseOrder.firstWhere(
      (e) => (e.pONo ?? "") == poNo,
      orElse: () => PurchaseOrders(),
    );

    selectedPOId = selected.id?.toString();
    setSelectedDlPoItems(selected.rawMaterials ?? []);

    notifyListeners();
  }

  void setSelectedDlPoItems(List<RawMaterialModel> items) {
    selectedDlPoItems = items;

    dispatchReceivedQtyControllers.clear();

    for (var item in selectedDlPoItems) {
      dispatchReceivedQtyControllers[item.rawMaterialId] =
          TextEditingController();
    }

    notifyListeners();
  }

  List<Map<String, dynamic>> generateDlItemsJson() {
    final items = selectedDlPoItems.map((item) {
      final receivedQty =
          dispatchReceivedQtyControllers[item.rawMaterialId]?.text ?? "0";

      return {
        "raw_material_id": item.rawMaterialId,
        "name": item.name,
        "category": item.category,
        "hsn_code": item.hsnCode,
        "price": item.price,
        "quantity": item.quantity.toString(),
        "unit": item.unit,
        "tax_percent": item.taxPercent,
        "tax_amount": item.taxAmount,
        "total": item.total,
        "received_qty": receivedQty,
      };
    }).toList();

    return items;
  }

  Future<void> createDispatchAndLogistics(
      {required BuildContext context}) async {
    setLoading(LoadingType.createLogistics, true);

    final String path = GwcApi.createDispatchApiUrl();

    try {
      var request = http.MultipartRequest('POST', Uri.parse(path));

      final token = NetworkService.getHeaderToken();
      if (token != null) {
        request.headers['Authorization'] = token;
      }
      request.headers['Accept'] = 'application/json';

      /// ==============================
      /// 🔥 TEXT FIELDS
      /// ==============================

      request.fields.addAll({
        "dispatch_date": selectedDispatchDate != null
            ? CommonDateUtils.formatToApi(selectedDispatchDate!)
            : "",
        "logistic_partner": selectedLogisticsPartner ?? "",
        "vehicle_number": vehicleNumberController.text.trim(),
        "tracking_id": trackingIdController.text.trim(),
        "purchase_order_id": selectedPOId ?? "",
        "items": jsonEncode(generateDlItemsJson()),
        "etd_date": selectedETDDate != null
            ? CommonDateUtils.formatToApi(selectedETDDate!)
            : "",
        "dispatch_type":
            (selectedDispatchType ?? "").toLowerCase(), // full / partial
      });

      /// ==============================
      /// 🔥 FILES
      /// ==============================

      // Invoice
      if (invoiceFile != null && invoiceFile!.bytes != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'invoice_upload',
            invoiceFile!.bytes!,
            filename: invoiceFile!.name,
          ),
        );
      }

      // Delivery Challan
      if (deliveryFile != null && deliveryFile!.bytes != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'delivery_challan',
            deliveryFile!.bytes!,
            filename: deliveryFile!.name,
          ),
        );
      }

      // Certificate
      if (certificateFile != null && certificateFile!.bytes != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'certificate_analysis',
            certificateFile!.bytes!,
            filename: certificateFile!.name,
          ),
        );
      }

      /// 🔍 DEBUG PRINT
      debugPrint("------------ Dispatch REQUEST FIELDS ------------");
      request.fields.forEach((key, value) {
        debugPrint("$key : $value");
      });

      debugPrint("------------ Dispatch REQUEST FILES ------------");
      for (var file in request.files) {
        debugPrint("File Field: ${file.field}");
        debugPrint("File Name : ${file.filename}");
        debugPrint("File Length: ${file.length}");
      }

      final response = await http.Response.fromStream(await request.send())
          .timeout(const Duration(seconds: 60));

      debugPrint("STATUS CODE: ${response.statusCode}");
      debugPrint("BODY: ${response.body}");

      final res = jsonDecode(response.body);

      if (res["success"].toString() == "true") {
        GwcApi().showSnackBar(
            context, res['message'] ?? "Dispatch created successfully");
        NavigationHelper.push(
            context, const DashboardScreen(index: 3, tapIndex: 1));
        clearDispatchForm();
        notifyListeners();
      } else {
        handleError(context, res["message"] ?? "Something went wrong");
      }
    } catch (e) {
      handleError(context, "Upload failed: $e");
    } finally {
      setLoading(LoadingType.createLogistics, false);
    }
  }

  void clearDispatchForm() {
    vehicleNumberController.clear();
    trackingIdController.clear();
    selectedDispatchDate = null;
    selectedETDDate = null;
    selectedLogisticsPartner = null;
    selectedDispatchType = null;
    selectedPONumber = null;
    invoiceFile = null;
    deliveryFile = null;
    certificateFile = null;
  }

  /// ===================================================
  /// CREATE GRN FORM STATE
  /// ===================================================
  String? selectedGrnPOId;
  String? selectedGrnPO;
  String? selectedGrnPR;
  String? selectedGrnVendorId;

  List<Items> selectedGrnPoItems = [];
  Map<String, TextEditingController> grnReceivedQtyControllers = {};

  final TextEditingController batchNumberController = TextEditingController();
  DateTime? expiryDateController;
  DateTime? manufacturingDateController;
  final TextEditingController remarksController = TextEditingController();

  List<PlatformFile>? grnPhotos;
  PlatformFile? grnVideos;

  void selectGrnPO(String? v) {
    if (v == null) return;

    String poNo = v.split("||").first;

    selectedGrnPO = poNo;

    final selected = delivered.firstWhere((e) => e.purchaseOrder?.pONo == poNo);

    selectedGrnPOId = selected.purchaseOrder?.id?.toString();
    selectedGrnVendorId = selected.vendor?.id?.toString();

    setSelectedGrnPoItems(selected.items ?? []);

    notifyListeners();
  }

  void setSelectedGrnPoItems(List<Items> items) {
    selectedGrnPoItems = items;

    grnReceivedQtyControllers.clear();

    for (var item in selectedGrnPoItems) {
      grnReceivedQtyControllers[item.rawMaterialId.toString()] =
          TextEditingController();
    }

    notifyListeners();
  }

  List<Map<String, dynamic>> generateGrnItemsJson() {
    final items = selectedGrnPoItems.map((item) {
      final receivedQty =
          grnReceivedQtyControllers[item.rawMaterialId]?.text ?? "0";

      return {
        "raw_material_id": item.rawMaterialId,
        "name": item.name,
        "category": item.category,
        "hsn_code": item.hsnCode,
        "price": item.price,
        "quantity": item.quantity,
        "dispatch_received_qty": item.receivedQty,
        "received_qty": receivedQty,
        "unit": item.unit,
        "tax_percent": item.taxPercent,
        "tax_amount": item.taxAmount,
        "total": item.total,
      };
    }).toList();

    return items;
  }

  Future<void> createGRN({required BuildContext context}) async {
    setLoading(LoadingType.createGrn, true);

    final String path = GwcApi.createGrnApiUrl();

    try {
      var request = http.MultipartRequest('POST', Uri.parse(path));

      final token = NetworkService.getHeaderToken();
      if (token != null) {
        request.headers['Authorization'] = token;
      }
      request.headers['Accept'] = 'application/json';

      /// 🔥 GRN TEXT FIELDS
      request.fields.addAll({
        // "PO_No":"FEM25PO0008",
        "purchase_order_id": selectedGrnPOId ?? "",
        // "PO_No": selectedGrnPO ?? "",
        // "PR_No": selectedGrnPR ?? '',
        // "vendor_id": selectedGrnVendorId ?? '',
        "items": jsonEncode(generateGrnItemsJson()),
        "batch_number": batchNumberController.text.trim(),
        "expiry_date": expiryDateController != null
            ? CommonDateUtils.formatToApi(expiryDateController!)
            : "",
        "mfg_date": manufacturingDateController != null
            ? CommonDateUtils.formatToApi(manufacturingDateController!)
            : "",
        "visual_remarks": remarksController.text.trim(),
      });

      /// 🔥 PHOTOS (MULTIPLE)
      await MultipartFileHelper.addFiles(
        request: request,
        fieldName: "photos[]",
        files: grnPhotos,
      );

      /// 🔥 VIDEO (SINGLE)
      await MultipartFileHelper.addSingleFile(
        request: request,
        fieldName: "videos",
        file: grnVideos,
      );

      /// 🔍 DEBUG PRINT
      debugPrint("------------ GRN REQUEST FIELDS ------------");
      request.fields.forEach((key, value) {
        debugPrint("$key : $value");
      });

      debugPrint("------------ GRN REQUEST FILES ------------");
      for (var file in request.files) {
        debugPrint("File Field: ${file.field}");
        debugPrint("File Name : ${file.filename}");
        debugPrint("File Length: ${file.length}");
      }

      final response = await http.Response.fromStream(await request.send())
          .timeout(const Duration(seconds: 60));

      debugPrint("STATUS CODE: ${response.statusCode}");
      debugPrint("BODY: ${response.body}");

      final res = jsonDecode(response.body);

      if (res["success"] == true) {
        GwcApi().showSnackBar(
            context, res['message'] ?? "GRN Created Successfully");
        NavigationHelper.push(context, DashboardScreen(index: 3, tapIndex: 2));
        clearGrnForm();
        notifyListeners();
      } else {
        handleError(context, res["message"] ?? "Something went wrong");
      }
    } catch (e) {
      handleError(context, "Upload failed: $e");
    } finally {
      setLoading(LoadingType.createGrn, false);
    }
  }

  void clearGrnForm() {
    selectedGrnPO = null;

    selectedGrnPoItems.clear();

    grnReceivedQtyControllers.forEach((key, controller) {
      controller.dispose();
    });
    grnReceivedQtyControllers.clear();

    batchNumberController.clear();
    expiryDateController = null;
    manufacturingDateController = null;
    remarksController.clear();

    grnPhotos = null;
    grnVideos = null;

    notifyListeners();
  }
}
