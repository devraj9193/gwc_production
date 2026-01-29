import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../utils/constants.dart';

class LabelWidget extends StatelessWidget {
  final String text;
  final bool isRequired;
  final Color clr;
  final Widget child;
  const LabelWidget({
    super.key,
    required this.text,
    this.isRequired = false,
    this.clr = gHintTextColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: text,
            style: TextStyle(
              color: clr,
              fontFamily: fontMedium,
              fontSize: fontSize12,
            ),
            children: isRequired
                ? [
              const TextSpan(
                text: ' *',
                style: TextStyle(color: gSecondaryColor),
              )
            ]
                : [],
          ),
        ),
        SizedBox(height: 1.5.h),
        child,
      ],
    );
  }
}
