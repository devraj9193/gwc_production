import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:printing/printing.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../utils/constants.dart';
import '../../../common_widget/button/button_widget.dart';
import '../../utils/navigation_helper.dart';
import '../../widgets/app_bar_widgets/common_app_bar_widget.dart';

class WelcomeLetterScreen extends StatefulWidget {
  final String? userName;
  final String? userId;
  final String? id;
  final String? tabIndex;

  const WelcomeLetterScreen({
    Key? key,
    this.userName,
    this.userId,
    this.tabIndex,
    this.id,
  }) : super(key: key);

  @override
  State<WelcomeLetterScreen> createState() => _WelcomeLetterScreenState();
}

class _WelcomeLetterScreenState extends State<WelcomeLetterScreen> {
  @override
  Widget build(BuildContext context) {
    String name = "Dear ${widget.userName},";
    String titleText1 =
        "We are pleased to have you experience our customized gut detox & healing program.\nOver the next 15 days you will witness first hand how effective 100% natural\nfood & yoga can not just detox, heal & enhance your gut’s immunity but also\nwork as a powerful alternative to the commercialized medical system to improve\nyour gut & gut related issues";

    String titleText2 =
        "This program will not just make you feel better but will also give you a basic\nintroduction on managing your health better with just food & yoga.\nWe hope to see you completely healed & well educated about the role of food &\nyoga in your overall well being at the end of your journey with us.";

    String titleText3 =
        "Wish you a pleasant detox & healing experience\nRegards,";

    String sign = "Gut Wellness Club Team";

    String point = "www.gutwellnessclub.in";

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: gWhiteColor,
        appBar: CommonAppBarWidget(
          showTitleText: true,
          title: "Welcome Letter",
          onBackTap: () {
            NavigationHelper.goReplace(
              context,
              Uri(
                path: '/shipping-details',
                queryParameters: {
                  'id': widget.id,
                  'tab': widget.tabIndex,
                },
              ).toString(),
            );
          },
          customAction: Padding(
            padding: EdgeInsets.only(right: 2.w),
            child: ButtonWidget(
              text: "Print",
              onPressed: () async {
                await Printing.layoutPdf(
                    onLayout: (format) =>
                        _generatePdf(titleText1,
                            titleText2, titleText3, sign, point, name));
              },
              isLoading: false,
              radius: 8,
            ),
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.only(bottom: 1.h, left: 2.w, right: 2.w),
            child: Column(
              children: [
                Expanded(
                  child: PdfPreview(
                    canChangeOrientation: false,
                    canChangePageFormat: false,
                    canDebug: false,
                    maxPageWidth: 700,
                    build: (format) =>
                        _generatePdf(
                          titleText1,
                          titleText2,
                          titleText3,
                          sign,
                          point,
                          name,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<Uint8List> _generatePdf(String titleText1,
      String titleText2,
      String titleText3,
      String sign,
      String point,
      String name,) async {
    final pdf = pw.Document(compress: true);

    /// ✅ Load Fonts (Web Safe)
    final titleFont = await fontFromAssetBundle("assets/font/Charm-Bold.ttf");
    final signFont = await fontFromAssetBundle("assets/font/Amsterdam.otf");
    final pointFont = await fontFromAssetBundle("assets/font/Mirza-Bold.ttf");

    /// ✅ WEB SAFE IMAGE LOADING (IMPORTANT)
    final logoBytes = await rootBundle.load('assets/images/logo.png');
    final image = pw.MemoryImage(logoBytes.buffer.asUint8List());

    pdf.addPage(
      pw.Page(
        margin: const pw.EdgeInsets.all(30),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [

              /// ✅ LOGO
              pw.Center(
                child: pw.Image(
                  image,
                  height: 80,
                ),
              ),

              pw.SizedBox(height: 20),

              /// NAME
              pw.Text(
                name,
                style: pw.TextStyle(
                  font: titleFont,
                  fontSize: 18,
                ),
              ),

              pw.SizedBox(height: 12),

              /// BODY TEXT
              pw.Text(
                titleText1,
                style: pw.TextStyle(font: titleFont, fontSize: 14),
              ),

              pw.SizedBox(height: 10),

              pw.Text(
                titleText2,
                style: pw.TextStyle(font: titleFont, fontSize: 14),
              ),

              pw.SizedBox(height: 10),

              pw.Text(
                titleText3,
                style: pw.TextStyle(font: titleFont, fontSize: 14),
              ),

              pw.SizedBox(height: 15),

              /// SIGNATURE
              pw.Text(
                sign,
                style: pw.TextStyle(font: signFont, fontSize: 18),
              ),

              pw.Spacer(),

              /// FOOTER
              pw.Center(
                child: pw.Text(
                  point,
                  style: pw.TextStyle(font: pointFont, fontSize: 14),
                ),
              ),
            ],
          );
        },
      ),
    );
    return pdf.save();
  }
}
