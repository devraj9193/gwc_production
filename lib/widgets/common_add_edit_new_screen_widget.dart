import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../common_widget/button/button_widget.dart';
import '../utils/constants.dart';
import '../utils/opacity_to_alpha.dart';
import 'common_divider.dart';

class CommonAddEditNewScreenWidget extends StatelessWidget {
  final String title;
  final Widget child;
  final String? primaryButtonText;
  final VoidCallback? onPrimaryPressed;
  final String secondaryButtonText;
  final VoidCallback? onSecondaryPressed;
  final bool isButtons;
  final bool isLoading;
  const CommonAddEditNewScreenWidget({
    super.key,
    required this.title,
    required this.child,
    this.primaryButtonText,
    this.onPrimaryPressed,
    this.secondaryButtonText = "Close",
    this.onSecondaryPressed,
    this.isButtons = false,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: gBgColor,
      body: SafeArea(
        child: Container(
          margin: const EdgeInsets.all(20.0),
          decoration: BoxDecoration(
            color: gWhiteColor,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(
              color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
            ),
            boxShadow: [
              BoxShadow(
                color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.3)),
                blurRadius: 10,
                offset: const Offset(2, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: 1.5.h, left: 0.w),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: Icon(
                        Icons.arrow_back_ios_new_outlined,
                        color: gBlackColor,
                        size: 3.h,
                      ),
                    ),
                    Text(
                      title,
                      style: TextStyle(
                        color: gBlackColor,
                        fontFamily: fontMedium,
                        fontSize: fontSize15,
                      ),
                    ),
                  ],
                ),
              ),
              const CommonDivider(),
              Expanded(
                child: child,
              ),
              if (isButtons)
                Column(
                  children: [
                    const Divider(),
                    Padding(
                      padding:
                          EdgeInsets.only(right: 2.w, bottom: 2.h, top: 1.h),
                      child: Align(
                        alignment: Alignment.bottomRight,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ButtonWidget(
                              text: secondaryButtonText,
                              onPressed: onSecondaryPressed ??
                                  () => Navigator.pop(context),
                              isLoading: false,
                              radius: 5,
                              color: gGreyColor,
                              // buttonWidth: 8.w,
                            ),
                            SizedBox(width: 2.w),
                            ButtonWidget(
                              text: primaryButtonText ?? '',
                              onPressed: onPrimaryPressed,
                              isLoading: isLoading,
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
