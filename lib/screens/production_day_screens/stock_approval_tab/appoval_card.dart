import 'dart:async';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../controller/model/low_stock_models/get_req_items_model.dart';
import '../../../../utils/constants.dart';
import '../../../../widgets/list_widgets/common_rich_label.dart';
import '../../../utils/responsive_helper.dart';
import '../../../utils/shipping_member_storage.dart';
import '../../../widgets/action_buttons/icon_button.dart';
import '../../../widgets/common_card.dart';
import '../../../widgets/iamge_picker_widget/common_image_picker.dart';
import '../../../widgets/iamge_picker_widget/thumbnail_view.dart';
import 'approve_reject_dialog.dart';
import 'manager_approve_dialog.dart';
import 'receiver_approve_dialog.dart';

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
  // List<String> _getImages(Items item) {
  //   final status = widget.tabStatus.toLowerCase().trim();
  //
  //   String? statusImage;
  //
  //   if (status == 'receiver_accepted' || status == 'receiver_rejected') {
  //     statusImage = item.receiverImage;
  //   } else if (status == 'manager_received' || status == 'manager_rejected') {
  //     statusImage = item.managerImage;
  //   }
  //
  //   // Use the status-specific image first.
  //   if (statusImage != null && statusImage.trim().isNotEmpty) {
  //     return [statusImage.trim()];
  //   }
  //
  //   // Fall back to itemImages if the relevant image is empty.
  //   return (item.itemImages ?? [])
  //       .where((image) => image.trim().isNotEmpty)
  //       .map((image) => image.trim())
  //       .toList();
  // }

  bool _hasImage(String? image) {
    return image != "null" && image!.trim().isNotEmpty;
  }

  bool _hasItemImages(Items item) {
    return (item.itemImages ?? []).any(
      (image) => image.trim().isNotEmpty,
    );
  }

  void _openImages({
    required String title,
    required List<String> images,
  }) {
    showDialog(
      context: context,
      builder: (_) => ItemImagesDialog(images: images),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveHelper(context).isDesktop;

    final item = widget.reqItems;

    // final images = _getImages(item);

    final roleId = ShippingMemberStorage.doctorAdminValue;
    final status = widget.tabStatus.toLowerCase().trim();

    final quantityValues = <Map<String, String>>[];

    void addQuantity(String label, String? value) {
      final qty = value?.trim() ?? '';

      if (qty.isEmpty ||
          qty.toLowerCase() == 'null' ||
          (double.tryParse(qty) ?? 0) <= 0) {
        return;
      }

      quantityValues.add({
        'label': label,
        'value': '$qty${item.unit ?? ''}',
      });
    }

    addQuantity('Reqd Qty', item.quantity);
    addQuantity('Output Qty', item.outputQty);
    addQuantity('Receiver Qty', item.receiverOutputQty);
    addQuantity('Stock at Requirement', item.stockAtRequirement);

    final outputQty = item.outputQty?.toString().trim() ?? '';

    final outputQtyValue = double.tryParse(outputQty);

    final bool hasValidOutputQty =
        outputQty.isNotEmpty && outputQtyValue != null && outputQtyValue > 0;

    final bool showButtons = hasValidOutputQty &&
        (
            // Receiver login (role 5)
            (roleId == 5 && status == 'pending') ||

                // Manager login (roles 1, 2 and 3)
                ((roleId == 1 || roleId == 2 || roleId == 3) &&
                    (status == 'receiver_rejected' ||
                        status == 'receiver_accepted')));

    // final bool showReject = status == 'pending' ||
    //     (showOnlyFirstThreeTabs && status == 'receiver_accepted');
    //
    // final bool showApprove = status == 'pending' ||
    //     (showOnlyFirstThreeTabs && status == 'receiver_rejected');
    //
    // final hideBothButtons = widget.tabStatus == "manager_received" ||
    //     widget.tabStatus == "manager_rejected";

    final actionButtons = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Item Images button
        if (_hasItemImages(item))
          IconButtonWidget(
            msg: "Item Images",
            icon: Icons.image_outlined,
            onTap: () {
              final images = (item.itemImages ?? [])
                  .where((image) => image.trim().isNotEmpty)
                  .map((image) => image.trim())
                  .toList();

              _openImages(
                title: "Item Images",
                images: images,
              );
            },
          ),

        // Receiver Image
        if (_hasImage(item.receiverImage)) ...[
          SizedBox(width: 1.w),
          IconButtonWidget(
            msg: "Receiver Image",
            icon: Icons.person_outline,
            onTap: () {
              _openImages(
                title: "Receiver Image",
                images: [item.receiverImage!.trim()],
              );
            },
          ),
        ],

        // Manager Image
        if (_hasImage(item.managerImage)) ...[
          SizedBox(width: 1.w),
          IconButtonWidget(
            msg: "Manager Image",
            icon: Icons.manage_accounts_outlined,
            onTap: () {
              _openImages(
                title: "Manager Image",
                images: [item.managerImage!.trim()],
              );
            },
          ),
        ],

        // Reject and Approve
        if (showButtons) ...[
          SizedBox(width: 1.w),

          IconButtonWidget(
            msg: "Reject",
            icon: Icons.close,
            onTap: () async {
              final files = await ImagePicker().pickImage(
                source: ImageSource.camera,
                imageQuality: 85,
              );

              if (files == null || !context.mounted) return;

              final bytes = await files.readAsBytes();

              final file = PlatformFile(
                name: files.name,
                bytes: bytes,
                size: bytes.length,
                path: files.path,
              );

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

          SizedBox(width: 1.w),

          IconButtonWidget(
            msg: "Approve",
            icon: Icons.check,
            onTap: () {
              final roleId = ShippingMemberStorage.doctorAdminValue;

              if (roleId == 1 || roleId == 2 || roleId == 3) {
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (_) => ManagerApproveDialog(
                    items: item,
                    reqId: widget.reqId,
                  ),
                );
                return;
              }

              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (_) => ReceiverApproveDialog(
                  items: item,
                  requirementId: widget.reqId,
                ),
              );
            },
          ),
        ],
      ],
    );

    return CommonCard(
      margin: EdgeInsets.only(bottom: 2.h),
      child: isDesktop

      /// DESKTOP - EXISTING HORIZONTAL LAYOUT
          ? Row(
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
            child: _itemDetails(item, quantityValues),
          ),

          actionButtons,
        ],
      )

      /// MOBILE - BUTTONS AT BOTTOM RIGHT
          : Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ThumbnailView(
                context: context,
                imageUrl: item.mealItemPhoto,
                fileName: item.mealItemName,
                width: 30,
                height: 30,
              ),

              SizedBox(width: 2.w),

              Expanded(
                child: _itemDetails(item, quantityValues),
              ),
            ],
          ),

          SizedBox(height: 1.h),

          Align(
            alignment: Alignment.centerRight,
            child: actionButtons,
          ),
        ],
      ),
    );
  }

  Widget _itemDetails(
      Items item,
      List<Map<String, String>> quantityValues,
      ) {
    return Column(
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

        if (quantityValues.isNotEmpty) ...[
          Wrap(
            spacing: 6,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (int i = 0; i < quantityValues.length; i++) ...[
                if (i > 0) const Text(' | '),
                CommonRichText.labelValue(
                  label: quantityValues[i]['label']!,
                  value: quantityValues[i]['value']!,
                  fontSize: 9,
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class ItemImagesDialog extends StatefulWidget {
  final List<String> images;

  const ItemImagesDialog({
    super.key,
    required this.images,
  });

  @override
  State<ItemImagesDialog> createState() => _ItemImagesDialogState();
}

class _ItemImagesDialogState extends State<ItemImagesDialog> {
  final PageController _controller = PageController();
  int currentIndex = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final isDesktop = screenSize.width >= 700;

    return Dialog(
      insetPadding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 30 : 8,
        vertical: isDesktop ? 20 : 8,
      ),
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: isDesktop ? 1200 : screenSize.width,
        height: screenSize.height * 0.94,
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 8,
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.image_outlined,
                    color: Colors.blue,
                    size: 26,
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Item Images',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  if (widget.images.length > 1)
                    Text(
                      '${currentIndex + 1} / ${widget.images.length}',
                      style: const TextStyle(
                        fontSize: 15,
                        color: Colors.grey,
                      ),
                    ),
                  const SizedBox(width: 12),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, size: 28),
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            // Large image viewer
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PageView.builder(
                    controller: _controller,
                    itemCount: widget.images.length,
                    onPageChanged: (index) {
                      setState(() => currentIndex = index);
                    },
                    itemBuilder: (context, index) {
                      return InteractiveViewer(
                        minScale: 0.5,
                        maxScale: 5,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: ThumbnailView(
                            context: context,
                            imageUrl: widget.images[index],
                            fit: BoxFit.contain,
                          ),
                        ),
                      );
                    },
                  ),

                  // Previous image
                  if (widget.images.length > 1)
                    Positioned(
                      left: 12,
                      child: _navigationButton(
                        icon: Icons.chevron_left,
                        onTap: () {
                          if (currentIndex > 0) {
                            _controller.previousPage(
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.easeInOut,
                            );
                          }
                        },
                      ),
                    ),

                  // Next image
                  if (widget.images.length > 1)
                    Positioned(
                      right: 12,
                      child: _navigationButton(
                        icon: Icons.chevron_right,
                        onTap: () {
                          if (currentIndex < widget.images.length - 1) {
                            _controller.nextPage(
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.easeInOut,
                            );
                          }
                        },
                      ),
                    ),
                ],
              ),
            ),

            // Image indicators
            if (widget.images.length > 1)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  children: List.generate(
                    widget.images.length,
                    (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: currentIndex == index ? 22 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: currentIndex == index
                            ? gSecondaryColor
                            : Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(10),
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

  Widget _navigationButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.black.withValues(alpha: 0.55),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 46,
          height: 46,
          child: Icon(
            icon,
            color: Colors.white,
            size: 32,
          ),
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
