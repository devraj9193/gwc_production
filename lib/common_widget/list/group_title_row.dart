import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../utils/constants.dart';
import '../../utils/opacity_to_alpha.dart';
import '../../widgets/common_tooltip_widget.dart';

class DateCountSummaryRow extends StatelessWidget {
  final String date;
  final int count;
  final Widget? child;

  const DateCountSummaryRow({
    super.key,
    required this.date,
    required this.count,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 1.h, left: 2.w),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            date,
            style: TextStyle(
              fontSize: fontSize12,
              fontFamily: fontMedium,
              color: Colors.blue,
            ),
          ),
          if (count > 0) ...[
            SizedBox(width: 0.5.w),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: kNumberCircleRed,
                shape: BoxShape.circle,
              ),
              child: Text(
                count.toString(),
                style: TextStyle(
                  fontSize: fontSize09,
                  fontFamily: fontMedium,
                  color: gWhiteColor,
                ),
              ),
            ),
          ],
          child ?? const SizedBox(),
        ],
      ),
    );
  }
}
