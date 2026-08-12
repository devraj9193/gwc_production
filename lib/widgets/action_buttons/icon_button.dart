import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../utils/constants.dart';

class IconButtonWidget extends StatelessWidget {
  final String msg;
  final IconData icon;
  final VoidCallback onTap;
  final Color? iconColor;
  final Color? bgColor;
  final Color? borderClr;
  final double? size;
  final EdgeInsets? padding;
  final double radius;

  const IconButtonWidget({
    super.key,
    required this.msg,
    required this.icon,
    required this.onTap,
    this.iconColor,
    this.bgColor,
    this.borderClr,
    this.size,
    this.padding,this.radius = 6
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
        message: msg,
        child: InkWell(
              borderRadius: BorderRadius.circular(radius),
              onTap: onTap,
              child: Container(
        padding: padding ?? const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: bgColor ?? gWhiteColor,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(
            color: borderClr ?? borderColor,
          ),
        ),
        child: Icon(
          icon,
          color: iconColor ?? gSecondaryColor,
          size: size ?? 2.5.h,
        ),
              ),),
    );
  }
}