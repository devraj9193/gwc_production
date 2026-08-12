import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../../common_widget/button/button_widget.dart';
import '../../../../utils/constants.dart';
import '../../../../utils/responsive_helper.dart';
import '../../leave_screen/request_leave.dart';

class WelcomeCard extends StatefulWidget {
  final String title;
  final String subTitle;
  const WelcomeCard({super.key, required this.title, required this.subTitle});

  @override
  State<WelcomeCard> createState() => _WelcomeCardState();
}

class _WelcomeCardState extends State<WelcomeCard> {
  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    final isDesktop = responsive.isDesktop;

    return Card(
      color: const Color(0xffFEFAED),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(
          color: Color(0xffFEF3C6),
        ),
      ),
      margin: EdgeInsets.symmetric(vertical: 2.h),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 1.w : 3.w,
          vertical: 2.h,
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: const Color(0xffFEF3C6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.auto_awesome_outlined,
                    color: gMainColor,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: TextStyle(
                          color: gBlackColor,
                          fontSize: fontSize13,
                          fontFamily: fontBold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.subTitle,
                        style: TextStyle(
                          color: gBlackColor,
                          fontSize: fontSize11,
                          fontFamily: fontBook,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isDesktop) _actionButtons(true),
              ],
            ),
            if (!isDesktop) ...[
              SizedBox(height: 2.h),
              Align(
                alignment: Alignment.centerRight,
                child: _actionButtons(false),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _actionButtons(bool isDesktop) {
    return ButtonWidget(
      text: "Request Leave",
      onPressed: () {
        showGeneralDialog(
          context: context,
          barrierDismissible: true,
          barrierLabel: "Logout Dialog",
          barrierColor: gBlackColor.withAlpha(45),
          transitionDuration: const Duration(milliseconds: 400),
          pageBuilder: (
            context,
            animation,
            secondaryAnimation,
          ) {
            return const SizedBox();
          },
          transitionBuilder:
              (context, animation, secondaryAnimation, child) {
            final curvedAnimation = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutBack,
            );

            return FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: curvedAnimation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.1),
                    end: Offset.zero,
                  ).animate(curvedAnimation),
                  child: Center(child: RequestLeaveDialog()),
                ),
              ),
            );
          },
        );
      },
      isLoading: false,
      icon: Icons.add,
      radius: 10,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 1.w : 3.w,
        vertical: 1.h,
      ),
    );
  }
}
