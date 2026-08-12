import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import '../../notification_screen.dart';
import '../../utils/constants.dart';
import '../../utils/navigation_helper.dart';
import '../../utils/opacity_to_alpha.dart';
import '../common_divider.dart';

class DashboardAppBar extends StatelessWidget {
  final String? title; // ✅ NEW
  final Widget? child;
  final bool isDrawer;
  final VoidCallback? onDrawerTap;

  const DashboardAppBar({
    super.key,
    this.title,
    this.child,
    this.isDrawer = false,
    this.onDrawerTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.only(
            topLeft: Radius.circular(8), topRight: Radius.circular(8)),
      ),
      child: Column(
        children: [
          Padding(
            padding:
                EdgeInsets.only(left: 1.5.w, top: 2.h, right: 3.w, bottom: 1.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                /// LEFT SIDE
                Row(
                  children: [
                    if (isDrawer)
                      InkWell(
                        onTap: onDrawerTap,
                        child: Icon(
                          Icons.menu_sharp,
                          color: gBlackColor,
                          size: 4.h,
                        ),
                      )
                    else
                      SizedBox(
                        height: 7.h,
                        child: const Image(
                          image: AssetImage("assets/images/logo.png"),
                        ),
                      ),
                    if (title != null) ...[
                      SizedBox(width: 1.w),
                      SelectableText(
                        title!,
                        style: TextStyle(
                          fontSize: fontSize15,
                          fontFamily: fontBold,
                          color: gBlackColor,
                        ),
                      ),
                    ],
                  ],
                ),

                /// RIGHT SIDE
                Row(
                  children: [
                    if (child != null) child!,
                    IconButton(
                      onPressed: () {
                        NavigationHelper.push(
                            context, const NotificationScreen());
                      },
                      icon: Icon(
                        Icons.notifications_outlined,
                        color: newBlackColor,
                        size: 3.5.h,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const CommonDivider(
            thickness: 1.8,
            color: kLineColor,
            opacity: 0.2,
            verticalMargin: 0,
          ),
        ],
      ),
    );
  }
}
