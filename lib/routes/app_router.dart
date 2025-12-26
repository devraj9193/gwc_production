import 'package:go_router/go_router.dart';

import '../controller/model/shipping_orders_model/order_lists_model.dart';
import '../screens/orders_screens/shipping_details_screen.dart';
import '../splash_screen.dart';
import '../dashboard_screen.dart';
import '../screens/login_screens/shipping_login.dart';
import '../common_widget/tracking/labels_screen.dart';
import '../common_widget/tracking/welcome_letter.dart';
import '../utils/gwc_apis.dart';

final GoRouter appRouter = GoRouter(
  // initialLocation: '/',
  redirect: (context, state) {
    final prefs = GwcApi.preferences!;
    final isLoggedIn = prefs.getBool(GwcApi.isLogin) ?? false;

    final path = state.uri.path; // ✅ IMPORTANT

    // ✅ Allow deep links on refresh
    if (path == '/welcome_letter' ||
        path == '/shipping-details' ||
        path == '/labels') {
      return null;
    }

    if (path == '/') {
      return isLoggedIn ? '/dash' : '/login';
    }

    if (!isLoggedIn && path != '/login') {
      return '/login';
    }

    if (isLoggedIn && path == '/login') {
      return '/dash';
    }

    return null;
  },
  routes: [
    /// Splash
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),

    /// Login
    GoRoute(
      path: '/login',
      builder: (context, state) => const ShippingLogin(),
    ),

    /// Dashboard (tab + index safe on refresh)
    GoRoute(
      path: '/dash',
      builder: (context, state) {
        final index =
            int.tryParse(state.uri.queryParameters['index'] ?? '0') ?? 0;
        final tapIndex =
            int.tryParse(state.uri.queryParameters['tab'] ?? '0') ?? 0;

        return DashboardScreen(
          index: index,
          tapIndex: tapIndex,
        );
      },
    ),

    /// Shipping Details (BIG params screen)
    GoRoute(
      path: '/shipping-details',
      builder: (context, state) {
        final qp = state.uri.queryParameters;
        final extra = state.extra as Map<String, dynamic>?;

        return ShippingDetailsScreen(
          tapIndex: qp['tapIndex'],
          userName: qp['userName'],
          id: qp['id'],
          address: qp['address'],
          addressNo: qp['addressNo'],
          city: qp['city'],
          state: qp['state'],
          country: qp['country'],
          pinCode: qp['pinCode'],
          status: qp['status'],
          userId: qp['userId'],
          patientId: qp['patientId'],
          notes: qp['notes'],
          finalDiagnosis: qp['finalDiagnosis'],

          // ✅ BOOLEANS FROM EXTRA (same as List<Orders>)
          isTracking: extra?['isTracking'] ?? false,
          isPacked: extra?['isPacked'] ?? false,
          isJain: extra?['isJain'] ?? false,
          isPriority: extra?['isPriority'] ?? false,
          isRtoAndDelivered: extra?['isRtoAndDelivered'] ?? false,
          showAddressNo: extra?['showAddressNo'] ?? false,

          // ✅ list
          label: extra?['label'] as List<Orders>?,
        );
      },
    ),

    /// Labels
    GoRoute(
      path: '/labels',
      builder: (context, state) {
        final qp = state.uri.queryParameters;

        return LabelsScreen(
          label: qp['label'] ?? '',
          title: qp['title'] ?? '',
          courierName: qp['courier'] ?? '',
        );
      },
    ),

    /// Welcome Letter
    GoRoute(
      path: '/welcome_letter',
      builder: (context, state) {
        final qp = state.uri.queryParameters;

        return WelcomeLetterScreen(
          userName: qp['userName'] ?? '',
          from: qp['from'],
          id: qp['id'], // add this
        );
      },
    ),

  ],
);
