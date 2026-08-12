import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../utils/gwc_apis.dart';
import '../../utils/network_service.dart';
import '../../widgets/iamge_picker_widget/multipart_file_helper.dart';
import '../model/daily_checks_models/get_daily_checks_model.dart';

enum DailyType { getDailyChecks, addDailyChecks }

class DailyCheckProvider extends ChangeNotifier {
  final Set<DailyType> _loadingTypes = {};

  bool isLoading(DailyType type) {
    return _loadingTypes.contains(type);
  }

  void setLoading(DailyType type, bool value) {
    value ? _loadingTypes.add(type) : _loadingTypes.remove(type);

    if (hasListeners) {
      notifyListeners();
    }
  }

  /// ERROR
  void handleError(BuildContext context, Object error) {
    GwcApi().showSnackBar(
      context,
      "Error: $error",
      isError: true,
    );
  }

  /// Fetch user leave history
  List<DailyChecks> gatDailyChecks = [];

  Future<void> fetchDailyChecks(BuildContext context) async {
    setLoading(DailyType.getDailyChecks, true);

    try {
      final data = await NetworkService.get(GwcApi.getDailyChecksApiUrl());

      if (data["status"] == true) {
        final model = GetDailyChecksModel.fromJson(data);

        gatDailyChecks = model.data ?? [];
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Fetch Leave Error: $e");
    } finally {
      setLoading(DailyType.getDailyChecks, false);
    }
  }

  /// Add Daily Checks
  String selectDescription = "";
  String selectUploadType = "";
  List<PlatformFile> selectedFiles = [];

  int isFromCamera = 0;

  void setImageSource(bool fromCamera) {
    isFromCamera = fromCamera ? 1 : 0;
    notifyListeners();
  }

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
    setLoading(DailyType.addDailyChecks, true);

    final String path = GwcApi.addDailyChecksApiUrl();

    try {
      var request = http.MultipartRequest('POST', Uri.parse(path));

      final token = NetworkService.getHeaderToken();
      if (token != null) {
        request.headers['Authorization'] = token;
      }
      request.headers['Accept'] = 'application/json';

      /// 🔥 GRN TEXT FIELDS
      request.fields.addAll({
        "description": "$selectDescription ($selectUploadType)",
        "is_from_camera": isFromCamera.toString(),
      });

      /// 🔥 PHOTOS (MULTIPLE)
      await MultipartFileHelper.addFiles(
        request: request,
        fieldName: "image",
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
            context, res['message'] ?? "Daily check added Successfully");
        await fetchDailyChecks(context);
        clearFields();
        notifyListeners();
      } else {
        handleError(context, res["message"] ?? "Something went wrong");
      }
    } catch (e) {
      handleError(context, "Upload failed: $e");
    } finally {
      setLoading(DailyType.addDailyChecks, false);
    }
  }

  /// Clear all input fields (optional helper)
  void clearFields() {
    selectDescription = "";
    selectUploadType = "";
    selectedFiles.clear();
    isFromCamera = 0;
    notifyListeners();
  }
}
