import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/utils/responsive_helper.dart';

import '../../utils/constants.dart';
import '../../utils/opacity_to_alpha.dart';
import '../../widgets/common_tooltip_widget.dart';

class CommonCircleIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final double? size;
  final Color? iconColor;
  final Color? borderColor;
  final Color? backgroundColor;
  final EdgeInsetsGeometry? padding;

  const CommonCircleIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onTap,
    this.size,
    this.iconColor,
    this.borderColor,
    this.backgroundColor,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveHelper(context).isDesktop;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: padding ?? EdgeInsets.all(isDesktop ? 6 : 4),
        decoration: BoxDecoration(
          color: backgroundColor ?? gWhiteColor,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: borderColor ??
                newLightGreyColor.withAlpha(
                  AlphaHelper.fromOpacity(0.5),
                ),
          ),
        ),
        child: CommonTooltipWidget(
          message: tooltip,
          iconColor: iconColor ?? gSecondaryColor,
          size: size ?? (isDesktop ? 2.5.h : 2.h),
          isIcon: true,
          iconData: icon,
        ),
      ),
    );
  }
}
