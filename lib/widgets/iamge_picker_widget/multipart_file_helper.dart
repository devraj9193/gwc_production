import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class MultipartFileHelper {
  static Future<void> addFiles({
    required http.MultipartRequest request,
    required String fieldName,
    List<PlatformFile>? files,
  }) async {
    debugPrint("📂 FILES RECEIVED: ${files?.length ?? 0}");

    if (files == null || files.isEmpty) return;

    for (final file in files) {
      try {
        debugPrint("📄 FILE NAME: ${file.name}");

        if (kIsWeb) {
          if (file.bytes != null) {
            request.files.add(
              http.MultipartFile.fromBytes(
                fieldName,
                file.bytes!,
                filename: file.name,
              ),
            );
            debugPrint("✅ FILE ADDED (WEB): ${file.name}");
          } else {
            debugPrint("❌ FILE BYTES NULL: ${file.name}");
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
            debugPrint("✅ FILE ADDED (MOBILE): ${file.name}");
          } else {
            debugPrint("❌ FILE PATH NULL: ${file.name}");
          }
        }
      } catch (e) {
        debugPrint("❌ FILE UPLOAD ERROR (${file.name}): $e");
      }
    }

    debugPrint("🚀 TOTAL FILES ADDED: ${request.files.length}");
  }

  static Future<void> addSingleFile({
    required http.MultipartRequest request,
    required String fieldName,
    PlatformFile? file,
  }) async {
    if (file == null) return;

    await addFiles(
      request: request,
      fieldName: fieldName,
      files: [file],
    );
  }
}