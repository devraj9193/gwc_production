import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:http/http.dart' as http;
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../common_widget/button/button_widget.dart';
import '../../../utils/constants.dart';
import '../../../widgets/widgets.dart';
import '../../routes/app_router.dart';
import '../../utils/common_utils.dart';
import '../../utils/navigation_helper.dart';

class LabelsScreen extends StatefulWidget {
  final String label; // PDF URL
  final String title;
  final String courierName;
  final String? from;
  final String? tabIndex;
  const LabelsScreen({
    Key? key,
    required this.label,
    required this.title,
    required this.courierName,
    this.from,
    this.tabIndex,
  }) : super(key: key);

  @override
  State<LabelsScreen> createState() => _LabelsScreenState();
}

class _LabelsScreenState extends State<LabelsScreen> {
  Uint8List? croppedImage;
  bool isPrinting = false;

  @override
  void initState() {
    super.initState();
    _convertPdfToImageAndAutoCrop();
  }

  /// ---------------- PDF → IMAGE → LEFT CROP ----------------
  Future<void> _convertPdfToImageAndAutoCrop() async {
    try {
      debugPrint("PDF URL : ${widget.label}");

      final response = await http.get(Uri.parse(widget.label));

      if (response.statusCode != 200 || response.bodyBytes.isEmpty) {
        debugPrint("PDF fetch failed");
        return;
      }

      final pdfBytes = response.bodyBytes;

      final pages = Printing.raster(
        pdfBytes,
        pages: [0],
        dpi: 150,
      );

      await for (final page in pages) {
        final imageBytes = await page.toPng();

// ✅ Check courier name
        final isAmazon = widget.courierName.toLowerCase().contains('amazon');

        final Uint8List finalImage;

        if (isAmazon) {
          // 🚫 NO CROP for Amazon
          finalImage = imageBytes;
        } else {
          // ✅ Crop for other couriers
          finalImage = await _leftCropImage(
            imageBytes,
            cropWidthRatio: 0.51,
            cropHeightRatio: 1.0,
          );
        }

        setState(() {
          croppedImage = finalImage;
        });
      }
    } catch (e) {
      debugPrint("PDF convert error: $e");
    }
  }

  /// ---------------- LEFT SIDE CROP FUNCTION ----------------
  Future<Uint8List> _leftCropImage(
    Uint8List imageBytes, {
    double cropWidthRatio = 0.48,
    double cropHeightRatio = 0.95,
  }) async {
    final codec = await ui.instantiateImageCodec(imageBytes);
    final frame = await codec.getNextFrame();
    final ui.Image image = frame.image;

    final int cropWidth = (image.width * cropWidthRatio).round();
    final int cropHeight = (image.height * cropHeightRatio).round();

    // ✅ Web-safe: use SceneBuilder
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    final paint = Paint()
      ..shader = ImageShader(
        image,
        TileMode.clamp,
        TileMode.clamp,
        Matrix4.identity().storage,
      );

    canvas.drawRect(
      Rect.fromLTWH(
        0,
        0,
        cropWidth.toDouble(),
        cropHeight.toDouble(),
      ),
      paint,
    );

    final picture = recorder.endRecording();
    final croppedImage = await picture.toImage(cropWidth, cropHeight);

    final byteData = await croppedImage.toByteData(
      format: ui.ImageByteFormat.png,
    );

    return byteData!.buffer.asUint8List();
  }

  /// ---------------- PRINT LABEL ----------------

  Future<void> printLabel() async {
    if (croppedImage == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Center(child: buildThreeBounceIndicator()),
    );

    await Future.delayed(const Duration(seconds: 2));

    await Printing.layoutPdf(
      onLayout: (format) async => _generatePdf(),
    );

    Navigator.pop(context); // close loader
  }

  Future<Uint8List> _generatePdf() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        // pageFormat: PdfPageFormat.a4,
        build: (_) => pw.Center(
          child: pw.Image(
            pw.MemoryImage(croppedImage!),
            fit: pw.BoxFit.contain,
          ),
        ),
      ),
    );

    return pdf.save();
  }

  /// ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;

        _goBack(context);
      },
      child: Scaffold(
        backgroundColor: gWhiteColor,
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 2.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 1.5.h),
                buildAppBar(
                  () => _goBack(context),
                  showChild: true,
                  showLogo: false,
                  child: SelectableText(
                    widget.title,
                    style: TextStyle(
                      color: gBlackColor,
                      fontFamily: fontMedium,
                      fontSize: fontSize15,
                    ),
                  ),
                ),
                SizedBox(height: 2.h),
                croppedImage == null
                    ? Expanded(
                        child: Center(child: buildCircularIndicator()),
                      )
                    : Expanded(
                        child: Column(
                          children: [
                            Expanded(
                              child: Center(
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: gWhiteColor,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Colors.black12,
                                        blurRadius: 10,
                                      ),
                                    ],
                                  ),
                                  child: Image.memory(
                                    croppedImage!,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Center(
                              child: IntrinsicWidth(
                                child: ButtonWidget(
                                  text: "Print Label",
                                  onPressed: isPrinting ? () {} : printLabel,
                                  isLoading: isPrinting,
                                  radius: 8,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                SizedBox(height: 1.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _goBack(BuildContext context) {
    switch (widget.from) {
      case 'shipping':
        final tabName = tabNameFromIndex(
          index: widget.tabIndex,
          tabMap: shippingTabs,
          defaultTab: 'approved',
        );
        NavigationHelper.goReplace(context, '/shipping/$tabName');
        break;

      case 'additional':
        final tabName = tabNameFromIndex(
          index: widget.tabIndex,
          tabMap: additionalTabs,
          defaultTab: 'pending',
        );
        NavigationHelper.goReplace(context, '/additional/$tabName');
        break;

      case 'custom':
        final tabName = tabNameFromIndex(
          index: widget.tabIndex,
          tabMap: customTabs,
          defaultTab: 'orders',
        );
        NavigationHelper.goReplace(context, '/custom/$tabName');
        break;

      default:
        NavigationHelper.goReplace(context, '/shipping/approved');
    }
  }
}

// import 'package:crop_your_image/crop_your_image.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_sizer/flutter_sizer.dart';
// import 'package:gwc_shipping_web/utils/constants.dart';
// import 'package:gwc_shipping_web/widgets/widgets.dart';
// import 'package:printing/printing.dart';
// import 'package:http/http.dart' as http;
// import 'dart:typed_data';
// import 'package:pdf/widgets.dart' as pw;
//
// import '../../../common_widget/button/button_widget.dart';
//
// class LabelsScreen extends StatefulWidget {
//   final String label;
//   final String title;
//   final String courierName;
//
//   const  LabelsScreen({
//     Key? key,
//     required this.label,
//     required this.title,
//     required this.courierName,
//   }) : super(key: key);
//
//   @override
//   State<LabelsScreen> createState() => _LabelsScreenState();
// }
//
// class _LabelsScreenState extends State<LabelsScreen> {
//   final CropController _cropController = CropController();
//   Uint8List? images;
//   Uint8List? croppedImage;
//   bool isCropping = false;
//   bool isPrinting = false;
//
//   @override
//   void initState() {
//     super.initState();
//     convertPdfToImage();
//     print("URL : ${widget.label}");
//   }
//
//   Future<void> convertPdfToImage() async {
//     String pdfUrl = widget.label;
//     try {
//       final response = await http.get(Uri.parse(pdfUrl));
//       if (response.statusCode == 200) {
//         final Uint8List pdfBytes = response.bodyBytes;
//         final pdfImages = await Printing.raster(pdfBytes, pages: [0], dpi: 150);
//         await for (var page in pdfImages) {
//           final Uint8List imageBytes = await page.toPng();
//           setState(() {
//             images = imageBytes;
//             if (widget.courierName.toLowerCase().contains('amazon')) {
//               croppedImage = images;
//             }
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
//   void cropImage() {
//     print("Crop button clicked");
//     setState(() {
//       isCropping = true;
//       print("Loading Indicator Started");
//     });
//
//     Future.delayed(const Duration(seconds: 5), () {
//       _cropController.crop();
//     });
//   }
//
//   Future<void> printLabel() async {
//     setState(() {
//       isPrinting = true;
//     });
//
//     await Future.delayed(const Duration(seconds: 5));
//     await Printing.layoutPdf(onLayout: (format) => _generatePdf());
//
//     setState(() {
//       isPrinting = false;
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: SafeArea(
//         child: Padding(
//           padding: EdgeInsets.symmetric(vertical: 0.h, horizontal: 2.w),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               SizedBox(height: 1.5.h),
//               buildAppBar(
//                     () {
//                       Navigator.pop(context);
//                 },
//                 showChild: true,
//                 showLogo: false,
//                 child: Text(
//                   widget.title,
//                   style: TextStyle(
//                     color: gBlackColor,
//                     fontFamily: fontMedium,
//                     fontSize: fontSize15,
//                   ),
//                 ),
//               ),
//               SizedBox(height: 1.5.h),
//               images == null
//                   ? Padding(
//                       padding: EdgeInsets.symmetric(vertical: 20.h),
//                       child: buildCircularIndicator(),
//                     )
//                   : croppedImage == null
//                       ? buildImage()
//                       : buildCroppedImage(),
//               SizedBox(height: 1.h),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget buildImage() {
//     return Expanded(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Expanded(
//             child: Crop(
//               image: images!,
//               controller: _cropController,
//               onCropped: (cropped) {
//                 print("Cropping completed");
//                 setState(() {
//                   croppedImage = cropped;
//                   isCropping = false;
//                   print("Loading Indicator Stopped");
//                 });
//               },
//             ),
//           ),
//           SizedBox(height: 3.h),
//           ButtonWidget(
//             text: "Crop & Print",
//             onPressed: isCropping ? (){} : cropImage,
//             isLoading: isCropping,
//             isLabel: true,
//             buttonWidth: MediaQuery.of(context).size.shortestSide < 600
//                 ? 17.w
//                 : 9.w,
//             radius: 8,
//           ),
//           // Center(
//           //   child: SizedBox(
//           //     width: 30.w,
//           //     child: ElevatedButton(
//           //       style: ElevatedButton.styleFrom(
//           //         backgroundColor: gSecondaryColor,
//           //         shape: RoundedRectangleBorder(
//           //           borderRadius: BorderRadius.circular(10),
//           //         ),
//           //       ),
//           //       onPressed: isCropping ? null : cropImage,
//           //       child: isCropping
//           //           ? buildThreeBounceIndicator()
//           //           : Text(
//           //               'Crop & Print',
//           //               style: TextStyle(
//           //                 fontFamily: fontMedium,
//           //                 color: gWhiteColor,
//           //                 fontSize: 13.dp,
//           //               ),
//           //             ),
//           //     ),
//           //   ),
//           // ),
//         ],
//       ),
//     );
//   }
//
//   Widget buildCroppedImage() {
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
//           // Expanded(
//           //   child: Center(
//           //     child: Image.memory(croppedImage!),
//           //   ),
//           // ),
//           SizedBox(height: 2.h),
//           ButtonWidget(
//             text: "Print Label",
//             onPressed: isPrinting ? (){} : printLabel,
//             isLoading: isPrinting,
//             buttonWidth: MediaQuery.of(context).size.shortestSide < 600
//                 ? 17.w
//                 : 9.w,
//             radius: 8,
//           ),
//         ],
//       ),
//     );
//   }
//
//   Future<Uint8List> _generatePdf() async {
//     final pdf = pw.Document();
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
//     return pdf.save();
//   }
// }
