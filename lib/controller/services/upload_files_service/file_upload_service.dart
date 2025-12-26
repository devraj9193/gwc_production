import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../repository/delivery_update_repo/delivery_update_repo.dart';
import '../api_services.dart';

class FileUploadService {
  final ImagePicker _picker = ImagePicker();

  Future<List<PlatformFile>> pickFiles() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['png', 'jpg', 'jpeg', 'pdf'],
      withData: true,
    );
    return result?.files ?? [];
  }

  Future<PlatformFile?> pickFromCamera() async {
    final image = await _picker.pickImage(source: ImageSource.camera);
    if (image == null) return null;

    Uint8List bytes;
    if (kIsWeb) {
      bytes = await image.readAsBytes();
    } else {
      final file = File(image.path);
      bytes = await file.readAsBytes();
    }

    return PlatformFile(
      name: "${DateTime.now().millisecondsSinceEpoch}.jpg",
      size: bytes.length,
      bytes: bytes,
    );
  }

  Future<dynamic> uploadFiles(
      Map<String, dynamic> body,
      List<PlatformFile> files,
      ) async {
    return await deliveryUpdateRepo.submitUploadFilesRepo(body, files);
  }

  final DeliveryUpdateRepo deliveryUpdateRepo = DeliveryUpdateRepo(
    apiClient: ApiClient(
      httpClient: http.Client(),
    ),
  );
}
