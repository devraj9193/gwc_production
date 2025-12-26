import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

class CommonDivider extends StatelessWidget {
  final double verticalMargin;
  final double horizontalMargin;
  final Color color;
  final double thickness;

  const CommonDivider({
    Key? key,
    this.verticalMargin = 1,
    this.horizontalMargin = 0.0,
    this.color = Colors.grey,
    this.thickness = 1.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: thickness,
      margin: EdgeInsets.symmetric(
        vertical: verticalMargin.h,
        horizontal: horizontalMargin.w,
      ),
      color: color.withOpacity(0.8),
    );
  }
}
