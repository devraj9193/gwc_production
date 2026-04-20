import 'package:gwc_shipping_web/common_widget/action_widgets/upload_screens/widgets/file_upload_box.dart';
import 'package:gwc_shipping_web/common_widget/action_widgets/upload_screens/widgets/upload_status_selector.dart';
import 'package:gwc_shipping_web/common_widget/button/button_widget.dart';
import 'package:flutter/material.dart';

import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/utils/app_config.dart';
import 'package:gwc_shipping_web/utils/constants.dart';
import 'package:gwc_shipping_web/utils/responsive_helper.dart';
import 'package:gwc_shipping_web/widgets/loading_indicator.dart';
import 'package:image_network/image_network.dart';
import 'package:provider/provider.dart';

import '../../../controller/model/upload_files_model/get_uploaded_files_model.dart';
import '../../../controller/providers/order_lists_provider.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/navigation_helper.dart';
import '../../../widgets/iamge_picker_widget/thumbnail_view.dart';
import '../../../widgets/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

import 'widgets/selected_files_list.dart';

class UploadScreen extends StatefulWidget {
  final String? userName;
  final String? orderId;
  final String? address;
  final String? addressNo;
  final String? userId;
  final bool fromAdditionalOrder;
  final String? additionalImage;

  const UploadScreen({
    Key? key,
    this.userName,
    this.orderId,
    this.address,
    this.addressNo,
    this.userId,
    this.fromAdditionalOrder = false,
    this.additionalImage,
  }) : super(key: key);

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {

  @override
  void initState() {
    super.initState();
    debugPrint("User Id : ${widget.userId}");
    Future.microtask(() {
      Provider.of<OrderListsProvider>(context, listen: false)
          .getOrderFiles(widget.userId.toString());
    });
  }

  headerWidget() {
    return buildAppBar(() {
      NavigationHelper.goBack(
        context,
        fallback: '/shipping-details',
      );
    },
        showChild: true,
        showLogo: false,
        child: SelectableText(
          "Upload File",
          style: TextStyle(
            fontFamily: fontMedium,
            fontSize: 15.dp,
            color: gBlackColor,
          ),
        ));
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    final provider = Provider.of<OrderListsProvider>(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: responsive.isDesktop
                        ? Row(
                            children: [
                              Expanded(
                                  child: leftSideWidget(provider, responsive)),
                              Expanded(
                                  child: rightSideWidget(provider, responsive)),
                            ],
                          )
                        : Padding(
                            padding: EdgeInsets.only(
                                top: 2.h, left: 3.w, right: 3.w),
                            child: Column(
                              children: [
                                headerWidget(),
                                Expanded(
                                  child: SingleChildScrollView(
                                    child: Column(
                                      children: [
                                        SizedBox(height: 2.h),
                                        fileSelectionWidget(
                                            provider, responsive),
                                        Padding(
                                          padding: EdgeInsets.only(
                                              top: 1.h, bottom: 4.h),
                                          child: Align(
                                            alignment: Alignment.topLeft,
                                            child: SelectableText(
                                                "Previously Uploaded:",
                                                style: ProfileScreenText()
                                                    .headingText()),
                                          ),
                                        ),
                                        provider.isLoading(LoadingType.orderedGetUpload)
                                            ? const Center(child: LoadingIndicator())
                                            : uploadSectionWidget(provider, responsive),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget leftSideWidget(
      OrderListsProvider provider, ResponsiveHelper responsive) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 2.h, horizontal: 2.w),
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        children: [
          headerWidget(),
          SizedBox(height: 2.h),
          Expanded(
            child: SingleChildScrollView(
                child: fileSelectionWidget(provider, responsive)),
          ),
        ],
      ),
    );
  }

  fileSelectionWidget(
      OrderListsProvider provider, ResponsiveHelper responsive) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FileUploadBox(onTap: () => showChooserSheet(provider)),
        SizedBox(height: 2.h),
        if (!widget.fromAdditionalOrder)
          UploadStatusSelector(
            statuses: const ['Before', 'After'],
            selectedStatus: provider.selectedStatus,
            onStatusSelected: (value) => provider.setSelectedStatus(value),
          ),
        if (provider.medicalRecords.isNotEmpty) ...[
          SizedBox(height: 2.h),
          SelectedFilesList(provider: provider),
          SizedBox(height: 2.h),
          Center(
            child: IntrinsicWidth(
              child: ButtonWidget(
                text: "Submit",
                onPressed: provider.isLoading(LoadingType.orderedSubmitUpload)
                    ? () {}
                    : () {
                        if (widget.fromAdditionalOrder) {
                          provider.submitUploadFiles(
                            context: context,
                            userId: widget.userId ?? '',
                            type: provider.selectedStatus.toLowerCase(),
                            orderId: widget.userId ?? '',
                            fromAdditional: true,
                          );
                        } else {
                          if (provider.selectedStatus.isNotEmpty) {
                            provider.submitUploadFiles(
                              context: context,
                              userId: widget.userId ?? '',
                              type: provider.selectedStatus.toLowerCase(),
                              orderId: widget.orderId ?? '',
                            );
                          } else {
                            AppConfig().showSnackbar(context, "Select Options",
                                isError: true);
                          }
                        }
                      },
                isLoading: provider.isLoading(LoadingType.orderedSubmitUpload),
                radius: 8,
                // buttonWidth: isMobile ? 15.w : 10.w,
              ),
            ),
          ),
        ]
      ],
    );
  }

  Widget rightSideWidget(
      OrderListsProvider provider, ResponsiveHelper responsive) {
    return Container(
      margin: EdgeInsets.only(top: 2.h, right: 2.w, bottom: 2.h),
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: provider.isLoading(LoadingType.orderedGetUpload)
          ? const Center(child: LoadingIndicator())
          : Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectableText("Previously Uploaded:",
              style: ProfileScreenText().headingText()),
          Expanded(child: uploadSectionWidget(provider, responsive)),
        ],
      ),
    );
  }

  uploadSectionWidget(
      OrderListsProvider provider, ResponsiveHelper responsive) {
    final hasAdditionalImage = widget.fromAdditionalOrder &&
        (widget.additionalImage?.isNotEmpty ?? false);
    final hasUploadedList = provider.uploadFilesList.isNotEmpty;

    if (!hasAdditionalImage && !hasUploadedList) return const SizedBox();
    return hasAdditionalImage
        ? Center(child: buildImage(widget.additionalImage.toString()))
        : SingleChildScrollView(
            child: Column(
              children: [
                buildImageGrid(provider.beforeList, "Before"),
                SizedBox(height: 2.h),
                buildImageGrid(provider.afterList, "After"),
              ],
            ),
          );
  }

  Widget buildImage(String img) {
    return ImageNetwork(
      image: img,
      height: 25.h,
      width: 50.w,
      duration: 1000,
      curve: Curves.easeIn,
      onPointer: true,
      debugPrint: false,
      fitAndroidIos: BoxFit.cover,
      fitWeb: BoxFitWeb.cover,
      borderRadius: BorderRadius.circular(10),
      onLoading: const CircularProgressIndicator(color: Colors.indigoAccent),
      onError: const Icon(Icons.error, color: Colors.red),
      onTap: () async {
        var path = img;
        if (await launchUrl(Uri.parse(path))) {
          throw Exception('Could not launch $path');
        }
        // showImage(img);
      },
    );
  }

  Widget buildImageGrid(List<UploadedFiles> list, String title) {
    if (list.isEmpty) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SelectableText(
          title,
          style: ProfileScreenText().subHeadingText(),
        ),
        SizedBox(height: 2.h),
        LayoutBuilder(
          builder: (context, constraints) {
            final isMobile = constraints.maxWidth < 600;

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: list.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: isMobile ? 2 : 3, // ✅ responsive
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                mainAxisExtent: isMobile ? 22.h : 25.h,
              ),
              itemBuilder: (context, index) {
                final img = list[index].photo ?? '';

                return ThumbnailView(
                  context: context,
                  imageUrl: img,
                  width: double.infinity,
                  height: double.infinity,
                  borderRadius: BorderRadius.circular(10),
                );
              },
            );
          },
        ),
      ],
    );
  }

  showChooserSheet(OrderListsProvider provider) {
    return showModalBottomSheet(
        backgroundColor: Colors.transparent,
        context: context,
        enableDrag: false,
        builder: (ctx) {
          return Wrap(
            children: [
              Container(
                margin: EdgeInsets.only(
                  bottom: 2.h,
                  left: 3.w,
                  right: 3.w,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    SizedBox(height: 3.h),
                    Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
                      decoration: const BoxDecoration(
                          border: Border(
                        bottom: BorderSide(
                          color: gGreyColor,
                          width: 3.0,
                        ),
                      )),
                      child: SelectableText(
                        'Choose File',
                        style: TextStyle(
                          color: gTextColor,
                          fontFamily: fontMedium,
                          fontSize: 12.dp,
                        ),
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        TextButton(
                            onPressed: () {
                              // getImageFromCamera();
                              provider.pickFromCamera(
                                  allowSingle: widget.fromAdditionalOrder);
                              Navigator.pop(context);
                            },
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.camera_enhance_outlined,
                                  color: gMainColor,
                                ),
                                SelectableText(
                                  'Camera',
                                  style: TextStyle(
                                    color: gTextColor,
                                    fontFamily: fontMedium,
                                    fontSize: 10.dp,
                                  ),
                                ),
                              ],
                            )),
                        Container(
                          width: 5,
                          height: 10,
                          decoration: const BoxDecoration(
                              border: Border(
                            right: BorderSide(
                              color: gGreyColor,
                              width: 1,
                            ),
                          )),
                        ),
                        TextButton(
                            onPressed: () {
                              // pickFromFile();
                              provider.pickFiles(
                                  allowSingle: widget.fromAdditionalOrder);
                              Navigator.pop(context);
                            },
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.photo_library,
                                  color: gMainColor,
                                ),
                                SelectableText(
                                  'Gallery',
                                  style: TextStyle(
                                    color: gTextColor,
                                    fontFamily: fontMedium,
                                    fontSize: 10.dp,
                                  ),
                                ),
                              ],
                            ))
                      ],
                    ),
                    SizedBox(height: 4.h),
                  ],
                ),
              )
            ],
          );
        });
  }
}
