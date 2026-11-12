import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/utils/opacity_to_alpha.dart';
import 'package:gwc_shipping_web/widgets/common_card.dart';

import '../../utils/constants.dart';
import '../../utils/responsive_helper.dart';

class DateCountSummaryRow extends StatelessWidget {
  final String date;
  final int count;
  final Widget? child;
  final Color? textColor;
  final double? textSize;
  final String? textFamily;
  final double? totalAmount;

  const DateCountSummaryRow({
    super.key,
    required this.date,
    required this.count,
    this.child,
    this.textColor = gBlueColor,
    this.textSize,
    this.textFamily,
    this.totalAmount,
  });

  @override
  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveHelper(context).isDesktop;
    return Padding(
      padding: EdgeInsets.only(bottom: 1.h, left: isDesktop ? 1.5.w: 3.w),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          /// DATE
          Center(
            child: Text(
              date,
              style: TextStyle(
                fontSize: textSize ?? fontSize12,
                fontFamily: textFamily ?? fontBold,
                color: textColor,
              ),
            ),
          ),

          /// COUNT BADGE
          if (count > 0) ...[
            SizedBox(width: isDesktop ? 0.5.w  :1.w),
            Center(
              child: Container(
                padding:
                    EdgeInsets.symmetric(horizontal: 1.2.w, vertical: 0.6.h),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: textColor?.withAlpha(AlphaHelper.fromOpacity(0.7)),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  count.toString(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: fontSize09,
                    fontFamily: fontMedium,
                    color: gWhiteColor,
                    height: 1,
                  ),
                ),
              ),
            ),
          ],
          if ((totalAmount ?? 0) > 0) ...[
            CommonCard(margin: EdgeInsets.only(left: 0.5.w,right: 0.5.w),
              padding: const EdgeInsets.symmetric(horizontal: 8,vertical: 4),
              borderClr: Colors.green,
              backgroundColor: Colors.green.shade50,
              child: Text(
                "₹${totalAmount!.toStringAsFixed(2)}",
                style: TextStyle(
                  fontSize: fontSize08,
                  fontFamily: fontBold,
                  color: Colors.green,
                ),
              ),
            ),
          ],

          /// RIGHT SIDE CHILD (IMPORTANT FIX)
          if (child != null) ...[
            Padding(
              padding: EdgeInsets.only(left: 1.w, bottom: 0.h),
              child: Align(
                alignment: Alignment.centerLeft,
                child: child!,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
