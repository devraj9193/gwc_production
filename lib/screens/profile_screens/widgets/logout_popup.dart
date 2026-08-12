import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:go_router/go_router.dart';

import '../../../common_widget/button/button_widget.dart';
import '../../../utils/constants.dart';
import '../../../utils/gwc_apis.dart';
import '../../../utils/navigation_helper.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/common_dialog.dart';
import '../../login_screens/shipping_login.dart';

class CommonLogoutDialog {
  static void show({required BuildContext context}) {
    final responsive = ResponsiveHelper(context);

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Logout Dialog",
      barrierColor: gBlackColor.withAlpha(115),
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (_, __, ___) => const SizedBox(),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curvedAnimation =
            CurvedAnimation(parent: animation, curve: Curves.easeOutBack);

        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: curvedAnimation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.1),
                end: Offset.zero,
              ).animate(curvedAnimation),
              child: Center(
                child: CommonDialog(
                  title: "Logout",
                  centerTitle: true,
                  width: responsive.isDesktop ? 40 : double.maxFinite,
                  isButtons: false,
                  radius: 22,
                  content: _logoutPopup(context, responsive),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  static Widget _logoutPopup(
      BuildContext context, ResponsiveHelper responsive) {
    final pref = GwcApi.preferences!;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: responsive.isMobile ? 9.h : 10.h,
          width: responsive.isMobile ? 9.h : 10.h,
          decoration: BoxDecoration(
            color: gSecondaryColor.withAlpha(20),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.logout_rounded,
            color: gSecondaryColor,
            size: responsive.isMobile ? 4.h : 4.5.h,
          ),
        ),
        SizedBox(height: 2.h),
        Text(
          "We will miss you 👋",
          style: TextStyle(
            fontSize: responsive.isMobile ? 16.dp : 13.dp,
            fontFamily: fontBold,
            fontWeight: FontWeight.w700,
            color: gBlackColor,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 1.h),
        Text(
          "Do you really want to logout from your account?",
          textAlign: TextAlign.center,
          style: TextStyle(
            color: gTextColor,
            fontSize: responsive.isMobile ? 11.dp : 9.dp,
            fontFamily: fontMedium,
            height: 1.5,
          ),
        ),
        SizedBox(height: 3.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ButtonWidget(
              onPressed: () async {
                Navigator.pop(context);
                await pref.clear();

                if (context.mounted) {
                  GoRouter.of(context).go('/login');
                }
              },
              text: "Yes, Logout",
              isLoading: false,isLabel: true,
              radius: 8,
            ),
            SizedBox(width: 2.w),
            ButtonWidget(
              onPressed: () {
                Navigator.pop(context);
              },
              text: "Cancel",
              isLoading: false,
              radius: 8,
              color: gWhiteColor,isLabel: true,
              textColor: gSecondaryColor,
            ),
          ],
        ),
        SizedBox(height: 4.h),
      ],
    );
  }
}
