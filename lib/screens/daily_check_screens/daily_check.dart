import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../common_widget/button/button_widget.dart';
import '../../../controller/providers/daily_check_provider.dart';
import '../../../utils/common_utils.dart';
import '../../../utils/constants.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/iamge_picker_widget/common_image_picker.dart';
import '../../../widgets/iamge_picker_widget/thumbnail_view.dart';
import '../../../widgets/loading_indicator.dart';
import '../../../widgets/text_field_widgets/text_field_title.dart';
import '../../controller/model/daily_checks_models/get_daily_checks_model.dart';
import '../../widgets/common_dialog.dart';
import '../../widgets/text_field_widgets/common_drop_down.dart';
import 'widgets/hover_scale_widget.dart';

class DailyCheck extends StatefulWidget {
  const DailyCheck({super.key});

  @override
  State<DailyCheck> createState() => _DailyCheckState();
}

class _DailyCheckState extends State<DailyCheck> with TickerProviderStateMixin {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  List<String> desc = [
    "Packaging Area",
    "Dehydration Area",
    "Chakki & Mixing Area",
    "Vegetable Processing Area",
    "Pomegranate Processing Area",
    "Heat Processing Area",
    "Raw Material Storage Area",
  ];

  List<String> type = ["Opening", "Closing"];

  bool isReviewed(DailyChecks check) {
    return (check.reviewStatus ?? '').trim().toLowerCase() == 'reviewed';
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DailyCheckProvider>().fetchDailyChecks(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DailyCheckProvider>();

    final responsive = ResponsiveHelper(context);
    final isDesktop = responsive.isDesktop;

    return isDesktop
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 4,
                child: Container(
                  height: double.maxFinite,
                  padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
                  decoration: const BoxDecoration(
                    color: gWhiteColor,
                    border: Border(right: BorderSide(color: borderColor)),
                  ),
                  child: SingleChildScrollView(
                      child: _uploadSection(provider, responsive)),
                ),
              ),
              Container(width: 2, color: gBgColor),
              Expanded(
                flex: 8,
                child: provider.isLoading(DailyType.getDailyChecks)
                    ? const Center(child: LoadingIndicator())
                    : _historySection(provider, responsive),
              ),
            ],
          )
        : SingleChildScrollView(
            child: Column(
              children: [
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
                  padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
                  decoration: BoxDecoration(
                      color: gWhiteColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: borderColor)),
                  child: _uploadSection(provider, responsive),
                ),
                provider.isLoading(DailyType.getDailyChecks)
                    ? const Center(child: LoadingIndicator())
                    : _historySection(provider, responsive),
              ],
            ),
          );
  }

  Widget _uploadSection(
      DailyCheckProvider provider, ResponsiveHelper responsive) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 3.h),
          LabelWidget(
            text: "Upload Images",
            space: responsive.isDesktop ? 2 : 1,
            isRequired: true,
            child: GestureDetector(
              onTap: () {
                selectImages(provider);
              },
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.grey.shade300,
                  ),
                ),
                child: provider.selectedFiles.isEmpty
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.cloud_upload_outlined,
                            size: 10.h,
                            color: gSecondaryColor,
                          ),
                          SizedBox(height: 1.h),
                          Text(
                            "Click to Upload Images",
                            style: TextStyle(
                              fontFamily: fontBold,
                              fontSize: fontSize15,
                              color: gBlackColor,
                            ),
                          ),
                          SizedBox(height: 1.h),
                          Text(
                            "Select one or more images",
                            style: TextStyle(
                              fontFamily: fontBook,
                              fontSize: fontSize11,
                              color: newLightGreyColor,
                            ),
                          ),
                          SizedBox(height: 2.h),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.image,
                                color: gSecondaryColor,
                                size: 3.h,
                              ),
                              SizedBox(width: 0.5.w),
                              Text(
                                "${provider.selectedFiles.length} Image(s) Selected",
                                style: TextStyle(
                                  fontFamily: fontBold,
                                  fontSize: fontSize12,
                                  color: gHintTextColor,
                                ),
                              ),
                              const Spacer(),
                              TextButton.icon(
                                onPressed: () {
                                  selectImages(provider);
                                },
                                icon: Icon(
                                  Icons.add,
                                  size: 2.h,
                                ),
                                label: Text(
                                  "Add More",
                                  style: TextStyle(
                                    fontFamily: fontMedium,
                                    fontSize: fontSize10,
                                    color: gHintTextColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 15),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: provider.selectedFiles.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                            itemBuilder: (_, index) {
                              final file = provider.selectedFiles[index];

                              return Stack(
                                children: [
                                  Positioned.fill(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.memory(
                                        file.bytes!,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 5,
                                    right: 5,
                                    child: InkWell(
                                      onTap: () {
                                        provider.removeFile(index);
                                      },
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
                              );
                            },
                          ),
                        ],
                      ),
              ),
            ),
          ),
          SizedBox(height: responsive.isDesktop ? 4.h : 2.h),
          LabelWidget(
            text: "Description",
            space: responsive.isDesktop ? 2 : 1,
            isRequired: true,
            child: CommonDropdown(
              label: 'Select Description',
              fullWidth: double.maxFinite,
              isFullBorder: true,
              value: provider.selectDescription,
              priority: desc,
              validator: (v) => v == null ? "Select Description" : null,
              onChanged: (name) {
                setState(() {
                  provider.selectDescription = name ?? "";
                });
              },
            ),
          ),
          SizedBox(height: responsive.isDesktop ? 4.h : 2.h),
          LabelWidget(
            text: "Upload Type",
            space: responsive.isDesktop ? 2 : 1,
            isRequired: true,
            child: CommonDropdown(
              label: 'Select Upload Type',
              fullWidth: double.maxFinite,
              isFullBorder: true,
              value: provider.selectUploadType,
              priority: type,
              validator: (v) => v == null ? "Select Upload Type" : null,
              onChanged: (name) {
                setState(() {
                  provider.selectUploadType = name ?? "";
                });
              },
            ),
          ),
          SizedBox(height: responsive.isDesktop ? 5.h : 3.h),
          Center(
            child: ButtonWidget(
              text: "Submit",
              onPressed: provider.isLoading(DailyType.addDailyChecks)
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      if (!provider.validate(context)) return;

                      await provider.addDailyChecks(context);
                    },
              isLoading: provider.isLoading(DailyType.addDailyChecks),
              radius: 8,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> selectImages(DailyCheckProvider provider) async {
    final result = await CommonMediaPicker.pickFiles(
      context: context,
      fileType: "image",
      allowMultiple: false,
    );

    if (result.files.isNotEmpty) {
      provider.setSelectedFiles(result.files);
      provider.setImageSource(result.isFromCamera);
    }
  }

  Widget _historySection(
      DailyCheckProvider provider, ResponsiveHelper responsive) {
    final groupedData = <String, List<DailyChecks>>{};

    for (final item in provider.gatDailyChecks) {
      final date = CommonDateUtils.formatDisplayDate(item.formattedDate);

      groupedData.putIfAbsent(date, () => []);
      groupedData[date]!.add(item);
    }

    if (provider.gatDailyChecks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.assignment_outlined,
              size: 80,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              "No Daily Checks Found",
              style: TextStyle(
                fontSize: fontSize15,
                fontFamily: fontBold,
                color: gGreyColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Upload images and add a description\nto create your first daily check.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: fontSize11,
                fontFamily: fontBook,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    }
    return ListView.builder(
      itemCount: groupedData.length,
      shrinkWrap: true,
      physics: responsive.isDesktop
          ? const BouncingScrollPhysics()
          : const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
      itemBuilder: (context, index) {
        final date = groupedData.keys.elementAt(index);
        final records = groupedData[date]!;

        return dateGroupCard(date, records, responsive);
      },
    );
    // return ListView.separated(
    //   shrinkWrap: true,
    //   physics: responsive.isDesktop
    //       ? const BouncingScrollPhysics()
    //       : const NeverScrollableScrollPhysics(),
    //   itemCount: provider.gatDailyChecks.length,
    //   padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
    //   separatorBuilder: (_, __) => SizedBox(height: 3.h),
    //   itemBuilder: (_, index) {
    //     final item = provider.gatDailyChecks[index];
    //
    //     return Container(
    //       padding: const EdgeInsets.all(20),
    //       decoration: BoxDecoration(
    //         color: Colors.white,
    //         borderRadius: BorderRadius.circular(18),
    //         boxShadow: [
    //           BoxShadow(
    //             color: Colors.black.withAlpha(15),
    //             blurRadius: 12,
    //             offset: const Offset(0, 4),
    //           ),
    //         ],
    //       ),
    //       child: Column(
    //         crossAxisAlignment: CrossAxisAlignment.start,
    //         children: [
    //           /// DATE HEADER
    //           Container(
    //             padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 1.h),
    //             decoration: BoxDecoration(
    //               color: gSecondaryColor.withAlpha(05),
    //               borderRadius: BorderRadius.circular(10),
    //               border: Border.all(color: gSecondaryColor.withAlpha(20)),
    //             ),
    //             child: Row(
    //               mainAxisSize: MainAxisSize.min,
    //               children: [
    //                 Icon(
    //                   Icons.calendar_month,
    //                   color: gSecondaryColor,
    //                   size: 2.5.h,
    //                 ),
    //                 const SizedBox(width: 10),
    //                 Text(
    //                   CommonDateUtils.formatDisplayDate(item.formattedDate),
    //                   style: TextStyle(
    //                     color: gSecondaryColor,
    //                     fontFamily: fontBold,
    //                     fontSize: fontSize13,
    //                   ),
    //                 ),
    //               ],
    //             ),
    //           ),
    //
    //           SizedBox(height: 2.h),
    //
    //           /// IMAGES
    //           HoverScaleWidget(
    //             child: ThumbnailView(
    //               context: context,
    //               imageUrl: item.imageUrl,
    //               fileName:
    //                   CommonDateUtils.formatDisplayDate(item.formattedDate),
    //               width: responsive.isDesktop ? 8.w : 12.w,
    //               height: responsive.isDesktop ? 8.w : 12.w,
    //               borderRadius: responsive.isDesktop ? 16 : 8,
    //             ),
    //           ),
    //           // GridView.builder(
    //           //   shrinkWrap: true,
    //           //   physics: const NeverScrollableScrollPhysics(),
    //           //   itemCount: item.imageUrl.length,
    //           //   gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
    //           //     crossAxisCount: 5,
    //           //     crossAxisSpacing: 15,
    //           //     mainAxisSpacing: 15,
    //           //     childAspectRatio: 1,
    //           //   ),
    //           //   itemBuilder: (_, imageIndex) {
    //           //     return HoverScaleWidget(
    //           //       child: InkWell(
    //           //         onTap: () {
    //           //           showDialog(
    //           //             context: context,
    //           //             builder: (_) {
    //           //               return Dialog(
    //           //                 child: ClipRRect(
    //           //                   borderRadius: BorderRadius.circular(20),
    //           //                   child: Image.network(
    //           //                     item.images[imageIndex],
    //           //                     fit: BoxFit.contain,
    //           //                   ),
    //           //                 ),
    //           //               );
    //           //             },
    //           //           );
    //           //         },
    //           //         child: ClipRRect(
    //           //           borderRadius: BorderRadius.circular(16),
    //           //           child: Image.network(
    //           //             item.images[imageIndex],
    //           //             fit: BoxFit.cover,
    //           //           ),
    //           //         ),
    //           //       ),
    //           //     );
    //           //   },
    //           // ),
    //
    //           SizedBox(height: 2.h),
    //
    //           /// DESCRIPTION
    //           Container(
    //             width: double.infinity,
    //             padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 1.5.h),
    //             decoration: BoxDecoration(
    //               color: borderColor.withAlpha(50),
    //               borderRadius: BorderRadius.circular(8),
    //               border: Border.all(
    //                 color: borderColor,
    //               ),
    //             ),
    //             child: Row(
    //               crossAxisAlignment: CrossAxisAlignment.start,
    //               children: [
    //                 Icon(
    //                   Icons.description,
    //                   color: gSecondaryColor,
    //                   size: 2.5.h,
    //                 ),
    //                 const SizedBox(width: 10),
    //                 Expanded(
    //                   child: Text(
    //                     item.description ?? '',
    //                     style: TextStyle(
    //                       color: gGreyColor,
    //                       fontSize: fontSize10,
    //                       fontFamily: fontMedium,
    //                     ),
    //                   ),
    //                 ),
    //               ],
    //             ),
    //           ),
    //         ],
    //       ),
    //     );
    //   },
    // );
  }

  Widget dateGroupCard(
      String date,
      List<DailyChecks> records,
      ResponsiveHelper responsive,
      ) {
    // Hide reviewed records for this date.
    final pendingRecords = records
        .where((record) => !isReviewed(record))
        .toList();

    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(12),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // DATE HEADER
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 1.w,
                  vertical: 1.h,
                ),
                decoration: BoxDecoration(
                  color: gSecondaryColor.withAlpha(5),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: gSecondaryColor.withAlpha(20),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.calendar_month,
                      color: gSecondaryColor,
                      size: 2.5.h,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      date,
                      style: TextStyle(
                        color: gSecondaryColor,
                        fontFamily: fontBold,
                        fontSize: fontSize13,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              if(pendingRecords.isNotEmpty) Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 1.w,
                  vertical: 1.h,
                ),
                decoration: BoxDecoration(
                  color: kNumberCircleGreen.withAlpha(5),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: kNumberCircleGreen.withAlpha(20),
                  ),
                ),
                child: Text(
                  "${pendingRecords.length} Updates",
                  style: TextStyle(
                    color: kNumberCircleGreen,
                    fontFamily: fontMedium,
                    fontSize: fontSize09,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 2.h),

          // CONTENT
          if (pendingRecords.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 3.h),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      color: Colors.green,
                      size: 4.h,
                    ),
                    SizedBox(height: 1.h),
                    Text(
                      "All daily checks for this date have been reviewed.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.green,
                        fontFamily: fontMedium,
                        fontSize: fontSize11,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: pendingRecords.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: responsive.isDesktop ? 4 : 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.1,
              ),
              itemBuilder: (_, index) {
                final item = pendingRecords[index];
                return _imageCard(item, responsive);
              },
            ),
        ],
      ),
    );
  }

  Widget _imageCard(DailyChecks item, ResponsiveHelper responsive) {
    return HoverScaleWidget(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(14)),
                child: ThumbnailView(
                  context: context,
                  imageUrl: item.imageUrl,
                  fileName: item.description,
                  width: double.infinity,
                  height: double.infinity,
                  borderRadius: 0,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: DescriptionWidget(text: item.description ?? ""),
            ),
          ],
        ),
      ),
    );
  }
}

class DescriptionWidget extends StatelessWidget {
  final String text;

  const DescriptionWidget({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveHelper(context).isDesktop;
    return Row(
      children: [
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: fontSize10,
              fontFamily: fontMedium,
              color: gGreyColor,
            ),
          ),
        ),
        const SizedBox(width: 8),
        InkWell(
          onTap: () {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (_) => CommonDialog(
                title: "Description",
                width: isDesktop ? 30 : double.maxFinite,
                content: Padding(
                  padding: EdgeInsets.only(bottom: 3.h),
                  child: Text(
                    text,
                    style: TextStyle(
                      fontSize: fontSize11,
                      fontFamily: fontMedium,
                    ),
                  ),
                ),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(4),
            child: const Icon(
              Icons.arrow_forward_ios,
              size: 14,
              color: gSecondaryColor,
            ),
          ),
        ),
      ],
    );
  }
}
