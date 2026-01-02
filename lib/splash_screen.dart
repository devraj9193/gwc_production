import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/utils/gwc_apis.dart';
import 'package:im_animations/im_animations.dart';
import 'package:provider/provider.dart';
import 'controller/providers/auth_provider.dart';
import 'utils/constants.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with WidgetsBindingObserver {
  final pref = GwcApi.preferences!;

  @override
  void initState() {
    super.initState();
    Provider.of<AuthProvider>(context, listen: false).checkLoginStatus(context);
  }


  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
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
      ),
    );
  }
}
