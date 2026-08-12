import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../common_widget/button/button_widget.dart';
import '../../../controller/providers/leave_provider.dart';
import '../../../utils/constants.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/app_bar_widgets/common_app_bar_widget.dart';
import '../../../widgets/loading_indicator.dart';
import 'request_leave.dart';
import 'widgets/leave_log.dart';

class LeaveScreen extends StatefulWidget {
  const LeaveScreen({super.key});

  @override
  State<LeaveScreen> createState() => _LeaveScreenState();
}

class _LeaveScreenState extends State<LeaveScreen>
    with TickerProviderStateMixin {
  late AnimationController _topController;
  late AnimationController _bottomController;

  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;
  late Animation<double> _opacityAnimation;

  late Animation<Offset> _bottomAnimation;
  late Animation<double> _bottomFade;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = Provider.of<LeaveProvider>(context, listen: false);
      await provider.fetchUserLeaves(context);
    });

    _topController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _bottomController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    /// WELLNESS CARD

    _scaleAnimation = Tween<double>(begin: .82, end: 1).animate(
      CurvedAnimation(
        parent: _topController,
        curve: Curves.easeOutBack,
      ),
    );

    _rotationAnimation = Tween<double>(begin: -.05, end: 0).animate(
      CurvedAnimation(
        parent: _topController,
        curve: Curves.easeOutQuart,
      ),
    );

    _opacityAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _topController,
        curve: Curves.easeIn,
      ),
    );

    /// OTHER WIDGETS

    _bottomAnimation = Tween<Offset>(
      begin: const Offset(0, .35),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _bottomController,
        curve: Curves.easeOutQuart,
      ),
    );

    _bottomFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _bottomController,
        curve: Curves.easeIn,
      ),
    );

    _topController.forward();

    Future.delayed(
      const Duration(
        milliseconds: 900,
      ),
      () {
        if (mounted) {
          _bottomController.forward();
        }
      },
    );
  }

  @override
  void dispose() {
    _topController.dispose();
    _bottomController.dispose();
    super.dispose();
  }

  Widget bottomAnimation(Widget child) {
    return FadeTransition(
      opacity: _bottomFade,
      child: SlideTransition(
        position: _bottomAnimation,
        child: child,
      ),
    );
  }

  Widget wellnessAnimation(Widget child) {
    return FadeTransition(
      opacity: _opacityAnimation,
      child: AnimatedBuilder(
        animation: _topController,
        builder: (_, c) {
          return Transform.translate(
            offset: Offset(
              (1 - _topController.value) * -140,
              0,
            ),
            child: Transform.rotate(
              angle: _rotationAnimation.value,
              child: Transform.scale(
                scale: _scaleAnimation.value,
                child: c,
              ),
            ),
          );
        },
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    final provider = context.watch<LeaveProvider>();

    return Scaffold(
      backgroundColor: gBgColor,
      appBar: CommonAppBarWidget(
        showLogo: true,appBarHeight: 8,
        onBackTap: () => context.go('/profile'),
        customAction: Padding(
          padding: EdgeInsets.only(right: 2.w),
          child: ButtonWidget(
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
                        child: const Center(child: RequestLeaveDialog()),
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
              horizontal: responsive.isDesktop ? 1.w : 3.w,
              vertical: 1.h,
            ),
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          provider.isLoading(LeaveType.getLeaves)
              ? const Expanded(child: Center(child: LoadingIndicator()))
              : Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal:  3.w,vertical: 2.h),
                    child: wellnessAnimation(
                        LeaveLog(leaves: provider.userLeaves)),
                  ),
                )
        ],
      ),
    );
  }
}
