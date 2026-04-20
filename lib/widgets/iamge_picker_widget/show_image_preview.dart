import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_network/image_network.dart';

import '../../utils/constants.dart';

/// Build image widget for preview (auto-size on web)
Widget _buildPreviewImage(XFile? file, String? imageUrl,
    {double? maxWidth, double? maxHeight}) {
  /// 1. File picked image
  if (file != null) {
    if (kIsWeb) {
      return Image.network(
        file.path,
        fit: BoxFit.contain,
      );
    }
    return Image.file(
      File(file.path),
      fit: BoxFit.contain,
    );
  }

  /// 2. Network image
  if (imageUrl != null && imageUrl.isNotEmpty) {
    return ImageNetwork(
      image: imageUrl,
      width: maxWidth ?? 500,
      height: maxHeight ?? 500,
      fitWeb: BoxFitWeb.contain,
      fitAndroidIos: BoxFit.contain,
      onLoading: SizedBox(),
      onError: Container(
        color: Colors.grey.shade200,
        alignment: Alignment.center,
        child: const Icon(Icons.image_not_supported, color: Colors.grey),
      ),
    );
  }

  /// 3. Fallback
  return Container(
    color: Colors.grey.shade200,
    alignment: Alignment.center,
    child: const Icon(Icons.image_not_supported, color: Colors.grey),
  );
}

/// Show image in a popup dialog (auto-size on web)
void showImagePreview({
  required BuildContext context,
  XFile? file,
  String? fileName,
  String? imageUrl,
  double? maxWidth, // max popup width
  double? maxHeight, // max popup height
}) {
  assert(file != null || imageUrl != null,
      'Either file or imageUrl must be provided');

  showDialog(
    context: context,
    builder: (_) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      insetPadding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.only(left: 2.w, right: 2.w, top: 2.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      file?.name ?? fileName ?? 'Image Preview',
                      style: TextStyle(
                        fontFamily: fontMedium,
                        fontSize: fontSize15,
                        color: gBlackColor,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Center(
                child: _buildPreviewImage(
                  file,
                  imageUrl,
                  maxWidth: maxWidth ?? 500,
                  maxHeight: maxHeight ?? 500,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
