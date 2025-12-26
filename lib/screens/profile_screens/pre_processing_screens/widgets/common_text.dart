import 'package:flutter/material.dart';
import 'package:gwc_shipping_web/utils/constants.dart';

class CommonLabelValueText extends StatelessWidget {
  final String label;
  final String value;
  final Color? labelColor;
  final Color? valueColor;
  final double? fontSize;

  const CommonLabelValueText({
    super.key,
    required this.label,
    required this.value,
    this.labelColor,
    this.valueColor,
    this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        text: '$label: ',
        style: TextStyle(
          fontFamily: fontBook,
          fontSize: fontSize ?? fontSize13,
          color: labelColor ?? gGreyColor,
          height: 1.5,
        ),
        children: [
          TextSpan(
            text: value,
            style: TextStyle(
              fontFamily: fontMedium,
              fontSize: fontSize ?? fontSize15,
              color: valueColor ?? gBlackColor,
              height: 0,
            ),
          ),
        ],
      ),
    );
  }
}
