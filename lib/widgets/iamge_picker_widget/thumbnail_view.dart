import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'show_image_preview.dart';
import 'web_image.dart';

class ThumbnailView extends StatelessWidget {
  final BuildContext context;
  final String? imageUrl;
  final String? fileName;
  final XFile? file;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius borderRadius;

  const ThumbnailView({
    super.key,
    required this.context,
    this.imageUrl,
    this.fileName,
    this.file,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius = const BorderRadius.all(Radius.circular(6)),
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _openPreview,
        child: _buildImage(),
      ),
    );
  }

  void _openPreview() {
    showImagePreview(
      context: context,
      fileName: fileName,
      imageUrl: imageUrl,
      file: file,
    );
  }

  Widget _buildImage() {
    /// ✅ 1. FILE (picked image)
    if (file != null) {
      if (kIsWeb) {
        return Image.network(
          file!.path,
          width: width,
          height: height,
          fit: fit,
        );
      }
      return Image.file(
        File(file!.path),
        width: width,
        height: height,
        fit: fit,
      );
    }

    /// ✅ 2. NETWORK IMAGE (using webImage)
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return webImage(
        imageUrl!,
        width: width,
        height: height,
        fit: fit,
        onTap: _openPreview,
      );
    }

    /// ✅ 3. FALLBACK
    return _errorImage();
  }

  Widget _errorImage() {
    return Container(
      width: width,
      height: height,
      color: Colors.grey.shade200,
      alignment: Alignment.center,
      child: const Icon(
        Icons.image_not_supported,
        color: Colors.grey,
      ),
    );
  }
}
