import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:go_router/go_router.dart';
import 'package:gwc_shipping_web/utils/gwc_apis.dart';
import 'package:im_animations/im_animations.dart';
import 'utils/constants.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  // final pref = GwcApi.preferences!;
  //
  // @override
  // void initState() {
  //   super.initState();
  //   _handleNavigation();
  // }
  //
  // Future<void> _handleNavigation() async {
  //   await Future.delayed(const Duration(seconds: 2));
  //   if (!mounted) return;
  //
  //   // ✅ CURRENT URL (WORKING)
  //   final location = GoRouterState.of(context).uri.toString();
  //
  //   debugPrint("Splash current URL => $location");
  //
  //   // ✅ Allow deep links (refresh safe)
  //   if (location.startsWith('/welcome_letter') ||
  //       location.startsWith('/shipping-details') ||
  //       location.startsWith('/labels')) {
  //     return;
  //   }
  //
  //   final isLoggedIn = pref.getBool(GwcApi.isLogin) ?? false;
  //
  //   if (isLoggedIn) {
  //     context.go('/dash');
  //   } else {
  //     context.go('/login');
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: gWhiteColor,
      body: Center(
        child: HeartBeat(
          beatsPerMinute: 25,
          child: Image(
            width: 50.w,
            height: 50.h,
            image: const AssetImage(
              "assets/images/Gut wellness logo.png",
            ),
          ),
        ),
      ),
    );
  }
}
