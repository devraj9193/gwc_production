import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../utils/constants.dart';
import '../utils/opacity_to_alpha.dart';
import 'common_tooltip_widget.dart';

class CustomerTagIcon extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final Color? iconColor;

  const CustomerTagIcon({
    super.key,
    required this.icon,
    required this.tooltip,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return CommonTooltipWidget(
      message: tooltip,
      iconColor: iconColor ?? gSecondaryColor,
      size: 2.5.h,
      isIcon: true,
      iconData: icon,
    );
  }
}
