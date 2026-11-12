import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import 'iamge_picker_widget/thumbnail_view.dart';
import 'pdf_view.dart';

class CertificateViewer extends StatelessWidget {
  final String? url;

  const CertificateViewer({super.key, required this.url});

  @override
  Widget build(BuildContext context) {
    bool isPdf(String url) {
      return url.toLowerCase().endsWith('.pdf');
    }

    bool isImage(String url) {
      return url.toLowerCase().endsWith('.png') ||
          url.toLowerCase().endsWith('.jpg') ||
          url.toLowerCase().endsWith('.jpeg') ||
          url.toLowerCase().endsWith('.webp');
    }

    if (url == null || url!.isEmpty) {
      return const Center(
          child: Text("No Certificate Available",
              style: TextStyle(color: Colors.grey)));
    }

    if (isPdf(url!)) {
      return PdfView(pdfUrl: url!, title: '');
    }

    if (isImage(url!)) {
      return Center(
        child: ThumbnailView(
          context: context,
          imageUrl: url!,
          fileName: '',
          width: 25.w,
          height: 25.w,
        ),
      );
    }

    return const Center(
        child: Text("Unsupported file format",
            style: TextStyle(color: Colors.grey)));
  }
}
