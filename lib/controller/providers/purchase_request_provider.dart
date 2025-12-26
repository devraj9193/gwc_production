import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../model/create_purchase_model/get_vendor_list_model.dart';
import '../model/create_purchase_model/get_vendor_raw_material_list_model.dart';
import '../model/create_purchase_model/items_row_model.dart';
import '../model/error_model.dart';
import '../../screens/profile_screens/purchase_list_screens/create_purchase_request/raw_material_multi_select.dart';
import '../../screens/profile_screens/purchase_list_screens/purchase_list_screen.dart';
import '../../utils/gwc_apis.dart';
import '../repository/create_purchase_repo/create_purchase_repo.dart';
import '../services/api_services.dart';
import 'package:http/http.dart' as http;

class PurchaseRequestProvider extends ChangeNotifier {
  final CreatePurchaseRepo repository = CreatePurchaseRepo(
    apiClient: ApiClient(
      httpClient: http.Client(),
    ),
  );

  List<VendorList>? vendors;
  bool isLoading = false;

  Future<void> fetchVendorList() async {
    isLoading = true;
    notifyListeners();

    final result = await repository.getVendorListRepo();

    if (result.runtimeType == GetVendorListModel) {
      GetVendorListModel model = result as GetVendorListModel;
      vendors = model.data;
    } else {
      ErrorModel model = result as ErrorModel;
      debugPrint("error: ${model.message}");
      vendors = null; // clear previous data on error
    }

    isLoading = false;
    notifyListeners();
  }

  String? selectedVendorName;
  int? selectedVendorId;

  void setSelectedVendor(int id, String name) {
    selectedVendorId = id;
    selectedVendorName = name;
    notifyListeners();
  }

  Map<String, List<VendorRawMaterial>>? rawMaterialList;

  Future<void> fetchRawMaterials(int id) async {
    notifyListeners();

    final result = await repository.getVendorRawMaterialListRepo(id);

    if (result.runtimeType == GetVendorRawMaterialListModel) {
      GetVendorRawMaterialListModel model =
          result as GetVendorRawMaterialListModel;
      rawMaterialList = model.data;
    } else {
      ErrorModel model = result as ErrorModel;
      debugPrint("error: ${model.message}");
      rawMaterialList = null;
    }

    notifyListeners();
  }

  List<ItemRow> itemRows = [ItemRow()];
  String? selectedPriority;
  double total = 0;
  double discount = 0;
  double grandTotal = 0;
  DateTime? poExpiryDate;
  DateTime? selectedDate;

  TextEditingController purposeController = TextEditingController();
  TextEditingController locationController =
      TextEditingController(text: 'Fembuddy Pvt ltd, Bangalore');
  TextEditingController discountController = TextEditingController(text: '0');

  void updateDiscount(String val) {
    discount = double.tryParse(val) ?? 0;
    calculateGrandTotal();
    notifyListeners();
  }

  void calculateTotal() {
    total = 0;
    for (var row in itemRows) {
      double price = double.tryParse(row.price ?? '') ?? 0;
      double qty = double.tryParse(row.quantity.toString()) ?? 0;
      total += price * qty;
    }
    calculateGrandTotal();
    notifyListeners();
  }

  void calculateGrandTotal() {
    grandTotal = total - discount;
  }

  void onItemTap(BuildContext context, int index) async {
    final selectedItems = await showModalBottomSheet<List<SelectedMaterial>>(
      context: context,
      isScrollControlled: true,
      builder: (_) => RawMaterialMultiSelect(
        materialMap: rawMaterialList ?? {},
        selectedItemsAlready: itemRows,
      ),
    );

    if (selectedItems != null && selectedItems.isNotEmpty) {
      if (itemRows[index].selectedItem == null) {
        final first = selectedItems.first;
        itemRows[index]
          ..id = first.material.id
          ..selectedItem =
              '${first.category} - ${first.material.rawMaterialName ?? ''}'
          ..unit = first.material.unit ?? ''
          ..price = first.material.pricePerUnit;
      }

      for (int j = 1; j < selectedItems.length; j++) {
        final item = selectedItems[j];
        itemRows.add(
          ItemRow(
            id: item.material.id,
            selectedItem:
                '${item.category} - ${item.material.rawMaterialName ?? ''}',
            unit: item.material.unit ?? '',
            quantity: 0,
            price: item.material.pricePerUnit,
          ),
        );
      }
      itemRows[index].itemError = null;
      notifyListeners();
    }
  }

  void updateQuantity(int index, int value) {
    itemRows[index].quantity = value;
    itemRows[index].quantityError = null;
    calculateTotal();
    notifyListeners();
  }

  void updateUnit(int index, String value) {
    itemRows[index].unit = value;
    notifyListeners();
  }

  void addOrRemoveRow(int index) {
    if (index == itemRows.length - 1) {
      calculateTotal();
      itemRows.add(ItemRow());
    } else {
      calculateTotal();
      itemRows.removeAt(index);
    }
    notifyListeners();
  }

  void resetRows() {
    itemRows = [ItemRow()];
    calculateTotal();
    notifyListeners();
  }

  bool validateItemRows(BuildContext context) {
    bool isValid = true;

    for (int i = 0; i < itemRows.length; i++) {
      final row = itemRows[i];

      row.itemError = null;
      row.quantityError = null;

      // Validate item
      if (row.selectedItem == null || row.selectedItem!.trim().isEmpty) {
        row.itemError = "Item is required";
        isValid = false;
      }

      // Validate quantity
      if (row.quantity == null || row.quantity.toString().isEmpty) {
        row.quantityError = "Quantity is required";
        isValid = false;
      } else {
        final qty = int.tryParse(row.quantity.toString());
        if (qty == null || qty <= 0) {
          row.quantityError = "Invalid quantity";
          isValid = false;
        }
      }
    }

    notifyListeners();
    return isValid;
  }

  bool submitProgress = false;

  Future<void> submitPurchaseRequest(BuildContext context) async {
    submitProgress = true;
    notifyListeners();

    // final rawMaterials = itemRows.map((e) {
    //   final parts = e.selectedItem?.split(' - ');
    //   return parts?.last.trim() ?? '';
    // }).toList();

    final rawMaterials = itemRows.map((e) => e.id ?? 0).toList();

    final quantities = itemRows.map((e) => e.quantity ?? 0).toList();

    // final payload = itemRows.map((e) => e.toSubmitJson()).toList();

    final Map<String, dynamic> bodyParam = {
      "vendor_id": selectedVendorId.toString(),
      "raw_materials": rawMaterials,
      "quantities": quantities,
      // "raw_materials": jsonEncode(payload),
      "discount_amount": discount.toString(),
      "po_expiry_date": poExpiryDate?.toIso8601String(),
      "total": total.toString(),
      "grand_total": grandTotal.toString(),
      "purpose_notes": purposeController.text.toString(),
      "required_by_date": selectedDate?.toIso8601String(),
      "priority": selectedPriority.toString(),
      "location": locationController.text.toString(),
    };

    final result = await repository.submitPORepo(bodyParam);

    submitProgress = false;
    notifyListeners();

    if (result.runtimeType.toString().contains('SendShippingStatusModel')) {
      Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => const PurchaseListScreen(
                  tapIndex: 0,
                ),),
      );
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      GwcApi().showSnackBar(context, "Submitted Successfully", isError: false);
    } else {
      GwcApi().showSnackBar(context, "Submission Failed", isError: true);
    }
  }

  /// dispatch and logistics funcs
  DateTime? selectedDispatchDate;
  TextEditingController vehicleNumberController =
  TextEditingController();
  TextEditingController trackingIdController = TextEditingController();
  DateTime? selectedETDDate;
  String? selectedLogisticPartner;
  String? selectedPONumber;

  PlatformFile? invoiceFile;
  PlatformFile? deliveryFile;
  PlatformFile? certificateFile;

  /// --- Single File Picker Method (Reusable) ---
  Future<void> pickSingleFile({
    required bool pdfOnly,
    required Function(PlatformFile?) onPicked,
  }) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: false,
        type: FileType.custom,
        allowedExtensions: pdfOnly
            ? ['pdf']
            : ['pdf', 'jpg', 'jpeg', 'png', 'doc', 'docx'],
      );

      if (result != null && result.files.isNotEmpty) {
        onPicked(result.files.first);
        notifyListeners(); // 👈 this will rebuild UI
      }
    } catch (e) {
      debugPrint("File pick failed: $e");
    }
  }
}
