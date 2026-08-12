import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../controller/providers/auth_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/loading_indicator.dart';

class ButtonWidget extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Color? color;
  final Color? textColor;
  final Color? loadingColor;
  final Color? borderClr;
  final double? radius;
  final EdgeInsets? padding;
  final double? buttonHeight;
  final double? fontSize;
  final String? font;
  final bool isLabel;

  /// OPTIONAL ICON
  final IconData? icon;
  final Color? iconColor;
  final double? iconSize;

  const ButtonWidget({
    Key? key,
    required this.text,
    required this.onPressed,
    required this.isLoading,
    this.isLabel = false,
    this.color,
    this.textColor,
    this.loadingColor,
    this.radius,this.borderClr,
    this.padding,
    this.buttonHeight,
    this.fontSize,
    this.font,this.icon,
    this.iconColor,
    this.iconSize,
  }) : super(key: key);

  @override
  State<ButtonWidget> createState() => _ButtonWidgetState();
}

class _ButtonWidgetState extends State<ButtonWidget> {
  @override
  Widget build(BuildContext context) {
    Color buttonColor = widget.color ?? gSecondaryColor;
    Color buttonTextColor = widget.textColor ?? gWhiteColor;
    Color loadingButtonColor = widget.loadingColor ?? gWhiteColor;
    double borRadius = widget.radius ?? 30.0;
    String buttonFont = widget.font ?? fontMedium;
    double fontSize = widget.fontSize ?? fontSize10;

    return Consumer<AuthProvider>(builder: (context, auth, _) {
      // ✅ Hide button if user is restricted AND isLabel is false
      // print("isRestricted: ${auth.isRestricted}, isLabel: ${widget.isLabel}, email: ${auth.userEmail}");

      if (auth.isRestricted && !widget.isLabel) {
        return const SizedBox.shrink();
      }

      return SizedBox(
        height: widget.buttonHeight ?? 4.h, // height optional
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: buttonColor,
            alignment: Alignment.center,
            padding: widget.padding ??
                EdgeInsets.symmetric(vertical: 1.h, horizontal: 3.w),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(borRadius),
              side: BorderSide(
                color: widget.borderClr ?? Colors.transparent,
                width: 1,
              ),
            ),
          ),
          onPressed: widget.isLoading ? null : widget.onPressed,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // 👇 reserve width using text
              Opacity(
                opacity: 0,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.icon != null)
                      Padding(
                        padding: const EdgeInsets.only(
                          right: 8,
                        ),
                        child: Icon(
                          widget.icon,
                          size: widget.iconSize ?? 18,
                        ),
                      ),
                    Text(
                      widget.text,
                      style: TextStyle(
                        fontFamily: buttonFont,
                        fontSize: fontSize12,
                      ),
                    ),
                  ],
                ),
              ),

              widget.isLoading
                  ? SizedBox(
                height: 18,
                width: 40,
                child: LoadingIndicator(
                  color: loadingButtonColor,
                  size: 15,
                ),
              )
                  : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.icon != null)
                    Padding(
                      padding: const EdgeInsets.only(
                        right: 8,
                      ),
                      child: Icon(
                        widget.icon,
                        color: widget.iconColor ?? buttonTextColor,
                        size: widget.iconSize ?? 18,
                      ),
                    ),
                  Text(
                    widget.text,
                    style: TextStyle(
                      fontFamily: buttonFont,
                      color: buttonTextColor,
                      fontSize:
                      fontSize12,
                    ),
                  ),
                ],
              ),
            ],
          ),
          // child: Center(
          //   child: widget.isLoading
          //       ? buildThreeBounceIndicator(color: loadingButtonColor)
          //       : Text(
          //     widget.text,
          //     style: TextStyle(
          //       fontFamily: buttonFont,
          //       color: buttonTextColor,
          //       fontSize: fontSize,
          //     ),
          //   ),
          // ),
        ),
      );
    });
  }
}
