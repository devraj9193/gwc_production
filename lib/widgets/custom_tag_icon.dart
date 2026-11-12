
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../utils/constants.dart';
import '../utils/responsive_helper.dart';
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
    final isDesktop = ResponsiveHelper(context).isDesktop;

    final tooltipIcon = CommonTooltipWidget(
      message: tooltip,
      iconColor: iconColor ?? gSecondaryColor,
      size: isDesktop ? 2.5.h : 2.h,
      isIcon: true,
      iconData: icon,
    );

    // Desktop: retain the existing hover tooltip.
    if (isDesktop) {
      return tooltipIcon;
    }

    // Mobile: show tooltip when tapped.
    return Tooltip(
      message: tooltip,
      triggerMode: TooltipTriggerMode.tap,
      showDuration: const Duration(seconds: 3),
      preferBelow: false,
      child: tooltipIcon,
    );
  }
}
