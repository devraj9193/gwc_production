import 'dart:html' as html; // 👈 for userAgent + iframe
import 'dart:ui_web' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../utils/constants.dart';
import 'app_bar_widgets/common_app_bar_widget.dart';
import 'loading_indicator.dart';

class PdfView extends StatefulWidget {
  final String pdfUrl;
  final String title;

  const PdfView({
    super.key,
    required this.pdfUrl,
    required this.title,
  });

  @override
  State<PdfView> createState() => _PdfViewState();
}

class _PdfViewState extends State<PdfView> {
  late final String _viewTypeId;
  bool _isLoading = true; // 👈 loading flag

  @override
  void initState() {
    super.initState();

    print("PDF URL : ${widget.pdfUrl}");
    _viewTypeId = 'pdf-viewer-${DateTime.now().millisecondsSinceEpoch}';

    final userAgent = html.window.navigator.userAgent.toLowerCase();
    final isMobile = userAgent.contains("iphone") ||
        userAgent.contains("ipad") ||
        userAgent.contains("android");

    final String viewerUrl = isMobile
        ? "https://docs.google.com/gview?embedded=true&url=${widget.pdfUrl}"
        : "${widget.pdfUrl}#toolbar=0&navpanes=0&scrollbar=0";

    // Register iframe view
    ui.platformViewRegistry.registerViewFactory(
      _viewTypeId,
      (int viewId) {
        final iframe = html.IFrameElement()
          ..src = viewerUrl
          ..style.border = 'none'
          ..style.width = '100%'
          ..style.height = '100%';

        // 👇 detect when PDF fully loaded
        iframe.onLoad.listen((event) {
          setState(() {
            _isLoading = false;
          });
        });

        return iframe;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                child: CommonAppBarWidget(
                    showLogo: false,
                    showTitleText: true,
                    title: widget.title,
                    onBackTap: () => Navigator.pop(context)),
              ),
              Expanded(
                child: Stack(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Container(
                        margin: EdgeInsets.symmetric(
                            vertical: 2.h, horizontal: 3.w),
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
                        child: HtmlElementView(viewType: _viewTypeId),
                      ),
                    ),
                    if (_isLoading) // 👈 show loader until iframe loaded
                      Center(child: LoadingIndicator())
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
