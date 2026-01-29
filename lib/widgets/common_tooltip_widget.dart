import 'package:flutter/material.dart';

class CommonTooltipWidget extends StatelessWidget {
  final String message;
  final bool isText;
  final bool isImage;
  final bool isIcon;

  final String? text;
  final String? assetPath;
  final IconData? iconData;
  final double size;
  final Color? iconColor;
  final TextStyle? textStyle;

  const CommonTooltipWidget({
    Key? key,
    required this.message,
    this.isText = false,
    this.isImage = false,
    this.isIcon = false,
    this.text,
    this.assetPath,
    this.iconData,
    this.size = 24.0,
    this.iconColor,
    this.textStyle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Widget child;

    if (isImage && assetPath != null) {
      child = Image.asset(assetPath!, height: size);
    } else if (isIcon && iconData != null) {
      child = Icon(iconData, size: size, color: iconColor);
    } else if (isText && text != null) {
      child = SelectableText(text!, style: textStyle ?? TextStyle(fontSize: size));
    } else {
      child = const SizedBox(); // fallback empty
    }

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: Tooltip(
        message: message,
        child: child,
      ),
    );
  }
}
