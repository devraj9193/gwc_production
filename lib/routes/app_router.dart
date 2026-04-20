import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../common_widget/action_widgets/upload_screens/upload_screen.dart';
import '../common_widget/delivery_update/delivery_update.dart';
import '../common_widget/delivery_update/get_delivery_update.dart';
import '../common_widget/tracking/cook_kit_tracking.dart';
import '../controller/model/additional_order_models/get_additional_order_model.dart';
import '../controller/model/shipping_orders_model/order_lists_model.dart';
import '../controller/providers/additional_orders_provider.dart';
import '../controller/providers/order_lists_provider.dart';
import '../screens/additional_order_screens/order_detils_screen.dart';
import '../screens/orders_screens/shipping_details_screen.dart';
import '../screens/orders_screens/shipping_product_screen/old_shipping_product_screen.dart';
import '../screens/ship_rocket_order_list_screens/widget/all_label_view_screen.dart';
import '../splash_screen.dart';
import '../dashboard_screen.dart';
import '../screens/login_screens/shipping_login.dart';
import '../common_widget/tracking/labels_screen.dart';
import '../common_widget/tracking/welcome_letter.dart';
import '../utils/gwc_apis.dart';

const shippingTabs = {
  'approved': 0,
  'paused': 1,
  'ready': 2,
  'in-transit': 3,
  'rto': 4,
  'delivered': 5,
};

const additionalTabs = {
  'pending': 0,
  'packed': 1,
  'dispatched': 2,
  'delivered': 3,
  'canceled': 4,
};

const customTabs = {
  'orders': 0,
  'partner_assigned': 1,
  'dispatched': 2,
  'delivered': 3,
  'canceled': 4,
  'Incorrect users': 5,
};

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  redirect: (context, state) {
    final prefs = GwcApi.preferences;
    final isLoggedIn = prefs?.getBool(GwcApi.isLogin) ?? false;

    final goingToLogin = state.matchedLocation == '/login';
    final goingToSplash = state.matchedLocation == '/';

    // 🔒 Not logged in → always go to login
    if (!isLoggedIn && !goingToLogin) {
      return '/login';
    }

    // 🔒 Logged in → block going back to login or splash
    if (isLoggedIn && (goingToLogin || goingToSplash)) {
      return '/shipping/approved';
    }

    return null; // allow navigation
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
      path: '/shipping/:tab',
      builder: (context, state) {
        final tabName = state.pathParameters['tab'] ?? 'approved';
        final tabIndex = shippingTabs[tabName] ?? 0;

        return DashboardScreen(
          index: 0, // ✅ Shipping
          tapIndex: tabIndex,
        );
      },
    ),

    GoRoute(
      path: '/additional/:tab',
      builder: (context, state) {
        final tabName = state.pathParameters['tab'] ?? 'pending';
        final tabIndex = additionalTabs[tabName] ?? 0;

        return DashboardScreen(
          index: 1, // ✅ Additional
          tapIndex: tabIndex,
        );
      },
    ),

    GoRoute(
      path: '/custom/:tab',
      builder: (context, state) {
        final tabName = state.pathParameters['tab'] ?? 'orders';
        final tabIndex = customTabs[tabName] ?? 0;

        return DashboardScreen(
          index: 2, // ✅ Custom
          tapIndex: tabIndex,
        );
      },
    ),

    GoRoute(
      path: '/repeat',
      builder: (context, state) {
        return const DashboardScreen(
          index: 3,
          tapIndex: 0,
        );
      },
    ),

    GoRoute(
      path: '/repeat/:product',
      builder: (context, state) {
        final product = state.pathParameters['product'];

        return DashboardScreen(
          index: 3,
          tapIndex: 0,
          repeatProduct: product, // ✅ PASS DOWN
        );
      },
    ),

    GoRoute(
      path: '/profile',
      builder: (context, state) {
        return const DashboardScreen(index: 4, tapIndex: 0);
      },
    ),

    /// Shipping Details (BIG params screen)
    GoRoute(
      path: '/shipping-details',
      builder: (context, state) {
        final id = state.uri.queryParameters['id'];
        final tab = state.uri.queryParameters['tab'];

        final provider = context.read<OrderListsProvider>();

        WidgetsBinding.instance.addPostFrameCallback((_) async {
          if (provider.selectedItem == null) {
            if (tab == '5') {
              await provider.fetchDeliveredAndOrders(1);
            } else {
              await provider.getShipmentList(1);
            }

            provider.restoreSelectedItem(
              id: id ?? '',
              tabIndex: tab ?? '',
            );
          }
        });

        return ShippingDetailsScreen(
          id: id ?? '',
          tapIndex: tab ?? '',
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
          courierName: qp['courierName'] ?? '',
          from: qp['from'] ?? '',
          tabIndex: qp['tabIndex'] ?? '',
        );
      },
    ),

    /// All Labels
    GoRoute(
      path: '/all_labels',
      builder: (context, state) {
        final qp = state.uri.queryParameters;

        return AllLabelViewScreen(
          pdfUrl: qp['pdfUrl'] ?? '',
          title: qp['title'] ?? '',
          courierName: qp['courierName'] ?? '',
          tabIndex: qp['tabIndex'] ?? '',
        );
      },
    ),

    /// Welcome Letter
    GoRoute(
      path: '/welcome_letter',
      builder: (context, state) {
        final qp = state.uri.queryParameters;

        return WelcomeLetterScreen(
          userName: qp['userName'],
          userId: qp['userId'],
          id: qp['id'],
          tabIndex: qp['tab'],
        );
      },
    ),

    ///old shipping product screen
    GoRoute(
      path: '/old_shipping_product_screen',
      builder: (context, state) {
        final qp = state.uri.queryParameters;

        return OldShippingProductScreen(
          userId: qp['userId'] ?? '',
        );
      },
    ),

    ///shipping Upload screen
    GoRoute(
      path: '/upload_screen',
      builder: (context, state) {
        final qp = state.uri.queryParameters;
        return UploadScreen(
          userName: qp['userName'] ?? '',
          address: qp['address'] ?? '',
          addressNo: qp['addressNo'] ?? '',
          userId: qp['userId'] ?? '',
          orderId: qp['orderId'],
        );
      },
    ),

    ///shipping get delivery Update
    GoRoute(
      path: '/get_delivery_update',
      builder: (context, state) {
        final qp = state.uri.queryParameters;

        return GetDeliveryUpdate(
          userId: qp['userId'] ?? '',
        );
      },
    ),

    ///shipping Delivery Update
    GoRoute(
      path: '/delivery_update',
      builder: (context, state) {
        final qp = state.uri.queryParameters;
        final extra = state.extra as Map<String, dynamic>?;

        return DeliveryUpdate(
          userName: qp['userName'] ?? '',
          address: qp['address'] ?? '',
          addressNo: qp['addressNo'] ?? '',
          userId: qp['userId'] ?? '',
          label: extra?['label'] as List<Orders>?,
        );
      },
    ),

    ///kit tracking
    GoRoute(
      path: '/kit_tracking',
      builder: (context, state) {
        final qp = state.uri.queryParameters;

        return CookKitTracking(
          awbNumber: qp['awbNumber'] ?? '',
          userName: qp['userName'] ?? '',
        );
      },
    ),

    ///additional details
    GoRoute(
      path: '/additional_details',
      builder: (context, state) {
        final qp = state.uri.queryParameters;

        final provider = context.read<AdditionalOrdersProvider>();

        /// 1️⃣ normal navigation
        AdditionalOrders? order = provider.selectedOrder;

        /// 2️⃣ refresh restore
        order ??= provider.restoreSelectedOrder();

        /// 3️⃣ hard fallback
        if (order == null) {
          return const DashboardScreen(index: 1, tapIndex: 1);
        }

        return OrderDetailsScreen(
          orderId: order.id.toString(),
          tapIndex: qp['tapIndex'] ?? '',
          isPacked: order.additionalOrderDetails?.status != null,
          isNotPending: order.additionalOrderDetails != null,
        );
      },
    ),
  ],
);
