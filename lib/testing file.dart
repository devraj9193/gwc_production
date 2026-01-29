// import 'package:flutter/material.dart';
// import 'package:flutter_sizer/flutter_sizer.dart';
// import 'package:gwc_shipping_web/widgets/loading_indicator.dart';
// import 'package:provider/provider.dart';
//
// import '../../common_widget/action_widgets/action_widget.dart';
// import '../../common_widget/details_screen/user_info.dart';
// import '../../controller/model/shipping_orders_model/order_lists_model.dart';
// import '../../controller/providers/auth_provider.dart';
// import '../../controller/providers/order_lists_provider.dart';
// import '../../routes/app_router.dart';
// import '../../utils/common_utils.dart';
// import '../../utils/constants.dart';
// import '../../utils/navigation_helper.dart';
// import '../../widgets/shipping_grid_view_data.dart';
// import '../../widgets/widgets.dart';
// import 'common_screen/shipping_grid_view_widget.dart';
// import 'shipping_product_screen/packed_product_details.dart';
// import 'shipping_product_screen/paused_packed_details.dart';
// import 'shipping_product_screen/shipping_product_screen.dart';
//
// class ShippingDetailsScreen extends StatefulWidget {
//   final String id;
//   final String tapIndex;
//
//   const ShippingDetailsScreen({
//     super.key,
//     required this.id,
//     required this.tapIndex,
//   });
//
//   @override
//   State<ShippingDetailsScreen> createState() => _ShippingDetailsScreenState();
// }
//
// class _ShippingDetailsScreenState extends State<ShippingDetailsScreen> {
//   List<Orders> normalizeOrders(dynamic rawOrders) {
//     if (rawOrders == null) return [];
//
//     // Already parsed Orders list
//     if (rawOrders is List<Orders>) {
//       return rawOrders;
//     }
//
//     // API response list
//     if (rawOrders is List) {
//       return rawOrders.map((e) {
//         if (e is Orders) return e;
//         if (e is Map<String, dynamic>) {
//           return Orders.fromJson(e);
//         }
//         throw Exception('Invalid order type: ${e.runtimeType}');
//       }).toList();
//     }
//
//     return [];
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final auth = context.watch<AuthProvider>();
//     final provider = context.watch<OrderListsProvider>();
//
//     if (provider.selectedItem == null) {
//       WidgetsBinding.instance.addPostFrameCallback((_) async {
//         if (widget.tapIndex == '5') {
//           await provider.fetchDeliveredAndOrders(1);
//         } else {
//           await provider.getShipmentList(1);
//         }
//
//         provider.restoreSelectedItem(
//           id: widget.id,
//           tabIndex: widget.tapIndex,
//         );
//       });
//
//       return const Scaffold(
//         body: Center(child: LoadingIndicator()),
//       );
//     }
//
//     dynamic item = provider.selectedItem;
//
// // ✅ Web refresh recovery
//     if (item == null) {
//       if (widget.tapIndex == '5') {
//         item = provider.combinedDeliveredAndOrders
//             .where((e) => e['patient']?.id?.toString() == widget.id)
//             .cast<Map<String, dynamic>?>()
//             .firstOrNull;
//       } else {
//         item = provider.pending
//             .cast<dynamic>()
//             .followedBy(provider.paused)
//             .followedBy(provider.dispatch)
//             .followedBy(provider.inTransit)
//             .followedBy(provider.rto)
//             .firstWhere(
//               (e) => e.id.toString() == widget.id,
//           orElse: () => null,
//         );
//       }
//     }
//
//     if (item == null) {
//       return const Scaffold(
//         body: Center(child: LoadingIndicator()),
//       );
//     }
//
//     /// -------- NORMALIZE DATA (Delivered vs Others) --------
//
//     Patient? resolvedPatient;
//
//     if (widget.tapIndex == '5') {
//       final p = item['patient'] as Patient?;
//       if (p?.user != null) {
//         // Delivered list case
//         resolvedPatient = p;
//       } else {
//         // Orders list case → get from Orders → teamPatients
//         final orders = normalizeOrders(item['orders']);
//         resolvedPatient = orders.firstOrNull?.teamPatients?.patient;
//       }
//     } else {
//       resolvedPatient = item.patient;
//     }
//
//     final List<Orders> orders = widget.tapIndex == '5'
//         ? normalizeOrders(item['orders'])
//         : (item.orders ?? []);
//
//     final order = orders.isNotEmpty ? orders.first : null;
//
//     final userName = resolvedPatient?.user?.name ?? '';
//     final address = resolvedPatient?.user?.address ?? '';
//     final addressNo = resolvedPatient?.address2 ?? '';
//     final city = resolvedPatient?.city ?? '';
//     final state = resolvedPatient?.state ?? '';
//     final country = resolvedPatient?.country ?? '';
//     final pinCode = resolvedPatient?.user?.pincode ?? '';
//     final patientId = resolvedPatient?.id?.toString();
//
//     final isManifestSubmitted =
//     widget.tapIndex == '5' ? item['isManifestSubmitted'] : item.isManifestSubmitted;
//
//     final isJain = widget.tapIndex == '5' ? item['isJain'] == true : item.isJain == true;
//     final isPriority =
//     widget.tapIndex == '5' ? item['isRepeat'] == true : item.isRepeat == true;
//
//     final isPacked = widget.tapIndex == '2' || widget.tapIndex == '3';
//     final isRtoAndDelivered = widget.tapIndex == '4' || widget.tapIndex == '5';
//
//     final isLabelEmpty = orders.isEmpty;
//
//     return PopScope(
//       canPop: false,
//       child: Scaffold(
//         backgroundColor: gWhiteColor,
//         body: SafeArea(
//           child: Column(
//             children: [
//               Padding(
//                 padding: EdgeInsets.symmetric(horizontal: 3.w),
//                 child: buildAppBar(
//                       () {
//                     final tabName = tabNameFromIndex(
//                       index: widget.tapIndex,
//                       tabMap: shippingTabs,
//                       defaultTab: 'approved',
//                     );
//                     NavigationHelper.goReplace(context, '/shipping/$tabName');
//                   },
//                   customAction: true,
//                   actions: [
//                     ActionWidget(
//                       onShoppingItems: () {
//                         NavigationHelper.goPush(
//                           context,
//                           Uri(
//                             path: '/old_shipping_product_screen',
//                             queryParameters: {"userId": patientId},
//                           ).toString(),
//                         );
//                       },
//                       onUpload: () {
//                         NavigationHelper.goPush(
//                           context,
//                           Uri(
//                             path: '/upload_screen',
//                             queryParameters: {
//                               "userName": userName,
//                               "address": address,
//                               "addressNo": addressNo,
//                               "userId": patientId,
//                             },
//                           ).toString(),
//                           extra: {"label": orders},
//                         );
//                       },
//                       onDeliveryUpdate: !isPacked
//                           ? null
//                           : () {
//                         final uri = isManifestSubmitted == "1"
//                             ? Uri(
//                           path: '/get_delivery_update',
//                           queryParameters: {"userId": patientId},
//                         )
//                             : Uri(
//                           path: '/delivery_update',
//                           queryParameters: {
//                             "userName": userName,
//                             "address": address,
//                             "addressNo": addressNo,
//                             "userId": patientId,
//                           },
//                         );
//
//                         NavigationHelper.goPush(
//                           context,
//                           uri.toString(),
//                           extra: {"label": orders},
//                         );
//                       },
//                       onCookKitTracking: !isPacked
//                           ? null
//                           : () {
//                         final awb = order?.awbCode ?? '';
//                         NavigationHelper.goPush(
//                           context,
//                           Uri(
//                             path: '/kit_tracking',
//                             queryParameters: {
//                               "awbNumber": awb,
//                               "userName": userName,
//                             },
//                           ).toString(),
//                         );
//                       },
//                     ),
//                   ],
//                 ),
//               ),
//
//               /// ---------------- BODY ----------------
//               Expanded(
//                 child: SingleChildScrollView(
//                   padding: EdgeInsets.symmetric(vertical: 1.h),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       CommonProfileTileWidget(
//                         title: "Name : ",
//                         subTitle: userName,
//                         status: status,
//                         showJain: isJain,
//                         address2: addressNo,
//                         city: city,
//                         country: country,
//                         state: state,
//                         pinCode: pinCode,
//                         showRepeat: false,
//                         showDispatch: false,
//                         showPriority: isPriority,
//                         order: orders,
//                         showAddressNo: true,
//                       ),
//
//                       SizedBox(height: 1.h),
//
//                       ShippingGrid(
//                         items: shippingDetails,
//                         backgroundColor: gSecondaryColor,
//                         iconColor: gWhiteColor,
//                         showOnlyThirdItem: isLabelEmpty,
//                         onItemTap: isLabelEmpty
//                             ? (id) {
//                           if (id == "3") {
//                             NavigationHelper.goReplace(
//                               context,
//                               Uri(
//                                 path: '/welcome_letter',
//                                 queryParameters: {
//                                   'userName': userName,
//                                   'userId': patientId,
//                                   'id': id,
//                                   'tab': widget.tapIndex,
//                                 },
//                               ).toString(),
//                             );
//
//                             // Navigator.push(
//                             //   context,
//                             //   MaterialPageRoute(
//                             //     builder: (_) => WelcomeLetterScreen(
//                             //       userName: widget.userName ?? '',
//                             //     ),
//                             //   ),
//                             // );
//                           }
//                         }
//                             : (id) {
//                           switch (id) {
//                             case "1":
//                               final uri = Uri(
//                                 path: '/labels', // ✅ underscore, not hyphen
//                                 queryParameters: {
//                                   "label": order?.manifestUrl ?? '',
//                                   "title": "Manifest",
//                                   "courierName": order?.courierName ?? '',
//                                   "from": 'details',
//                                 },
//                               );
//
//                               NavigationHelper.goPush(
//                                 context,
//                                 uri.toString(),
//                               );
//                               break;
//                             case "2":
//                               final uri = Uri(
//                                 path: '/labels', // ✅ underscore, not hyphen
//                                 queryParameters: {
//                                   "label": order?.labelUrl ?? '',
//                                   "title": "Shipping Label",
//                                   "courierName": order?.courierName ?? '',
//                                   "from": 'details',
//                                 },
//                               );
//
//                               NavigationHelper.goPush(
//                                 context,
//                                 uri.toString(),
//                               );
//                               break;
//                             case "3":
//                               final uri = Uri(
//                                 path: '/welcome_letter',
//                                 queryParameters: {
//                                   "userName": userName ?? '',
//                                   "userId": patientId ?? '',
//                                   "id": id,
//                                   "tab": widget.tapIndex,
//                                 },
//                               );
//
//                               NavigationHelper.goPush(context, uri.toString());
//
//                               break;
//                           }
//                         },
//                       ),
//
//                       SizedBox(height: 1.h),
//
//                       _buildBody(
//                         auth: auth,
//                         userId: patientId,
//                         isPacked: isPacked,
//                         isRtoAndDelivered: isRtoAndDelivered,
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   String getStatus(dynamic item, String tapIndex) {
//     if (tapIndex == '0') {
//       return item.status ?? '';
//     }
//
//     if (tapIndex == '5') {
//       final orders = normalizeOrders(item['orders']);
//       return orders.isNotEmpty ? orders.first.status ?? '' : '';
//     }
//
//     final orders = item.orders as List<Orders>?;
//     return orders != null && orders.isNotEmpty
//         ? orders.first.status ?? ''
//         : '';
//   }
//
//   Widget _buildBody({
//     required AuthProvider auth,
//     required String? userId,
//     required bool isPacked,
//     required bool isRtoAndDelivered,
//   }) {
//     if (auth.isRestricted || isRtoAndDelivered) {
//       return ShippingProductScreen(userId: userId ?? '');
//     }
//
//     if (isPacked) {
//       return PackedProductDetails(userId: userId ?? '');
//     }
//
//     return Column(
//       children: [
//         ShippingProductScreen(userId: userId ?? ''),
//         SizedBox(height: 5.h),
//         PausedPackedDetails(
//           id: userId ?? '',
//           userId: userId ?? '',
//           userName: '',
//           note: '',
//           pinCode: '',
//         ),
//       ],
//     );
//   }
// }    crt it and give full code bro