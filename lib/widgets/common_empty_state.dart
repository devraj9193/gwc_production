import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../utils/constants.dart';

class CommonEmptyState extends StatefulWidget {
  final String title;
  final String message;
  final IconData icon;

  const CommonEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.inbox_outlined,
  });

  @override
  State<CommonEmptyState> createState() => _CommonEmptyStateState();
}

class _CommonEmptyStateState extends State<CommonEmptyState>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late AnimationController _floatController;
  late AnimationController _pulseController;

  late Animation<double> _fade;
  late Animation<double> _scale;
  late Animation<double> _slide;

  @override
  void initState() {
    super.initState();

    // Main entrance animation
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(
        0.0,
        0.7,
        curve: Curves.easeOut,
      ),
    );

    _scale = Tween<double>(
      begin: 0.82,
      end: 1,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(
          0.0,
          0.8,
          curve: Curves.easeOutBack,
        ),
      ),
    );

    _slide = Tween<double>(
      begin: 30,
      end: 0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(
          0.15,
          1.0,
          curve: Curves.easeOutCubic,
        ),
      ),
    );

    // Soft floating animation
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);

    // Soft pulse around icon
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _floatController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Opacity(
              opacity: _fade.value,
              child: Transform.translate(
                offset: Offset(0, _slide.value),
                child: Transform.scale(
                  scale: _scale.value,
                  child: child,
                ),
              ),
            );
          },
          child: Container(
            constraints: const BoxConstraints(
              maxWidth: 520,
            ),
            margin: EdgeInsets.symmetric(
              horizontal: 3.w,
              vertical: 3.h,
            ),
            padding: EdgeInsets.symmetric(
              horizontal: 4.w,
              vertical: 5.h,
            ),
            decoration: BoxDecoration(
              color: gWhiteColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: gSecondaryColor.withAlpha(18),
              ),
              boxShadow: [
                BoxShadow(
                  color: gBlackColor.withAlpha(8),
                  blurRadius: 30,
                  spreadRadius: 2,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // =================================================
                // ANIMATED ICON
                // =================================================
                AnimatedBuilder(
                  animation: Listenable.merge([
                    _floatController,
                    _pulseController,
                  ]),
                  builder: (context, child) {
                    final float =
                        math.sin(_floatController.value * math.pi) * 6;

                    final pulse = 1 + (_pulseController.value * 0.04);

                    return Transform.translate(
                      offset: Offset(0, -float),
                      child: Transform.scale(
                        scale: pulse,
                        child: child,
                      ),
                    );
                  },
                  child: SizedBox(
                    width: 130,
                    height: 130,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Outer glow
                        AnimatedBuilder(
                          animation: _pulseController,
                          builder: (context, child) {
                            final size = 105 + (_pulseController.value * 10);

                            return Container(
                              width: size,
                              height: size,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: gSecondaryColor.withAlpha(5),
                                border: Border.all(
                                  color: gSecondaryColor.withAlpha(
                                    12,
                                  ),
                                  width: 1,
                                ),
                              ),
                            );
                          },
                        ),

                        // Dashed-style decorative circles
                        Container(
                          width: 88,
                          height: 88,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: gSecondaryColor.withAlpha(10),
                            border: Border.all(
                              color: gSecondaryColor.withAlpha(25),
                              width: 1.5,
                            ),
                          ),
                        ),

                        // Main icon container
                        Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                gSecondaryColor.withAlpha(35),
                                gSecondaryColor.withAlpha(15),
                              ],
                            ),
                            border: Border.all(
                              color: gSecondaryColor.withAlpha(35),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: gSecondaryColor.withAlpha(18),
                                blurRadius: 18,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Icon(
                            widget.icon,
                            size: 31,
                            color: gSecondaryColor.withAlpha(190),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 2.5.h),
                Text(
                  widget.title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: fontSize16,
                    fontFamily: fontBold,
                    color: gBlackColor,
                    height: 1.2,
                  ),
                ),
                SizedBox(height: 1.h),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Text(
                    widget.message,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: fontSize11,
                      fontFamily: fontBook,
                      color: gHintTextColor,
                      height: 1.5,
                    ),
                  ),
                ),
                SizedBox(height: 2.2.h),
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 1.2.w, vertical: 0.7.h),
                  decoration: BoxDecoration(
                    color: gSecondaryColor.withAlpha(10),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: gSecondaryColor.withAlpha(150),
                        ),
                      ),
                      SizedBox(width: 0.5.w),
                      Text(
                        "Nothing to display",
                        style: TextStyle(
                          fontSize: fontSize09,
                          fontFamily: fontMedium,
                          color: gSecondaryColor.withAlpha(180),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
