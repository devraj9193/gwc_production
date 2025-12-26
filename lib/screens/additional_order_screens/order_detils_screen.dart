import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/screens/additional_order_screens/widgets/order_status.dart';
import 'package:gwc_shipping_web/screens/additional_order_screens/widgets/product_details.dart';
import 'package:intl/intl.dart';
import '../../common_widget/action_widgets/action_widget.dart';
import '../../common_widget/action_widgets/upload_screens/upload_screen.dart';
import '../../common_widget/tracking/labels_screen.dart';
import '../../common_widget/tracking/welcome_letter.dart';
import '../../controller/model/additional_order_models/get_additional_order_model.dart';
import '../../utils/common_screen_widget.dart';
import '../../utils/constants.dart';
import '../../widgets/customers_list_widgets.dart';
import '../../widgets/shipping_grid_view_data.dart';
import '../../widgets/widgets.dart';

class OrderDetailsScreen extends StatefulWidget {
  final AdditionalOrders item;
  final bool isPacked;
  final bool isNotPending;
  const OrderDetailsScreen(
      {Key? key,
      required this.item,
      this.isPacked = false,
      this.isNotPending = false})
      : super(key: key);

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: gWhiteColor,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 3.w),
              child: buildAppBar(
                () => Navigator.pop(context),
                customAction: true,
                actions: [
                  ActionWidget(
                    onUpload: () {
                      Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => UploadScreen(
                          userId: widget
                              .item.additionalOrderDetails?.additionalRazorpayId
                              .toString(),
                          fromAdditionalOrder: true,
                          additionalImage: widget.item.packageImageUrl,
                        ),
                      ));
                    },
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    profileTile("Name : ", widget.item.name ?? ''),
                    Padding(
                      padding: EdgeInsets.symmetric(
                          vertical: 0.5.h, horizontal: 3.w),
                      child: Row(
                        children: [
                          Text(
                            "Status : ",
                            style: AllListText().otherText(),
                          ),
                          Text(
                            widget.item.additionalOrderDetails == null
                                ? "Pending"
                                : widget.item.additionalOrderDetails?.status ??
                                    '',
                            style: AllListText().subHeadingText(),
                          ),
                        ],
                      ),
                    ),
                    profileTile(
                      "Address : ",
                      "${widget.item.city}, ${widget.item.state}, ${widget.item.country} - ${widget.item.pincode}.",
                      // "${widget.item.houseNo}, ${widget.item.address}, ${widget.item.city}, ${widget.item.state}, ${widget.item.country} - ${widget.item.pincode}.",
                    ),
                    widget.isNotPending
                        ? buildPackedAndDeliveredDetails()
                        : OrderStatus(item: widget.item),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  buildPackedAndDeliveredDetails() {
    List<dynamic> filteredItems = shippingDetails;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        widget.item.additionalOrderDetails == null
            ? const SizedBox()
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  profileTile("Shipment Id : ",
                      widget.item.additionalOrderDetails?.shippingId ?? ''),
                  profileTile("Order Id : ",
                      widget.item.additionalOrderDetails?.orderId ?? ''),
                  profileTile("Ship Rocket Status : ",
                      widget.item.additionalOrderDetails?.status ?? ''),
                  widget.isNotPending
                      ? profileTile(
                          "Pickup Schedule : ",
                          formatPickup(widget.item.additionalOrderDetails
                              ?.pickupScheduledDate))
                      : const SizedBox(),
                ],
              ),
        SizedBox(height: 1.h),
        GridView.builder(
            padding: EdgeInsets.symmetric(horizontal: 3.w),
            scrollDirection: Axis.vertical,
            physics: const ScrollPhysics(),
            shrinkWrap: true,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 2.w,
              mainAxisSpacing: 10,
              mainAxisExtent: 10.h,
            ),
            itemCount: filteredItems.length,
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () async {
                  if (filteredItems[index]["id"] == "1") {
                    String path =
                        widget.item.additionalOrderDetails?.manifestUrl ?? '';
                    print("MainFest : $path");
                    // if (kIsWeb) {
                    //   // html.window
                    //   //     .open(widget.label?[0].manifestUrl ?? '', "MainFest");
                    //   if (await launchUrl(
                    //       Uri.parse(path))) {
                    //     throw Exception(
                    //         'Could not launch $path');
                    //   }
                    // } else {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (ct) => LabelsScreen(
                          label: path,
                          title: "Manifest",
                          courierName:
                              widget.item.additionalOrderDetails?.courierName ??
                                  '',
                        ),
                      ),
                    );
                    // }
                  } else if (filteredItems[index]["id"] == "2") {
                    String path =
                        widget.item.additionalOrderDetails?.labelUrl ?? '';
                    // if (kIsWeb) {
                    //   if (await launchUrl(
                    //       Uri.parse(path))) {
                    //     throw Exception(
                    //         'Could not launch $path');
                    //   }
                    // } else {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (ct) => LabelsScreen(
                          label: path,
                          title: "Shipping Label",
                          courierName:
                              widget.item.additionalOrderDetails?.courierName ??
                                  '',
                        ),
                      ),
                    );
                    // }
                  } else if (filteredItems[index]["id"] == "3") {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (ct) => WelcomeLetterScreen(
                          userName: widget.item.name ?? '',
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
                    //  border: Border.all(color: gMainColor, width: 1),
                    //   boxShadow: [
                    //     BoxShadow(
                    //       color: Colors.grey.withOpacity(0.3),
                    //       blurRadius: 5,
                    //       offset: const Offset(2, 6),
                    //     ),
                    //   ],
                  ),
                  child: Center(
                    child: Row(
                      // mainAxisAlignment: MainAxisAlignment.center,
                      // crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Image(
                          height: 5.h,
                          image: AssetImage(filteredItems[index]["image"]),
                          color: gWhiteColor,
                        ),
                        SizedBox(width: 2.w),
                        Expanded(
                          child: Text(
                            filteredItems[index]["title"],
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
                ),
              );
            }),
        SizedBox(height: 1.h),
        ProductDetails(item: widget.item),
      ],
    );
  }
}
