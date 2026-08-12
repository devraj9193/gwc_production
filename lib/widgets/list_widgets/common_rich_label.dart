import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../utils/constants.dart';

class CommonRichText {
  /// Example: Status : Delivered
  /// label = "Status"
  /// value = "Delivered" (bold)
  static Widget labelValue({
    required String label,
    required String value,
    Color labelColor = gHintTextColor,
    Color valueColor = gBlackColor,
    double fontSize = 10,
    bool showColon = true,
    String labelWeight = fontBook,
    String valueWeight = fontMedium,
  }) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: label,
            style: TextStyle(
              color: labelColor,
              fontSize: fontSize.dp,
              fontFamily: labelWeight,
            ),
          ),
          if (showColon)
            TextSpan(
              text: ' : ',
              style: TextStyle(
                color: labelColor,
                fontSize: fontSize.dp,
                fontFamily: labelWeight,
              ),
            ),
          TextSpan(
            text: value,
            style: TextStyle(
              color: valueColor,
              fontSize: fontSize.dp,
              fontFamily: valueWeight,
            ),
          ),
        ],
      ),
    );
  }
}
