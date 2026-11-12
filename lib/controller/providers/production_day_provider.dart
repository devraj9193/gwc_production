import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;

import '../../dashboard_screen.dart';
import '../../utils/gwc_apis.dart';
import '../../utils/navigation_helper.dart';
import '../../utils/network_service.dart';
import '../../widgets/iamge_picker_widget/multipart_file_helper.dart';
import '../model/create_purchase_model/get_vendor_list_model.dart';
import '../model/create_purchase_model/items_row_model.dart';
import '../model/low_stock_models/get_prod_model.dart';
import '../model/low_stock_models/get_raw_material_stock.dart';
import '../model/low_stock_models/get_req_items_model.dart';
import '../model/low_stock_models/low_raw_material_model.dart';
import '../model/low_stock_models/low_stock_model.dart';
import '../model/product_models/products_model.dart';
import '../model/supply_chain_models/raw_materials_model.dart';

enum LoadingType {
  lowStock,
  products,
  rawMaterial,
  weightType,
  submitProdRequirements,
  getProdRequirements,
  deductRawMaterialStock,
  getRawMaterialStock,
  getAllRawMaterialStock,
  markUsCompleted,
  vendorList,
  submitPurchase,
  reqItemsByStatus,
  submitRejectApprove,
}

class ProductionDayProvider extends ChangeNotifier {
  final pref = GwcApi.preferences;
  final Set<LoadingType> _loadingTypes = {};

  bool isLoading(LoadingType type) => _loadingTypes.contains(type);

  void _setLoading(LoadingType type, bool value) {
    value ? _loadingTypes.add(type) : _loadingTypes.remove(type);
    notifyListeners();
  }

  List<ProductsList> lowStockList = [];

  Future<void> fetchLowStock(BuildContext context) async {
    _setLoading(LoadingType.lowStock, true);

    try {
      final data = await NetworkService.get(GwcApi.getLowStockApiUrl);

      if (data["status"] == 200) {
        final model = LowStockModel.fromJson(data);

        lowStockList = model.data ?? [];
      } else {
        GwcApi().showSnackBar(context, data["message"], isError: true);
      }
    } catch (e) {
      GwcApi().showSnackBar(context, "Error $e", isError: true);
    }

    _setLoading(LoadingType.lowStock, false);
  }

  List<ProductsList> productList = [];

  Future<void> fetchProducts(BuildContext context) async {
    _setLoading(LoadingType.products, true);

    try {
      final data = await NetworkService.get(GwcApi.getProductsApiUrl());

      if (data["status"] == 200) {
        final model = ProductsModel.fromJson(data);

        productList = model.data ?? [];
      } else {
        GwcApi().showSnackBar(context, data["message"], isError: true);
      }
    } catch (e) {
      GwcApi().showSnackBar(context, "Error $e", isError: true);
    }

    _setLoading(LoadingType.products, false);
  }

  void addMoreLowStockProducts(List<ProductsList> products) {
    for (final product in products) {
      final alreadyExists = lowStockList.any(
            (item) => item.id == product.id,
      );

      if (!alreadyExists) {
        lowStockList.add(product);
      }
    }

    notifyListeners();
  }

  List<LowRawMaterial> lowRawMaterialList = [];

  Future<void> fetchRawMaterialLowStock(BuildContext context) async {
    _setLoading(LoadingType.rawMaterial, true);

    try {
      final data =
          await NetworkService.get(GwcApi.getRawMaterialLowStockApiUrl);

      if (data["status"] == 200) {
        final model = LowRawMaterialModel.fromJson(data);

        lowRawMaterialList = model.data ?? [];
      } else {
        GwcApi().showSnackBar(context, data["message"], isError: true);
      }
    } catch (e) {
      GwcApi().showSnackBar(context, "Error $e", isError: true);
    }

    _setLoading(LoadingType.rawMaterial, false);
  }

  /// --------------------------------------------------
  /// RAW MATERIALS LIST
  /// --------------------------------------------------

  Map<String, List<SubItems>>? rawMaterials;
  List<SubItems> rawMaterialsList = [];
  List<WeightTypeList> weightTypeList = [];

  Future<void> fetchWeightType(BuildContext context) async {
    _setLoading(LoadingType.weightType, true);

    try {
      final data = await NetworkService.get(GwcApi.getRawMaterialsApiUrl());

      if (data["status"] == 200) {
        final model = RawMaterialsModel.fromJson(data);

        weightTypeList = model.data?.weightTypeList ?? [];

        rawMaterials = model.data?.categoryWiseRawMaterials?.subItems;

        rawMaterialsList = rawMaterials?.values.expand((e) => e).toList() ?? [];
      } else {
        GwcApi().showSnackBar(context, data["message"], isError: true);
      }
    } catch (e) {
      GwcApi().showSnackBar(context, "Error $e", isError: true);
    }

    _setLoading(LoadingType.weightType, false);
  }

  Future<bool> submitDeductRawMaterialStock(
      {required BuildContext context,
      required Map<String, dynamic> deductDetails,
      required String id}) async {
    _setLoading(LoadingType.deductRawMaterialStock, true);

    try {
      final res = await NetworkService.post(
          GwcApi.deductRawMaterialStockApiUrl, deductDetails);

      if (res["status"] == 200) {
        GwcApi()
            .showSnackBar(context, res["message"] ?? "Submitted Successfully!");
        await getRawMaterialStock(context, id);
        return true; // ✅ SUCCESS
      } else {
        GwcApi().showSnackBar(context, res["message"], isError: true);
        return false;
      }
    } catch (e) {
      GwcApi().showSnackBar(context, "Error $e", isError: true);
      return false;
    } finally {
      _setLoading(LoadingType.deductRawMaterialStock, false);
    }
  }

  List<GetRawMaterials> getRawMaterials = [];

  Future<void> getRawMaterialStock(BuildContext context, String id) async {
    _setLoading(LoadingType.getRawMaterialStock, true);

    try {
      final data =
          await NetworkService.get("${GwcApi.getRawMaterialStockApiUrl}/$id");

      if (data["status"] == 200) {
        final model = GetRawMaterialStockModel.fromJson(data);
        getRawMaterials = model.data ?? [];
      } else {
        GwcApi().showSnackBar(context, data["message"], isError: true);
      }
    } catch (e) {
      GwcApi().showSnackBar(context, "Error $e", isError: true);
    }

    _setLoading(LoadingType.getRawMaterialStock, false);
  }

  List<GetRawMaterials> getAllRawMaterials = [];

  Future<void> getAllRawMaterialStock(BuildContext context) async {
    _setLoading(LoadingType.getAllRawMaterialStock, true);

    try {
      final data =
      await NetworkService.get(GwcApi.getAllRawMaterialStockApiUrl);

      if (data["status"] == 200) {
        final model = GetRawMaterialStockModel.fromJson(data);
        getAllRawMaterials = model.data ?? [];
      } else {
        GwcApi().showSnackBar(context, data["message"], isError: true);
      }
    } catch (e) {
      GwcApi().showSnackBar(context, "Error $e", isError: true);
    }

    _setLoading(LoadingType.getAllRawMaterialStock, false);
  }

  Future<bool> submitProd(
      {required BuildContext context,
      required Map<String, dynamic> prodDetails}) async {
    _setLoading(LoadingType.submitProdRequirements, true);

    try {
      final res =
          await NetworkService.post(GwcApi.submitProdApiUrl, prodDetails);

      if (res["status"] == 200) {
        GwcApi()
            .showSnackBar(context, res["message"] ?? "Submitted Successfully!");
        await fetchLowStock(context);
        await fetchRawMaterialLowStock(context);
        await fetchWeightType(context);
        await fetchProd(context);

        await fetchReqItemsByStatus(context);

        return true; // ✅ SUCCESS
      } else {
        GwcApi().showSnackBar(context, res["message"], isError: true);
        return false;
      }
    } catch (e) {
      GwcApi().showSnackBar(context, "Error $e", isError: true);
      return false;
    } finally {
      _setLoading(LoadingType.submitProdRequirements, false);
    }
  }

  List<GetProd> getProdList = [];

  /// Grouped production requirements by date
  Map<String, List<GetProd>> upcomingGrouped = {};
  Map<String, List<GetProd>> completedGrouped = {};
  Map<String, List<GetProd>> approvedGrouped = {};

  /// Counts
  int get upcomingCount => upcomingGrouped.length;
  int get completedCount => completedGrouped.length;
  int get approvedCount => approvedGrouped.length;

  int get totalProdCount =>
      upcomingCount + completedCount + approvedCount;

  Future<void> fetchProd(BuildContext context) async {
    _setLoading(LoadingType.getProdRequirements, true);

    try {
      final data = await NetworkService.get(GwcApi.getProdApiUrl);

      if (data["status"] == 200) {
        final model = GetProdModel.fromJson(data);
        getProdList = model.data ?? [];

        upcomingGrouped.clear();
        completedGrouped.clear();
        approvedGrouped.clear();

        final today = DateTime.now();
        final todayOnly = DateTime(today.year, today.month, today.day);

        for (final prod in getProdList) {
          if (prod.prodDate == null || prod.prodDate!.isEmpty) {
            continue;
          }

          final prodDate = DateTime.tryParse(prod.prodDate!);
          if (prodDate == null) continue;

          final prodOnly = DateTime(
            prodDate.year,
            prodDate.month,
            prodDate.day,
          );

          final key = prod.prodDate!;
          final status = (prod.status ?? '').trim().toLowerCase();

          // APPROVED records get their own group.
          if (status == 'approved') {
            approvedGrouped.putIfAbsent(key, () => []).add(prod);
            continue;
          }

          // All other records are grouped by production date.
          if (prodOnly.isBefore(todayOnly)) {
            completedGrouped.putIfAbsent(key, () => []).add(prod);
          } else {
            upcomingGrouped.putIfAbsent(key, () => []).add(prod);
          }
        }

        debugPrint('Upcoming groups: ${upcomingGrouped.length}');
        debugPrint('Completed groups: ${completedGrouped.length}');
        debugPrint('Approved groups: ${approvedGrouped.length}');
        debugPrint(
          'Approved records: ${approvedGrouped.values.fold<int>(0, (sum, list) => sum + list.length)}',
        );
      } else {
        GwcApi().showSnackBar(
          context,
          data["message"] ?? 'Failed to load production requirements',
          isError: true,
        );
      }
    } catch (e) {
      debugPrint('fetchProd error: $e');
      GwcApi().showSnackBar(context, 'Error $e', isError: true);
    } finally {
      _setLoading(LoadingType.getProdRequirements, false);
      notifyListeners();
    }
  }

// ================= PRODUCTION ITEMS =================

// ====== Mark Us Completed ======= //
  Future<bool> submitMarkUsCompleted({
    required BuildContext context,
    required Map<String, String> completedDetails,
    List<PlatformFile>? photos,
  }) async {
    _setLoading(LoadingType.markUsCompleted, true);

    final String path = GwcApi.submitMarkUsCompletedApiUrl;

    try {
      var request = http.MultipartRequest('POST', Uri.parse(path));

      final token = NetworkService.getHeaderToken();
      if (token != null) {
        request.headers['Authorization'] = token;
      }
      request.headers['Accept'] = 'application/json';

      /// 🔥 GRN TEXT FIELDS
      request.fields.addAll(completedDetails);

      /// 🔥 PHOTOS (MULTIPLE)
      await MultipartFileHelper.addFiles(
        request: request,
        fieldName: "item_images",
        files: photos,
      );

      /// 🔍 DEBUG PRINT
      debugPrint("------------ MARK US COMPLETED FIELDS ------------");
      request.fields.forEach((key, value) {
        debugPrint("$key : $value");
      });

      debugPrint("------------ MARK US COMPLETED FILES ------------");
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

      if (res["status"] == 200) {
        GwcApi()
            .showSnackBar(context, res["message"] ?? "Submitted Successfully!");

        /// 🔥 VERY IMPORTANT — UPDATE LOCAL MODEL FROM API RESPONSE
        final data = res["data"];

        if (data != null) {
          final requirementId = data["requirement_id"];
          final mealItemId = data["meal_item_id"];
          final outputQty = data["output_qty"].toString();

          debugPrint(
              "Updating Local Model → requirementId:$requirementId mealItemId:$mealItemId outputQty:$outputQty");

          /// 🔥 LOOP THROUGH PROVIDER LIST
          for (final prod in getProdList) {
            if (prod.id.toString() == requirementId.toString()) {
              for (final item in prod.items ?? []) {
                if (item.mealItemId.toString() == mealItemId.toString()) {
                  item.outputQty = outputQty;

                  debugPrint(
                      "UPDATED ITEM SUCCESS → ${item.mealItemName} outputQty=$outputQty");
                }
              }
            }
          }
        }

        /// 🔥 TRIGGER UI REBUILD
        notifyListeners();

        return true;
      } else {
        GwcApi().showSnackBar(context, res["message"], isError: true);
        return false;
      }
    } catch (e) {
      GwcApi().showSnackBar(context, "Upload failed: $e", isError: true);
      return false;
    } finally {
      _setLoading(LoadingType.markUsCompleted, false);
    }
  }

  List<VendorList> vendorList = [];

  Future<void> fetchVendorList(BuildContext context) async {
    _setLoading(LoadingType.vendorList, true);
    try {
      final data = await NetworkService.get(GwcApi.getVendorsApiUrl());

      if (data["status"] == 200) {
        final model = GetVendorListModel.fromJson(data);
        vendorList = model.data ?? [];
      } else {
        GwcApi().showSnackBar(context, data["message"], isError: true);
      }
    } catch (e) {
      GwcApi().showSnackBar(context, "Error $e", isError: true);
    } finally {
      _setLoading(LoadingType.vendorList, false);
    }
  }

  // ---------------- VENDOR ----------------
  String? selectedVendorName;
  int? selectedVendorId;

  void setSelectedVendor(int id, String name) {
    selectedVendorId = id;
    selectedVendorName = name;
    notifyListeners();
  }

  // ---------------- ITEMS ----------------
  List<ItemRow> itemRows = [];

  // ---------------- AMOUNTS ----------------
  double subTotal = 0;
  double shippingCharges = 0;
  double discount = 0;
  double grandTotal = 0;

  // ---------------- FORM ----------------
  DateTime? poExpiryDate;
  DateTime? selectedDate;
  String? selectedPriority;

  // inside PurchaseRequestProvider

  TextEditingController requiredByDateController = TextEditingController();
  TextEditingController poExpiryDateController = TextEditingController();
  TextEditingController shippingChargesController = TextEditingController();
  TextEditingController discountController = TextEditingController();
  TextEditingController purposeController = TextEditingController();
  TextEditingController locationController =
      TextEditingController(text: 'Fembuddy Pvt Ltd, Bangalore');

  String _lockedPurposeText = '';
  String get lockedPurposeText => _lockedPurposeText;

  // =========================================================
  // 🔹 PRIMARY VENDOR HELPERS
  // =========================================================
  int? _getMOQ(List<Vendors>? vendors) {
    final primary =
        vendors?.firstWhere((v) => v.isPrimary == "1", orElse: () => Vendors());
    final moq = double.tryParse(primary?.moq ?? '');
    return (moq != null && moq > 0) ? moq.toInt() : null;
  }

  String? _getPrice(List<Vendors>? vendors) {
    final primary =
        vendors?.firstWhere((v) => v.isPrimary == "1", orElse: () => Vendors());
    final price = double.tryParse(primary?.pricePerUnit ?? '');
    return (price != null && price > 0) ? price.toString() : null;
  }

  // =========================================================
  // 🔹 AUTO PURPOSE TEXT
  // =========================================================
  String _buildPurpose(List<LowRawMaterial> items) {
    return items.map((e) {
      final stock = int.tryParse(e.currentStock ?? '0') ?? 0;
      final threshold = int.tryParse(e.thresholdQty ?? '0') ?? 0;
      return "• ${e.rawMaterialName} - $stock/$threshold - ${e.status}";
    }).join('\n');
  }

  // =========================================================
  // 🔹 DATE SETTERS
  // =========================================================
  void setRequiredByDate(DateTime date) {
    selectedDate = date;
    requiredByDateController.text = DateFormat('dd/MM/yyyy').format(date);
    notifyListeners();
  }

  void setPoExpiryDate(DateTime date) {
    poExpiryDate = date;
    poExpiryDateController.text = DateFormat('dd/MM/yyyy').format(date);
    notifyListeners();
  }

  // =========================================================
  // 🔹 SET SELECTED RAW MATERIALS
  // =========================================================
  void setSelectedRawMaterials(List<LowRawMaterial> materials) {
    itemRows = materials.map((m) {
      final qty = _getMOQ(m.vendors);
      final price = _getPrice(m.vendors);

      final row = ItemRow(
        id: m.id,
        selectedItem: m.rawMaterialName,
        unit: m.weightUnit,
        taxPercent: double.tryParse(m.tax ?? '0') ?? 0,
      );

      // ✅ set unit once
      row.unitController.text = m.weightUnit ?? '';

      if (qty != null) {
        row.quantityController.text = qty.toString();
        row.quantity = qty;
      }

      if (price != null) {
        row.priceController.text = price;
        row.isVendorPrice = true;
      }

      // 🔥 LISTENERS
      row.quantityController.addListener(() {
        _onRowChanged(row);
      });

      row.priceController.addListener(() {
        _onRowChanged(row);
      });

      _calculateRow(row);
      return row;
    }).toList();

    _lockedPurposeText = _buildPurpose(materials);
    purposeController.text = "$_lockedPurposeText\n\n";
    purposeController.selection =
        TextSelection.collapsed(offset: purposeController.text.length);

    calculateSubTotal();

    /// 🔥 AUTO SELECT VENDOR
    if (materials.isNotEmpty &&
        materials.first.vendors != null &&
        materials.first.vendors!.isNotEmpty) {
      final vendor = materials.first.vendors!.firstWhere(
        (v) => v.isPrimary == "1",
        orElse: () => materials.first.vendors!.first,
      );

      final matchedVendor = vendorList.firstWhere(
        (v) => v.id == vendor.vendorId,
        orElse: () => VendorList(),
      );

      if (matchedVendor.id != null) {
        selectedVendorId = matchedVendor.id;
        selectedVendorName = matchedVendor.vendorName;
      }
    }

    notifyListeners();
  }

  void autoSelectVendorFromItems(List<LowRawMaterial> materials) {
    if (materials.isEmpty) return;

    /// take first material
    final material = materials.first;

    if (material.vendors == null || material.vendors!.isEmpty) return;

    /// find primary vendor
    final primaryVendor = material.vendors!.firstWhere(
      (v) => v.isPrimary == "1",
      orElse: () => material.vendors!.first,
    );

    final vendorId = primaryVendor.vendorId;

    if (vendorId == null) return;

    /// match vendor list
    final matchedVendor = vendorList.firstWhere(
      (v) => v.id == vendorId,
      orElse: () => VendorList(),
    );

    if (matchedVendor.id != null) {
      selectedVendorId = matchedVendor.id;
      selectedVendorName = matchedVendor.vendorName;

      notifyListeners();
    }
  }

  void _onRowChanged(ItemRow row) {
    final qty = double.tryParse(row.quantityController.text) ?? 0;
    row.quantity = qty.toInt();

    _calculateRow(row);
    calculateSubTotal();
    notifyListeners();
  }

  void _calculateRow(ItemRow row) {
    final qty = double.tryParse(row.quantityController.text) ?? 0;
    final price = double.tryParse(row.priceController.text) ?? 0;

    final base = qty * price;
    row.taxAmount = base * row.taxPercent / 100;
    row.totalPrice = base + row.taxAmount;
  }

  // =========================================================
  // 🔹 CALCULATIONS (🔥 IMPORTANT)
  // =========================================================
  void calculateSubTotal() {
    subTotal = 0;

    for (final row in itemRows) {
      subTotal += row.totalPrice; // 👈 USE ROW TOTAL
    }

    calculateGrandTotal();
  }

  void updateShippingCharges(String val) {
    shippingCharges = double.tryParse(val) ?? 0;
    calculateGrandTotal();
  }

  void updateDiscount(String val) {
    discount = double.tryParse(val) ?? 0;
    calculateGrandTotal();
  }

  void calculateGrandTotal() {
    grandTotal = subTotal + shippingCharges - discount;
    if (grandTotal < 0) grandTotal = 0;
    notifyListeners();
  }

  // =========================================================
  // 🔹 QUANTITY UPDATE
  // =========================================================
  void updateQuantity(int index, String val) {
    itemRows[index].quantity = int.tryParse(val) ?? 0;
    _calculateRow(itemRows[index]);
    calculateSubTotal();
  }

  void updatePrice(int index, String val) {
    _calculateRow(itemRows[index]);
    calculateSubTotal();
  }

  // =========================================================
  // 🔹 VALIDATION
  // =========================================================
  bool validateItemRows(BuildContext context) {
    bool valid = true;

    for (final row in itemRows) {
      row.itemError = null;
      row.quantityError = null;

      if (row.quantityController.text.isEmpty ||
          int.tryParse(row.quantityController.text) == null ||
          int.parse(row.quantityController.text) <= 0) {
        row.quantityError = "Invalid quantity";
        valid = false;
      }

      if (row.priceController.text.isEmpty ||
          double.tryParse(row.priceController.text) == null) {
        row.itemError = "Invalid price";
        valid = false;
      }
    }

    notifyListeners();
    return valid;
  }

  // =========================================================
  // 🔹 SUBMIT PURCHASE REQUEST (FINAL PAYLOAD)
  // =========================================================
  Future<void> submitPurchaseRequest(BuildContext context) async {
    _setLoading(LoadingType.submitPurchase, true);

    try {
      final items = itemRows.map((r) {
        return {
          "raw_material_id": r.id,
          "quantity": int.parse(r.quantityController.text),
          "unit": r.unit,
          "price": double.parse(r.priceController.text),
          "tax %": r.taxPercent,
          "tax_amount": r.taxAmount,
          "total_price": r.totalPrice,
        };
      }).toList();

      final body = {
        "vendor_id": selectedVendorId,
        "invoice_type": "proforma_invoice",
        "items": items,
        "discount_amount": discount,
        "shipping_charges": shippingCharges,
        "subtotal": subTotal,
        "total": subTotal,
        "grand_total": grandTotal,
        "tax_amount": 0,
        "purpose_notes": purposeController.text,
        "required_by_date": DateFormat('yyyy-MM-dd').format(selectedDate!),
        "po_expiry_date": DateFormat('yyyy-MM-dd').format(poExpiryDate!),
        "priority": selectedPriority?.toLowerCase(),
        "location": locationController.text,
      };

      debugPrint("FINAL PAYLOAD 👉 $body");

      final res =
          await NetworkService.post(GwcApi.submitLowRawMaterialApiUrl, body);

      if (res["success"] == true) {
        GwcApi().showSnackBar(context, res["message"]);
        reset();
        NavigationHelper.push(context, DashboardScreen(index: 1, tapIndex: 1));
      } else {
        GwcApi().showSnackBar(context, res["message"], isError: true);
      }
    } catch (e) {
      GwcApi().showSnackBar(context, "Error: $e", isError: true);
    } finally {
      _setLoading(LoadingType.submitPurchase, false);
    }
  }

  void reset() {
    itemRows.clear();
    subTotal = shippingCharges = discount = grandTotal = 0;
    notifyListeners();
  }

// =========================================================
// REQ ITEMS BY STATUS
// =========================================================
  List<ReqItems> reqItems = [];

  Map<String, List<ReqItems>> pending = {};
  Map<String, List<ReqItems>> receiverRejected = {};
  Map<String, List<ReqItems>> receiverAccepted = {};
  Map<String, List<ReqItems>> managerReceived = {};
  Map<String, List<ReqItems>> managerRejected = {};

  Map<String, List<ReqItems>> _groupByDate(List<ReqItems> items) {
    final Map<String, List<ReqItems>> grouped = {};

    for (final item in items) {
      final date = item.prodDate ?? '';
      if (date.isEmpty) continue;

      grouped.putIfAbsent(date, () => []).add(item);
    }

    final sortedEntries = grouped.entries.toList()
      ..sort((a, b) => DateTime.parse(b.key).compareTo(DateTime.parse(a.key)));

    return Map<String, List<ReqItems>>.fromEntries(sortedEntries);
  }

  Future<void> fetchReqItemsByStatus(BuildContext context) async {
    _setLoading(LoadingType.reqItemsByStatus, true);

    try {
      final statuses = <String, void Function(List<ReqItems>)>{
        "pending": (items) => pending = _groupByDate(items),
        "reciever_rejected": (items) => receiverRejected = _groupByDate(items),
        "reciever_approved": (items) => receiverAccepted = _groupByDate(items),
        "manager_approved": (items) => managerReceived = _groupByDate(items),
        "manager_rejected": (items) => managerRejected = _groupByDate(items),
      };

      pending.clear();
      receiverRejected.clear();
      receiverAccepted.clear();
      managerReceived.clear();
      managerRejected.clear();

      for (final entry in statuses.entries) {
        final body = {"status": entry.key};

        debugPrint("REQ ITEMS PAYLOAD 👉 $body");

        final res =
            await NetworkService.post(GwcApi.reqItemsByStatusApiUrl, body);

        if (res["status"] == 200) {
          final model = ReqItemsModel.fromJson(res);
          final items = model.data ?? [];
          reqItems = items;
          entry.value(items);
        } else {
          GwcApi().showSnackBar(
            context,
            res["message"] ?? "Failed to load ${entry.key}",
            isError: true,
          );
        }
      }

      notifyListeners();
    } catch (e) {
      GwcApi().showSnackBar(context, "Error: $e", isError: true);
    } finally {
      _setLoading(LoadingType.reqItemsByStatus, false);
    }
  }

  Future<void> addFiles(
      {required http.MultipartRequest request,
      required String fieldName,
      PlatformFile? file}) async {
    if (file == null) return;

    if (kIsWeb) {
      if (file.bytes != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            fieldName,
            file.bytes!,
            filename: file.name,
          ),
        );
      }
    } else {
      if (file.path != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            fieldName,
            file.path!,
            filename: file.name,
          ),
        );
      }
    }
  }

  Future<bool> submitRejectApprove({
    required BuildContext context,
    required Map<String, dynamic> details,
    PlatformFile? thumbnail,
  }) async {
    _setLoading(LoadingType.submitRejectApprove, true);

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse(GwcApi.submitRejectApproveApiUrl),
      );

      final token = NetworkService.getHeaderToken();
      if (token != null) {
        request.headers['Authorization'] = token;
      }
      request.headers['Accept'] = 'application/json';

      request.fields.addAll(
        details.map((key, value) => MapEntry(key, value.toString())),
      );

      await addFiles(request: request, fieldName: 'file', file: thumbnail);

      debugPrint("========== REJECT APPROVE REQUEST ==========");
      debugPrint("URL: ${request.url}");
      debugPrint("HEADERS: ${request.headers}");

      debugPrint("---------- FIELDS ----------");
      request.fields.forEach((key, value) {
        debugPrint("$key => $value");
      });

      debugPrint("---------- FILES ----------");
      for (final file in request.files) {
        debugPrint("field: ${file.field}");
        debugPrint("filename: ${file.filename}");
        debugPrint("length: ${file.length}");
      }

      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed)
          .timeout(const Duration(seconds: 60));

      debugPrint("========== RESPONSE ==========");
      debugPrint("STATUS: ${response.statusCode}");
      debugPrint("BODY: ${response.body}");

      if (response.body.trim().isEmpty) {
        GwcApi()
            .showSnackBar(context, "Empty response from server", isError: true);
        return false;
      }

      final decoded = jsonDecode(response.body);
      debugPrint("DECODED: $decoded");

      final res =
          decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};

      if (res["status"] == 200) {
        GwcApi().showSnackBar(context, res["message"] ?? "Success");
        await fetchReqItemsByStatus(context);
        return true;
      } else {
        GwcApi().showSnackBar(
          context,
          res["message"]?.toString() ?? "Request failed",
          isError: true,
        );
        return false;
      }
    } catch (e) {
      debugPrint("submitRejectApprove ERROR => $e");
      GwcApi().showSnackBar(context, "Upload failed: $e", isError: true);
      return false;
    } finally {
      _setLoading(LoadingType.submitRejectApprove, false);
    }
  }
}
