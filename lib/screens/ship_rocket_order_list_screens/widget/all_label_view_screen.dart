import 'dart:html' as html;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:printing/printing.dart';
import 'package:url_launcher/url_launcher.dart';

import 'dart:ui_web' as ui_web;
import 'package:http/http.dart' as http;

import '../../../routes/app_router.dart';
import '../../../utils/common_utils.dart';
import '../../../utils/constants.dart';
import '../../../utils/navigation_helper.dart';
import '../../../widgets/widgets.dart';

class AllLabelViewScreen extends StatefulWidget {
  final String pdfUrl;
  final String title;
  final String courierName;
  final String? tabIndex;
  final String? from;

  const AllLabelViewScreen({
    Key? key,
    required this.pdfUrl,
    required this.title,
    required this.courierName, this.tabIndex, this.from,
  }) : super(key: key);

  @override
  State<AllLabelViewScreen> createState() => _AllLabelViewScreenState();
}

class _AllLabelViewScreenState extends State<AllLabelViewScreen> {
  bool isPrinting = false;

  Future<void> printPdfFromUrl() async {
    setState(() {
      isPrinting = true;
    });

    try {
      final response = await http.get(Uri.parse(widget.pdfUrl));
      if (response.statusCode == 200) {
        Uint8List pdfBytes = response.bodyBytes;

        await Printing.layoutPdf(
          onLayout: (format) async => pdfBytes,
        );
      } else {
        _showErrorDialog(
            "Failed to load PDF. Status code: ${response.statusCode}");
      }
    } catch (e) {
      _showErrorDialog("Error while printing PDF: $e");
    }

    setState(() {
      isPrinting = false;
    });
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Error"),
        content: Text(message),
        actions: [
          TextButton(
            child: const Text("OK"),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String viewID = 'pdf-viewer-${widget.pdfUrl.hashCode}';

    // ✅ Only register the view if running on the web
    if (kIsWeb) {
      ui_web.platformViewRegistry.registerViewFactory(
        viewID,
            (int viewId) {
          final element = html.IFrameElement()
            ..src =
                'https://docs.google.com/gview?embedded=true&url=${widget.pdfUrl}'
            ..style.border = 'none'
            ..style.width = '100%'
            ..style.height = '100%';

          return element;
        },
      );
    }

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
                Expanded(
                  child: Center(
                    child: Container(
                      // padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: gWhiteColor,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 5,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: HtmlElementView(viewType: viewID),
                      ),
                    ),
                  ),
                ),
                // Expanded(
                //   child: Center(
                //     child: Image.memory(croppedImage!),
                //   ),
                // ),
                SizedBox(height: 2.h),
                Center(
                  child: SizedBox(
                    width: 35.w,
                    child: ElevatedButton(
                      onPressed: isPrinting
                          ? null
                          : () async {
                              if (widget.courierName
                                  .toLowerCase()
                                  .contains('amazon')) {
                                printPdfFromUrl();
                              } else {
                                if (await launchUrl(Uri.parse(widget.pdfUrl))) {
                                  throw Exception(
                                      'Could not launch ${widget.pdfUrl}');
                                }
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: gSecondaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: isPrinting
                          ? buildThreeBounceIndicator()
                          : Text(
                              widget.courierName.toLowerCase().contains('amazon')
                                  ? 'Print Label'
                                  : 'Download label',
                              style: TextStyle(
                                fontFamily: fontMedium,
                                color: gWhiteColor,
                                fontSize: 13.dp,
                              ),
                            ),
                    ),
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
