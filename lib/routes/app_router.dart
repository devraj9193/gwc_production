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
import '../screens/profile_screens/available_couriers/available_couriers.dart';
import '../screens/profile_screens/check_order_status_screens/order_status.dart';
import '../screens/profile_screens/check_pincode_screens/check_pincode_screen.dart';
import '../screens/profile_screens/leave_screen/leave_screen.dart';
import '../screens/profile_screens/my_profile_details.dart';
import '../screens/ship_rocket_order_list_screens/widget/all_label_view_screen.dart';
import '../splash_screen.dart';
import '../dashboard_screen.dart';
import '../screens/login_screens/shipping_login.dart';
import '../common_widget/tracking/labels_screen.dart';
import '../common_widget/tracking/welcome_letter.dart';
import '../utils/gwc_apis.dart';
import '../utils/shipping_member_storage.dart';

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
  'RTO': 3,
  'delivered': 4,
  'canceled': 5,
  'Incorrect users': 6,
  "Order Search": 7,
};

const customTabs = {
  'orders': 0,
  'partner_assigned': 1,
  'dispatched': 2,
  'RTO': 3,
  'delivered': 4,
  'UnDelivered': 5,
  // 'canceled': 6,
  'Incorrect users': 6,
  "Order Search": 7,
};

const productionDayTabs = {
  'low_Stock': 0,
  'low_stock_raw_materials': 1,
  'production_requirements': 2,
  'stock_approval': 3,
};

const orderSearchTabs = {
  'Incorrect users': 0,
  'Order Search': 1,
};

const procurementTabs = {
  'dispatch_and_logistics': 0,
  'grn': 1,
};

const supplyChainTabs = {'raw_materials': 0};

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

    GoRoute(
      path: '/shipping/:tab',
      builder: (context, state) {
        final tabName = state.pathParameters['tab'] ?? 'approved';
        final tabIndex = shippingTabs[tabName] ?? 0;

        return DashboardScreen(index: 0, tapIndex: tabIndex);
      },
    ),

    GoRoute(
      path: '/additional/:tab',
      builder: (context, state) {
        final tabName = state.pathParameters['tab'] ?? 'pending';
        final tabIndex = additionalTabs[tabName] ?? 0;

        return DashboardScreen(index: 1, tapIndex: tabIndex);
      },
    ),

    GoRoute(
      path: '/custom/:tab',
      builder: (context, state) {
        final tabName = state.pathParameters['tab'] ?? 'orders';
        final tabIndex = customTabs[tabName] ?? 0;

        return DashboardScreen(index: 2, tapIndex: tabIndex);
      },
    ),

// Add this route for Order Search
    GoRoute(
      path: '/order-search/:tab',
      redirect: (context, state) {
        final userString =
            GwcApi.preferences?.getString(ShippingMemberStorage.userDetails);

        if (userString == null) return '/login';

        // ✅ Only Divya user can access Order Search
        if (ShippingMemberStorage.isDivyaUser) {
          return null;
        }

        // ✅ For other users, redirect to default
        return '/shipping/approved';
      },
      builder: (context, state) {
        final tabName = state.pathParameters['tab'] ?? 'Incorrect users';

        final tabIndex = orderSearchTabs[tabName] ?? 0;

        return DashboardScreen(index: 0, tapIndex: tabIndex);
      },
    ),

    GoRoute(
      path: '/daily-checks',
      redirect: (context, state) {
        final userString =
            GwcApi.preferences?.getString(ShippingMemberStorage.userDetails);

        if (userString == null) return '/login';

        if (ShippingMemberStorage.isAjayUser) {
          return null;
        }

        return '/shipping/approved';
      },
      builder: (context, state) => const DashboardScreen(index: 3, tapIndex: 0),
    ),

    GoRoute(
      path: '/products',
      redirect: (context, state) {
        final userString =
            GwcApi.preferences?.getString(ShippingMemberStorage.userDetails);

        if (userString == null) return '/login';

        if (ShippingMemberStorage.isAjayUser) {
          return null;
        }

        return '/shipping/approved';
      },
      builder: (context, state) => const DashboardScreen(index: 4, tapIndex: 0),
    ),

    GoRoute(
      path: '/production-day/:tab',
      redirect: (context, state) {
        final userString =
            GwcApi.preferences?.getString(ShippingMemberStorage.userDetails);

        if (userString == null) return '/login';

        if (ShippingMemberStorage.isAjayUser) {
          return null;
        }

        return '/shipping/approved';
      },
      builder: (context, state) {
        final tabName = state.pathParameters['tab'] ?? 'low_Stock';
        final tabIndex = productionDayTabs[tabName] ?? 0;
        return DashboardScreen(index: 5, tapIndex: tabIndex);
      },
    ),

    GoRoute(
      path: '/po-item-tracking',
      redirect: (context, state) {
        final userString =
            GwcApi.preferences?.getString(ShippingMemberStorage.userDetails);

        if (userString == null) return '/login';

        if (ShippingMemberStorage.isAjayUser) {
          return null;
        }

        return '/shipping/approved';
      },
      builder: (context, state) => const DashboardScreen(index: 6, tapIndex: 0),
    ),

    GoRoute(
      path: '/procurement/:tab',
      redirect: (context, state) {
        final userString =
            GwcApi.preferences?.getString(ShippingMemberStorage.userDetails);

        if (userString == null) return '/login';

        if (ShippingMemberStorage.isAjayUser) {
          return null;
        }

        return '/shipping/approved';
      },
      builder: (context, state) {
        final tabName = state.pathParameters['tab'] ?? 'dispatch_and_logistics';
        final tabIndex = procurementTabs[tabName] ?? 0;
        return DashboardScreen(index: 7, tapIndex: tabIndex);
      },
    ),

    GoRoute(
      path: '/supply-chain/:tab',
      redirect: (context, state) {
        final userString =
            GwcApi.preferences?.getString(ShippingMemberStorage.userDetails);

        if (userString == null) return '/login';

        if (ShippingMemberStorage.isAjayUser) {
          return null;
        }

        return '/shipping/approved';
      },
      builder: (context, state) {
        final tabName = state.pathParameters['tab'] ?? 'raw_materials';
        final tabIndex = supplyChainTabs[tabName] ?? 0;
        return DashboardScreen(index: 8, tapIndex: tabIndex);
      },
    ),

    GoRoute(
      path: '/petty-cash',
      redirect: (context, state) {
        final userString =
            GwcApi.preferences?.getString(ShippingMemberStorage.userDetails);

        if (userString == null) return '/login';

        if (ShippingMemberStorage.isAjayUser) {
          return null;
        }

        return '/shipping/approved';
      },
      builder: (context, state) => const DashboardScreen(index: 9, tapIndex: 0),
    ),

    GoRoute(
      path: '/profile',
      redirect: (context, state) {
        final userString =
        GwcApi.preferences?.getString(ShippingMemberStorage.userDetails);

        if (userString == null) return '/login';

        // ✅ Divya user can access profile
        if (ShippingMemberStorage.isDivyaUser) {
          return null;
        }

        return null; // everyone can access profile
      },
      builder: (context, state) {
        final userString =
        GwcApi.preferences?.getString(ShippingMemberStorage.userDetails);

        int profileIndex = 10; // default for admin/ajay

        if (userString != null) {
          if (ShippingMemberStorage.isAjayUser) {
            profileIndex = 10;
          } else if (ShippingMemberStorage.isDivyaUser) {
            profileIndex = 1; // Profile is index 1 for Divya
          } else {
            profileIndex = 3; // Profile is index 4 for others
          }
        }

        return DashboardScreen(index: profileIndex, tapIndex: 0);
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

            provider.restoreSelectedItem(id: id ?? '', tabIndex: tab ?? '');
          }
        });

        return ShippingDetailsScreen(id: id ?? '', tapIndex: tab ?? '');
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
          from: qp['from'] ?? '',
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

    // ///Custom details
    // GoRoute(
    //   path: '/custom_details',
    //   builder: (context, state) {
    //     final qp = state.uri.queryParameters;
    //     final orderId = qp['orderId'] ?? '';
    //     final tapIndex = qp['tapIndex'];
    //
    //     return UploadPackagePhoto(orderId: orderId, tapIndex: tapIndex);
    //   },
    // ),

    GoRoute(
      path: '/my-profile',
      builder: (context, state) => const MyProfileDetails(),
    ),

    GoRoute(
      path: '/check-pincode',
      builder: (context, state) => const CheckPinCodeScreen(),
    ),

    GoRoute(
      path: '/order-status',
      builder: (context, state) => const OrderStatusScreen(),
    ),

    GoRoute(
      path: '/available-couriers',
      builder: (context, state) => const AvailableCouriers(),
    ),

    GoRoute(
      path: '/user-leaves',
      builder: (context, state) => const LeaveScreen(),
      // const Leaves(),
    ),
  ],
);
