import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/routes/app_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../common_widget/action_widgets/action_widget.dart';
import '../../common_widget/action_widgets/upload_screens/upload_screen.dart';
import '../../common_widget/tracking/labels_screen.dart';
import '../../common_widget/tracking/welcome_letter.dart';
import '../../controller/model/additional_order_models/get_additional_order_model.dart';
import '../../controller/providers/additional_orders_provider.dart';
import '../../utils/common_screen_widget.dart';
import '../../utils/common_utils.dart';
import '../../utils/constants.dart';
import '../../utils/navigation_helper.dart';
import '../../widgets/shipping_grid_view_data.dart';
import '../../widgets/widgets.dart';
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
  Widget build(BuildContext context) {
    final provider = context.watch<AdditionalOrdersProvider>();

    AdditionalOrders? item;

    try {
      item = [
        ...provider.pending,
        ...provider.packed,
        ...provider.dispatched,
        ...provider.delivered,
        ...provider.canceled,
      ].firstWhere(
        (e) => e.id.toString() == widget.orderId,
      );
    } catch (_) {
      item = null;
    }

    /// ❌ Safety fallback (edge case)
    if (item == null) {
      return  Scaffold(
        body: Center(
          child: buildCircularIndicator(),
        ),
      );
    }


    return Scaffold(
      backgroundColor: gWhiteColor,
      body: SafeArea(
        child: Column(
          children: [
            /// ---------------- APP BAR ----------------
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 3.w),
              child: buildAppBar(
                (){
                  final tabName = tabNameFromIndex(
                    index: widget.tapIndex,
                    tabMap: additionalTabs,
                    defaultTab: 'pending',
                  );
                  NavigationHelper.goReplace(context, '/additional/$tabName');
                },
                customAction: true,
                actions: [
                  ActionWidget(
                    onUpload: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => UploadScreen(
                            userId: item
                                ?.additionalOrderDetails?.additionalRazorpayId
                                ?.toString(),
                            fromAdditionalOrder: true,
                            additionalImage: item?.packageImageUrl,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            /// ---------------- BODY ----------------
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    profileTile("Name : ", item.name ?? ''),
                    Padding(
                      padding: EdgeInsets.symmetric(
                          vertical: 0.5.h, horizontal: 3.w),
                      child: Row(
                        children: [
                          Text("Status : ", style: AllListText().otherText()),
                          Text(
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
                        : OrderStatus(item: item),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ---------------- PACKED / DELIVERED DETAILS ----------------
  Widget _buildPackedAndDeliveredDetails(AdditionalOrders item) {
    return Column(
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
            _formatPickup(item.additionalOrderDetails?.pickupScheduledDate),
          ),
        ],

        SizedBox(height: 1.h),

        /// ---------------- GRID ----------------
        GridView.builder(
          padding: EdgeInsets.symmetric(horizontal: 3.w),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 2.w,
            mainAxisSpacing: 10,
            mainAxisExtent: 10.h,
          ),
          itemCount: shippingDetails.length,
          itemBuilder: (context, index) {
            final itemGrid = shippingDetails[index];

            return GestureDetector(
              onTap: () {
                if (itemGrid["id"] == "1") {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LabelsScreen(
                        label: item.additionalOrderDetails?.manifestUrl ?? '',
                        title: "Manifest",
                        courierName:
                            item.additionalOrderDetails?.courierName ?? '',
                      ),
                    ),
                  );
                } else if (itemGrid["id"] == "2") {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LabelsScreen(
                        label: item.additionalOrderDetails?.labelUrl ?? '',
                        title: "Shipping Label",
                        courierName:
                            item.additionalOrderDetails?.courierName ?? '',
                      ),
                    ),
                  );
                } else if (itemGrid["id"] == "3") {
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
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: gSecondaryColor,
                ),
                child: Row(
                  children: [
                    Image(
                      height: 5.h,
                      image: AssetImage(itemGrid["image"]),
                      color: gWhiteColor,
                    ),
                    SizedBox(width: 2.w),
                    Expanded(
                      child: Text(
                        itemGrid["title"],
                        style: TextStyle(
                          fontFamily: "GothamMedium",
                          color: gWhiteColor,
                          fontSize: fontSize13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),

        SizedBox(height: 1.h),

        /// ---------------- PRODUCT DETAILS ----------------
        ProductDetails(item: item),
      ],
    );
  }

  String _formatPickup(String? value) {
    if (value == null || value == "null") return "-";
    final date = DateTime.parse(value);
    return DateFormat('dd MMM yyyy').format(date);
  }
}
