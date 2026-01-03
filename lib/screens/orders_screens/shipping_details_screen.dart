import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/widgets/loading_indicator.dart';
import 'package:provider/provider.dart';

import '../../common_widget/action_widgets/action_widget.dart';
import '../../common_widget/details_screen/user_info.dart';
import '../../controller/model/shipping_orders_model/order_lists_model.dart';
import '../../controller/providers/auth_provider.dart';
import '../../controller/providers/order_lists_provider.dart';
import '../../routes/app_router.dart';
import '../../utils/common_utils.dart';
import '../../utils/constants.dart';
import '../../utils/navigation_helper.dart';
import '../../widgets/shipping_grid_view_data.dart';
import '../../widgets/widgets.dart';
import 'common_screen/shipping_grid_view_widget.dart';
import 'shipping_product_screen/packed_product_details.dart';
import 'shipping_product_screen/paused_packed_details.dart';
import 'shipping_product_screen/shipping_product_screen.dart';

class ShippingDetailsScreen extends StatelessWidget {
  final String id;
  final String tapIndex;

  const ShippingDetailsScreen({
    super.key,
    required this.id,
    required this.tapIndex,
  });

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final provider = context.watch<OrderListsProvider>();

    if (provider.selectedItem == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (tapIndex == '5') {
          await provider.fetchDeliveredAndOrders(1);
        } else {
          await provider.getShipmentList(1);
        }

        provider.restoreSelectedItem(
          id: id,
          tabIndex: tapIndex,
        );
      });

      return const Scaffold(
        body: Center(child: LoadingIndicator()),
      );
    }

    dynamic item = provider.selectedItem;

// ✅ Web refresh recovery
    if (item == null) {
      if (tapIndex == '5') {
        item = provider.combinedDeliveredAndOrders
            .where((e) => e['patient']?.id?.toString() == id)
            .cast<Map<String, dynamic>?>()
            .firstOrNull;
      } else {
        item = provider.pending
            .cast<dynamic>()
            .followedBy(provider.paused)
            .followedBy(provider.dispatch)
            .followedBy(provider.inTransit)
            .followedBy(provider.rto)
            .firstWhere(
              (e) => e.id.toString() == id,
          orElse: () => null,
        );
      }
    }

    if (item == null) {
      return const Scaffold(
        body: Center(child: LoadingIndicator()),
      );
    }

    /// -------- NORMALIZE DATA (Delivered vs Others) --------
    final patient = tapIndex == '5' ? item['patient'] : item.patient;
    final List<Orders> orders =
    tapIndex == '5' ? List<Orders>.from(item['orders']) : item.orders ?? [];

    final order = orders.isNotEmpty ? orders.first : null;

    final userName = patient?.user?.name ?? '';
    final status = getStatus(item, tapIndex);
    final address = patient?.user?.address ?? '';
    final addressNo = patient?.address2 ?? '';
    final city = patient?.city ?? '';
    final state = patient?.state ?? '';
    final country = patient?.country ?? '';
    final pinCode = patient?.user?.pincode ?? '';
    final patientId = patient?.id?.toString();

    final isManifestSubmitted =
    tapIndex == '5' ? item['isManifestSubmitted'] : item.isManifestSubmitted;

    final isJain = tapIndex == '5' ? item['isJain'] == true : item.isJain == true;
    final isPriority =
    tapIndex == '5' ? item['isRepeat'] == true : item.isRepeat == true;

    final isPacked = tapIndex == '2' || tapIndex == '3';
    final isRtoAndDelivered = tapIndex == '4' || tapIndex == '5';

    final isLabelEmpty = orders.isEmpty;

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: gWhiteColor,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 3.w),
                child: buildAppBar(
                      () {
                        final tabName = tabNameFromIndex(
                          index: tapIndex,
                          tabMap: shippingTabs,
                          defaultTab: 'approved',
                        );
                        NavigationHelper.goReplace(context, '/shipping/$tabName');
                      },
                  customAction: true,
                  actions: [
                    ActionWidget(
                      onShoppingItems: () {
                        NavigationHelper.goPush(
                          context,
                          Uri(
                            path: '/old_shipping_product_screen',
                            queryParameters: {"userId": patientId},
                          ).toString(),
                        );
                      },
                      onUpload: () {
                        NavigationHelper.goPush(
                          context,
                          Uri(
                            path: '/upload_screen',
                            queryParameters: {
                              "userName": userName,
                              "address": address,
                              "addressNo": addressNo,
                              "userId": patientId,
                            },
                          ).toString(),
                          extra: {"label": orders},
                        );
                      },
                      onDeliveryUpdate: !isPacked
                          ? null
                          : () {
                        final uri = isManifestSubmitted == "1"
                            ? Uri(
                          path: '/get_delivery_update',
                          queryParameters: {"userId": patientId},
                        )
                            : Uri(
                          path: '/delivery_update',
                          queryParameters: {
                            "userName": userName,
                            "address": address,
                            "addressNo": addressNo,
                            "userId": patientId,
                          },
                        );

                        NavigationHelper.goPush(
                          context,
                          uri.toString(),
                          extra: {"label": orders},
                        );
                      },
                      onCookKitTracking: !isPacked
                          ? null
                          : () {
                        final awb = order?.awbCode ?? '';
                        NavigationHelper.goPush(
                          context,
                          Uri(
                            path: '/kit_tracking',
                            queryParameters: {
                              "awbNumber": awb,
                              "userName": userName,
                            },
                          ).toString(),
                        );
                      },
                    ),
                  ],
                ),
              ),

              /// ---------------- BODY ----------------
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(vertical: 1.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CommonProfileTileWidget(
                        title: "Name : ",
                        subTitle: userName,
                        status: status,
                        showJain: isJain,
                        address2: addressNo,
                        city: city,
                        country: country,
                        state: state,
                        pinCode: pinCode,
                        showRepeat: false,
                        showDispatch: false,
                        showPriority: isPriority,
                        order: orders,
                        showAddressNo: true,
                      ),

                      SizedBox(height: 1.h),

                      ShippingGrid(
                        items: shippingDetails,
                        backgroundColor: gSecondaryColor,
                        iconColor: gWhiteColor,
                        showOnlyThirdItem: isLabelEmpty,
                        onItemTap: isLabelEmpty
                            ? (id) {
                          if (id == "3") {
                            NavigationHelper.goReplace(
                              context,
                              Uri(
                                path: '/welcome_letter',
                                queryParameters: {
                                  'userName': userName,
                                  'userId': patientId,
                                  'id': id,
                                  'tab': tapIndex,
                                },
                              ).toString(),
                            );

                            // Navigator.push(
                            //   context,
                            //   MaterialPageRoute(
                            //     builder: (_) => WelcomeLetterScreen(
                            //       userName: widget.userName ?? '',
                            //     ),
                            //   ),
                            // );
                          }
                        }
                            : (id) {
                          switch (id) {
                            case "1":
                              final uri = Uri(
                                path: '/labels', // ✅ underscore, not hyphen
                                queryParameters: {
                                  "label": order?.manifestUrl ?? '',
                                  "title": "Manifest",
                                  "courierName": order?.courierName ?? '',
                                  "from": 'details',
                                },
                              );

                              NavigationHelper.goPush(
                                context,
                                uri.toString(),
                              );
                              break;
                            case "2":
                              final uri = Uri(
                                path: '/labels', // ✅ underscore, not hyphen
                                queryParameters: {
                                  "label": order?.labelUrl ?? '',
                                  "title": "Shipping Label",
                                  "courierName": order?.courierName ?? '',
                                  "from": 'details',
                                },
                              );

                              NavigationHelper.goPush(
                                context,
                                uri.toString(),
                              );
                              break;
                            case "3":
                              final uri = Uri(
                                path: '/welcome_letter',
                                queryParameters: {
                                  "userName": userName ?? '',
                                  "userId": patientId ?? '',
                                  "id": id,
                                  "tab": tapIndex,
                                },
                              );

                              NavigationHelper.goPush(context, uri.toString());

                              break;
                          }
                        },
                      ),

                      SizedBox(height: 1.h),

                      _buildBody(
                        auth: auth,
                        userId: patientId,
                        isPacked: isPacked,
                        isRtoAndDelivered: isRtoAndDelivered,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String getStatus(dynamic item, String tapIndex) {
    // ✅ Approved tab
    if (tapIndex == '0') {
      return item.status ?? '';
    }

    // ✅ Delivered tab (Map)
    if (tapIndex == '5') {
      final orders = item['orders'] as List<Orders>?;
      return orders != null && orders.isNotEmpty
          ? orders.first.status ?? ''
          : '';
    }

    // ✅ All other tabs
    final orders = item.orders as List<Orders>?;
    return orders != null && orders.isNotEmpty
        ? orders.first.status ?? ''
        : '';
  }

  Widget _buildBody({
    required AuthProvider auth,
    required String? userId,
    required bool isPacked,
    required bool isRtoAndDelivered,
  }) {
    if (auth.isRestricted || isRtoAndDelivered) {
      return ShippingProductScreen(userId: userId ?? '');
    }

    if (isPacked) {
      return PackedProductDetails(userId: userId ?? '');
    }

    return Column(
      children: [
        ShippingProductScreen(userId: userId ?? ''),
        SizedBox(height: 5.h),
        PausedPackedDetails(
          id: userId ?? '',
          userId: userId ?? '',
          userName: '',
          note: '',
          pinCode: '',
        ),
      ],
    );
  }
}
