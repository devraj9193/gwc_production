import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/controller/providers/repeat_analysis_provider.dart';
import 'package:gwc_shipping_web/controller/providers/ship_rocket_orders_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'controller/providers/awb_details_provider.dart';
import 'routes/app_router.dart';
import 'utils/gwc_apis.dart';

import 'controller/providers/auth_provider.dart';
import 'controller/providers/order_lists_provider.dart';
import 'controller/providers/summary_provider.dart';
import 'controller/providers/shipping_orders_provider.dart';
import 'controller/providers/additional_orders_provider.dart';
import 'controller/providers/custom_order_temp_providers.dart';
import 'controller/providers/file_upload_provider.dart';
import 'controller/providers/user_leave_provider.dart';
import 'controller/providers/profile_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GwcApi.preferences = await SharedPreferences.getInstance();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return FlutterSizer(
      builder: (context, orientation, screenType) {
        return MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => AuthProvider()),
            ChangeNotifierProvider(create: (_) => OrderListsProvider()),
            ChangeNotifierProvider(create: (_) => ShipRocketOrdersProvider()),
            ChangeNotifierProvider(create: (_) => SummaryProvider()),
            ChangeNotifierProvider(create: (_) => ShippingOrdersProvider()),
            ChangeNotifierProvider(create: (_) => AdditionalOrdersProvider()),
            ChangeNotifierProvider(create: (_) => CustomOrderTempProviders()),
            ChangeNotifierProvider(create: (_) => RepeatAnalysisProvider()),
            ChangeNotifierProvider(create: (_) => FileUploadProvider()),
            ChangeNotifierProvider(create: (_) => UserLeaveProvider()),
            ChangeNotifierProvider(create: (_) => ProfileProvider()),
            ChangeNotifierProvider(create: (_) => AwbDetailsProvider()),
          ],
          child: MaterialApp.router(
            debugShowCheckedModeBanner: false,
            routerConfig: appRouter,
            scrollBehavior: MyCustomScrollBehavior(),
          ),
        );
      },
    );
  }
}

class MyCustomScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<ui.PointerDeviceKind> get dragDevices => {
    ui.PointerDeviceKind.touch,
    ui.PointerDeviceKind.mouse,
    ui.PointerDeviceKind.trackpad,
  };
}
