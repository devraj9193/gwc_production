import 'dart:async';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:image_picker/image_picker.dart';

import '../../utils/constants.dart';

class MediaPickerResult {
  final List<PlatformFile> files;
  final bool isFromCamera;

  MediaPickerResult({
    required this.files,
    required this.isFromCamera,
  });
}

class CommonMediaPicker {
  static final ImagePicker _picker = ImagePicker();

  static Future<MediaPickerResult> pickFiles({
    required BuildContext context,
    String fileType = "image",
    bool allowMultiple = false,
  }) async {
    final completer = Completer<MediaPickerResult>();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return Container(
          padding: const EdgeInsets.all(20),
          margin: EdgeInsets.only(bottom: 2.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 50,
                height: 5,
                decoration: BoxDecoration(
                  color: borderColor,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                "Choose File Source",
                style: TextStyle(
                  fontSize: fontSize13,
                  fontFamily: fontBold,
                ),
              ),
              SizedBox(height: 2.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _sourceCard(
                    context: context,
                    icon: Icons.camera_alt,
                    title: "Camera",
                    color: Colors.orange,
                    onTap: () async {
                      Navigator.pop(context);

                      final files = await _pickFromCamera(
                        allowSingle: !allowMultiple,
                      );

                      completer.complete(
                        MediaPickerResult(
                          files: files,
                          isFromCamera: true,
                        ),
                      );
                    },
                  ),
                  SizedBox(width: 3.w),
                  _sourceCard(
                    context: context,
                    icon: Icons.photo_library,
                    title: "Gallery",
                    color: Colors.blue,
                    onTap: () async {
                      Navigator.pop(context);

                      final files = await _pickFromGallery(
                        allowMultiple: allowMultiple,
                        fileType: fileType,
                      );

                      completer.complete(
                        MediaPickerResult(
                          files: files,
                          isFromCamera: false,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );

    return completer.future;
  }

  // =====================================================
  // CAMERA
  // =====================================================

  static Future<List<PlatformFile>> _pickFromCamera(
      {bool allowSingle = true}) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (image == null) return [];

      final Uint8List bytes = await image.readAsBytes();

      return [
        PlatformFile(
          name: image.name,
          bytes: bytes,
          size: bytes.length,
          path: image.path,
        ),
      ];
    } catch (e) {
      debugPrint("Camera Pick Error => $e");
      return [];
    }
  }

  // =====================================================
  // GALLERY / WEB / DESKTOP
  // =====================================================

  static Future<List<PlatformFile>> _pickFromGallery(
      {required bool allowMultiple, required String fileType}) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: allowMultiple,
        withData: true,
        type: fileType == "video" ? FileType.video : FileType.custom,
        allowedExtensions:
            fileType == "video" ? null : ['jpg', 'jpeg', 'png', 'webp'],
      );

      if (result == null) {
        return [];
      }

      return result.files;
    } catch (e) {
      debugPrint("Gallery Pick Error => $e");
      return [];
    }
  }

  // =====================================================
  // UI CARD
  // =====================================================

  static Widget _sourceCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: 1.5.h,
          horizontal: 1.5.w,
        ),
        decoration: BoxDecoration(
          color: color.withAlpha(20),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: color.withAlpha(60),
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 3.h,
              backgroundColor: color.withAlpha(40),
              child: Icon(
                icon,
                color: color,
                size: 2.5.h,
              ),
            ),
            SizedBox(width: 1.w),
            Text(
              title,
              style: TextStyle(
                fontSize: fontSize12,
                fontFamily: fontMedium,
                color: gBlackColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
