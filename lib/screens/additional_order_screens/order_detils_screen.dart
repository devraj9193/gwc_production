import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../common_widget/action_widgets/action_widget.dart';
import '../../common_widget/action_widgets/upload_screens/upload_screen.dart';
import '../../common_widget/tracking/welcome_letter.dart';
import '../../controller/model/additional_order_models/get_additional_order_model.dart';
import '../../controller/providers/additional_orders_provider.dart';
import '../../routes/app_router.dart';
import '../../utils/common_screen_widget.dart';
import '../../utils/common_utils.dart';
import '../../utils/constants.dart';
import '../../utils/navigation_helper.dart';
import '../../widgets/app_bar_widgets/common_app_bar_widget.dart';
import '../../widgets/customers_list_widgets.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/shipping_grid_view_data.dart';
import '../orders_screens/common_screen/shipping_grid_view_widget.dart';
import 'widgets/order_status.dart';
import 'widgets/product_details.dart';

class OrderDetailsScreen extends StatefulWidget {
  final String orderId; // ✅ ONLY ID (refresh safe)
  final String? tapIndex;
  final bool isPacked;
  final bool isNotPending;

  const OrderDetailsScreen({
    super.key,
    required this.orderId,
    this.tapIndex,
    this.isPacked = false,
    this.isNotPending = false,
  });

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final provider = context.read<AdditionalOrdersProvider>();

      if (provider.orders.isEmpty && !provider.isLoading) {
        provider.getShipmentList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdditionalOrdersProvider>();

    AdditionalOrders? item;

    try {
      item = [
        ...provider.pending,
        ...provider.manuallyAssigned,
        ...provider.packed,
        ...provider.dispatched,
        ...provider.inTransit,
        ...provider.rto,
        ...provider.delivered,
        ...provider.canceled,
        ...provider.incorrectUsers,
        ...provider.incorrectPacked,
        ...provider.resendOrders,
      ].firstWhere(
        (e) => e.id.toString() == widget.orderId,
      );
    } catch (_) {
      item = null;
    }

    if (item == null) {
      if (provider.isLoading || provider.orders.isEmpty) {
        return const Scaffold(body: Center(child: LoadingIndicator()));
      }

      return const Scaffold(
          body: Center(
              child: Text(
                  'Order details not found. Please go back and try again.')));
    }

    return Scaffold(
      backgroundColor: gTapColor,
      appBar: CommonAppBarWidget(
        showLogo: true,
        onBackTap: () {
          final tabName = tabNameFromIndex(
            index: widget.tapIndex,
            tabMap: additionalTabs,
            defaultTab: 'pending',
          );
          NavigationHelper.goReplace(context, '/additional/$tabName');
        },
        customAction: ActionWidget(
          onUpload: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => UploadScreen(
                  userId: item?.additionalOrderDetails?.additionalRazorpayId
                      ?.toString(),
                  fromAdditionalOrder: true,
                  additionalImage: item?.packageImageUrl,
                ),
              ),
            );
          },
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 1.5.h),
            profileTile("Name : ", item.name ?? ''),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 0.5.h, horizontal: 3.w),
              child: Row(
                children: [
                  SelectableText("Status : ", style: AllListText().otherText()),
                  SelectableText(
                    item.additionalOrderDetails == null
                        ? "Pending"
                        : item.additionalOrderDetails?.status ?? '',
                    style: AllListText().subHeadingText(),
                  ),
                ],
              ),
            ),
            profileTile(
              "Address : ",
              "${item.city}, ${item.state}, ${item.country} - ${item.pincode}.",
            ),
            widget.isNotPending
                ? _buildPackedAndDeliveredDetails(item)
                : Expanded(child: OrderStatus(item: item)),
          ],
        ),
      ),
    );
  }

  /// ---------------- PACKED / DELIVERED DETAILS ----------------
  Widget _buildPackedAndDeliveredDetails(AdditionalOrders item) {
    final screenWidth = MediaQuery.sizeOf(context).width;

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (item.additionalOrderDetails != null) ...[
            profileTile(
                "Shipment Id : ", item.additionalOrderDetails?.shippingId ?? ''),
            profileTile(
                "Order Id : ", item.additionalOrderDetails?.orderId ?? ''),
            profileTile("Ship Rocket Status : ",
                item.additionalOrderDetails?.status ?? ''),
            profileTile(
              "Pickup Schedule : ",
              formatPickup(item.additionalOrderDetails?.pickupScheduledDate),
            ),
          ],
      
          SizedBox(height: 1.h),
      
          ShippingGrid(
            items: shippingDetails,
            backgroundColor: gSecondaryColor,
            iconColor: gWhiteColor,
            onItemTap: (id) async {
              if (id == "1") {
                final url = item.additionalOrderDetails?.manifestUrl ?? '';
      
                if (url.isNotEmpty) {
                  final uri = Uri.tryParse(url);
      
                  if (uri != null && await canLaunchUrl(uri)) {
                    await launchUrl(uri);
                  }
                }
              } else if (id == "2") {
                final uri = Uri(
                  path: '/all_orders_label',
                  queryParameters: {
                    'shipmentId':
                    item.additionalOrderDetails?.shippingId.toString(),
                    'title': item.name.toString(),
                    'tabIndex': widget.tapIndex.toString(),
                    'from': 'additional',
                  },
                );
      
                if (!context.mounted) return;
                NavigationHelper.goReplace(context, uri.toString());
              } else if (id == "3") {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => WelcomeLetterScreen(
                      userName: item.name ?? '',
                    ),
                  ),
                );
              }
            },
          ),
      
          /// ---------------- RESPONSIVE GRID ----------------
          // GridView.builder(
          //   padding: EdgeInsets.symmetric(horizontal: 3.w),
          //   shrinkWrap: true,
          //   physics: const NeverScrollableScrollPhysics(),
          //   gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          //     crossAxisCount: 3, // Always exactly 3 columns
          //     crossAxisSpacing: isMobile ? 1.5.w : 1.w,
          //     mainAxisSpacing: 10,
          //     mainAxisExtent: isMobile ? 65 : 75,
          //   ),
          //   itemCount: 3, // Only 3 action cards
          //   itemBuilder: (context, index) {
          //     final itemGrid = shippingDetails[index];
          //
          //     return GestureDetector(
          //       onTap: () async {
          //         if (itemGrid["id"] == "1") {
          //           final url = item.additionalOrderDetails?.manifestUrl ?? '';
          //
          //           if (await canLaunchUrl(Uri.parse(url))) {
          //             await launch(url);
          //           }
          //         } else if (itemGrid["id"] == "2") {
          //           final uri = Uri(
          //             path: '/all_orders_label',
          //             queryParameters: {
          //               'shipmentId':
          //                   item.additionalOrderDetails?.shippingId.toString(),
          //               'title': item.name.toString(),
          //               'tabIndex': widget.tapIndex.toString(),
          //               'from': 'additional',
          //             },
          //           );
          //
          //           NavigationHelper.goReplace(context, uri.toString());
          //         } else if (itemGrid["id"] == "3") {
          //           Navigator.push(
          //             context,
          //             MaterialPageRoute(
          //               builder: (_) => WelcomeLetterScreen(
          //                 userName: item.name ?? '',
          //               ),
          //             ),
          //           );
          //         }
          //       },
          //       child: Container(
          //         padding: EdgeInsets.symmetric(
          //           horizontal: isMobile ? 2.w : 1.w,
          //           vertical: isMobile ? 1.h : 0.5.h,
          //         ),
          //         decoration: BoxDecoration(
          //           borderRadius: BorderRadius.circular(8),
          //           color: gSecondaryColor,
          //         ),
          //         child: isMobile
          //             ? Column(
          //                 mainAxisAlignment: MainAxisAlignment.center,
          //                 children: [
          //                   Image.asset(
          //                     itemGrid["image"],
          //                     height: 3.h,
          //                     color: gWhiteColor,
          //                   ),
          //                   SizedBox(height: 0.5.h),
          //                   Expanded(
          //                     child: Center(
          //                       child: Text(
          //                         itemGrid["title"],
          //                         textAlign: TextAlign.center,
          //                         maxLines: 2,
          //                         overflow: TextOverflow.ellipsis,
          //                         style: TextStyle(
          //                           fontFamily: "GothamMedium",
          //                           color: gWhiteColor,
          //                           fontSize: 9.sp,
          //                         ),
          //                       ),
          //                     ),
          //                   ),
          //                 ],
          //               )
          //             : Row(
          //                 mainAxisAlignment: MainAxisAlignment.center,
          //                 children: [
          //                   Image.asset(
          //                     itemGrid["image"],
          //                     height: 4.h,
          //                     color: gWhiteColor,
          //                   ),
          //                   SizedBox(width: 1.w),
          //                   Flexible(
          //                     child: Text(
          //                       itemGrid["title"],
          //                       maxLines: 2,
          //                       overflow: TextOverflow.ellipsis,
          //                       style: TextStyle(
          //                         fontFamily: "GothamMedium",
          //                         color: gWhiteColor,
          //                         fontSize: fontSize13,
          //                       ),
          //                     ),
          //                   ),
          //                 ],
          //               ),
          //       ),
          //     );
          //   },
          // ),
      
          SizedBox(height: 1.h),
      
          /// ---------------- PRODUCT DETAILS ----------------
          Expanded(child: ProductDetails(item: item)),
        ],
      ),
    );
  }
}
