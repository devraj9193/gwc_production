import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:image_picker/image_picker.dart';

import '../../utils/constants.dart';
import 'web_image.dart';

Widget _buildPreviewImage(XFile? file, String? imageUrl) {
  /// Local picked image
  if (file != null) {
    if (kIsWeb) {
      return Image.network(file.path, fit: BoxFit.contain);
    }

    return Image.file(File(file.path), fit: BoxFit.contain);
  }

  /// Network image
  if (imageUrl != null && imageUrl.isNotEmpty) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: webImage(imageUrl, fit: BoxFit.contain, borderRadius: 20),
    );
  }

  return const Icon(Icons.image_not_supported, color: Colors.white, size: 80);
}

void showImagePreview(
    {required BuildContext context,
      XFile? file,
      String? fileName,
      String? imageUrl}) {
  assert(file != null || imageUrl != null,
  'Either file or imageUrl must be provided');

  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: "Image",
    barrierColor: Colors.black.withAlpha(180),
    transitionDuration: const Duration(milliseconds: 180),
    pageBuilder: (_, __, ___) {
      final media = MediaQuery.of(context);

      return Material(
        color: Colors.black.withAlpha(180),
        child: Stack(
          children: [
            /// Tap outside
            Positioned.fill(
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const SizedBox.expand(),
              ),
            ),

            /// Image + Zoom
            Center(
              child: GestureDetector(
                onTap: () {},
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: media.size.width * .85,
                    maxHeight: media.size.height * .85,
                  ),
                  child: InteractiveViewer(
                    minScale: 1,
                    maxScale: 8,
                    boundaryMargin: const EdgeInsets.all(300),
                    child: _buildPreviewImage(file, imageUrl),
                  ),
                ),
              ),
            ),

            /// File Name
            Positioned(
              left: 25,
              top: 25,
              right: 90,
              child: Text(
                file?.name ?? fileName ?? "Image Preview",
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: fontMedium,
                  fontSize: 15.dp,
                ),
              ),
            ),

            /// Close Button
            Positioned(
              top: 20,
              right: 20,
              child: Material(
                color: Colors.black54,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.pop(context),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 2.6.h,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
    transitionBuilder: (_, animation, __, child) {
      return FadeTransition(
        opacity: animation,
        child: ScaleTransition(
            scale: Tween<double>(begin: .95, end: 1).animate(animation),
            child: child),
      );
    },
  );
}
