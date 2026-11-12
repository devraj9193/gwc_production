// import 'package:flutter/material.dart';
// import 'package:flutter_sizer/flutter_sizer.dart';
// import 'package:gwc_shipping_web/utils/opacity_to_alpha.dart';
// import 'package:provider/provider.dart';
//
// import '../../../common_widget/button/common_circle_icon_button.dart';
// import '../../../controller/providers/ship_rocket_orders_provider.dart';
// import '../../../utils/constants.dart';
// import '../../../common_widget/button/button_widget.dart';
// import '../../../widgets/widgets.dart';
//
// class CourierButton extends StatelessWidget {
//   final String pinCode;
//   final double weight;
//
//   const CourierButton({
//     Key? key,
//     required this.pinCode,
//     required this.weight,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return CommonCircleIconButton(
//       icon: Icons.local_shipping_outlined,
//       tooltip: "Courier Partner",
//       onTap: () => _showCourierDialog(context),
//     );
//     // return GestureDetector(
//     //   onTap: () => _showCourierDialog(context),
//     //   child: Container(
//     //     padding: const EdgeInsets.all(8),
//     //     decoration: const BoxDecoration(
//     //       color: gSecondaryColor,
//     //       shape: BoxShape.circle,
//     //     ),
//     //     child: Icon(
//     //       Icons.local_shipping_outlined,
//     //       color: gWhiteColor,
//     //       size: 3.h,
//     //     ),
//     //   ),
//     // );
//   }
//
//   void _showCourierDialog(BuildContext context) {
//     final screenWidth = MediaQuery.of(context).size.width;
//     final dialogWidth = screenWidth < 700 ? screenWidth * 0.9 : 600.0;
//     debugPrint("Total Weight : $weight");
//     debugPrint("Total Pin Code : $pinCode");
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) {
//         return FutureBuilder(
//           future: Provider.of<ShipRocketOrdersProvider>(context, listen: false)
//               .fetchCourier(context: context, pinCode: pinCode, weight: weight),
//           builder: (context, snapshot) {
//             return Center(
//               child: ConstrainedBox(
//                 constraints: BoxConstraints(maxWidth: dialogWidth),
//                 child: Material(
//                   color: Colors.transparent,
//                   child: Consumer<ShipRocketOrdersProvider>(
//                     builder: (context, provider, _) {
//                       return AlertDialog(
//                         backgroundColor: gWhiteColor,
//                         title: SelectableText(
//                           'Available Courier Partners',
//                           style: TextStyle(
//                             fontFamily: fontMedium,
//                             fontSize: fontSize15,
//                             color: gBlackColor,
//                           ),
//                         ),
//                         content: provider.isCourierPacking
//                             ? buildCircularIndicator()
//                             : provider.couriers.isEmpty
//                             ? SelectableText(
//                           'No couriers available.',
//                           style: TextStyle(
//                             fontFamily: fontBook,
//                             fontSize: fontSize15,
//                             color: gBlackColor,
//                           ),
//                         )
//                             : SizedBox(
//                           width: double.maxFinite,
//                           child: ListView.builder(
//                             shrinkWrap: true,
//                             itemCount: provider.couriers.length,
//                             itemBuilder: (context, index) {
//                               final courier =
//                               provider.couriers[index];
//                               final isFirst = index == 0;
//
//                               return isFirst
//                                   ? ListTile(
//                                 leading: Icon(
//                                   Icons.local_shipping,
//                                   color: gHintTextColor,
//                                   size: 3.h,
//                                 ),
//                                 title: Row(
//                                   children: [
//                                     Expanded(
//                                       child: SelectableText(
//                                         courier.courierName ??
//                                             'Unknown',
//                                         style: TextStyle(
//                                           fontFamily:
//                                           fontMedium,
//                                           fontSize:
//                                           fontSize13,
//                                           color: gBlackColor,
//                                         ),
//                                       ),
//                                     ),
//                                     Container(
//                                       padding:
//                                       EdgeInsets.symmetric(
//                                         horizontal: 1.w,
//                                         vertical: 0.5.h,
//                                       ),
//                                       decoration: BoxDecoration(
//                                         color: gPrimaryColor
//                                             .withAlpha(AlphaHelper.fromOpacity(0.2)),
//                                         borderRadius:
//                                         BorderRadius
//                                             .circular(8),
//                                       ),
//                                       child: SelectableText(
//                                         'Recommended',
//                                         style: TextStyle(
//                                           color: gPrimaryColor,
//                                           fontSize:
//                                           fontSize10,
//                                           fontFamily:
//                                           fontMedium,
//                                         ),
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                                 subtitle: SelectableText(
//                                   'Delivery: ${courier.estimatedDeliveryDays ?? '-'} days',
//                                   style: TextStyle(
//                                     fontFamily: fontBook,
//                                     fontSize: fontSize12,
//                                     color: gBlackColor,
//                                   ),
//                                 ),
//                               )
//                                   : const SizedBox();
//                             },
//                           ),
//                         ),
//                         actions: [
//                           ButtonWidget(
//                             text: "Close",
//                             onPressed: () => Navigator.pop(context),
//                             isLoading: false,
//                             // buttonWidth:
//                             // MediaQuery.of(context).size.shortestSide < 600
//                             //     ? 14.w
//                             //     : 6.w,
//                             radius: 8,
//                           ),
//                         ],
//                       );
//                     },
//                   ),
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
// }
