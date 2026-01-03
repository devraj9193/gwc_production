import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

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
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: padding ?? const EdgeInsets.all(4),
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
          size: size ?? 2.5.h,
          isIcon: true,
          iconData: icon,
        ),
      ),
    );
  }
}
