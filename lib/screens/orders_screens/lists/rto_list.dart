import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/widgets/no_data.dart';
import 'package:provider/provider.dart';

import '../../../common_widget/list/awb_copy_row.dart';
import '../../../common_widget/list/group_divider.dart';
import '../../../common_widget/list/group_title_row.dart';
import '../../../common_widget/list/search_and_filter.dart';
import '../../../controller/model/login_model/login_model.dart';
import '../../../controller/providers/order_lists_provider.dart';
import '../../../controller/providers/search_filter_provider.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/constants.dart';
import '../../../utils/dialog_helper.dart';
import '../../../utils/navigation_helper.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/responsive_helper.dart';
import '../../../utils/shipping_member_storage.dart';
import '../../../widgets/custom_tag_icon.dart';
import '../../../widgets/customers_list_widgets.dart';
import '../../../widgets/location_labels_buttons.dart';
import '../../custom_orders_temp/widgets/order_time_line.dart';
import '../common_screen/address_popup.dart';

class RtoList extends StatefulWidget {
  final List packedList;
  final bool isPacked;
  final UserDetails? userDetails;

  final String? tapIndex;

  const RtoList(
      {Key? key,
      required this.packedList,
      this.isPacked = false,
      this.userDetails,
      this.tapIndex})
      : super(key: key);

  @override
  State<RtoList> createState() => _RtoListState();
}

class _RtoListState extends State<RtoList> {
  Map<String, List> groupedData = {};
  Set<String> uniqueCouriers = {};

  @override
  void initState() {
    super.initState();
    groupPackedData();
  }

  void groupPackedData() {
    for (var item in widget.packedList) {
      if (item.orders?.isNotEmpty ?? false) {
        String courier = item.orders!.first.courierName ?? '';
        uniqueCouriers.add(courier);
        groupedData.putIfAbsent(courier, () => []).add(item);
      }
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context
          .read<SearchFilterProvider<dynamic>>()
          .setCourierNames(uniqueCouriers);
    });
  }

  @override
  Widget build(BuildContext context) {
    final searchProvider = context.watch<SearchFilterProvider<dynamic>>();
    final filteredCourier = searchProvider.selectedCourier;
    final searchText = searchProvider.searchText.toLowerCase();

    final dataMap = filteredCourier == "All Couriers"
        ? groupedData
        : {filteredCourier: groupedData[filteredCourier] ?? []};

    final searchResults = widget.packedList
        .where((item) => (item.patient?.user?.name?.toLowerCase() ?? '')
            .contains(searchText))
        .toList();

    return widget.packedList.isEmpty
        ? const NoData()
        : Column(
            children: [
              SearchFilterBar<dynamic>(provider: searchProvider),
              Expanded(
                child: searchText.isNotEmpty
                    ? ListView.builder(
                        padding: EdgeInsets.all(1.w),
                        itemCount: searchResults.length,
                        itemBuilder: (context, i) =>
                            buildMainView(searchResults[i], isSearch: true),
                      )
                    : ListView(
                        children: dataMap.entries
                            .map((entry) => buildGroup(entry))
                            .toList(),
                      ),
              ),
            ],
          );
  }

  Widget buildGroup(MapEntry<String, List> entry) {
    final ids = entry.value
        .map((e) => (e.orders != null && e.orders!.isNotEmpty)
            ? e.orders!.first.shippingId
            : null)
        .where((id) => id != null && id.isNotEmpty)
        .map((id) => int.parse(id!))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DateCountSummaryRow(
          date: entry.key == ''
              ? 'Courier Not Assigned'
              : entry.key.toUpperCase(),
          count: entry.value.length,
          child: LocationLabelsButtons(
            shipmentIds: ids,
            showAllLabels: true,
            tabIndex: widget.tapIndex.toString(),
            orderId: entry.key,
            from: 'shipping',
            courier: entry.key,
          ),
        ),
        ...entry.value.asMap().entries.map((entryMap) {
          return buildMainView(entryMap.value);
        }).toList(),
        const CustomGroupDivider(isLastInGroup: true),
        SizedBox(height: 1.h),
      ],
    );
  }

  Widget buildMainView(dynamic data,
      {bool isSearch = false, bool isLastInGroup = false}) {
    final orders = data.orders;
    final order = (orders != null && orders.isNotEmpty) ? orders.first : null;
    final isDesktop = ResponsiveHelper(context).isDesktop;

    return GestureDetector(
      onTap: () {
        context.read<OrderListsProvider>().setSelectedItem(
              id: data.id.toString(),
              tabIndex: widget.tapIndex.toString(),
            );

        NavigationHelper.goReplace(
          context,
          '/shipping-details?id=${data.id}&tab=${widget.tapIndex}',
        );
        // Navigator.push(
        //   context,
        //   MaterialPageRoute(
        //     builder: (_) => ShippingDetailsScreen(
        //       isTracking: true,
        //       label: orders ?? [],
        //       userId: data.patient?.user?.id.toString() ?? "",
        //       patientId: data.patient?.id.toString(),
        //       userName: data.patient?.user?.name ?? "",
        //       address: data.patient?.address2 ?? "",
        //       city: data.patient?.city ?? '',
        //       state: data.patient?.state ?? '',
        //       country: data.patient?.country ?? '',
        //       pinCode: data.patient?.user?.pincode ?? '',
        //       status: order.status ?? "",
        //       addressNo: data.patient?.user?.address ?? "",
        //       finalDiagnosis: data.csDetails?.isEmpty == true
        //           ? ""
        //           : data.csDetails?[0].finalDiagnosis ?? '',
        //       isManifestSubmitted: data.isManifestSubmitted,
        //       isPacked: widget.isPacked,
        //       isRtoAndDelivered: true,
        //       isJain: data.isJain == "1",
        //       isPriority: data.userLabelId != "null",
        //     ),
        //   ),
        // );
      },
      child: Card(
        color: gWhiteColor,
        elevation: 1,
        shadowColor: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
        margin: EdgeInsets.only(left: isDesktop ? 1.5.w : 3.w,
            right: isDesktop ? 1.5.w : 3.w,bottom: 1.5.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: BorderSide(
            color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
            width: 1,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: isDesktop ? 1.5.w : 2.w, vertical: 1.5.h),
          child: Row(
            children: [
              Expanded(child: buildDetails(data, order, isSearch: isSearch)),
              if (order != null)
                LocationLabelsButtons(
                  shipmentIds: [int.parse(order.shippingId)],
                  orderId: data.id.toString(),
                  courier: order.courierName ?? '',
                  showSingleLabel: false,
                  tabIndex: widget.tapIndex.toString(),
                  showTrackIcon: true,
                  from: 'shipping',
                  awb: order.awbCode,
                  onSingleLabel: () {
                    final uri = Uri(
                      path: '/all_orders_label',
                      queryParameters: {
                        'shipmentId': order.shippingId.toString(),
                        'title': data?.patient?.user?.name.toString(),
                        "tabIndex": widget.tapIndex.toString(),
                        "from": 'program',
                      },
                    );

                    NavigationHelper.goReplace(context, uri.toString());
                  },
                  onAddress: (widget.userDetails?.email == ShippingMemberStorage.debugAdminEmail)
                      ? () {
                    DialogHelper.showCommonDialog(
                      context: context,
                      title: "Address",
                      content: AddressPopup(pending: data),
                    );
                  }
                      : null,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildDetails(dynamic data, dynamic order, {bool isSearch = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SelectableText(
              data.patient?.user?.name ?? '',
              style: TextStyle(
                fontSize: fontSize13,
                color: gBlackColor,
                fontFamily: fontMedium,
              ),
            ),
            SizedBox(width: 0.5.w),
            if (data.isJain == "1")
              const CustomerTagIcon(
                icon: Icons.eco_outlined,
                tooltip: "Jain Customer",
              ),
            if (data.isJain == "1" && data.userLabelId != "null")
              SizedBox(width: 0.5.w),
            if (data.userLabelId != "null")
              const CustomerTagIcon(
                icon: Icons.priority_high,
                tooltip: "Priority",
              ),
            if (data.isManifestSubmitted == "1")
              Padding(
                padding: EdgeInsets.only(left: 1.w),
                child:
                    Icon(Icons.check_circle, color: gPrimaryColor, size: 2.5.h),
              ),
            if (data.isRepeat == "1")
              const CustomerTagIcon(
                icon: Icons.repeat,
                tooltip: "Repeat Customer",
              ),
          ],
        ),
        if (isSearch) buildInfoRow("", order?.courierName ?? ''),
        buildInfoRow("", order?.status ?? ''),
        AwbCopyRow(awb: order?.awbCode),
        OrderTimeline(
          createdAt: "",
          approvedDate: "",
          packedDate: order?.pickupScheduledDate,
          dispatchedDate: "",
        ),
      ],
    );
  }
}

// class RtoList extends StatefulWidget {
//   final List packedList;
//   final bool isPacked;
//   const RtoList({
//     Key? key,
//     required this.packedList,
//     this.isPacked = false,
//   }) : super(key: key);
//
//   @override
//   State<RtoList> createState() => _RtoListState();
// }
//
// class _RtoListState extends State<RtoList> {
//   Map<String, List> groupedData = {};
//   Set<String> uniqueCouriers = {};
//   Map<String, bool> isLoadingMap = {};
//
//   @override
//   void initState() {
//     super.initState();
//     groupPackedData();
//   }
//
//   void groupPackedData() {
//     for (var item in widget.packedList) {
//       if (item.orders?.isNotEmpty ?? false) {
//         String courierName = item.orders!.first.courierName ?? '';
//         uniqueCouriers.add(courierName);
//         groupedData.putIfAbsent(courierName, () => []).add(item);
//       }
//     }
//
//     // Delay provider call until after widget is mounted
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       final provider =
//           Provider.of<SearchFilterProvider<dynamic>>(context, listen: false);
//       provider.setCourierNames(uniqueCouriers);
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final searchProvider = Provider.of<SearchFilterProvider<dynamic>>(context);
//     final filteredCourier = searchProvider.selectedCourier;
//
//     Map<String, List<dynamic>> filteredData = filteredCourier == "All"
//         ? groupedData
//         : {
//             filteredCourier: groupedData[filteredCourier] ?? [],
//           };
//
//     List<dynamic> searchResults = widget.packedList.where((item) {
//       final name = item.patient?.user?.name?.toLowerCase() ?? '';
//       final searchText = searchProvider.searchText.toLowerCase();
//       return name.contains(searchText);
//     }).toList();
//
//     return Column(
//       children: [
//         SearchFilterBar<dynamic>(provider: searchProvider),
//         Expanded(
//           child: widget.packedList.isNotEmpty
//               ? searchProvider.searchText.isEmpty
//                   ? ListView(
//                       children: filteredData.entries.map((entry) {
//                         List<int> ids = entry.value
//                             .map((data) =>
//                         data.orders?[0].shippingId)
//                             .where((id) =>
//                         id != null &&
//                             id.toString().isNotEmpty)
//                             .map((id) =>
//                             int.parse(id.toString()))
//                             .toList();
//                         return Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             SizedBox(height: 1.h),
//                             Row(
//                               children: [
//                                 Text(
//                                   entry.key.toUpperCase(),
//                                   style: TextStyle(
//                                       fontSize: fontSize13,
//                                       fontFamily: fontBold,
//                                       color: Colors.blue),
//                                 ),
//                                 LocationLabelsButtons(
//                                   shipmentIds: ids,
//                                   showAllLabels: true,
//                                   orderId: entry.key,
//                                   courier: entry.key,
//                                 ),
//                               ],
//                             ),
//                             SizedBox(height: 1.h),
//                             Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: entry.value.map<Widget>((data) {
//                                 return buildMainView(data, context);
//                               }).toList(),
//                             ),
//                             SizedBox(
//                                 height: 1.5.h), // Space between courier groups
//                           ],
//                         );
//                       }).toList(),
//                     )
//                   : buildList(searchResults)
//               : Padding(
//                   padding: EdgeInsets.symmetric(vertical: 10.h),
//                   child: Image(
//                     image: const AssetImage("assets/images/Group 5295.png"),
//                     height: 40.h,
//                   ),
//                 ),
//         ),
//       ],
//     );
//   }
//
//   buildList(List packedList) {
//     return ListView.builder(
//       scrollDirection: Axis.vertical,
//       padding: EdgeInsets.only(left: 1.w, right: 1.w, top: 1.h),
//       physics: const ScrollPhysics(),
//       shrinkWrap: true,
//       itemCount: packedList.length,
//       itemBuilder: ((context, index) {
//         var data = packedList[index];
//         return buildMainView(data, context, isSearch: true);
//       }),
//     );
//   }
//
//   buildMainView(dynamic data, BuildContext context, {bool isSearch = false}) {
//     return GestureDetector(
//       onTap: () {
//         // shipRocketLoginController
//         //     .shipRocketLogin();
//         // context.go(
//         //   Uri(
//         //     path: '/shipping-details',
//         //     queryParameters: {'tapIndex':'4',
//         //       "isTracking": "true",
//         //       "label": jsonEncode(data.orders.map((e) => e.toJson()).toList()),
//         //       "userId": data.patient?.user?.id
//         //           .toString() ??
//         //           "",
//         //       "patientId":
//         //       data.patient?.id.toString(),
//         //       "userName":
//         //       data.patient?.user?.name ?? "",
//         //       "address": data.patient?.address2 ?? "",
//         //       "city": data.patient?.city ?? '',
//         //       "state": data.patient?.state ?? '',
//         //       "country": data.patient?.country ?? '',
//         //       "pincode":
//         //       data.patient?.user?.pincode ?? '',
//         //       "status": data.patient?.status ?? "",
//         //       "addressNo":
//         //       data.patient?.user?.address ?? "",
//         //       "finalDiagnosis":
//         //       data.csDetails!.isEmpty
//         //           ? ""
//         //           : data.csDetails?[0]
//         //           .finalDiagnosis ??
//         //           '',
//         //       "notes": data.patient?.notes ?? '',
//         //       "isManifestSubmitted":
//         //       data.isManifestSubmitted,
//         //       "isPacked": widget.isPacked.toString(),
//         //       "isJain": (data.isJain == "1").toString(),
//         //       "isPriority": (data.userLabelId != "null").toString(),
//         //     },
//         //   ).toString(),
//         // );
//         Navigator.of(context).push(
//           MaterialPageRoute(
//             builder: (ct) => ShippingDetailsScreen(
//               isTracking: true,
//               label: data.orders ?? [],
//               userId: data.patient?.user?.id.toString() ?? "",
//               patientId: data.patient?.id.toString(),
//               userName: data.patient?.user?.name ?? "",
//               address: data.patient?.address2 ?? "",
//               city: data.patient?.city ?? '',
//               state: data.patient?.state ?? '',
//               country: data.patient?.country ?? '',
//               pincode: data.patient?.user?.pincode ?? '',
//               status: data.patient?.status ?? "",
//               addressNo: data.patient?.user?.address ?? "",
//               finalDiagnosis: data.csDetails!.isEmpty
//                   ? ""
//                   : data.csDetails?[0].finalDiagnosis ?? '',
//               notes: data.patient?.notes ?? '',
//               isManifestSubmitted: data.isManifestSubmitted,
//               isPacked: widget.isPacked,
//               isJain: data.isJain == "1" ? true : false,
//               isPriority: data.userLabelId != "null" ? true : false,
//             ),
//           ),
//         );
//       },
//       child: Column(
//         children: [
//           Row(
//             crossAxisAlignment: CrossAxisAlignment.center,
//             children: [
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           data.patient?.user?.name ?? '',
//                           style: AllListText().headingText(),
//                         ),
//                         SizedBox(
//                             width: data.isManifestSubmitted == "1" ? 1.w : 0.w),
//                         data.isManifestSubmitted == "1"
//                             ? Icon(
//                                 Icons.check_circle,
//                                 color: gPrimaryColor,
//                                 size: 2.5.h,
//                               )
//                             : const SizedBox(),
//                         SizedBox(width: 1.w),
//                         data.isRepeat == "1"
//                             ? isRepeatIcon()
//                             : const SizedBox(),
//                       ],
//                     ),
//                     isSearch
//                         ? Row(
//                             children: [
//                               Text(
//                                 "Courier Name : ",
//                                 style: AllListText().otherText(),
//                               ),
//                               Text(
//                                 "${data.orders?[0].courierName}",
//                                 style: AllListText().subHeadingText(),
//                               ),
//                             ],
//                           )
//                         : const SizedBox(),
//                     Row(
//                       children: [
//                         Text(
//                           "Status : ",
//                           style: AllListText().otherText(),
//                         ),
//                         Text(
//                           data.orders?.first.status ?? '',
//                           style: AllListText().subHeadingText(),
//                         ),
//                       ],
//                     ),
//                     data.orders!.isEmpty
//                         ? const SizedBox()
//                         : Row(
//                             children: [
//                               Text(
//                                 "Pickup Scheduled Date : ",
//                                 style: AllListText().otherText(),
//                               ),
//                               Text(
//                                 data.orders?[0].pickupScheduledDate == "null"
//                                     ? "Courier not assigned"
//                                     : DateFormat('dd/MM/yyyy').format(
//                                         DateFormat("yyyy-MM-dd hh:mm:ss").parse(
//                                             data.orders?[0]
//                                                     .pickupScheduledDate ??
//                                                 '')),
//                                 style: AllListText().pickupScheduledDateText(
//                                     "${data.orders?[0].pickupScheduledDate}"),
//                               ),
//                             ],
//                           ),
//                     data.isJain == "1" ? isJainTest() : const SizedBox(),
//                     data.userLabelId != "null"
//                         ? isPriorityText()
//                         : const SizedBox(),
//                     // data.orders!.isEmpty
//                     //     ? const SizedBox()
//                     //     : Row(
//                     //   children: [
//                     //     Text(
//                     //       "Packed On : ",
//                     //       style: AllListText().otherText(),
//                     //     ),
//                     //     Text(
//                     //       DateFormat("dd/MM/yyyy").format(DateTime.parse(
//                     //           "${data.orders?[0].createdAt}")),
//                     //       style: AllListText().subHeadingText(),
//                     //     ),
//                     //   ],
//                     // ),
//                     // data.patient?.shippingDeliveryDate == null
//                     //     ? const SizedBox()
//                     //     : Row(
//                     //   children: [
//                     //     Text(
//                     //       "Shipping Delivery Date : ",
//                     //       style: AllListText().otherText(),
//                     //     ),
//                     //     Text(
//                     //       data.patient?.shippingDeliveryDate ?? '',
//                     //       style: AllListText().subHeadingText(),
//                     //     ),
//                     //   ],
//                     // ),
//                   ],
//                 ),
//               ),
//               LocationLabelsButtons(
//                 shipmentIds: [int.parse(data.orders?.first.shippingId)],
//                 orderId: data.id.toString(),
//                 courier: data.orders?.first.courierName ?? '',
//                 showSingleLabel: true,
//                 showTrackIcon: true,
//                 awb: data.orders?[0].awbCode,
//               ),
//             ],
//           ),
//           Container(
//             height: 1,
//             margin: EdgeInsets.symmetric(vertical: 2.5.h),
//             color: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
//           ),
//         ],
//       ),
//     );
//   }
// }
