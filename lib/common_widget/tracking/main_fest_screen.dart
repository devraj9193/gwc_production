// import 'dart:typed_data';
// import 'package:crop_your_image/crop_your_image.dart';
// import 'package:pdf/shipping_grid_view_widget.dart' as pw;
//
// import 'package:flutter/material.dart';
// import 'package:flutter_sizer/flutter_sizer.dart';
// import '../../../utils/constants.dart';
// import '../../../widgets/shipping_grid_view_widget.dart';
// import 'package:http/http.dart' as http;
// import 'package:printing/printing.dart';
//
// class MainFestScreen extends StatefulWidget {
//   final String mainFest;
//   final String title;
//   const MainFestScreen({Key? key, required this.mainFest, required this.title,}) : super(key: key);
//
//   @override
//   State<MainFestScreen> createState() => _MainFestScreenState();
// }
//
// class _MainFestScreenState extends State<MainFestScreen> {
//   final CropController _cropController = CropController();
//   Uint8List? images;
//   Uint8List? croppedImage;
//
//   @override
//   void initState() {
//     super.initState();
//     print(
//         "Label : https://kr-shipmultichannel-mum.s3.ap-south-1.amazonaws.com/2290767/labels/shipping-label-743448729-628273676.pdf");
//     print("Label : ${widget.mainFest}");
//     convertPdfToImage();
//   }
//
//   Future<void> convertPdfToImage() async {
//     String pdfUrl = widget.mainFest;
//
//     try {
//       // Step 1: Download PDF as bytes
//       final response = await http.get(Uri.parse(pdfUrl));
//       if (response.statusCode == 200) {
//         final Uint8List pdfBytes = response.bodyBytes;
//
//         // Step 2: Convert PDF to image using `printing` package
//         final pdfImages = await Printing.raster(pdfBytes, pages: [0], dpi: 100);
//
//         await for (var page in pdfImages) {
//           final Uint8List imageBytes = await page.toPng();
//
//           setState(() {
//             images = imageBytes;
//           });
//         }
//       } else {
//         print('Failed to download PDF: ${response.statusCode}');
//       }
//     } catch (e) {
//       print('Error: $e');
//     }
//   }
//
//   /// **Step 2: Crop Image**
//   void cropImage() {
//     _cropController.crop();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: SafeArea(
//         child: Padding(
//           padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 5.w),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               buildAppBar(() {
//                 Navigator.pop(context);
//               }),
//               SizedBox(height: 1.h),
//               Text(
//                 widget.title,
//                 // "Shipping Label",
//                 style: TextStyle(
//                     fontFamily: fontBold, color: gBlackColor, fontSize: 15.dp),
//               ),
//               SizedBox(height: 2.h),
//               images == null
//                   ? Padding(
//                 padding: EdgeInsets.symmetric(vertical: 20.h),
//                 child: buildCircularIndicator(),
//               )
//                   : croppedImage == null
//                   ? buildImage()
//                   : buildCroppedImage(),
//               SizedBox(height: 3.h),
//               // Expanded(
//               //   child: buildPdfList(widget.label),
//               // ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   buildImage() {
//     print("pdf image : $images");
//     return (images != null)
//         ? Expanded(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           Expanded(
//             child: Center(
//               child: Crop(
//                 image: images!,
//                 controller: _cropController,
//                 onCropped: (cropped) {
//                   setState(() {
//                     croppedImage = cropped;
//                   });
//                 },
//               ),
//             ),
//           ),
//           SizedBox(height: 3.h),
//           Center(
//             child: SizedBox(
//               width: 30.w,
//               child: ElevatedButton(
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: gSecondaryColor,
//                   alignment: Alignment.center,
//                   padding: EdgeInsets.symmetric(
//                       vertical: 1.h, horizontal: 0.w),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                 ),
//                 onPressed: cropImage,
//                 //     () async {
//                 //   if (images != null) {
//                 //     Uint8List? cropped = await _showCropperDialog(
//                 //         context, images!, setState);
//                 //     if (cropped != null) {
//                 //       setState(() {
//                 //         croppedImage = cropped;
//                 //       });
//                 //     }
//                 //   }
//                 //
//                 //   // print(files[index].labelUrl.toString());
//                 //   // http.Response response = await http.get(
//                 //   //   Uri.parse(files[index].labelUrl.toString()),
//                 //   // );
//                 //   // var pdfData = response.bodyBytes;
//                 //   // await Printing.layoutPdf(
//                 //   //     onLayout: (format) async => pdfData);
//                 // },
//                 child: Center(
//                   child: Text(
//                     'Crop & Print',
//                     style: TextStyle(
//                       fontFamily: fontMedium,
//                       color: gWhiteColor,
//                       fontSize: 13.dp,
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     )
//         : const SizedBox();
//   }
//
//   buildCroppedImage() {
//     return Expanded(
//       child: Column(
//         children: [
//           Expanded(
//             child: Center(
//               child: Container(
//                 padding: const EdgeInsets.all(10),
//                 decoration: BoxDecoration(
//                   color: gWhiteColor,
//                   borderRadius: BorderRadius.circular(15),
//                   boxShadow: const [
//                     BoxShadow(
//                       color: Colors.black12,
//                       blurRadius: 10,
//                       spreadRadius: 2,
//                     ),
//                   ],
//                 ),
//                 child: ClipRRect(
//                   borderRadius: BorderRadius.circular(15),
//                   child: Image.memory(
//                     croppedImage!,
//                     // height: 25.h,
//                     // width: 35.w,
//                     fit: BoxFit.fill,
//                   ),
//                 ),
//               ),
//             ),
//           ),
//           SizedBox(height: 2.h),
//           // Expanded(
//           //   child: Padding(
//           //     padding: EdgeInsets.symmetric(horizontal: 3.w),
//           //     child: PdfPreview(
//           //       build: (format) => _generatePdf(),
//           //     ),
//           //   ),
//           // ),
//           SizedBox(
//             width: 35.w,
//             child: ElevatedButton(
//               onPressed: () async {
//                 print("cropped Image : $croppedImage");
//                 await Printing.layoutPdf(onLayout: (format) => _generatePdf());
//               },
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: gSecondaryColor,
//                 alignment: Alignment.center,
//                 padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 3.w),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//               ),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Image(
//                     height: 2.5.h,
//                     image: const AssetImage(
//                         "assets/images/noun-print-1788507.png"),
//                     color: gWhiteColor,
//                   ),
//                   SizedBox(width: 1.w),
//                   Text(
//                     'Print Label',
//                     style: TextStyle(
//                       fontFamily: fontMedium,
//                       color: gWhiteColor,
//                       fontSize: 13.dp,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Future<Uint8List> _generatePdf() async {
//     final pdf = pw.Document(compress: true);
//     pdf.addPage(
//       pw.Page(
//         build: (pw.Context context) {
//           return pw.Center(
//             child: pw.Image(
//               pw.MemoryImage(croppedImage!),
//               fit: pw.BoxFit.contain,
//             ),
//           );
//         },
//       ),
//     );
//
//     return pdf.save();
//   }
// // final CropController cropController = CropController();
// //
// // Future<Uint8List?> _showCropperDialog(
// //     BuildContext context, Uint8List imageBytes, Function setstate) async {
// //   return await showDialog<Uint8List?>(
// //     context: context,
// //     barrierDismissible: false, // Prevent dismissing by clicking outside
// //     builder: (BuildContext context) {
// //       bool isCropping =
// //           false; // Track the cropping status to show a progress indicator
// //       return AlertDialog(
// //         contentPadding: const EdgeInsets.all(10),
// //         shape: const RoundedRectangleBorder(
// //           borderRadius: BorderRadius.all(Radius.circular(20.0)),
// //         ),
// //         content: SizedBox(
// //           width: double.maxFinite,
// //           height: MediaQuery.of(context).size.height * 0.6,
// //           child: Column(
// //             mainAxisSize: MainAxisSize.min,
// //             children: [
// //               const Text('Crop Image',
// //                   style: TextStyle(fontWeight: FontWeight.bold)),
// //               const SizedBox(height: 10),
// //               Expanded(
// //                 child: Crop(
// //                   image: imageBytes,
// //                   controller: cropController,
// //                   onCropped: (cropped) {
// //                     setState(() {
// //                       isCropping = false;
// //                     });
// //                     print("Cropped Image :$croppedImage");
// //                     Navigator.of(context)
// //                         .pop(croppedImage); // Return cropped image
// //                   },
// //                   onStatusChanged: (CropStatus status) {
// //                     setState(() {
// //                       isCropping = (status == CropStatus.cropping);
// //                     });
// //                   },
// //                 ),
// //               ),
// //               const SizedBox(height: 20),
// //               if (isCropping)
// //                 const CircularProgressIndicator() // Show loader while cropping
// //               else
// //                 ElevatedButton(
// //                   onPressed: () {
// //
// //                     print("Cropped Image :$croppedImage");
// //                     // Call the crop function here
// //                     cropController.crop();
// //                     if (croppedImage != null) {
// //                       setState(() {
// //                         Navigator.of(context).pop(croppedImage);
// //                       });
// //                     }
// //                   },
// //                   child: const Text("Crop and Return"),
// //                 ),
// //             ],
// //           ),
// //         ),
// //       );
// //     },
// //   );
// // }
//   // // final PdfImageConverter _converter = PdfImageConverter();
//   // Uint8List? image;
//   //
//   // String? pdfLocalPath;
//   // bool isLoading = false;
//   //
//   // @override
//   // void initState() {
//   //   super.initState();
//   //   _downloadPdf();
//   // }
//   //
//   // Future<void> _downloadPdf() async {
//   //
//   //   print("URL : ${widget.mainFest}");
//   //
//   //   final pdfUrl = widget.mainFest;
//   //   // 'https://kr-shipmultichannel-mum.s3.ap-south-1.amazonaws.com/2290767/labels/shipping-label-644554361-627374143.pdf'; // Replace with your PDF URL
//   //
//   //   setState(() {
//   //     isLoading = true;
//   //   });
//   //   try {
//   //     // Step 1: Download the PDF
//   //     final pdfFile = await _downloadPdfFromUrl(pdfUrl);
//   //
//   //     if (pdfFile != null) {
//   //       setState(() {
//   //         pdfLocalPath =
//   //             pdfFile.path; // Get the local path of the downloaded PDF
//   //       });
//   //
//   //       // await _converter.openPdf(pdfLocalPath!);
//   //       // image = await _converter.renderPage(0);
//   //       // setState(() {});
//   //
//   //       print('PDF downloaded and saved at: $pdfLocalPath');
//   //     } else {
//   //       print('Failed to download PDF.');
//   //     }
//   //   } catch (e) {
//   //     print('Error downloading PDF: $e');
//   //   }
//   //   setState(() {
//   //     isLoading = false;
//   //   });
//   // }
//   //
//   // // Download PDF from URL and save it to a temporary directory
//   // Future<File?> _downloadPdfFromUrl(String url) async {
//   //   try {
//   //     final response = await http.get(Uri.parse(url));
//   //
//   //     if (response.statusCode == 200) {
//   //       // Step 2: Get the temporary directory of the device
//   //       final directory = await getTemporaryDirectory();
//   //       final filePath = '${directory.path}/downloaded_pdf.pdf';
//   //
//   //       // Step 3: Write the PDF file to the temporary directory
//   //       final file = File(filePath);
//   //       return file.writeAsBytes(response.bodyBytes);
//   //     } else {
//   //       print('Failed to load PDF from URL');
//   //       return null;
//   //     }
//   //   } catch (e) {
//   //     print('Error downloading PDF: $e');
//   //     return null;
//   //   }
//   // }
//   // @override
//   // Widget build(BuildContext context) {
//   //   return SafeArea(
//   //     child: Scaffold(
//   //       body: Column(
//   //         children: [
//   //           Padding(
//   //             padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 5.w),
//   //             child: Column(
//   //               crossAxisAlignment: CrossAxisAlignment.start,
//   //               children: [
//   //                 buildAppBar(() {
//   //                   Navigator.pop(context);
//   //                 }),
//   //                 SizedBox(height: 1.h),
//   //                 Text(
//   //                   widget.title,
//   //                   style: TextStyle(
//   //                       fontFamily: fontBold,
//   //                       color: gBlackColor,
//   //                       fontSize: 15.dp),
//   //                 ),
//   //               ],
//   //             ),
//   //           ),
//   //           croppedImage == null ? buildImage() : buildCroppedImage(),
//   //           SizedBox(height: 3.h),
//   //           // Expanded(child: buildPdfList(widget.mainFest)),
//   //         ],
//   //       ),
//   //     ),
//   //   );
//   // }
//   //
//   // buildImage() {
//   //   return isLoading
//   //       ? buildCircularIndicator()
//   //       : (image != null)
//   //       ? Expanded(
//   //     child: Column(
//   //       children: [
//   //         Expanded(
//   //           child: Center(
//   //             child: Image(
//   //               image: MemoryImage(image!),
//   //             ),
//   //           ),
//   //         ),
//   //         Center(
//   //           child: SizedBox(
//   //             width: 30.w,
//   //             child: ElevatedButton(
//   //               style: ElevatedButton.styleFrom(
//   //                 backgroundColor: gSecondaryColor,
//   //                 alignment: Alignment.center,
//   //                 padding: EdgeInsets.symmetric(
//   //                     vertical: 1.h, horizontal: 0.w),
//   //                 shape: RoundedRectangleBorder(
//   //                   borderRadius: BorderRadius.circular(10),
//   //                 ),
//   //               ),
//   //               onPressed: () async {
//   //                 if (image != null) {
//   //                   Uint8List? cropped = await _showCropperDialog(
//   //                       context, image!, setState);
//   //                   if (cropped != null) {
//   //                     setState(() {
//   //                       croppedImage = cropped;
//   //                     });
//   //                   }
//   //                 }
//   //
//   //                 // print(files[index].labelUrl.toString());
//   //                 // http.Response response = await http.get(
//   //                 //   Uri.parse(files[index].labelUrl.toString()),
//   //                 // );
//   //                 // var pdfData = response.bodyBytes;
//   //                 // await Printing.layoutPdf(
//   //                 //     onLayout: (format) async => pdfData);
//   //               },
//   //               child: Center(
//   //                 child: Text(
//   //                   'Crop & Print',
//   //                   style: TextStyle(
//   //                     fontFamily: fontMedium,
//   //                     color: gWhiteColor,
//   //                     fontSize: 13.dp,
//   //                   ),
//   //                 ),
//   //               ),
//   //             ),
//   //           ),
//   //         ),
//   //       ],
//   //     ),
//   //   )
//   //       : const SizedBox();
//   // }
//   //
//   // buildCroppedImage() {
//   //   return Expanded(
//   //     child: Column(
//   //       children: [
//   //         Expanded(
//   //           child: Center(
//   //             child: Container(
//   //               padding: const EdgeInsets.all(10),
//   //               decoration: BoxDecoration(
//   //                 color: gWhiteColor,
//   //                 borderRadius: BorderRadius.circular(15),
//   //                 boxShadow: const [
//   //                   BoxShadow(
//   //                     color: Colors.black12,
//   //                     blurRadius: 10,
//   //                     spreadRadius: 2,
//   //                   ),
//   //                 ],
//   //               ),
//   //               child: ClipRRect(
//   //                 borderRadius: BorderRadius.circular(15),
//   //                 child: Image.memory(
//   //                   croppedImage!,
//   //                   // height: 25.h,
//   //                   // width: 35.w,
//   //                   fit: BoxFit.fill,
//   //                 ),
//   //               ),
//   //             ),
//   //           ),
//   //         ),
//   //         // Expanded(
//   //         //   child: Padding(
//   //         //     padding: EdgeInsets.symmetric(horizontal: 3.w),
//   //         //     child: PdfPreview(
//   //         //       build: (format) => _generatePdf(),
//   //         //     ),
//   //         //   ),
//   //         // ),
//   //         SizedBox(
//   //           width: 35.w,
//   //           child: ElevatedButton(
//   //             onPressed: () async {
//   //               print("cropped Image : $croppedImage");
//   //               await Printing.layoutPdf(
//   //                   onLayout: (format) => _generatePdf());
//   //             },
//   //             style: ElevatedButton.styleFrom(
//   //               backgroundColor: gSecondaryColor,
//   //               alignment: Alignment.center,
//   //               padding: EdgeInsets.symmetric(
//   //                   vertical: 1.h, horizontal: 3.w),
//   //               shape: RoundedRectangleBorder(
//   //                 borderRadius: BorderRadius.circular(10),
//   //               ),
//   //             ),
//   //             child: Row(
//   //               mainAxisAlignment: MainAxisAlignment.center,
//   //               children: [
//   //                 Image(
//   //                   height: 2.5.h,
//   //                   image: const AssetImage(
//   //                       "assets/images/noun-print-1788507.png"),
//   //                   color: gWhiteColor,
//   //                 ),
//   //                 SizedBox(width: 1.w),
//   //                 Text(
//   //                   'Print Label',
//   //                   style: TextStyle(
//   //                     fontFamily: fontMedium,
//   //                     color: gWhiteColor,
//   //                     fontSize: 13.dp,
//   //                   ),
//   //                 ),
//   //               ],
//   //             ),
//   //           ),
//   //         ),
//   //       ],
//   //     ),
//   //   );
//   // }
//   //
//   // Future<Uint8List> _generatePdf() async {
//   //   final pdf = pw.Document(compress: true);
//   //   pdf.addPage(
//   //     pw.Page(
//   //       build: (pw.Context context) {
//   //         return pw.Center(
//   //           child: pw.Image(
//   //             pw.MemoryImage(croppedImage!),
//   //             fit: pw.BoxFit.contain,
//   //           ),
//   //         );
//   //       },
//   //     ),
//   //   );
//   //
//   //   return pdf.save();
//   // }
//   //
//   // Uint8List? croppedImage;
//   // final CropController cropController = CropController();
//   //
//   // Future<Uint8List?> _showCropperDialog(
//   //     BuildContext context, Uint8List imageBytes, Function setstate) async {
//   //   return await showDialog<Uint8List?>(
//   //     context: context,
//   //     barrierDismissible: false, // Prevent dismissing by clicking outside
//   //     builder: (BuildContext context) {
//   //       bool _isCropping =
//   //       false; // Track the cropping status to show a progress indicator
//   //       return AlertDialog(
//   //         contentPadding: const EdgeInsets.all(10),
//   //         shape: const RoundedRectangleBorder(
//   //           borderRadius: BorderRadius.all(Radius.circular(20.0)),
//   //         ),
//   //         content: SizedBox(
//   //           width: double.maxFinite,
//   //           height: MediaQuery.of(context).size.height * 0.6,
//   //           child: Column(
//   //             mainAxisSize: MainAxisSize.min,
//   //             children: [
//   //               const Text('Crop Image',
//   //                   style: TextStyle(fontWeight: FontWeight.bold)),
//   //               const SizedBox(height: 10),
//   //               Expanded(
//   //                 child: Crop(
//   //                   image: imageBytes,
//   //                   controller: cropController,
//   //                   onCropped: (croppedImage) {
//   //                     setState(() {
//   //                       _isCropping = false;
//   //                     });
//   //                     Navigator.of(context)
//   //                         .pop(croppedImage); // Return cropped image
//   //                   },
//   //                   onStatusChanged: (CropStatus status) {
//   //                     setState(() {
//   //                       _isCropping = (status == CropStatus.cropping);
//   //                     });
//   //                   },
//   //                 ),
//   //               ),
//   //               const SizedBox(height: 20),
//   //               if (_isCropping)
//   //                 const CircularProgressIndicator() // Show loader while cropping
//   //               else
//   //                 ElevatedButton(
//   //                   onPressed: () {
//   //                     // Call the crop function here
//   //                     cropController.crop();
//   //                     if (croppedImage != null) {
//   //                       setState(() {
//   //                         Navigator.of(context).pop(croppedImage);
//   //                       });
//   //                     }
//   //                   },
//   //                   child: const Text("Crop and Return"),
//   //                 ),
//   //             ],
//   //           ),
//   //         ),
//   //       );
//   //     },
//   //   );
//   // }
//   //
//   // buildPdfList(List<Order> files) {
//   //   return ListView.builder(
//   //       scrollDirection: Axis.vertical,
//   //       physics: const BouncingScrollPhysics(),
//   //       itemCount: files.length,
//   //       shrinkWrap: true,
//   //       itemBuilder: (context, index) {
//   //         return Column(
//   //           children: [
//   //             Padding(
//   //               padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 5.w),
//   //               child: SizedBox(
//   //                 height: 200.h,
//   //                 width: double.maxFinite,
//   //                 child: SfPdfViewer.network(
//   //                   files[index].manifestUrl.toString(),
//   //                 ),
//   //               ),
//   //             ),
//   //             IntrinsicWidth(
//   //               child: Center(
//   //                 child: GestureDetector(
//   //                   onTap: () async {
//   //                     http.Response response = await http.get(
//   //                       Uri.parse(files[index].manifestUrl.toString()),
//   //                     );
//   //                     var pdfData = response.bodyBytes;
//   //                     await Printing.layoutPdf(
//   //                         onLayout: (format) async => pdfData);
//   //                   },
//   //                   child: Container(
//   //                     margin:
//   //                         EdgeInsets.symmetric(horizontal: 0.w, vertical: 2.h),
//   //                     padding:
//   //                         EdgeInsets.symmetric(vertical: 1.5.h, horizontal: 5.w),
//   //                     decoration: BoxDecoration(
//   //                       color: gPrimaryColor,
//   //                       borderRadius: BorderRadius.circular(20),
//   //                       border: Border.all(color: gMainColor, width: 1),
//   //                     ),
//   //                     child: Row(
//   //                       mainAxisAlignment: MainAxisAlignment.center,
//   //                       children: [
//   //                         Image(
//   //                           height: 4.h,
//   //                           image: const AssetImage(
//   //                               "assets/images/noun-print-1788507.png"),
//   //                           color: gWhiteColor,
//   //                         ),
//   //                         SizedBox(width: 1.w),
//   //                         Text(
//   //                           'Print',
//   //                           style: TextStyle(
//   //                             fontFamily: fontMedium,
//   //                             color: gWhiteColor,
//   //                             fontSize: 13.dp,
//   //                           ),
//   //                         ),
//   //                       ],
//   //                     ),
//   //                   ),
//   //                 ),
//   //               ),
//   //             ),
//   //           ],
//   //         );
//   //       });
//   // }
// }
