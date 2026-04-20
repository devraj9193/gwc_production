import 'dart:convert';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:gwc_shipping_web/utils/network_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import '../../dashboard_screen.dart';
import '../../utils/app_config.dart';
import '../../utils/gwc_apis.dart';
import '../model/additional_order_models/submit_upload_image_model.dart';
import '../model/error_model.dart';
import '../model/upload_files_model/get_uploaded_files_model.dart';
import '../model/upload_files_model/submit_upload_files_model.dart';

class FileUploadProvider with ChangeNotifier {

  // bool statusLoading = false;
  //
  // List<UploadedFiles> uploadFilesList = [];
  // List<UploadedFiles> beforeList = [];
  // List<UploadedFiles> afterList = [];
  //
  // Future<void> getUploadFilesList(String userId) async {
  //   statusLoading = true;
  //   notifyListeners();
  //
  //   final data = await NetworkService.get("${GwcApi.getUploadFilesApiUrl}/$userId");
  //   final model = GetUploadedFilesModel.fromJson(data);
  //
  //   if (model.status ==  200) {
  //     uploadFilesList = model.data ?? [];
  //
  //     beforeList.clear();
  //     afterList.clear();
  //
  //     for (var file in uploadFilesList) {
  //       if (file.type == "before") {
  //         beforeList.add(file);
  //       } else {
  //         afterList.add(file);
  //       }
  //     }
  //   } else if (data is ErrorModel) {
  //     debugPrint("Upload file error: ${data.message}");
  //   }
  //
  //   statusLoading = false;
  //   notifyListeners();
  // }

  final List<PlatformFile> _medicalRecords = [];
  bool _isLoading = false;

  bool get isLoading => _isLoading;
  List<PlatformFile> get medicalRecords => List.unmodifiable(_medicalRecords);

  final ImagePicker _picker = ImagePicker();

  Future<void> pickFromCamera({bool allowSingle = false}) async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.camera);
      if (image != null) {
        Uint8List bytes = await image.readAsBytes();
        PlatformFile file = PlatformFile(
          name: image.name,
          bytes: bytes,
          size: bytes.length,
          path: image.path,
        );

        if (allowSingle) {
          _medicalRecords
            ..clear()
            ..add(file); // Replace with single image
        } else {
          _medicalRecords.add(file);
        }

        notifyListeners();
      }
    } catch (e) {
      debugPrint("Camera pick failed: $e");
    }
  }

  Future<void> pickFiles({bool allowSingle = false}) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowMultiple: !allowSingle,
        allowedExtensions: ['png', 'jpg', 'jpeg', 'pdf'],
      );
      if (result != null && result.files.isNotEmpty) {
        if (allowSingle) {
          _medicalRecords
            ..clear()
            ..add(result.files.first);
        } else {
          _medicalRecords.addAll(result.files);
        }

        notifyListeners();
      }
    } catch (e) {
      debugPrint("File pick failed: $e");
    }
  }

  void removeMedicalRecordAt(int index) {
    if (index >= 0 && index < _medicalRecords.length) {
      _medicalRecords.removeAt(index);
      notifyListeners();
    }
  }

  void clearAll() {
    _medicalRecords.clear();
    notifyListeners();
  }

  Future<void> submitUploadFiles({
    required BuildContext context,
    required String userId,
    required String type,
    required String orderId,
  }) async {
    _isLoading = true;
    notifyListeners();

    final Map<String, String> form = {
      'user_id': userId,
      'type': type,
      'order_id': orderId,
    };

    final String path = GwcApi.submitUploadFilesApiUrl;
    var result;

    try {
      var request = http.MultipartRequest('POST', Uri.parse(path));
      final token = NetworkService.getHeaderToken();
      final headers = {
        if (token != null) "Authorization": token,
        'Accept': 'application/json',
      };

      if (_medicalRecords.isNotEmpty) {
        for (var element in _medicalRecords) {
          request.files.add(http.MultipartFile.fromBytes(
            'files[]',
            element.bytes as List<int>,
            filename: element.name,
          ));
        }
      }

      request.headers.addAll(headers);
      request.fields.addAll(form);

      var response = await http.Response.fromStream(await request.send())
          .timeout(const Duration(seconds: 50));

      final res = jsonDecode(response.body);

      _isLoading = false;
      notifyListeners();

      if (res['status'].toString() == '200') {
        result = SubmitUploadFilesModel.fromJson(res);
        GwcApi().showSnackBar(context, result.errorMsg, isError: false);
        clearAll();
        Navigator.pop(context);
      } else if (response.statusCode == 500) {
        result = ErrorModel(status: "0", message: AppConfig.oopsMessage);
        GwcApi().showSnackBar(context, result.message ?? "Server Error", isError: true);
      } else {
        result = ErrorModel.fromJson(res);
        GwcApi().showSnackBar(context, result.message ?? "Error", isError: true);
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      GwcApi().showSnackBar(context, "Upload failed: $e", isError: true);
    }
  }

  Future<void> submitAdditionalOrderUploadFiles({
    required BuildContext context,
    required String orderId,
  }) async {
    _isLoading = true;
    notifyListeners();

    final Map<String, String> form = {
      'order_id': orderId,
    };

    final String path = GwcApi.additionalUploadImageApiUrl; // ✅ CHANGE TO YOUR ACTUAL API
    var result;

    try {
      var request = http.MultipartRequest('POST', Uri.parse(path));
      final token = NetworkService.getHeaderToken();

      final headers = {
        if (token != null) "Authorization": token,
        'Accept': 'application/json',
      };

      if (_medicalRecords.isNotEmpty) {
        for (var element in _medicalRecords) {
          request.files.add(http.MultipartFile.fromBytes(
            'package_image',
            element.bytes as List<int>,
            filename: element.name,
          ));
        }
      }

      request.headers.addAll(headers);
      request.fields.addAll(form);

      print("Body : ${request.fields}");

      var response = await http.Response.fromStream(await request.send())
          .timeout(const Duration(seconds: 50));

      final res = jsonDecode(response.body);

      _isLoading = false;
      notifyListeners();

      print("Response Status Code : ${response.statusCode}");
      print("Response Body : ${response.body}");

      if (res['status']== true) {
        result = SubmitUploadImageModel.fromJson(res);
        GwcApi().showSnackBar(context, result.message, isError: false);
        clearAll();
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const DashboardScreen(index: 1, tapIndex: 1),
          ),
        );
      } else if (response.statusCode == 500) {
        result = ErrorModel(status: "0", message: AppConfig.oopsMessage);
        GwcApi().showSnackBar(context, result.message ?? "Server Error", isError: true);
      } else {
        result = ErrorModel.fromJson(res);
        GwcApi().showSnackBar(context, result.message ?? "Error", isError: true);
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      GwcApi().showSnackBar(context, "Upload failed: $e", isError: true);
    }
  }

}