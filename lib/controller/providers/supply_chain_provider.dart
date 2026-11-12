import 'package:flutter/material.dart';

import '../../utils/gwc_apis.dart';
import '../../utils/network_service.dart';
import '../model/login_model/login_model.dart';
import '../model/supply_chain_models/raw_material_models/raw_material_vendors_model.dart';
import '../model/supply_chain_models/raw_materials_model.dart';
import '../model/supply_chain_models/vendors_model/get_vendor_list_model.dart';

enum SupplyChainLoadingType { rawMaterials, rawMaterialVendors, vendors }

class SupplyChainProvider extends ChangeNotifier {
  final pref = GwcApi.preferences;
  UserDetails? userDetails;

  // ------------------- LOADING STATES -------------------
  final Set<SupplyChainLoadingType> _loadingTypes = {};

  bool isLoading(SupplyChainLoadingType type) => _loadingTypes.contains(type);

  void _setLoading(SupplyChainLoadingType type, bool value) {
    value ? _loadingTypes.add(type) : _loadingTypes.remove(type);
    notifyListeners();
  }

  /// ERROR
  void handleError(BuildContext context, Object error) {
    GwcApi().showSnackBar(context, "Error: $error", isError: true);
  }

  // ------------------- API: RAW MATERIALS -------------------
  Map<String, List<SubItems>>? rawMaterials;
  List<SubItems> rawMaterialsList = [];

// ------------------- FILTER OPTIONS -------------------
  List<String> categories = [];
  List<String> weightTypes = [];

// ------------------- FILTER STATES -------------------
  String selectedCategory = "All Category";
  String selectedWeightType = "All Weight Type";
  String selectedArchive = "All Is Archive";

// ------------------- SETTERS -------------------
  void setCategory(String? v) {
    selectedCategory = v ?? "All Category";
    notifyListeners();
  }

  void setWeightType(String? v) {
    selectedWeightType = v ?? "All Weight Type";
    notifyListeners();
  }

  void setArchive(String? v) {
    selectedArchive = v ?? "All Is Archive";
    notifyListeners();
  }

// ------------------- FILTERED RAW MATERIALS -------------------
  List<SubItems> get filteredRawMaterials {
    return rawMaterialsList.where((item) {
      // CATEGORY
      if (selectedCategory != "All Category" &&
          item.category?.categoryName != selectedCategory) {
        return false;
      }

      // WEIGHT TYPE
      if (selectedWeightType != "All Weight Type" &&
          item.weightType?.unit != selectedWeightType) {
        return false;
      }

      // ARCHIVE
      if (selectedArchive == "Yes" && item.isArchived != "1") return false;
      if (selectedArchive == "No" && item.isArchived == "1") return false;

      return true;
    }).toList();
  }

// ------------------- API: FETCH RAW MATERIALS -------------------
  Future<void> fetchRawMaterials(BuildContext context) async {
    _setLoading(SupplyChainLoadingType.rawMaterials, true);

    try {
      final data = await NetworkService.get(GwcApi.getRawMaterialsApiUrl(),showResponse: false);

      if (data["status"] == 200) {
        final model = RawMaterialsModel.fromJson(data);

        rawMaterials = model.data?.categoryWiseRawMaterials?.subItems;

        // ✅ Flatten map → single list
        final allMaterials =
            rawMaterials?.values.expand((e) => e).toList() ?? [];

        rawMaterialsList = allMaterials.where((item) {
          return item.category?.categoryType?.toLowerCase().trim() ==
              "packaging materials";
        }).toList();
        debugPrint("packaging material : ${allMaterials}");

         debugPrint("packaging material : ${rawMaterialsList}");

        // ✅ CLEAR OLD FILTER DATA
        categories.clear();
        weightTypes.clear();

        // ✅ BUILD UNIQUE FILTER OPTIONS
        categories = rawMaterialsList
            .map((e) => e.category?.categoryName)
            .whereType<String>()
            .toSet()
            .toList();

        weightTypes = rawMaterialsList
            .map((e) => e.weightType?.unit)
            .whereType<String>()
            .toSet()
            .toList();

        // ✅ RESET FILTER SELECTION
        selectedCategory = "All Category";
        selectedWeightType = "All Weight Type";
        selectedArchive = "All Is Archive";
      } else {
        handleError(context, data["message"]);
      }
    } catch (e) {
      handleError(context, "Error $e");
    }

    _setLoading(SupplyChainLoadingType.rawMaterials, false);
  }

  List<VendorsDetails>? rawMaterialVendorsList;

  Future<void> fetchRawMaterialVendors(
      BuildContext context, String rawMaterialId) async {
    _setLoading(SupplyChainLoadingType.rawMaterialVendors, true);

    try {
      final data = await NetworkService.get(
          GwcApi.getRawMaterialVendorsApiUrl(rawMaterialId));

      if (data["status"] == 200) {
        final model = RawMaterialVendorsModel.fromJson(data);
        rawMaterialVendorsList = model.data ?? [];
        notifyListeners();
      } else {
        handleError(context, data["message"]);
      }
    } catch (e) {
      handleError(context, "Error $e");
    } finally {
      _setLoading(SupplyChainLoadingType.rawMaterialVendors, false);
    }
  }

  Set<String> updatingPrimaryIds = {};

  Future<void> updateRawMaterialVendorPrimary({
    required BuildContext context,
    required Map<String, String> details,
    required String rawMaterialId,
  }) async {
    final id = details["id"] ?? "";

    updatingPrimaryIds.add(id);
    notifyListeners();

    debugPrint("PAYLOAD : $details");

    try {
      final res = await NetworkService.post(
          GwcApi.updateRawMaterialVendorPrimaryApiUrl(), details);

      if (res["status"] == 200) {
        GwcApi()
            .showSnackBar(context, res["message"] ?? "Submitted Successfully!");
        await fetchRawMaterialVendors(context, rawMaterialId);
        notifyListeners();
      } else {
        handleError(context, res["message"]);
      }
    } catch (e) {
      handleError(context, "Error $e");
    } finally {
      updatingPrimaryIds.remove(id);
      notifyListeners();
    }
  }

  /// VENDORS
  List<VendorList> vendorList = [];
  List<CourierPartners> courierPartners = [];

// Full objects (needed for Add/Edit screen)
  List<VendorCategoriesList> vendorCategories = [];
  List<VendorSubCategoriesList> vendorSubCategories = [];

  // Dropdown selected values (NAME)
  String selectedVendorCategory = "All Category";
  String selectedVendorSubCategory = "All Sub Category";

// ------------------- SETTERS -------------------
  void setVendorCategory(String? value) {
    selectedVendorCategory = value ?? "All Category";
    notifyListeners();
  }

  void setVendorSubCategory(String? value) {
    selectedVendorSubCategory = value ?? "All Sub Category";
    notifyListeners();
  }

// ------------------- HELPERS -------------------

// Names list → for dropdown
  List<String> get vendorCategoryNames => [
    "All Category",
    ...vendorCategories.map((e) => e.categoryName).whereType<String>(),
  ];

// Selected category ID → for API
  int? get selectedVendorCategoryId {
    if (selectedVendorCategory == "All Category") return null;

    final cat = vendorCategories.firstWhere(
          (e) => e.categoryName == selectedVendorCategory,
      orElse: () => VendorCategoriesList(),
    );

    return cat.id;
  }

  Future<void> fetchVendors(BuildContext context) async {
    _setLoading(SupplyChainLoadingType.vendors, true);

    try {
      final data = await NetworkService.get(GwcApi.getVendorsApiUrl());

      if (data["status"] == 200) {
        final model = GetVendorsListModel.fromJson(data);
        vendorList = model.data?.vendors ?? [];

        final List<VendorCategoriesList> cat = model.data?.categories ?? [];
        final List<VendorSubCategoriesList> subCat =
            model.data?.subCategories ?? [];

        vendorCategories =
            cat.fold<List<VendorCategoriesList>>([], (list, item) {
              if (!list.any((e) => e.id == item.id)) {
                list.add(item);
              }
              return list;
            });

        vendorSubCategories =
            subCat.fold<List<VendorSubCategoriesList>>([], (list, item) {
              if (!list.any((e) => e.id == item.id)) {
                list.add(item);
              }
              return list;
            });

        courierPartners = model.data?.courierPartners ?? [];
      } else {
        handleError(context, data["message"]);
      }
    } catch (e) {
      handleError(context, "Error $e");
    } finally {
      _setLoading(SupplyChainLoadingType.vendors, false);
    }
  }

}
