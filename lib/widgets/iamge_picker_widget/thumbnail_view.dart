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
  final VoidCallback? onTap;
  final double borderRadius;
  final bool isHovered;
  final bool enablePreview;

  const ThumbnailView({
    super.key,
    required this.context,
    this.imageUrl,
    this.fileName,
    this.file,
    this.width,
    this.height,
    this.onTap,
    this.enablePreview = true,
    this.fit = BoxFit.cover,
    this.borderRadius = 6,
    this.isHovered = false,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.all(Radius.circular(borderRadius)),
      child: _buildImage(),
    );
  }

  void _openPreview() {
    debugPrint("ThumbnailView _openPreview");
    showImagePreview(context: context, imageUrl: imageUrl);
  }

  Widget _buildImage() {
    final VoidCallback? previewCallback =
    enablePreview ? (onTap ?? _openPreview) : onTap;

    /// FILE
    if (file != null) {
      final image = kIsWeb
          ? Image.network(
        file!.path,
        width: width,
        height: height,
        fit: fit,
      )
          : Image.file(
        File(file!.path),
        width: width,
        height: height,
        fit: fit,
      );

      if (previewCallback == null) return image;

      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: previewCallback,
        child: image,
      );
    }

    /// NETWORK
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      Widget image = Stack(
        children: [
          webImage(
            imageUrl!,
            width: width,
            height: height,
            fit: fit,
            borderRadius: borderRadius,
            isHovered: isHovered,
          ),
          Positioned.fill(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                splashColor: Colors.transparent,
                hoverColor: Colors.transparent,
                highlightColor: Colors.transparent,
                onTap: previewCallback,
              ),
            ),
          ),
        ],
      );

      if (previewCallback == null) return image;

      return image;
    }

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
