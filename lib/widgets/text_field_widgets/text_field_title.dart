import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../utils/constants.dart';

class LabelWidget extends StatelessWidget {
  final String text;
  final bool isRequired;
  final Color clr;
  final Widget child;
  final double? size;
  final double? space;
  /// 🔥 NEW
  final bool isRow;        // row or column layout

  const LabelWidget({
    super.key,
    required this.text,
    this.isRequired = false,
    this.clr = gHintTextColor,
    required this.child,this.space = 1,
    this.size,
    this.isRow = false,
  });

  Widget _label() {
    return RichText(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: clr,
          fontFamily: fontMedium,
          fontSize: size ?? fontSize12,
        ),
        children: isRequired
            ? const [
          TextSpan(
            text: ' *',
            style: TextStyle(color: gSecondaryColor),
          )
        ]
            : [],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    /// ================= COLUMN MODE (DEFAULT) =================
    if (!isRow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label(),
          SizedBox(height: space?.h),
          child,
        ],
      );
    }

    /// ================= ROW MODE =================
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _label(),
        Expanded(child: child),
      ],
    );
  }
}
