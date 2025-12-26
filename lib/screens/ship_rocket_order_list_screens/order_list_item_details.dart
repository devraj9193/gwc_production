import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/screens/ship_rocket_order_list_screens/widget/order_status.dart';
import 'package:gwc_shipping_web/screens/ship_rocket_order_list_screens/widget/product_details.dart';
import 'package:provider/provider.dart';
import '../../common_widget/tracking/labels_screen.dart';
import '../../common_widget/tracking/welcome_letter.dart';
import '../../controller/providers/auth_provider.dart';
import '../../controller/repository/ship_rocket_repository/ship_track_repo.dart';
import '../../controller/services/api_services.dart';
import '../../controller/model/error_model.dart';
import '../../controller/model/shiprocket_auth_model/label_model.dart';
import '../../controller/model/shiprocket_auth_model/ship_rocket_order_list_model.dart';
import '../../utils/common_screen_widget.dart';
import '../../utils/constants.dart';
import '../../utils/gwc_apis.dart';
import '../../widgets/shipping_grid_view_data.dart';
import '../../widgets/widgets.dart';
import 'package:http/http.dart' as http;

class OrderListItemDetails extends StatefulWidget {
  final OrderList item;
  final bool isPacked;
  final bool isNotPending;
  const OrderListItemDetails({
    Key? key,
    required this.item,
    this.isPacked = false,
    this.isNotPending = false,
  }) : super(key: key);

  @override
  State<OrderListItemDetails> createState() => _OrderListItemDetailsState();
}

class _OrderListItemDetailsState extends State<OrderListItemDetails> {
  bool orderUpdateLoading = false;

  @override
  void initState() {
    super.initState();
    // orderUpdate();
  }

  orderUpdate() async {
    setState(() {
      orderUpdateLoading = true;
    });
    print("--------- Order Update ---------");

    final result = await repository.orderUpdateRepo(widget.item);

    if (result.runtimeType == LabelModel) {
      // LabelModel model = result as LabelModel;
      setState(() {
        orderUpdateLoading = false;
      });
    } else {
      setState(() {
        orderUpdateLoading = false;
      });
      ErrorModel response = result as ErrorModel;
      GwcApi().showSnackBar(context, response.message!, isError: true);
    }
  }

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
                        : const SizedBox();
                  }),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    profileTile("Name : ", widget.item.customerName ?? ''),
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
                            widget.item.status ?? '',
                            style: AllListText().subHeadingText(),
                          ),
                        ],
                      ),
                    ),
                    profileTile(
                      "Address : ",
                      "${widget.item.customerCity}, ${widget.item.customerState}, ${widget.item.customerCountry} - ${widget.item.customerPincode}.",
                      // "${widget.item.customerAddress}, ${widget.item.customerCity}, ${widget.item.customerState}, ${widget.item.customerCountry} - ${widget.item.customerPincode}.",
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
    List<dynamic> filteredItems =
        shippingDetails.where((item) => item["id"] != "1").toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // widget.item.additionalOrderDetails == null
        //     ? const SizedBox()
        //     : Column(
        //   crossAxisAlignment: CrossAxisAlignment.start,
        //   children: [
        //     profileTile("Shipment Id : ",
        //         widget.item.additionalOrderDetails?.shippingId ?? ''),
        //     profileTile("Order Id : ",
        //         widget.item.additionalOrderDetails?.orderId ?? ''),
        //     profileTile("Ship Rocket Status : ",
        //         widget.item.additionalOrderDetails?.status ?? ''),
        //     widget.isPacked
        //         ? profileTile(
        //       "Pickup Schedule : ",
        //       widget.item.additionalOrderDetails
        //           ?.pickupScheduledDate ==
        //           "null"
        //           ? "Courier not assigned"
        //           : DateFormat('dd/MM/yyyy').format(
        //           DateFormat("yyyy-MM-dd hh:mm:ss").parse(widget
        //               .item
        //               .additionalOrderDetails
        //               ?.pickupScheduledDate ??
        //               '')),
        //     )
        //         : const SizedBox(),
        //   ],
        // ),
        SizedBox(height: 1.h),
        GridView.builder(
            padding: EdgeInsets.symmetric(horizontal: 3.w),
            scrollDirection: Axis.vertical,
            physics: const ScrollPhysics(),
            shrinkWrap: true,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 2.w,
              mainAxisSpacing: 10,
              mainAxisExtent: 10.h,
            ),
            itemCount: filteredItems.length,
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () async {
                  if (filteredItems[index]["id"] == "2") {
                    List<int> ids = [widget.item.shipments?.first.id ?? 0];
                    labelUrl(ids,
                        widget.item.shipments?.first.courier.toString() ?? '');
                  } else if (filteredItems[index]["id"] == "3") {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (ct) => WelcomeLetterScreen(
                          userName: widget.item.customerName ?? '',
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
        ProductDetails(item: widget.item.products ?? []),
      ],
    );
  }

  bool isLoading = false;

  labelUrl(List<int> shipmentId, String courier) async {
    setState(() {
      isLoading = true;
    });
    print("---------labelUrl---------");

    final result = await repository.getLabelRepo(shipmentId);

    if (result.runtimeType == LabelModel) {
      LabelModel model = result as LabelModel;
      setState(() {
        isLoading = false;
      });
      String path = model.data?.labelUrl ?? '';
      print("Label Path : $path");
      if (path.isNotEmpty || path != "null") {
        // if (kIsWeb) {
        //   if (await launchUrl(Uri.parse(path))) {
        //     throw Exception('Could not launch $path');
        //   }
        // } else {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (ct) => LabelsScreen(
              label: path,
              title: "Shipping Label",
              courierName: courier,
            ),
          ),
        );
        // }
      }
    } else {
      setState(() {
        isLoading = false;
      });
      ErrorModel response = result as ErrorModel;
      GwcApi().showSnackBar(context, response.message!, isError: true);
    }
  }

  final ShipRocketRepository repository = ShipRocketRepository(
    apiClient: ApiClient(
      httpClient: http.Client(),
    ),
  );
}
