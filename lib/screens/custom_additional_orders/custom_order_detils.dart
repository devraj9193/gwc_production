import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/screens/custom_additional_orders/widgets/custom_order_status.dart';
import 'package:gwc_shipping_web/screens/custom_additional_orders/widgets/custom_product_details.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../common_widget/tracking/labels_screen.dart';
import '../../common_widget/tracking/welcome_letter.dart';
import '../../controller/providers/auth_provider.dart';
import '../../controller/model/custom_order_model/get_custom_order_model.dart';
import '../../utils/common_screen_widget.dart';
import '../../utils/constants.dart';
import '../../widgets/shipping_grid_view_data.dart';
import '../../widgets/widgets.dart';

class CustomOrderDetails extends StatefulWidget {
  final CustomOrder item;
  final bool isPacked;
  final bool isNotPending;
  const CustomOrderDetails({
    Key? key,
    required this.item,
    this.isPacked = false,
    this.isNotPending = false,
  }) : super(key: key);

  @override
  State<CustomOrderDetails> createState() => _CustomOrderDetailsState();
}

class _CustomOrderDetailsState extends State<CustomOrderDetails> {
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
                () {
                  Navigator.pop(context);
                },
                customAction: true,
                actions: [
              Consumer<AuthProvider>(builder: (context, auth, _) {
          // ✅ Hide button if user is restricted AND isLabel is false
          print("isRestricted: ${auth.isRestricted}");

        if (auth.isRestricted) {
      return const SizedBox.shrink();
    }

    return widget.isNotPending
                      ? Row(
                          children: [
                            GestureDetector(
                              onTap: () {
                                // getShipRocketToken();
                                // Navigator.of(context).push(
                                //   MaterialPageRoute(
                                //     builder: (ct) => UploadScreen(
                                //       userName: widget.userName,
                                //       address: widget.address,
                                //       addressNo: widget.addressNo,
                                //       label: widget.label,
                                //       userId: widget.userId,
                                //     ),
                                //   ),
                                // );
                              },
                              child: Icon(
                                Icons.upload_file_outlined,
                                size: 4.h,
                                color: gBlackColor,
                              ),
                            ),
                            SizedBox(width: 2.w),
                            GestureDetector(
                              onTap: () {
                                // Navigator.of(context).push(
                                //   MaterialPageRoute(
                                //     builder: (ct) =>
                                //     widget.isManifestSubmitted == "1"
                                //         ? GetDeliveryUpdate(
                                //       userId:
                                //       widget.userId.toString(),
                                //     )
                                //         : DeliveryUpdate(
                                //       userId: widget.userId,
                                //       userName: widget.userName,
                                //       address: widget.address,
                                //       addressNo: widget.addressNo,
                                //       label: widget.label,
                                //     ),
                                //   ),
                                // );
                              },
                              child: Icon(
                                Icons.delivery_dining_sharp,
                                size: 3.h,
                                color: gBlackColor,
                              ),
                            ),
                            SizedBox(width: 2.w),
                            GestureDetector(
                              onTap: () {
                                // getShipRocketToken();
                                // Navigator.of(context).push(
                                //   MaterialPageRoute(
                                //     builder: (ct) => CookKitTracking(
                                //       awbNumber:
                                //       widget.label?.first.awbCode ?? '',
                                //       userName: widget.userName ?? '',
                                //     ),
                                //   ),
                                // );
                              },
                              child: Image(
                                image: const AssetImage(
                                  'assets/images/Group 62759.png',
                                ),
                                color: gBlackColor,
                                height: 4.h,
                              ),
                            ),
                          ],
                        )
                      : const SizedBox();}),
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
                        : CustomOrderStatus(item: widget.item),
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
                          widget.item.additionalOrderDetails
                                      ?.pickupScheduledDate ==
                                  "null"
                              ? "Courier not assigned"
                              : DateFormat('dd/MM/yyyy').format(
                                  DateFormat("yyyy-MM-dd hh:mm:ss").parse(widget
                                          .item
                                          .additionalOrderDetails
                                          ?.pickupScheduledDate ??
                                      '')),
                        )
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
        CustomProductDetails(item: widget.item),
      ],
    );
  }
}
