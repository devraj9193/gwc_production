import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import '../../utils/constants.dart';
import '../../utils/opacity_to_alpha.dart';

class CustomGroupDivider extends StatelessWidget {
  final bool isLastInGroup;
  final double height;

  const CustomGroupDivider({
    Key? key,
    this.isLastInGroup = false,
    this.height = 1,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: height.h,      // 👈 total vertical space
      thickness: 0.6,        // 👈 actual line thickness      indent: 0,
      endIndent: 0,
      color: isLastInGroup
          ? gSecondaryColor.withAlpha(AlphaHelper.fromOpacity(0.8))
          : gBlackColor.withAlpha(80),
    );
  }
}
