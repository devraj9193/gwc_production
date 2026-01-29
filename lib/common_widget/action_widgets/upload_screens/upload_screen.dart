import 'package:gwc_shipping_web/common_widget/action_widgets/upload_screens/widgets/file_upload_box.dart';
import 'package:gwc_shipping_web/common_widget/action_widgets/upload_screens/widgets/upload_status_selector.dart';
import 'package:gwc_shipping_web/common_widget/button/button_widget.dart';
import 'package:flutter/material.dart';

import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/utils/app_config.dart';
import 'package:gwc_shipping_web/utils/constants.dart';
import 'package:image_network/image_network.dart';
import 'package:provider/provider.dart';

import '../../../controller/model/shipping_orders_model/order_lists_model.dart';
import '../../../controller/providers/file_upload_provider.dart';
import '../../../controller/model/upload_files_model/get_uploaded_files_model.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/navigation_helper.dart';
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
  String selectedStatus = "";

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<FileUploadProvider>(context, listen: false)
          .getUploadFilesList(widget.userId.toString());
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
    final isMobile = MediaQuery.of(context).size.width < 600;
    final provider = Provider.of<FileUploadProvider>(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: isMobile
                  ? Padding(
                    padding: EdgeInsets.only(top: 2.h,left: 3.w,right: 3.w),
                    child: Column(
                        children: [
                          headerWidget(),
                          Expanded(
                            child: SingleChildScrollView(
                              child: Column(
                                children: [
                                  SizedBox(height: 2.h),
                                  fileSelectionWidget(provider, isMobile),
                                  Padding(
                                    padding: EdgeInsets.only(top: 1.h,bottom: 4.h),
                                    child: Align(alignment: Alignment.topLeft,
                                      child: SelectableText("Previously Uploaded:",
                                          style: ProfileScreenText().headingText()),
                                    ),
                                  ),
                                  uploadSectionWidget(provider, isMobile),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                  )
                  : Row(
                      children: [
                        Expanded(child: leftSideWidget(provider, isMobile)),
                        Expanded(
                            child: rightSideWidget(provider, isMobile)),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget leftSideWidget(FileUploadProvider provider, bool isMobile) {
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
                child: fileSelectionWidget(provider, isMobile)),
          ),
        ],
      ),
    );
  }

  fileSelectionWidget(FileUploadProvider provider, bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FileUploadBox(onTap: () => showChooserSheet(provider)),
        SizedBox(height: 2.h),
        if (!widget.fromAdditionalOrder)
          UploadStatusSelector(
            statuses: const ['Before', 'After'],
            selectedStatus: selectedStatus,
            onStatusSelected: (value) => setState(() => selectedStatus = value),
          ),
        if (provider.medicalRecords.isNotEmpty) ...[
          SizedBox(height: 2.h),
          SelectedFilesList(provider: provider),
          SizedBox(height: 2.h),
        Center(
            child: ButtonWidget(
              text: "Submit",
              onPressed: () {
                if (widget.fromAdditionalOrder) {
                  provider.submitAdditionalOrderUploadFiles(
                    context: context,
                    orderId: widget.userId ?? '',
                  );
                } else {
                 if( selectedStatus.isNotEmpty){   provider.submitUploadFiles(
                    context: context,
                    userId: widget.userId ?? '',
                    type: selectedStatus.toLowerCase(),
                    orderId: widget.orderId ?? '',
                  );} else{
                   AppConfig().showSnackbar(context, "Select Options",isError: true);
                 }
                }
              },
              isLoading: provider.isLoading,
              radius: 8,
              // buttonWidth: isMobile ? 15.w : 10.w,
            ),
          ),
        ]
      ],
    );
  }

  Widget rightSideWidget(FileUploadProvider provider, bool isMobile) {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectableText("Previously Uploaded:",
              style: ProfileScreenText().headingText()),
          Expanded(
            child: uploadSectionWidget(provider,isMobile)
          ),
        ],
      ),
    );
  }

  uploadSectionWidget(FileUploadProvider provider, bool isMobile){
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
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: list.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 15,
            mainAxisSpacing: 15,
            mainAxisExtent: 25.h,
          ),
          itemBuilder: (context, index) {
            final img = list[index].photo ?? '';
            return buildImage(img);
          },
        ),
      ],
    );
  }

  showChooserSheet(FileUploadProvider provider) {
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
                        'Choose Profile Pic',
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

// class UploadScreen extends StatefulWidget {
//   final String? userName;
//   final List<Order>? label;
//   final String? address;
//   final String? addressNo;
//   final String? userId;
//   final bool fromAdditionalOrder;
//   final String? additionalImage;
//   const UploadScreen({
//     Key? key,
//     this.userName,
//     this.label,
//     this.address,
//     this.addressNo,
//     this.userId,
//     this.fromAdditionalOrder = false,
//     this.additionalImage,
//   }) : super(key: key);
//
//   @override
//   State<UploadScreen> createState() => _UploadScreenState();
// }
//
// class _UploadScreenState extends State<UploadScreen> {
//   String selectedStatus = "";
//
//   @override
//   void initState() {
//     super.initState();
//     Future.microtask(() {
//       Provider.of<FileUploadProvider>(context, listen: false)
//           .getUploadFilesList(widget.userId.toString());
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final isMobile = MediaQuery.of(context).size.width < 600;
//     final provider = Provider.of<FileUploadProvider>(context);
//     return Scaffold(
//       body: SafeArea(
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Padding(
//               padding: EdgeInsets.symmetric(horizontal: 5.w),
//               child: buildAppBar(() {
//                 Navigator.pop(context);
//               }),
//             ),
//             SizedBox(height: 1.h),
//             Padding(
//               padding: EdgeInsets.symmetric(horizontal: 5.w),
//               child: Text(
//                 "Upload File",
//                 style: ProfileScreenText().headingText(),
//               ),
//             ),
//             Expanded(
//               child: SingleChildScrollView(
//                 child: (provider.statusLoading)
//                     ? Padding(
//                         padding: EdgeInsets.symmetric(vertical: 30.h),
//                         child: buildCircularIndicator(),
//                       )
//                     : Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           buildScreens(provider),
//                           widget.fromAdditionalOrder
//                               ? widget.additionalImage!.isNotEmpty ||
//                                       widget.additionalImage == "null"
//                                   ? ImageNetwork(
//                                       image: widget.additionalImage.toString(),
//                                       height: 25.h,
//                                       width: 50.w,
//                                       duration: 1000,
//                                       curve: Curves.easeIn,
//                                       onPointer: true,
//                                       debugPrint: false,
//                                       fitAndroidIos: BoxFit.cover,
//                                       fitWeb: BoxFitWeb.fill,
//                                       borderRadius: BorderRadius.circular(10),
//                                       onLoading:
//                                           const CircularProgressIndicator(
//                                               color: gSecondaryColor),
//                                       onTap: () async {
//                                         var path = widget.additionalImage;
//                                         if (await launchUrl(
//                                             Uri.parse(path.toString()))) {
//                                           throw Exception(
//                                               'Could not launch $path');
//                                         }
//                                         // showImage(img);
//                                       },
//                                     )
//                                   : const SizedBox()
//                               : provider.uploadFilesList.isEmpty
//                                   ? const SizedBox()
//                                   : buildGetUploadedFiles(provider),
//                         ],
//                       ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   buildScreens(FileUploadProvider provider) {
//     return Column(
//       children: [
//         FileUploadBox(onTap: () {
//           showChooserSheet(provider);
//         }),
//         SizedBox(height: 2.h),
//
//         if (provider.medicalRecords.isNotEmpty)
//           SelectedFilesList(provider: provider),
//
//         // Show radio buttons only if not fromAdditionalOrder
//         if (!widget.fromAdditionalOrder)
//           UploadStatusSelector(
//             statuses: const ['Before', 'After'],
//             selectedStatus: selectedStatus,
//             onStatusSelected: (value) {
//               setState(() {
//                 selectedStatus = value;
//               });
//             },
//           ),
//
//         // Submit button shown in both cases
//         if (provider.medicalRecords.isNotEmpty)
//           ButtonWidget(
//             text: "Submit",
//             onPressed: () {
//               if (widget.fromAdditionalOrder) {
//                 provider.submitAdditionalOrderUploadFiles(
//                   context: context,
//                   orderId: widget.userId ?? '',
//                 );
//               } else {
//                 // ✅ Case 1 → normal upload
//                 provider.submitUploadFiles(
//                   context: context,
//                   userId: widget.userId ?? '',
//                   type: selectedStatus.toLowerCase(),
//                   orderId: widget.label?.first.orderId ?? '',
//                 );
//               }
//             },
//             isLoading: provider.isLoading,
//             radius: 8,
//             buttonWidth: 10.w,
//           ),
//       ],
//     );
//   }
//
//   showChooserSheet(FileUploadProvider provider) {
//     return showModalBottomSheet(
//         backgroundColor: Colors.transparent,
//         context: context,
//         enableDrag: false,
//         builder: (ctx) {
//           return Wrap(
//             children: [
//               Container(
//                 margin: EdgeInsets.only(
//                   bottom: 2.h,
//                   left: 3.w,
//                   right: 3.w,
//                 ),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: Column(
//                   children: [
//                     SizedBox(height: 3.h),
//                     Container(
//                       padding:
//                           EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
//                       decoration: const BoxDecoration(
//                           border: Border(
//                         bottom: BorderSide(
//                           color: gGreyColor,
//                           width: 3.0,
//                         ),
//                       )),
//                       child: Text(
//                         'Choose Profile Pic',
//                         style: TextStyle(
//                           color: gTextColor,
//                           fontFamily: fontMedium,
//                           fontSize: 12.dp,
//                         ),
//                       ),
//                     ),
//                     SizedBox(height: 4.h),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                       children: [
//                         TextButton(
//                             onPressed: () {
//                               // getImageFromCamera();
//                               provider.pickFromCamera(
//                                   allowSingle: widget.fromAdditionalOrder);
//                               Navigator.pop(context);
//                             },
//                             child: Row(
//                               mainAxisSize: MainAxisSize.min,
//                               children: [
//                                 const Icon(
//                                   Icons.camera_enhance_outlined,
//                                   color: gMainColor,
//                                 ),
//                                 Text(
//                                   'Camera',
//                                   style: TextStyle(
//                                     color: gTextColor,
//                                     fontFamily: fontMedium,
//                                     fontSize: 10.dp,
//                                   ),
//                                 ),
//                               ],
//                             )),
//                         Container(
//                           width: 5,
//                           height: 10,
//                           decoration: const BoxDecoration(
//                               border: Border(
//                             right: BorderSide(
//                               color: gGreyColor,
//                               width: 1,
//                             ),
//                           )),
//                         ),
//                         TextButton(
//                             onPressed: () {
//                               // pickFromFile();
//                               provider.pickFiles(
//                                   allowSingle: widget.fromAdditionalOrder);
//                               Navigator.pop(context);
//                             },
//                             child: Row(
//                               mainAxisSize: MainAxisSize.min,
//                               children: [
//                                 const Icon(
//                                   Icons.photo_library,
//                                   color: gMainColor,
//                                 ),
//                                 Text(
//                                   'Gallery',
//                                   style: TextStyle(
//                                     color: gTextColor,
//                                     fontFamily: fontMedium,
//                                     fontSize: 10.dp,
//                                   ),
//                                 ),
//                               ],
//                             ))
//                       ],
//                     ),
//                     SizedBox(height: 4.h),
//                   ],
//                 ),
//               )
//             ],
//           );
//         });
//   }
//
//   Widget buildGetUploadedFiles(FileUploadProvider provider) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         SizedBox(height: 2.h),
//         const Divider(),
//         SizedBox(height: 2.h),
//         Padding(
//           padding: EdgeInsets.symmetric(horizontal: 5.w),
//           child: Text("Previously Uploaded:",
//               style: ProfileScreenText().headingText()),
//         ),
//         buildImageGrid(provider.beforeList, "Before:"),
//         buildImageGrid(provider.afterList, "After:"),
//         SizedBox(height: 2.h),
//       ],
//     );
//   }
//
//   Widget buildImageGrid(List<UploadedFiles> list, String title) {
//     if (list.isEmpty) return const SizedBox();
//
//     return Padding(
//       padding: EdgeInsets.only(left: 5.w, top: 3.h, right: 5.w),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(title, style: ProfileScreenText().subHeadingText()),
//           SizedBox(height: 1.h),
//           GridView.builder(
//             shrinkWrap: true,
//             physics: const NeverScrollableScrollPhysics(),
//             itemCount: list.length,
//             gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//               crossAxisCount:
//                   MediaQuery.of(context).size.shortestSide < 600 ? 2 : 4,
//               crossAxisSpacing: 15,
//               mainAxisSpacing: 15,
//               mainAxisExtent: 25.h,
//             ),
//             itemBuilder: (context, index) {
//               final img = list[index].photo ?? '';
//               return ImageNetwork(
//                 image: img,
//                 height: 25.h,
//                 width: 50.w,
//                 duration: 1000,
//                 curve: Curves.easeIn,
//                 onPointer: true,
//                 debugPrint: false,
//                 fitAndroidIos: BoxFit.cover,
//                 fitWeb: BoxFitWeb.fill,
//                 borderRadius: BorderRadius.circular(10),
//                 onLoading:
//                     const CircularProgressIndicator(color: Colors.indigoAccent),
//                 onError: const Icon(Icons.error, color: Colors.red),
//                 onTap: () async {
//                   var path = img;
//                   if (await launchUrl(Uri.parse(path))) {
//                     throw Exception('Could not launch $path');
//                   }
//                   // showImage(img);
//                 },
//               );
//             },
//           )
//         ],
//       ),
//     );
//   }
//
//   Future showImage(String attachmentUrl) {
//     return showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         backgroundColor: Colors.transparent.withOpacity(0),
//         shape: const RoundedRectangleBorder(
//           borderRadius: BorderRadius.all(
//             Radius.circular(15.0),
//           ),
//         ),
//         contentPadding: EdgeInsets.only(top: 1.h),
//         content: Stack(
//           children: [
//             ImageView(attachmentUrl: attachmentUrl), // Your image viewer
//             Positioned(
//               top: 10, // Adjust position as needed
//               left: 0,
//               child: IconButton(
//                 icon: const Icon(Icons.arrow_back, color: Colors.white),
//                 onPressed: () => Navigator.pop(context), // Close dialog
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
