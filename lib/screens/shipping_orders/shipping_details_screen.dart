import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/screens/shipping_orders/shipping_product_screen/old_shipping_product_screen.dart';
import 'package:provider/provider.dart';
import '../../common_widget/action_widgets/action_widget.dart';
import '../../common_widget/action_widgets/upload_screens/upload_screen.dart';
import '../../common_widget/delivery_update/delivery_update.dart';
import '../../common_widget/delivery_update/get_delivery_update.dart';
import '../../common_widget/tracking/cook_kit_tracking.dart';
import '../../common_widget/tracking/labels_screen.dart';
import '../../common_widget/tracking/welcome_letter.dart';
import '../../common_widget/details_screen/user_info.dart';
import '../../controller/model/shipping_orders_model/order_lists_model.dart';
import '../../controller/providers/auth_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/shipping_grid_view_data.dart';
import '../../widgets/widgets.dart';
import 'common_screen/shipping_grid_view_widget.dart';
import 'shipping_product_screen/packed_product_details.dart';
import 'shipping_product_screen/paused_packed_details.dart';
import 'shipping_product_screen/shipping_product_screen.dart';

class ShippingDetailsScreen extends StatefulWidget {
  final String? tapIndex,
      userName,
      id,
      address,
      addressNo,
      city,
      state,
      country,
      pinCode,
      status,
      userId,
      patientId,
      isManifestSubmitted,
      notes,
      finalDiagnosis;
  final List<Orders>? label;
  final bool isTracking, isPacked, isJain, isPriority, isRtoAndDelivered;

  const ShippingDetailsScreen({
    Key? key,
    this.tapIndex,
    this.id,
    this.userName,
    this.address,
    this.addressNo,
    this.status,
    this.userId,
    this.isManifestSubmitted,
    this.city,
    this.state,
    this.country,
    this.pinCode,
    this.patientId,
    this.finalDiagnosis,
    this.notes,
    this.label,
    this.isTracking = false,
    this.isPacked = false,
    this.isJain = false,
    this.isPriority = false,
    this.isRtoAndDelivered = false,
  }) : super(key: key);

  @override
  State<ShippingDetailsScreen> createState() => _ShippingDetailsScreenState();
}

class _ShippingDetailsScreenState extends State<ShippingDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final isLabelEmpty = widget.label == null || widget.label!.isEmpty;
    final order = isLabelEmpty ? null : widget.label!.first;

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
                    onShoppingItems: () {
                      Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => OldShippingProductScreen(
                          userId: widget.userId.toString(),
                        ),
                      ));
                    },
                    onUpload: () {
                      Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => UploadScreen(
                          userName: widget.userName,
                          address: widget.address,
                          addressNo: widget.addressNo,
                          orderId: widget.label?.first.orderId,
                          userId: widget.userId,
                        ),
                      ));
                    },
                    onDeliveryUpdate: () {
                      Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => widget.isManifestSubmitted == "1"
                            ? GetDeliveryUpdate(userId: widget.userId ?? '')
                            : DeliveryUpdate(
                                userId: widget.userId,
                                userName: widget.userName,
                                address: widget.address,
                                addressNo: widget.addressNo,
                                label: widget.label,
                              ),
                      ));
                    },
                    onCookKitTracking: () {
                      final awb = (widget.label?.isNotEmpty == true)
                          ? widget.label!.first.awbCode ?? ''
                          : '';
                      Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => CookKitTracking(
                          awbNumber: awb,
                          userName: widget.userName ?? '',
                        ),
                      ));
                    },
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(vertical: 1.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CommonProfileTileWidget(
                      title: "Name : ",
                      subTitle: widget.userName,
                      status: widget.status,
                      showJain: widget.isJain,
                      city: widget.city,
                      country: widget.country,
                      state: widget.state,
                      pinCode: widget.pinCode,
                      showRepeat: false,
                      showDispatch: false,
                      showPriority: widget.isPriority,
                      order: widget.label ?? [],
                    ),
                    SizedBox(height: 1.h),
                    ShippingGrid(
                      items: shippingDetails,
                      onItemTap: isLabelEmpty
                          ? (id) {
                              if (id == "3") {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => WelcomeLetterScreen(
                                      userName: widget.userName ?? '',
                                    ),
                                  ),
                                );
                              }
                            }
                          : (id) {
                              switch (id) {
                                case "1":
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => LabelsScreen(
                                        label: order?.manifestUrl ?? '',
                                        title: "Manifest",
                                        courierName: order?.courierName ?? '',
                                      ),
                                    ),
                                  );
                                  break;
                                case "2":
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => LabelsScreen(
                                        label: order?.labelUrl ?? '',
                                        title: "Shipping Label",
                                        courierName: order?.courierName ?? '',
                                      ),
                                    ),
                                  );
                                  break;
                                case "3":
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => WelcomeLetterScreen(
                                        userName: widget.userName ?? '',
                                      ),
                                    ),
                                  );
                                  break;
                              }
                            },
                      backgroundColor: gSecondaryColor,
                      iconColor: gWhiteColor,
                      showOnlyThirdItem: isLabelEmpty,
                    ),
                    SizedBox(height: 10.h),
                    auth.isRestricted || widget.isRtoAndDelivered
                        ? ShippingProductScreen(userId: widget.userId ?? '')
                        : widget.isPacked
                            ? PackedProductDetails(
                                userId: widget.userId ?? '',
                                patientId: widget.patientId,
                              )
                            : Column(
                                children: [
                                  ShippingProductScreen(
                                      userId: widget.userId ?? ""),
                                  SizedBox(height: 5.h),
                                  PausedPackedDetails(
                                    id: widget.id.toString(),
                                    userId: widget.userId.toString(),
                                    userName: widget.userName.toString(),
                                    note: widget.notes.toString(),
                                    pinCode: widget.pinCode.toString(),
                                  ),
                                ],
                              ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Widget buildMainContent(AuthProvider auth) {
//   if (widget.isTracking) {
//     return PackedAndDeliveredDetails(
//       orders: widget.label ?? [],
//       shippingDetails: shippingDetails,
//       userId: widget.userId.toString(),
//       patientId: widget.patientId,
//       isPacked: widget.isPacked,
//       userName: widget.userName,
//       auth: auth,
//     );
//   } else if (auth.isRestricted) {
//     return ShippingProductScreen(userId: widget.userId ?? '');
//   } else {
//     return PausedPackedDetails(
//       id: widget.id.toString(),
//       userId: widget.userId.toString(),
//       userName: widget.userName.toString(),
//       note: widget.notes.toString(),
//       pinCode: widget.pinCode.toString(),
//     );
//   }
// }
// class ShippingDetailsScreen extends StatefulWidget {
//   final String? tapIndex;
//   final String? userName;
//   final String? id;
//   // final String? label;
//   final List<Order>? label;
//   final String? address;
//   final String? addressNo;
//   final String? city;
//   final String? state;
//   final String? country;
//   final String? pincode;
//   final String notes;
//   final String finalDiagnosis;
//   final String? isManifestSubmitted;
//   final String? status;
//   final String? userId;
//   final String? patientId;
//   final bool isTracking;
//   final bool isPacked;
//   final bool isJain;
//   final bool isPriority;
//   const ShippingDetailsScreen({
//     Key? key,
//     this.tapIndex,
//     this.id,
//     this.userName,
//     this.label,
//     this.address,
//     this.addressNo,
//     this.status,
//     this.userId,
//     this.isTracking = false,
//     this.isPacked = false,
//     this.isJain = false,
//     this.isPriority = false,
//     required this.finalDiagnosis,
//     required this.notes,
//     this.isManifestSubmitted,
//     this.city,
//     this.state,
//     this.country,
//     this.pincode,
//     this.patientId,
//   }) : super(key: key);
//
//   @override
//   State<ShippingDetailsScreen> createState() => _ShippingDetailsScreenState();
// }
//
// class _ShippingDetailsScreenState extends State<ShippingDetailsScreen> {
//
//   @override
//   Widget build(BuildContext context) {
//     final auth = Provider.of<AuthProvider>(context);
//     return Scaffold(
//       backgroundColor: gWhiteColor,
//       body: SafeArea(
//         child: Column(
//           children: [
//             Padding(
//               padding: EdgeInsets.symmetric(horizontal: 3.w),
//               child: buildAppBar(
//                 () {
//                   Navigator.pop(context);
//                 },
//                 customAction: true,
//                 actions: [
//                   ActionWidget(
//                     userName: widget.userName,
//                     label: widget.label,
//                     address: widget.address,
//                     addressNo: widget.addressNo,
//                     userId: widget.userId,
//                     isManifestSubmitted: widget.isManifestSubmitted,
//                     isTracking: widget.isTracking,
//                   ),
//                 ],
//               ),
//             ),
//             Expanded(
//               child: SingleChildScrollView(
//                 padding: EdgeInsets.symmetric(vertical: 1.h),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     profileTile("Name : ", widget.userName ?? ''),
//                     statusWidget(widget.status ?? ''),
//                     if (widget.isJain)
//                       Padding(
//                         padding: EdgeInsets.only(left: 3.w),
//                         child: isJainTest(),
//                       ),
//                     if (widget.isPriority)
//                       Padding(
//                         padding: EdgeInsets.only(left: 3.w),
//                         child: isPriorityText(),
//                       ),
//                     profileTile(
//                       "Address : ",
//                       "${widget.city ?? ''}, ${widget.state ?? ''}, ${widget.country ?? ''} - ${widget.pincode ?? ''}.",
//                     ),
//                     widget.isTracking
//                         ? PackedAndDeliveredDetails(
//                             orders: widget.label ?? [],
//                             shippingDetails: shippingDetails,
//                             userId: widget.userId.toString(),
//                             patientId: widget.patientId,
//                             isPacked: widget.isPacked,
//                             userName: widget.userName,
//                             auth: auth,
//                           )
//                         : auth.isRestricted
//                             ? ShippingProductScreen(
//                                 userId: widget.userId ?? '',
//                               )
//                             : PausedPackedDetails(
//                                 id: widget.id.toString(),
//                                 userId: widget.userId.toString(),
//                                 userName: widget.userName.toString(),
//                                 note: widget.notes.toString(),
//                                 pinCode: widget.pincode.toString(),
//                               ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// {
//   // final SharedPreferences? _pref = GwcApi.preferences;
//
//   List<Order>? orders;
//
//   @override
//   void initState() {
//     print("Orders : ${jsonDecode(widget.label.toString())}");
//
//     super.initState();
//
//     final List<dynamic> decoded = jsonDecode(widget.label.toString());
//     orders = decoded.map((e) => Order.fromJson(e)).toList();
//     print("Orders : $orders");
//     // final labelString = Uri.base.queryParameters['label'];
//     // if (labelString != null && labelString.isNotEmpty) {
//     //   final List<dynamic> jsonList = jsonDecode(labelString);
//     //   setState(() {
//     //     orders = jsonList.map((e) => Order.fromJson(e)).toList();
//     //   });
//     //
//     //
//     // }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: gWhiteColor,
//       body: SafeArea(
//         child: Column(
//           children: [
//             Padding(
//               padding: EdgeInsets.symmetric(horizontal: 3.w),
//               child: buildAppBar(
//                 () {
//                   context.go(
//                       '/dash?index=0&tapIndex=${int.parse(widget.tapIndex.toString())}');
//                 },
//                 customAction: true,
//                 actions: [
//                   Consumer<AuthProvider>(builder: (context, auth, _) {
//                     // ✅ Hide button if user is restricted AND isLabel is false
//                     print("isRestricted: ${auth.isRestricted}");
//
//                     if (auth.isRestricted) {
//                       return const SizedBox.shrink();
//                     }
//
//                     return widget.isTracking
//                         ? Row(
//                             children: [
//                               GestureDetector(
//                                 onTap: () {
//                                   // getShipRocketToken();
//                                   Navigator.of(context).push(
//                                     MaterialPageRoute(
//                                       builder: (ct) =>
//                                           // NewUploadScreen(
//                                           //   userName: widget.userName,
//                                           //   address: widget.address,
//                                           //   addressNo: widget.addressNo,
//                                           //   label: orders,
//                                           //   userId: widget.userId,
//                                           // ),
//                                           UploadScreen(
//                                         userName: widget.userName,
//                                         address: widget.address,
//                                         addressNo: widget.addressNo,
//                                         label: orders,
//                                         userId: widget.userId,
//                                       ),
//                                     ),
//                                   );
//                                 },
//                                 child: Icon(
//                                   Icons.upload_file_outlined,
//                                   size: 4.h,
//                                   color: gBlackColor,
//                                 ),
//                               ),
//                               SizedBox(width: 2.w),
//                               GestureDetector(
//                                 onTap: () {
//                                   print(
//                                       "isManifestSubmitted : ${widget.isManifestSubmitted}");
//
//                                   // getShipRocketToken();
//                                   Navigator.of(context).push(
//                                     MaterialPageRoute(
//                                       builder: (ct) =>
//                                           widget.isManifestSubmitted == "1"
//                                               ? GetDeliveryUpdate(
//                                                   userId:
//                                                       widget.userId.toString(),
//                                                 )
//                                               : DeliveryUpdate(
//                                                   userId: widget.userId,
//                                                   userName: widget.userName,
//                                                   address: widget.address,
//                                                   addressNo: widget.addressNo,
//                                                   label: orders,
//                                                 ),
//                                     ),
//                                   );
//                                 },
//                                 child: Icon(
//                                   Icons.delivery_dining_sharp,
//                                   size: 3.h,
//                                   color: gBlackColor,
//                                 ),
//                               ),
//                               SizedBox(width: 2.w),
//                               GestureDetector(
//                                 onTap: () {
//                                   // getShipRocketToken();
//                                   Navigator.of(context).push(
//                                     MaterialPageRoute(
//                                       builder: (ct) => CookKitTracking(
//                                         awbNumber: orders?.first.awbCode ?? '',
//                                         userName: widget.userName ?? '',
//                                       ),
//                                     ),
//                                   );
//                                 },
//                                 child: Image(
//                                   image: const AssetImage(
//                                     'assets/images/Group 62759.png',
//                                   ),
//                                   color: gBlackColor,
//                                   height: 4.h,
//                                 ),
//                               ),
//                             ],
//                           )
//                         : const SizedBox();
//                   }),
//                 ],
//               ),
//               // Row(
//               //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               //   children: [
//               //
//               //     Row(
//               //       children: [
//               //         GestureDetector(
//               //           onTap: () {
//               //             Navigator.pop(context);
//               //           },
//               //           child: Icon(
//               //             Icons.arrow_back_ios_new_sharp,
//               //             color: gSecondaryColor,
//               //             size: 3.h,
//               //           ),
//               //         ),
//               //         SizedBox(width: 0.5.w),
//               //         SizedBox(
//               //           height: 8.h,
//               //           child: const Image(
//               //             image: AssetImage(
//               //                 "assets/images/Gut wellness logo.png"),
//               //           ),
//               //         ),
//               //       ],
//               //     ),
//               //     widget.isTracking
//               //         ? Row(
//               //             children: [
//               //               GestureDetector(
//               //                 onTap: () {
//               //                   // getShipRocketToken();
//               //                   Navigator.of(context).push(
//               //                     MaterialPageRoute(
//               //                       builder: (ct) =>  UploadScreen(
//               //                         userName: widget.userName,
//               //                         address: widget.address,
//               //                         addressNo: widget.addressNo,
//               //                         label: widget.label,
//               //                         userId: widget.userId,
//               //                       ),
//               //                     ),
//               //                   );
//               //                 },
//               //                 child: Icon(
//               //                   Icons.upload_file_outlined,
//               //                   size: 3.h,
//               //                   color: gBlackColor,
//               //                 ),
//               //               ),
//               //               SizedBox(width: 2.w),
//               //               // GestureDetector(
//               //               //   onTap: () {
//               //               //     // getShipRocketToken();
//               //               //     Navigator.of(context).push(
//               //               //       MaterialPageRoute(
//               //               //         builder: (ct) =>  DeliveryUpdate(
//               //               //           userName: widget.userName,
//               //               //           address: widget.address,
//               //               //           addressNo: widget.addressNo,
//               //               //           label: widget.label,
//               //               //         ),
//               //               //       ),
//               //               //     );
//               //               //   },
//               //               //   child: Icon(
//               //               //     Icons.delivery_dining_sharp,
//               //               //     size: 3.h,
//               //               //     color: gBlackColor,
//               //               //   ),
//               //               // ),
//               //               // SizedBox(width: 2.w),
//               //               GestureDetector(
//               //                 onTap: () {
//               //                   // getShipRocketToken();
//               //                   Navigator.of(context).push(
//               //                     MaterialPageRoute(
//               //                       builder: (ct) => CookKitTracking(
//               //                         awbNumber:
//               //                             widget.label?.first.awbCode ?? '',
//               //                         userName: widget.userName ?? '',
//               //                       ),
//               //                     ),
//               //                   );
//               //                 },
//               //                 child: Image(
//               //                   image: const AssetImage(
//               //                     'assets/images/Group 62759.png',
//               //                   ),
//               //                   color: gBlackColor,
//               //                   height: 6.h,
//               //
//               //                 ),
//               //               ),
//               //             ],
//               //           )
//               //         : const SizedBox(),
//               //   ],
//               // ),
//             ),
//             Expanded(
//               child: SingleChildScrollView(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     profileTile("Name : ", widget.userName ?? ''),
//                     Padding(
//                       padding: EdgeInsets.symmetric(
//                           vertical: 0.5.h, horizontal: 3.w),
//                       child: Row(
//                         children: [
//                           Text(
//                             "Status : ",
//                             style: AllListText().otherText(),
//                           ),
//                           Text(
//                             buildStatusText("${widget.status}"),
//                             style: AllListText()
//                                 .deliveryDateText("${widget.status}"),
//                           ),
//                         ],
//                       ),
//                     ),
//                     widget.isJain
//                         ? Center(
//                             child: Container(
//                               margin: EdgeInsets.symmetric(
//                                   vertical: 0.5.h, horizontal: 3.w),
//                               padding: EdgeInsets.only(
//                                   top: 1.h,
//                                   left: 3.w,
//                                   right: 3.w,
//                                   bottom: 0.5.h),
//                               decoration: BoxDecoration(
//                                 color: gSecondaryColor.withOpacity(0.5),
//                                 borderRadius: BorderRadius.circular(15),
//                               ),
//                               child: isJainTest(textColor: gWhiteColor),
//                             ),
//                           )
//                         : const SizedBox(),
//                     widget.isPriority
//                         ? Center(
//                             child: Container(
//                               margin: EdgeInsets.symmetric(
//                                   vertical: 0.5.h, horizontal: 3.w),
//                               padding: EdgeInsets.only(
//                                   top: 1.h,
//                                   left: 3.w,
//                                   right: 3.w,
//                                   bottom: 0.5.h),
//                               decoration: BoxDecoration(
//                                 color: gSecondaryColor.withOpacity(0.5),
//                                 borderRadius: BorderRadius.circular(15),
//                               ),
//                               child: isPriorityText(textColor: gWhiteColor),
//                             ),
//                           )
//                         : const SizedBox(),
//                     profileTile(
//                       "Address : ",
//                       "${widget.city}, ${widget.state}, ${widget.country} - ${widget.pincode}.",
//                     ),
//                     // profileTile(
//                     //   "Address : ",
//                     //   "${widget.addressNo}, ${widget.address}, ${widget.city}, ${widget.state}, ${widget.country} - ${widget.pincode}.",
//                     // ),
//                     // widget.finalDiagnosis.isEmpty
//                     //     ? const SizedBox()
//                     //     : profileTile(
//                     //         "Final Diagnosis : ", widget.finalDiagnosis),
//                     widget.isTracking
//                         ? buildPackedAndDeliveredDetails()
//                         : PausedPackedDetails(
//                             userId: widget.userId.toString(),
//                             userName: widget.userName.toString(),
//                             note: widget.notes.toString(),
//                             pinCode: widget.pincode.toString(),
//                           ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   buildPackedAndDeliveredDetails() {
//     // DateTime tempDate = DateFormat("yyyy-MM-dd hh:mm:ss")
//     //     .parse(widget.label!.first.pickupScheduledDate ?? '');
//
//     print("pickupScheduledDate : ${orders?.first.pickupScheduledDate}");
//     print("pickupScheduledDate : ${widget.isPacked}");
//     print("pickupScheduledDate : ${widget.userId}");
//
//     // Specific item to exclude if the user is an admin
//     // String itemIdToRemove = "2";
//     // print("readyToDispatch : ${widget.label?.first.readyToDispatch}");
//     //
//     // // Filter the list based on admin status
//     // List<dynamic> filteredItems = widget.label?.first.readyToDispatch == "0"
//     //     ? shippingDetails.where((item) => item['id'] != itemIdToRemove).toList()
//     //     : shippingDetails;
//     //
//     // print("Filtered Items: $filteredItems");
//
//     List<dynamic> filteredItems = shippingDetails;
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         orders!.isNotEmpty
//             ? Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   orders?.first.courierName == "null"
//                       ? const SizedBox()
//                       : Padding(
//                           padding: EdgeInsets.symmetric(
//                               vertical: 0.5.h, horizontal: 3.w),
//                           child: Row(
//                             children: [
//                               Text(
//                                 "Courier Name : ",
//                                 style: AllListText().otherText(),
//                               ),
//                               Text(
//                                 "${orders?.first.courierName}",
//                                 style: AllListText().subHeadingText(),
//                               ),
//                             ],
//                           ),
//                         ),
//                   Padding(
//                     padding:
//                         EdgeInsets.symmetric(vertical: 0.5.h, horizontal: 3.w),
//                     child: Row(
//                       children: [
//                         Text(
//                           "Pickup Scheduled On : ",
//                           style: AllListText().otherText(),
//                         ),
//                         Text(
//                           orders?.first.pickupScheduledDate == "null"
//                               ? "Courier not assigned"
//                               : DateFormat('dd MMM yyyy').format(
//                                   DateFormat("yyyy-MM-dd hh:mm:ss").parse(
//                                       orders?.first.pickupScheduledDate ?? '')),
//                           style: AllListText().pickupScheduledDateText(
//                               "${orders?.first.pickupScheduledDate}"),
//                         ),
//                       ],
//                     ),
//                   ),
//                   // widget.label!.first.shippingId!.isEmpty
//                   //     ? const SizedBox()
//                   //     : profileTile("Shipment Id : ",
//                   //         widget.label?.first.shippingId ?? ''),
//                   // profileTile("Order Id : ", widget.label?.first.orderId ?? ''),
//                   // profileTile("Ship Rocket Status : ",
//                   //     widget.label?.first.status ?? ''),
//                   // widget.isPacked
//                   //     ? profileTile(
//                   //         "Pickup Schedule : ",
//                   //         widget.label?.first.pickupScheduledDate == "null"
//                   //             ? "Courier not assigned"
//                   //             : DateFormat('dd/MM/yyyy').format(
//                   //                 DateFormat("yyyy-MM-dd hh:mm:ss").parse(
//                   //                     widget.label!.first.pickupScheduledDate ??
//                   //                         '')),
//                   //       )
//                   //     : const SizedBox(),
//                   // _pref?.getString(ShippingMemberStorage.shippingIsAdmin) == "1"
//                   //     ? widget.label?.first.readyToDispatch == "1"
//                   //         ? const SizedBox()
//                   //         : ReadyToDispatch(
//                   //             patientId: widget.patientId,
//                   //           )
//                   // Padding(
//                   //             padding: EdgeInsets.only(left: 3.w),
//                   //             child: ButtonWidget(
//                   //               text: 'Ready for Dispatch',
//                   //               onPressed: () {},
//                   //               isLoading: false,
//                   //               buttonWidth: 30.w,
//                   //               radius: 5,
//                   //               font: fontMedium,
//                   //             ),
//                   //           )
//                   // : const SizedBox(),
//                 ],
//               )
//             : const SizedBox(),
//         SizedBox(height: 1.h),
//         GridView.builder(
//             padding: EdgeInsets.symmetric(horizontal: 3.w),
//             scrollDirection: Axis.vertical,
//             physics: const ScrollPhysics(),
//             shrinkWrap: true,
//             gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//               crossAxisCount: 3,
//               crossAxisSpacing: 2.w,
//               mainAxisSpacing: 10,
//               mainAxisExtent: 10.h,
//             ),
//             itemCount: filteredItems.length,
//             itemBuilder: (context, index) {
//               return GestureDetector(
//                 onTap: () async {
//                   if (filteredItems[index]["id"] == "1") {
//                     // print("MainFest : ${widget.label?[0].manifestUrl}");
//                     // if (kIsWeb) {
//                     //   // html.window
//                     //   //     .open(widget.label?[0].manifestUrl ?? '', "MainFest");
//                     //   if (await launchUrl(
//                     //       Uri.parse("${widget.label?[0].manifestUrl}"))) {
//                     //     throw Exception(
//                     //         'Could not launch ${widget.label?[0].manifestUrl}');
//                     //   }
//                     // } else {
//                     Navigator.of(context).push(
//                       MaterialPageRoute(
//                         builder: (ct) => LabelsScreen(
//                           label: orders?[0].manifestUrl ?? '',
//                           title: "Manifest",
//                           courierName: orders?[0].courierName ?? '',
//                         ),
//                       ),
//                     );
//                     // }
//                   } else if (filteredItems[index]["id"] == "2") {
//                     // if (kIsWeb) {
//                     //   if (await launchUrl(
//                     //       Uri.parse("${widget.label?[0].labelUrl}"))) {
//                     //     throw Exception(
//                     //         'Could not launch ${widget.label?[0].labelUrl}');
//                     //   }
//                     // } else {
//                     Navigator.of(context).push(
//                       MaterialPageRoute(
//                         builder: (ct) => LabelsScreen(
//                           label: orders?[0].labelUrl ?? '',
//                           title: "Shipping Label",
//                           courierName: orders?[0].courierName ?? '',
//                         ),
//                       ),
//                     );
//                     // }
//                   } else if (filteredItems[index]["id"] == "3") {
//                     Navigator.of(context).push(
//                       MaterialPageRoute(
//                         builder: (ct) => WelcomeLetterScreen(
//                           label: orders ?? [],
//                           userName: widget.userName ?? '',
//                         ),
//                       ),
//                     );
//                   }
//                 },
//                 child: Container(
//                   padding: EdgeInsets.symmetric(horizontal: 4.w),
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(8),
//                     color: gSecondaryColor,
//                     //  border: Border.all(color: gMainColor, width: 1),
//                     //   boxShadow: [
//                     //     BoxShadow(
//                     //       color: Colors.grey.withOpacity(0.3),
//                     //       blurRadius: 5,
//                     //       offset: const Offset(2, 6),
//                     //     ),
//                     //   ],
//                   ),
//                   child: Center(
//                     child: Row(
//                       // mainAxisAlignment: MainAxisAlignment.center,
//                       // crossAxisAlignment: CrossAxisAlignment.center,
//                       children: [
//                         Image(
//                           height: 5.h,
//                           image: AssetImage(filteredItems[index]["image"]),
//                           color: gWhiteColor,
//                         ),
//                         SizedBox(width: 2.w),
//                         Expanded(
//                           child: Text(
//                             filteredItems[index]["title"],
//                             style: TextStyle(
//                               fontFamily: "GothamMedium",
//                               color: gWhiteColor,
//                               fontSize: fontSize13,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               );
//             }),
//         // (widget.notes.isEmpty || widget.notes == "null")
//         //     ? const SizedBox()
//         //     : Padding(
//         //         padding: EdgeInsets.only(top: 2.h),
//         //         child: profileTile("Notes : ", widget.notes),
//         //       ),
//         widget.isPacked
//             ? PackedProductDetails(
//                 userId: widget.userId.toString(),
//                 patientId: widget.patientId,
//               )
//             : ShippingProductScreen(
//                 userId: "${widget.userId}",
//               ),
//       ],
//     );
//   }
// }
