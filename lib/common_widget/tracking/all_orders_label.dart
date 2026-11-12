import 'dart:html' as html;
import 'dart:ui_web' as ui_web;

import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/widgets/loading_indicator.dart';
import 'package:provider/provider.dart';

import '../../../utils/constants.dart';
import '../../controller/providers/ship_rocket_orders_provider.dart';
import '../../routes/app_router.dart';
import '../../utils/common_utils.dart';
import '../../utils/navigation_helper.dart';
import '../../widgets/app_bar_widgets/common_app_bar_widget.dart';

class AllOrdersLabel extends StatefulWidget {
  final String title;
  final String? from;
  final String? tabIndex;
  final String? shipmentId;

  const AllOrdersLabel(
      {Key? key,
      required this.title,
      this.from,
      this.tabIndex,
      this.shipmentId})
      : super(key: key);

  @override
  State<AllOrdersLabel> createState() => _LabelsScreenState();
}

class _LabelsScreenState extends State<AllOrdersLabel> {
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

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchAndLoadPdf();
    });
  }

  Future<void> _fetchAndLoadPdf() async {
    try {
      final shipmentId = widget.shipmentId;

      if (shipmentId == null || shipmentId.isEmpty) {
        throw Exception('Order ID is missing');
      }

      // API call happens here, from this screen.
      await context.read<ShipRocketOrdersProvider>().fetchLabel(
          context: context, type: widget.from.toString(), orderId: shipmentId);

      if (!mounted) return;

      // API must store the PDF bytes before this line.
      final bytes = LabelPdfStore.get(shipmentId);

      if (bytes == null || bytes.isEmpty) {
        throw Exception('PDF bytes not found after API call');
      }

      pdfBytes = bytes;

      final blob = html.Blob(<Object>[bytes], 'application/pdf');

      displayPdfUrl = html.Url.createObjectUrlFromBlob(blob);

      ui_web.platformViewRegistry.registerViewFactory(
        viewType,
        (int viewId) {
          return html.IFrameElement()
            ..src = displayPdfUrl!
            ..title = 'Shipping Label PDF'
            ..style.border = 'none'
            ..style.width = '100%'
            ..style.height = '100%';
        },
      );

      setState(() {
        isLoading = false;
        errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Unable to load label: $e';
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
    return Scaffold(
      backgroundColor: gBgColor,
      appBar: CommonAppBarWidget(
        showTitleText: true,
        appBarHeight: 8,
        title: widget.title,
        onBackTap: () => _goBack(context),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(1.w),
          child: Column(
            children: [
              Expanded(
                child: isLoading
                    ? const LoadingIndicator()
                    : errorMessage != null
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Text(errorMessage!,
                                  textAlign: TextAlign.center),
                            ),
                          )
                        : displayPdfUrl == null
                            ? const Center(child: Text('PDF not available'))
                            : Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                    color: gWhiteColor,
                                    borderRadius: BorderRadius.circular(12)),
                                clipBehavior: Clip.antiAlias,
                                child: HtmlElementView(viewType: viewType),
                              ),
              ),

              // if (!isLoading &&
              //     errorMessage == null &&
              //     displayPdfUrl != null)
              //   Padding(
              //     padding: EdgeInsets.symmetric(vertical: 1.h),
              //     child: ButtonWidget(
              //       text: 'Open PDF for Printing',
              //       onPressed: printLabel,
              //       isLoading: isPrinting,
              //       radius: 8,
              //     ),
              //   ),
            ],
          ),
        ),
      ),
    );
  }

  void _goBack(BuildContext context) {
    switch (widget.from) {
      case 'program':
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
