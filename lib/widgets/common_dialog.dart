import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../common_widget/button/button_widget.dart';
import '../utils/constants.dart';

class CommonDialog extends StatelessWidget {
  final String title;
  final Widget content;
  final String? primaryButtonText;
  final VoidCallback? onPrimaryPressed;
  final String secondaryButtonText;
  final VoidCallback? onSecondaryPressed;
  final double width;
  final bool isButtons;
  final bool isLoading;
  final Alignment alignment;
  final bool isLabel;
  final double radius;
  final bool centerTitle;

  const CommonDialog({
    super.key,
    required this.title,
    required this.content,
    this.primaryButtonText,
    this.onPrimaryPressed,
    this.secondaryButtonText = "Close",
    this.onSecondaryPressed,
    this.width = 40,
    this.isButtons = false,
    this.isLoading = false,
    this.alignment = Alignment.bottomRight,
    this.isLabel = false,
    this.radius = 8,
    this.centerTitle = false,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final isMobile = !kIsWeb || screenWidth < 600;

    final dialogWidth = isMobile ? screenWidth * 0.94 : width.w;

    final maxDialogHeight = screenHeight * (isMobile ? 0.88 : 0.8);

    return Dialog(
      insetPadding: EdgeInsets.symmetric(
        horizontal: isMobile ? 12 : 40,
        vertical: isMobile ? 16 : 24,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
      ),
      child: SizedBox(
        width: dialogWidth,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            color: gWhiteColor,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ---------- TITLE ----------
              Padding(
                padding: EdgeInsets.only(top: 1.5.h, left: 2.w, right: 1.w),
                child: centerTitle
                    ? Stack(
                        alignment: Alignment.center,
                        children: [
                          Center(
                            child: Text(
                              title,
                              style: TextStyle(
                                fontFamily: fontMedium,
                                fontSize: fontSize14,
                                color: gBlackColor,
                              ),
                            ),
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: Icon(
                                Icons.close,
                                color: gBlackColor,
                                size: 3.h,
                              ),
                            ),
                          ),
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              fontFamily: fontMedium,
                              fontSize: fontSize14,
                              color: gBlackColor,
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: Icon(
                              Icons.close,
                              color: gBlackColor,
                              size: 3.h,
                            ),
                          ),
                        ],
                      ),
              ),

              const Divider(),

              // ---------- CONTENT WITH AUTO HEIGHT + SCROLL ----------
              Flexible(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: maxDialogHeight,
                  ),
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.only(top: 2.h, left: 2.w, right: 2.w),
                      child: content,
                    ),
                  ),
                ),
              ),

              // SizedBox(height: 2.h),

              // ---------- BUTTONS ----------
              if (isButtons)
                Column(
                  children: [
                    const Divider(),
                    Padding(
                      padding:
                          EdgeInsets.only(right: 2.w, bottom: 2.h, top: 1.h),
                      child: Align(
                        alignment: alignment,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ButtonWidget(
                              text: secondaryButtonText,
                              onPressed: onSecondaryPressed ??
                                  () => Navigator.pop(context),
                              isLoading: false, isLabel: isLabel,
                              radius: 5,
                              color: gGreyColor,
                              // buttonWidth: 8.w,
                            ),
                            SizedBox(width: 2.w),
                            ButtonWidget(
                              text: primaryButtonText ?? '',
                              onPressed: onPrimaryPressed ?? () {},
                              isLoading: isLoading, isLabel: isLabel,
                              radius: 5,
                              color: gBlueColor,
                              // buttonWidth: 8.w,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
