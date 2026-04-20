import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class CommonImagePicker {
  static final ImagePicker _picker = ImagePicker();

  /// Picks a SINGLE image (camera or gallery)
  static Future<XFile?> pickSingleImage({
    required BuildContext context,
  }) async {
    final ImageSource? source = await showDialog<ImageSource>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Select Image Source'),
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.photo_camera),
            label: const Text('Camera'),
            onPressed: () => Navigator.pop(context, ImageSource.camera),
          ),
          TextButton.icon(
            icon: const Icon(Icons.photo_library),
            label: const Text('Gallery'),
            onPressed: () => Navigator.pop(context, ImageSource.gallery),
          ),
        ],
      ),
    );

    if (source == null) return null;

    try {
      // 📌 Flutter Web → camera not supported
      if (kIsWeb) {
        return await _picker.pickImage(
          source: ImageSource.gallery,
          imageQuality: 80,
        );
      }

      return await _picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1000,
        maxHeight: 1000,
      );
    } catch (e) {
      debugPrint('Image pick error: $e');
      return null;
    }
  }
}
