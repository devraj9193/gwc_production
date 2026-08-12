import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/widgets/common_card.dart';
import 'package:provider/provider.dart';

import '../../../common_widget/button/button_widget.dart';
import '../../../controller/model/custom_orders_temp_models/get_custom_orders_temp_model.dart';
import '../../../controller/providers/custom_order_temp_providers.dart';
import '../../../utils/constants.dart';
import '../../../utils/navigation_helper.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/app_bar_widgets/common_app_bar_widget.dart';
import '../../../widgets/iamge_picker_widget/common_image_picker.dart';
import '../../../widgets/iamge_picker_widget/thumbnail_view.dart';
import '../../../widgets/loading_indicator.dart';
import '../../daily_check_screens/widgets/hover_scale_widget.dart';

class UploadPackagePhoto extends StatefulWidget {
  final CustomOrdersTempList order;
  final String? tapIndex;

  const UploadPackagePhoto({super.key, required this.order, this.tapIndex});

  @override
  State<UploadPackagePhoto> createState() => _UploadPackagePhotoState();
}

class _UploadPackagePhotoState extends State<UploadPackagePhoto> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<CustomOrderTempProviders>();
      await provider.fetchUploadedPhotos(context, widget.order.id.toString());
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CustomOrderTempProviders>();

    final isDesktop = ResponsiveHelper(context).isDesktop;

    return Scaffold(
      appBar: CommonAppBarWidget(
        showTitleText: true,
        title: widget.order.name,
        onBackTap: () {
          NavigationHelper.pop(context);
        },
      ),
      body: provider.isLoading(LoadingType.getUploadedPhotos)
          ? const Center(child: LoadingIndicator())
          : provider.getUploadedPhotos.isNotEmpty
              ? SingleChildScrollView(
                  key: const ValueKey("history"),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1200),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 2.w, vertical: 2.h),
                        child: _historySection(provider, isDesktop),
                      ),
                    ),
                  ),
                )
              : _uploadSection(provider, isDesktop),
      // isDesktop
      //         ? Row(
      //             crossAxisAlignment: CrossAxisAlignment.start,
      //             children: [
      //               Expanded(
      //                 flex: 4,
      //                 child: Container(
      //                   height: double.maxFinite,
      //                   padding: EdgeInsets.symmetric(
      //                       horizontal: 2.w, vertical: 2.h),
      //                   decoration: const BoxDecoration(
      //                     color: gWhiteColor,
      //                     border: Border(right: BorderSide(color: borderColor)),
      //                   ),
      //                   child: SingleChildScrollView(
      //                       child: _uploadSection(provider, responsive)),
      //                 ),
      //               ),
      //               Container(width: 2, color: gBgColor),
      //               Expanded(
      //                 flex: 8,
      //                 child: _historySection(provider, responsive),
      //               ),
      //             ],
      //           )
      //         : SingleChildScrollView(
      //             child: Column(
      //               children: [
      //                 Container(
      //                   margin: EdgeInsets.symmetric(
      //                       horizontal: 3.w, vertical: 2.h),
      //                   padding: EdgeInsets.symmetric(
      //                       horizontal: 3.w, vertical: 2.h),
      //                   decoration: BoxDecoration(
      //                       color: gWhiteColor,
      //                       borderRadius: BorderRadius.circular(12),
      //                       border: Border.all(color: borderColor)),
      //                   child: _uploadSection(provider, responsive),
      //                 ),
      //                 _historySection(provider, responsive),
      //               ],
      //             ),
      //           ),
    );
  }

  Widget _uploadSection(CustomOrderTempProviders provider, bool isDesktop) {
    final hasFiles = provider.selectedFiles.isNotEmpty;

    return Padding(
      padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 15.w : 3.w, vertical: 2.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => selectImages(provider),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.2.h),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: gSecondaryColor.withAlpha(25),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.cloud_upload_outlined,
                      size: 28,
                      color: gSecondaryColor,
                    ),
                  ),
                  SizedBox(width: 1.2.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Click to Upload Images",
                          style: TextStyle(
                            fontFamily: fontBold,
                            fontSize: fontSize15,
                            color: gBlackColor,
                          ),
                        ),
                        SizedBox(height: .6.h),
                        Text(
                          hasFiles
                              ? "${provider.selectedFiles.length} image(s) selected. Tap to add more."
                              : "Select one or more images",
                          style: TextStyle(
                            fontFamily: fontBook,
                            fontSize: fontSize11,
                            color: newLightGreyColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.add_circle_outline, color: gSecondaryColor),
                ],
              ),
            ),
          ),
          if (hasFiles) ...[
            SizedBox(height: 2.h),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(1.5.w),
                decoration: BoxDecoration(
                  color: gWhiteColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(8),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.image, color: gSecondaryColor, size: 3.h),
                        SizedBox(width: 1.w),
                        Text(
                          "${provider.selectedFiles.length} Selected",
                          style: TextStyle(
                            fontFamily: fontBold,
                            fontSize: fontSize12,
                            color: gHintTextColor,
                          ),
                        ),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: () => selectImages(provider),
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text("Add More"),
                        ),
                      ],
                    ),
                    SizedBox(height: 1.h),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: isDesktop ? 42.h : 32.h,
                      ),
                      child: Scrollbar(
                        child: GridView.builder(
                          shrinkWrap: true,
                          physics: const BouncingScrollPhysics(),
                          itemCount: provider.selectedFiles.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: isDesktop ? 6 : 3,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            childAspectRatio: 1,
                          ),
                          itemBuilder: (_, index) {
                            final file = provider.selectedFiles[index];

                            return CommonCard(
                              padding: EdgeInsets.zero,
                              margin: EdgeInsets.zero,
                              child: Stack(
                                children: [
                                  Positioned.fill(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: file.bytes != null
                                          ? Image.memory(
                                              file.bytes!,
                                              fit: BoxFit.cover,
                                            )
                                          : Container(
                                              color: Colors.grey.shade200,
                                              child: const Icon(
                                                Icons.image_not_supported,
                                              ),
                                            ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 6,
                                    right: 6,
                                    child: InkWell(
                                      onTap: () => provider.removeFile(index),
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: const BoxDecoration(
                                          color: Colors.red,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.close,
                                          color: Colors.white,
                                          size: 16,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 2.h),
            Center(
              child: ButtonWidget(
                text: "Submit",
                onPressed: provider.isLoading(LoadingType.addUploadPhotos)
                    ? null
                    : () async {
                        if (!provider.validate(context)) return;
                        await provider.addUploadPhotos(
                          context,
                          widget.order.id.toString(),
                        );
                      },
                isLoading: provider.isLoading(LoadingType.addUploadPhotos),
                radius: 8,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> selectImages(CustomOrderTempProviders provider) async {
    final result = await CommonMediaPicker.pickFiles(
      context: context,
      fileType: "image",
      allowMultiple: true,
    );

    if (result.files.isEmpty) return;

    final existingNames = provider.selectedFiles.map((e) => e.name).toSet();
    final newFiles = <PlatformFile>[];
    int duplicateCount = 0;

    for (final file in result.files) {
      if (existingNames.contains(file.name)) {
        duplicateCount++;
      } else {
        newFiles.add(file);
        existingNames.add(file.name);
      }
    }

    if (newFiles.isNotEmpty) {
      provider.setSelectedFiles([...provider.selectedFiles, ...newFiles]);
    }

    if (duplicateCount > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("$duplicateCount already selected file(s) ignored"),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  Widget _historySection(CustomOrderTempProviders provider, bool isDesktop) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 15.w : 3.w, vertical: 2.h),
      itemCount: provider.getUploadedPhotos.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isDesktop ? 6 : 3,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1,
      ),
      itemBuilder: (_, index) {
        final item = provider.getUploadedPhotos[index];
        return HoverScaleWidget(
          child: CommonCard(
            padding: EdgeInsets.zero,
            margin: EdgeInsets.zero,
            borderRadius: 14,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: ThumbnailView(
                context: context,
                imageUrl: item.imageUrl,
                width: double.infinity,
                height: double.infinity,
                borderRadius: 0,
              ),
            ),
          ),
        );
      },
    );
  }
}
