import 'dart:html' as html;
import 'dart:ui_web' as ui_web;

import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../utils/constants.dart';
import '../../../widgets/widgets.dart';
import '../../controller/providers/ship_rocket_orders_provider.dart';
import '../../routes/app_router.dart';
import '../../utils/common_utils.dart';
import '../../utils/navigation_helper.dart';

class LabelsScreen extends StatefulWidget {
  final String label;
  final String title;
  final String courierName;
  final String? from;
  final String? tabIndex;
  final String? pdfId;

  const LabelsScreen({
    Key? key,
    required this.label,
    required this.title,
    required this.courierName,
    this.from,
    this.tabIndex,
    this.pdfId,
  }) : super(key: key);

  @override
  State<LabelsScreen> createState() => _LabelsScreenState();
}

class _LabelsScreenState extends State<LabelsScreen> {
  String? displayPdfUrl;
  String? errorMessage;

  bool isLoading = true;
  bool isPrinting = false;

  late final String viewType;

  Uint8List? pdfBytes;

  @override
  void initState() {
    super.initState();

    viewType = 'shipping-label-${identityHashCode(this)}';
    _loadPdf();
  }

  Future<void> _loadPdf() async {
    try {
      final pdfId = widget.pdfId;

      if (pdfId == null || pdfId.isEmpty) {
        throw Exception(
          'Missing PDF ID. Please open the label using fetchLabel().',
        );
      }

      final bytes = LabelPdfStore.get(pdfId);

      if (bytes == null || bytes.isEmpty) {
        throw Exception(
          'PDF bytes not found. Please fetch the label again.',
        );
      }

      pdfBytes = bytes;

      // Create a browser URL from the PDF bytes.
      final blob = html.Blob(
        <Object>[bytes],
        'application/pdf',
      );

      displayPdfUrl = html.Url.createObjectUrlFromBlob(blob);

      final pdfUrl = displayPdfUrl!;

      // Register the iframe using the local Blob URL.
      ui_web.platformViewRegistry.registerViewFactory(
        viewType,
            (int viewId) {
          return html.IFrameElement()
            ..src = pdfUrl
            ..title = 'Shipping Label PDF'
            ..style.border = 'none'
            ..style.width = '100%'
            ..style.height = '100%';
        },
      );

      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> printLabel() async {
    if (displayPdfUrl == null || isPrinting) return;

    setState(() => isPrinting = true);

    try {
      // Open the PDF Blob URL in a new tab.
      html.window.open(displayPdfUrl!, '_blank');
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to open PDF: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => isPrinting = false);
      }
    }
  }

  @override
  void dispose() {
    final url = displayPdfUrl;

    if (url != null) {
      html.Url.revokeObjectUrl(url);
    }

    super.dispose();
  }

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

                Expanded(
                  child: isLoading
                      ? Center(
                    child: buildCircularIndicator(),
                  )
                      : errorMessage != null
                      ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        errorMessage!,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                      : displayPdfUrl == null
                      ? const Center(
                    child: Text('PDF not available'),
                  )
                      : Container(
                    width: double.infinity,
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
                    clipBehavior: Clip.antiAlias,
                    child: HtmlElementView(
                      viewType: viewType,
                    ),
                  ),
                ),

                // SizedBox(height: 2.h),
                //
                // if (!isLoading && displayPdfUrl != null)
                //   Center(
                //     child: IntrinsicWidth(
                //       child: ButtonWidget(
                //         text: 'Print Label',
                //         onPressed: isPrinting ? () {} : printLabel,
                //         isLoading: isPrinting,
                //         radius: 8,
                //       ),
                //     ),
                //   ),
                //
                // SizedBox(height: 1.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------
  // BACK NAVIGATION
  // ---------------------------------------------------------

  void _goBack(BuildContext context) {
    switch (widget.from) {
      case 'shipping':
        final tabName = tabNameFromIndex(
          index: widget.tabIndex,
          tabMap: shippingTabs,
          defaultTab: 'approved',
        );

        NavigationHelper.goReplace(
          context,
          '/shipping/$tabName',
        );
        break;

      case 'additional':
        final tabName = tabNameFromIndex(
          index: widget.tabIndex,
          tabMap: additionalTabs,
          defaultTab: 'pending',
        );

        NavigationHelper.goReplace(
          context,
          '/additional/$tabName',
        );
        break;

      case 'custom':
        final tabName = tabNameFromIndex(
          index: widget.tabIndex,
          tabMap: customTabs,
          defaultTab: 'orders',
        );

        NavigationHelper.goReplace(
          context,
          '/custom/$tabName',
        );
        break;

      default:
        NavigationHelper.goReplace(
          context,
          '/shipping/approved',
        );
    }
  }
}
