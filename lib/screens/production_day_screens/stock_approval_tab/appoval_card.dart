import 'dart:async';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../controller/model/low_stock_models/get_req_items_model.dart';
import '../../../../utils/constants.dart';
import '../../../../widgets/list_widgets/common_rich_label.dart';
import '../../../utils/shipping_member_storage.dart';
import '../../../widgets/action_buttons/icon_button.dart';
import '../../../widgets/common_card.dart';
import '../../../widgets/iamge_picker_widget/common_image_picker.dart';
import '../../../widgets/iamge_picker_widget/thumbnail_view.dart';
import 'approve_reject_dialog.dart';

class ApprovalCard extends StatefulWidget {
  final Items reqItems;
  final String reqId;
  final String tabStatus;

  const ApprovalCard({
    super.key,
    required this.reqItems,
    required this.reqId,
    required this.tabStatus,
  });

  @override
  State<ApprovalCard> createState() => _ApprovalCardState();
}

class _ApprovalCardState extends State<ApprovalCard> {
  @override
  Widget build(BuildContext context) {
    final item = widget.reqItems;
    final hideButtons = ShippingMemberStorage.hideApprovalButtons;

    final showReject = widget.tabStatus == "pending" ||
        widget.tabStatus == "receiver_accepted";

    final showApprove = widget.tabStatus == "pending" ||
        widget.tabStatus == "receiver_rejected";

    final hideBothButtons = widget.tabStatus == "manager_received" ||
        widget.tabStatus == "manager_rejected";

    return CommonCard(
      margin: EdgeInsets.only(bottom: 2.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ThumbnailView(
            context: context,
            imageUrl: item.mealItemPhoto,
            fileName: item.mealItemName,
            width: 30,
            height: 30,
          ),
          SizedBox(width: 0.6.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.mealItemName ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: fontMedium,
                    fontSize: fontSize11,
                  ),
                ),
                Row(
                  children: [
                    CommonRichText.labelValue(
                      label: "Reqd Qty",
                      value: "${item.quantity}${item.unit}",
                      fontSize: 9,
                    ),
                    Text("  |  "),
                    CommonRichText.labelValue(
                      label: "Output Qty",
                      value: "${item.outputQty}${item.unit}",
                      fontSize: 9,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Row(
            children: [
              if ((item.itemImages?.isNotEmpty ?? false))
                IconButtonWidget(
                  msg: "Images",
                  icon: Icons.image,
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (_) =>
                          ItemImagesDialog(images: item.itemImages!),
                    );
                  },
                ),
              SizedBox(width: 1.w),
              if (!hideButtons && !hideBothButtons)
                Row(
                  children: [
                    if (showReject)
                      IconButtonWidget(
                        msg: "Reject",
                        icon: Icons.close,
                        onTap: () async {
                          final file =
                              await CommonFilePickerHelper.pickSingleImage(
                                  context);
                          if (file == null) return;
                          if (!context.mounted) return;

                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (_) => ApprovalActionDialog(
                              items: item,
                              reqId: widget.reqId,
                              isReject: true,
                              selectedFile: file,
                            ),
                          );
                        },
                      ),
                    if (showReject && showApprove) SizedBox(width: 1.w),
                    if (showApprove)
                      IconButtonWidget(
                        msg: "Approve",
                        icon: Icons.check,
                        onTap: () async {
                          final file =
                              await CommonFilePickerHelper.pickSingleImage(
                                  context);
                          if (file == null) return;
                          if (!context.mounted) return;

                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (_) => ApprovalActionDialog(
                              items: item,
                              reqId: widget.reqId,
                              isReject: false,
                              selectedFile: file,
                            ),
                          );
                        },
                      ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class ItemImagesDialog extends StatefulWidget {
  final List<String> images;

  const ItemImagesDialog({super.key, required this.images});

  @override
  State<ItemImagesDialog> createState() => _ItemImagesDialogState();
}

class _ItemImagesDialogState extends State<ItemImagesDialog> {
  final PageController _controller = PageController();
  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: SizedBox(
        width: 600,
        height: 450,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Text(
                    "Item Images",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: widget.images.length,
                onPageChanged: (index) {
                  setState(() {
                    currentIndex = index;
                  });
                },
                itemBuilder: (_, index) {
                  return InteractiveViewer(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: ThumbnailView(
                        context: context,
                        imageUrl: widget.images[index],
                      ),
                    ),
                  );
                },
              ),
            ),
            if (widget.images.length > 1)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    widget.images.length,
                    (index) => Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: currentIndex == index ? 12 : 8,
                      height: currentIndex == index ? 12 : 8,
                      decoration: BoxDecoration(
                        color: currentIndex == index
                            ? gSecondaryColor
                            : Colors.grey.shade400,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class CommonFilePickerHelper {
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

  static Future<PlatformFile?> pickSingleImage(BuildContext context) async {
    final result = await pickFiles(
      context: context,
      fileType: "image",
      allowMultiple: false,
    );

    if (result.files.isEmpty) return null;
    return result.files.first;
  }

  static Future<List<PlatformFile>> _pickFromCamera({
    bool allowSingle = true,
  }) async {
    final XFile? image = await ImagePicker().pickImage(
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
  }

  static Future<List<PlatformFile>> _pickFromGallery({
    required bool allowMultiple,
    required String fileType,
  }) async {
    FileType pickerType = FileType.custom;
    List<String> extensions = ['jpg', 'jpeg', 'png', 'webp'];

    final result = await FilePicker.platform.pickFiles(
      allowMultiple: allowMultiple,
      withData: true,
      type: pickerType,
      allowedExtensions: extensions,
    );

    return result?.files ?? [];
  }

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
        padding: EdgeInsets.symmetric(vertical: 1.5.h, horizontal: 1.5.w),
        decoration: BoxDecoration(
          color: color.withAlpha(20),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withAlpha(60)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 3.h,
              backgroundColor: color.withAlpha(40),
              child: Icon(icon, color: color, size: 2.5.h),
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
