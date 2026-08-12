import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../../utils/gwc_apis.dart';
import '../../utils/network_service.dart';
import '../../widgets/iamge_picker_widget/multipart_file_helper.dart';
import '../model/login_model/login_model.dart';
import '../model/petty_cash_models/get_petty_cash_model.dart';
import '../model/petty_cash_models/get_wallet_balance_model.dart';

enum PettyCashLoadingType { getWalletBalance, getPettyCash, submitPettyCash }

class PettyCashProvider extends ChangeNotifier {
  final pref = GwcApi.preferences;
  UserDetails? userDetails;

  // ------------------- LOADING STATES -------------------
  final Set<PettyCashLoadingType> _loadingTypes = {};

  bool isLoading(PettyCashLoadingType type) => _loadingTypes.contains(type);

  void _setLoading(PettyCashLoadingType type, bool value) {
    value ? _loadingTypes.add(type) : _loadingTypes.remove(type);
    notifyListeners();
  }

  /// ERROR
  void handleError(BuildContext context, Object error) {
    GwcApi().showSnackBar(context, "Error: $error", isError: true);
  }

  /// --------------------------------------------------
  /// GET WALLET BALANCE
  /// --------------------------------------------------
  String walletBalance = '';

  Future<void> fetchWalletBalance(BuildContext context) async {
    _setLoading(PettyCashLoadingType.getWalletBalance, true);

    try {
      final data =
          await NetworkService.get(GwcApi.getPettyCashWalletBalanceApiUrl());

      if (data["status"] == true) {
        final model = GetWalletBalanceModel.fromJson(data);
        walletBalance = model.formattedBalance ?? '';
      } else {
        handleError(context, data["message"] ?? "Something went wrong");
      }
    } catch (e) {
      handleError(context, "Error $e");
    }

    _setLoading(PettyCashLoadingType.getWalletBalance, false);
  }

  /// --------------------------------------------------
  /// GET PETTY CASH
  /// --------------------------------------------------
  List<PettyCash> pettyCashList = [];

  Future<void> fetchPettyCash(BuildContext context,
      {required DateTime fromDate, required DateTime toDate}) async {
    _setLoading(PettyCashLoadingType.getPettyCash, true);

    try {
      final formatter = DateFormat('yyyy-MM-dd');

      final data = await NetworkService.get(GwcApi.getPettyCashApiUrl(
          formatter.format(fromDate), formatter.format(toDate)));

      if (data["status"] == true) {
        final model = GetPettyCashModel.fromJson(data);
        pettyCashList = model.data ?? [];
      } else {
        handleError(context, data["message"] ?? "Something went wrong");
      }
    } catch (e) {
      handleError(context, "Error $e");
    }

    _setLoading(PettyCashLoadingType.getPettyCash, false);
  }

  /// Add Daily Checks
  TextEditingController dateController = TextEditingController();
  TextEditingController timeController = TextEditingController();
  TextEditingController titleController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  TextEditingController amountController = TextEditingController();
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

  Future<void> addDailyChecks(BuildContext context) async {
    _setLoading(PettyCashLoadingType.submitPettyCash, true);

    final String path = GwcApi.submitPettyCashApiUrl();

    try {
      var request = http.MultipartRequest('POST', Uri.parse(path));

      final token = NetworkService.getHeaderToken();
      if (token != null) {
        request.headers['Authorization'] = token;
      }
      request.headers['Accept'] = 'application/json';

      /// 🔥 GRN TEXT FIELDS
      request.fields.addAll({
        "date": dateController.text,
        "time": timeController.text,
        "title": titleController.text,
        "description": descriptionController.text,
        "amount": amountController.text,
        'is_paid': "0"
      });

      /// 🔥 PHOTOS (MULTIPLE)
      await MultipartFileHelper.addFiles(
        request: request,
        fieldName: "invoice",
        files: selectedFiles,
      );

      /// 🔍 DEBUG PRINT
      debugPrint("------------ ADD DAILY REQUEST FIELDS ------------");
      request.fields.forEach((key, value) {
        debugPrint("$key : $value");
      });

      debugPrint("------------ ADD DAILY REQUEST FILES ------------");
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

      if (res["status"] == true) {
        GwcApi().showSnackBar(
            context, res['message'] ?? "Petty Cash added Successfully");

        final today = DateTime.now();
        final fromDate = DateTime(today.year, today.month - 1, today.day);
        final toDate = DateTime(today.year, today.month, today.day);

        await fetchPettyCash(context, fromDate: fromDate, toDate: toDate);
        clearFields();
        notifyListeners();
      } else {
        handleError(context, res["message"] ?? "Something went wrong");
      }
    } catch (e) {
      handleError(context, "Upload failed: $e");
    } finally {
      _setLoading(PettyCashLoadingType.submitPettyCash, false);
    }
  }

  /// Clear all input fields (optional helper)
  void clearFields() {
    dateController.clear();
    timeController.clear();
    titleController.clear();
    descriptionController.clear();
    amountController.clear();
    selectedFiles.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    dateController.dispose();
    timeController.dispose();
    titleController.dispose();
    descriptionController.dispose();
    amountController.dispose();
    super.dispose();
  }
}
