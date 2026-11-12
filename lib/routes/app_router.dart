import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../common_widget/action_widgets/upload_screens/upload_screen.dart';
import '../common_widget/delivery_update/delivery_update.dart';
import '../common_widget/delivery_update/get_delivery_update.dart';
import '../common_widget/list/all_label_view_screeen.dart';
import '../common_widget/tracking/all_orders_label.dart';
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
  'manually_assigned': 1,
  'packed': 2,
  'dispatched': 3,
  'in_transit': 4,
  'RTO': 5,
  'delivered': 6,
  'canceled': 7,
  'Incorrect users': 8,
  'Incorrect Packed': 9,
  "Resend Order": 10,
  "Order Search": 11,
};

const customTabs = {
  'orders': 0,
  'manually_assigned': 1,
  'partner_assigned': 2,
  'dispatched': 3,
  'RTO': 4,
  'delivered': 5,
  'UnDelivered': 6,
  'UnApproved': 7,
  'Incorrect users': 8,
  'Incorrect Packed': 9,
  "Resend Order": 10,
  "Order Search": 11,
};

const orderSummaryTabs = {
  'additional_orders': 0,
  'custom_orders': 1,
};

const productionDayTabs = {
  'low_Stock': 0,
  'production_requirements': 1,
  'raw_material_stock': 2,
  'stock_approval': 3,
};

const orderSearchTabs = {
  'incorrect-users': 0,
  'incorrect-packed': 1,
  'rto': 2,
  'un-approved': 3,
  'order-search': 4,
};

const procurementTabs = {
  'low_stock_raw_materials': 0,
  'dispatch_and_logistics': 1,
  'grn': 2,
};

const supplyChainTabs = {'raw_materials': 0, 'vendors': 1};

bool _isLoggedIn() {
  return GwcApi.preferences?.getBool(GwcApi.isLogin) ?? false;
}

String? _roleRedirect({required bool allowed}) {
  if (!_isLoggedIn()) {
    return '/login';
  }

  return allowed ? null : '/shipping/approved';
}

int _getProcurementIndex() => 3;

int _getProfileIndex() {
  if (ShippingMemberStorage.isProductionProductsUser) return 2;

  if (ShippingMemberStorage.isDivyaUser) return 1;

  if (ShippingMemberStorage.isShowPriceUser) return 12;

  if (ShippingMemberStorage.canShowExtraMenus) {
    return ShippingMemberStorage.canSeeOrderSummary ? 11 : 10;
  }

  return ShippingMemberStorage.canSeeOrderSummary ? 5 : 4;
}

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

    GoRoute(
      path: '/order-summary/:tab',
      redirect: (context, state) {
        return _roleRedirect(
          allowed: ShippingMemberStorage.canSeeOrderSummary,
        );
      },
      builder: (context, state) {
        final tabName = state.pathParameters['tab'] ?? 'additional_orders';

        final tabIndex = orderSummaryTabs[tabName] ?? 0;

        return DashboardScreen(
          index: 4,
          tapIndex: tabIndex,
        );
      },
    ),

    GoRoute(
      path: '/order-search/:tab',
      redirect: (context, state) {
        return _roleRedirect(
          allowed: ShippingMemberStorage.isDivyaUser,
        );
      },
      builder: (context, state) {
        final tabName = state.pathParameters['tab'] ?? 'incorrect-users';

        final tabIndex = orderSearchTabs[tabName] ?? 0;

        return DashboardScreen(index: 0, tapIndex: tabIndex);
      },
    ),

    GoRoute(
      path: '/daily-checks',
      redirect: (context, state) {
        return _roleRedirect(
            allowed: ShippingMemberStorage.canShowExtraMenus ||
                ShippingMemberStorage.isShowPriceUser);
      },
      builder: (context, state) {
        final isPriceUser = ShippingMemberStorage.isShowPriceUser;
        final hasOrderSummary = ShippingMemberStorage.canSeeOrderSummary;
        final index = isPriceUser ? 8 : (hasOrderSummary ? 5 : 4);

        return DashboardScreen(index: index, tapIndex: 0);
      },
    ),

    GoRoute(
      path: '/products',
      redirect: (context, state) {
        return _roleRedirect(
          allowed: ShippingMemberStorage.canShowExtraMenus ||
              ShippingMemberStorage.isShowPriceUser ||
              ShippingMemberStorage.isProductionProductsUser,
        );
      },
      builder: (context, state) {
        final isPriceUser = ShippingMemberStorage.isShowPriceUser;
        final isRole7 = ShippingMemberStorage.isProductionProductsUser;
        final hasOrderSummary = ShippingMemberStorage.canSeeOrderSummary;

        final index = isRole7
            ? 1
            : isPriceUser
                ? 5
                : (hasOrderSummary ? 6 : 5);

        return DashboardScreen(index: index, tapIndex: 0);
      },
    ),

    GoRoute(
      path: '/production-day/:tab',
      redirect: (context, state) {
        return _roleRedirect(
          allowed: ShippingMemberStorage.canShowExtraMenus ||
              ShippingMemberStorage.isShowPriceUser ||
              ShippingMemberStorage.isProductionProductsUser,
        );
      },
      builder: (context, state) {
        final isPriceUser = ShippingMemberStorage.isShowPriceUser;
        final isRole7 = ShippingMemberStorage.isProductionProductsUser;

        final tabName = state.pathParameters['tab'] ?? 'low_Stock';

        final tabIndex =
            isPriceUser || isRole7 ? 0 : productionDayTabs[tabName] ?? 0;

        final hasOrderSummary = ShippingMemberStorage.canSeeOrderSummary;

        final index = isRole7
            ? 0
            : isPriceUser
                ? 6
                : (hasOrderSummary ? 7 : 6);

        return DashboardScreen(index: index, tapIndex: tabIndex);
      },
    ),

    GoRoute(
      path: '/po-item-tracking',
      redirect: (context, state) {
        return _roleRedirect(
            allowed: ShippingMemberStorage.canShowExtraMenus ||
                ShippingMemberStorage.isShowPriceUser);
      },
      builder: (context, state) {
        final isPriceUser = ShippingMemberStorage.isShowPriceUser;
        final hasOrderSummary = ShippingMemberStorage.canSeeOrderSummary;
        final index = isPriceUser ? 10 : (hasOrderSummary ? 8 : 7);

        return DashboardScreen(index: index, tapIndex: 0);
      },
    ),

    GoRoute(
      path: '/supply-chain/:tab',
      redirect: (context, state) {
        return _roleRedirect(
            allowed: ShippingMemberStorage.canShowExtraMenus ||
                ShippingMemberStorage.isShowPriceUser);
      },
      builder: (context, state) {
        final isPriceUser = ShippingMemberStorage.isShowPriceUser;
        final tabName = state.pathParameters['tab'] ?? 'raw_materials';

        final tabIndex = isPriceUser ? (tabName == 'raw_materials' ? 1 : 0) : 0;

        final hasOrderSummary = ShippingMemberStorage.canSeeOrderSummary;
        final index = isPriceUser ? 7 : (hasOrderSummary ? 9 : 8);

        return DashboardScreen(index: index, tapIndex: tabIndex);
      },
    ),

    GoRoute(
      path: '/stock-out-log',
      redirect: (context, state) {
        return _roleRedirect(allowed: ShippingMemberStorage.isShowPriceUser);
      },
      builder: (context, state) {
        return const DashboardScreen(index: 9, tapIndex: 0);
      },
    ),

    GoRoute(
      path: '/petty-cash',
      redirect: (context, state) {
        return _roleRedirect(
            allowed: ShippingMemberStorage.canShowExtraMenus ||
                ShippingMemberStorage.isShowPriceUser);
      },
      builder: (context, state) {
        final isPriceUser = ShippingMemberStorage.isShowPriceUser;
        final hasOrderSummary = ShippingMemberStorage.canSeeOrderSummary;
        final index = isPriceUser ? 11 : (hasOrderSummary ? 10 : 9);

        return DashboardScreen(index: index, tapIndex: 0);
      },
    ),

    GoRoute(
      path: '/procurement/:tab',
      redirect: (context, state) {
        return _roleRedirect(
          allowed: !ShippingMemberStorage.isDivyaUser,
        );
      },
      builder: (context, state) {
        final tabName =
            state.pathParameters['tab'] ?? 'low_stock_raw_materials';

        return DashboardScreen(
          index: _getProcurementIndex(),
          tapIndex: procurementTabs[tabName] ?? 0,
        );
      },
    ),

    GoRoute(
      path: '/profile',
      redirect: (context, state) {
        return _isLoggedIn() ? null : '/login';
      },
      builder: (context, state) {
        return DashboardScreen(index: _getProfileIndex(), tapIndex: 0);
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
      path: '/all_orders_label',
      builder: (context, state) {
        final qp = state.uri.queryParameters;

        return AllOrdersLabel(
          title: qp['title'] ?? 'Shipping Label',
          shipmentId: qp['shipmentId'],
          from: qp['from'] ?? '',
          tabIndex: qp['tabIndex'] ?? '',
        );
      },
    ),

    GoRoute(
      path: '/labels',
      builder: (context, state) {
        final qp = state.uri.queryParameters;

        return LabelsScreen(
          label: qp['label'] ?? '',
          title: qp['title'] ?? 'Shipping Label',
          pdfId: qp['pdfId'],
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

        final orderId = qp['orderId'] ?? '';
        final tapIndex = qp['tapIndex'] ?? '0';

        final provider = context.read<AdditionalOrdersProvider>();

        AdditionalOrders? order;

        // Normal navigation
        if (provider.selectedOrder?.id.toString() == orderId) {
          order = provider.selectedOrder;
        }

        // Refresh / direct URL
        if (order == null) {
          order = provider.restoreSelectedOrder();
        }

        if (order != null) {
          return OrderDetailsScreen(
            orderId: order.id.toString(),
            tapIndex: tapIndex,
            isPacked: order.additionalOrderDetails?.status != null,
            isNotPending: order.additionalOrderDetails != null,
          );
        }

        // If provider data is not loaded, load it first
        return FutureBuilder(
          future: Future<void>.microtask(
            () => provider.getShipmentList(),
          ),
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }

            final restoredOrder = provider.restoreSelectedOrder();

            if (restoredOrder == null) {
              return const DashboardScreen(
                index: 1,
                tapIndex: 0,
              );
            }

            return OrderDetailsScreen(
              orderId: restoredOrder.id.toString(),
              tapIndex: tapIndex,
              isPacked: restoredOrder.additionalOrderDetails?.status != null,
              isNotPending: restoredOrder.additionalOrderDetails != null,
            );
          },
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
