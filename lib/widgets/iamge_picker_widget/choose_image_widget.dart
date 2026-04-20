import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:image_picker/image_picker.dart';

import '../../utils/constants.dart';
import '../../utils/opacity_to_alpha.dart';
import 'show_image_preview.dart';

class ChooseImageWidget extends StatefulWidget {
  final String label;
  final XFile? selectedFile;
  final VoidCallback onPick;

  const ChooseImageWidget({
    super.key,
    required this.label,
    required this.selectedFile,
    required this.onPick,
  });

  @override
  State<ChooseImageWidget> createState() => _ChooseImageWidgetState();
}

class _ChooseImageWidgetState extends State<ChooseImageWidget> {
  bool isPreviewLoading = false;

  @override
  void didUpdateWidget(covariant ChooseImageWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    /// File changed → show loader briefly
    if (widget.selectedFile != null &&
        widget.selectedFile != oldWidget.selectedFile) {
      isPreviewLoading = true;

      /// Small delay allows browser/image decoder to start
      Future.delayed(const Duration(milliseconds: 400), () {
        if (mounted) {
          setState(() => isPreviewLoading = false);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      // padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(
          color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: widget.onPick,
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 0.8.h, horizontal: 1.w),
              decoration: BoxDecoration(
                color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.2)),
                border: Border(
                  right: BorderSide(
                    color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
                    width: 1,
                  ),
                ),
              ),
              child: Text(
                "Choose File",
                style: TextStyle(
                  fontFamily: fontBook,
                  color: gBlackColor,
                  fontSize: fontSize12,
                ),
              ),
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            child: isPreviewLoading
                ? Row(
              children: [
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 8),
                Text(
                  "Loading...",
                  style: TextStyle(color: gGreyColor),
                ),
              ],
            )
                : GestureDetector(
              onTap: widget.selectedFile == null
                  ? null
                  : () =>
                      showImagePreview(context: context, file: widget.selectedFile),
              child: Text(
                widget.selectedFile?.name ?? "No file chosen",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: widget.selectedFile == null ? gGreyColor : Colors.blue,
                  decoration: widget.selectedFile == null
                      ? TextDecoration.none
                      : TextDecoration.underline,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
