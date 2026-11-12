import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';
import '../../../common_widget/list/awb_copy_row.dart';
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
import '../../../widgets/no_data.dart';
import '../../../widgets/widgets.dart';
import '../../custom_orders_temp/widgets/order_time_line.dart';
import '../common_screen/address_popup.dart';
import '../common_screen/pagination_widget.dart';

class DeliveredListPage extends StatefulWidget {
  final List<Map<String, dynamic>> deliveredList;
  final bool isPacked;
  final UserDetails? userDetails;

  final String? tapIndex;
  const DeliveredListPage(
      {Key? key,
      required this.deliveredList,
      this.isPacked = false,
      this.userDetails,
      this.tapIndex})
      : super(key: key);

  @override
  State<DeliveredListPage> createState() => _DeliveredListPageState();
}

class _DeliveredListPageState extends State<DeliveredListPage> {
  final ScrollController _scrollController = ScrollController();
  final Map<String, List<Map<String, dynamic>>> groupedData = {};
  final Set<String> uniqueCouriers = {};

  @override
  void initState() {
    super.initState();

    final provider = Provider.of<OrderListsProvider>(context, listen: false);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      provider.fetchDeliveredAndOrders(1);
    });

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 200 &&
          provider.deliveredPage < provider.deliveredTotalPages) {
        provider.fetchDeliveredAndOrders(provider.deliveredPage);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<OrderListsProvider>(
      builder: (context, deliveredProvider, _) {
        // Group dynamically each build
        groupedData.clear();
        uniqueCouriers.clear();

        for (var item in deliveredProvider.combinedDeliveredAndOrders) {
          if (item['orders'].isNotEmpty) {
            final courierName = item['orders'].first.courierName ?? '';
            uniqueCouriers.add(courierName);
            groupedData.putIfAbsent(courierName, () => []).add(item);
          }
        }

        WidgetsBinding.instance.addPostFrameCallback((_) {
          Provider.of<SearchFilterProvider<Map<String, dynamic>>>(context,
                  listen: false)
              .setCourierNames(uniqueCouriers);
        });

        if (deliveredProvider.combinedDeliveredAndOrders.isEmpty) {
          return Center(child: buildCircularIndicator());
        }

        if (deliveredProvider.combinedDeliveredAndOrders.isEmpty) {
          return const NoData();
        }

        final filterProvider =
            Provider.of<SearchFilterProvider<Map<String, dynamic>>>(context);
        final searchText = filterProvider.searchText.toLowerCase();

        final filteredGroup = filterProvider.selectedCourier == "All Couriers"
            ? groupedData
            : {
                filterProvider.selectedCourier:
                    groupedData[filterProvider.selectedCourier] ?? []
              };

        final searchResults =
            deliveredProvider.combinedDeliveredAndOrders.where((item) {
          final name = item['patient'].user?.name?.toLowerCase() ?? '';
          return name.contains(searchText);
        }).toList();

        return Column(
          children: [
            SearchFilterBar<Map<String, dynamic>>(provider: filterProvider),
            deliveredProvider.isLoading(ProgramLoadingType.deliveryOrders)
                ? Center(child: buildCircularIndicator())
                : Expanded(
                    child: searchText.isNotEmpty
                        ? ListView.builder(
                            controller: _scrollController,
                            padding: EdgeInsets.symmetric(
                                horizontal: 1.w, vertical: 1.h),
                            itemCount: searchResults.length +
                                (deliveredProvider.isLoading(ProgramLoadingType.deliveryOrders) ? 1 : 0),
                            itemBuilder: (context, i) {
                              if (i < searchResults.length) {
                                return buildItem(searchResults[i],
                                    isSearch: true);
                              } else {
                                return Center(child: buildCircularIndicator());
                              }
                            },
                          )
                        : ListView(
                            controller: _scrollController,
                            children: filteredGroup.entries.map((entry) {
                              final ids = entry.value
                                  .map((e) => e["orders"][0].shippingId)
                                  .where((id) =>
                                      id != null && id.toString().isNotEmpty)
                                  .map((id) => int.parse(id.toString()))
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
                                      orderId: entry.key,
                                      courier: entry.key,
                                      tabIndex: widget.tapIndex.toString(),
                                      from: 'shipping',
                                    ),
                                  ),
                                  ...entry.value
                                      .asMap()
                                      .entries
                                      .map((entryMap) {
                                    return buildItem(entryMap.value);
                                  }),
                                ],
                              );
                            }).toList()),
                  ),
            PaginationWidget(
              currentPage: deliveredProvider.deliveredPage,
              totalPages: deliveredProvider.deliveredTotalPages,
              onPageChanged: (page) {
                deliveredProvider.fetchDeliveredAndOrders(page);
              },
            ),
            SizedBox(height: 1.h),
          ],
        );
      },
    );
  }

  Widget buildItem(Map patient,
      {bool isSearch = false, bool isLastInGroup = false}) {
    final isDesktop = ResponsiveHelper(context).isDesktop;

    final data = patient['patient'];
    final order = patient['orders']?.first;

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
        //     context,
        //     MaterialPageRoute(
        //       builder: (_) => ShippingDetailsScreen(
        //         label: patient["orders"] ?? [],
        //         userId: data.user?.id?.toString() ?? '',
        //         patientId: data.id?.toString() ?? '',
        //         userName: data.user?.name.toString() ?? '',
        //         // address: data.user?.address2 ?? '',
        //         // city: data.user?.city ?? '',
        //         // state: data.user?.state ?? '',
        //         // country: data.user?.country ?? '',
        //         pinCode: data.user?.pincode ?? '',
        //         status: order.status ?? '',
        //         addressNo: data.user?.address ?? '',
        //         finalDiagnosis:
        //             patient['csDetails']?.first?.finalDiagnosis.toString(),
        //         // // notes: data.notes ?? '',
        //         isManifestSubmitted: patient['isManifestSubmitted'].toString(),
        //         isJain: patient['isJain'].toString() == "1",
        //         isPriority: patient['userLabelId'].toString() != "null",
        //         isPacked: widget.isPacked,
        //         isRtoAndDelivered: true,
        //         showAddressNo: true,
        //       ),
        //     ));
      },
      child: Card(
        color: gWhiteColor,
        elevation: 1,
        shadowColor: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
        margin: EdgeInsets.only( left: isDesktop ? 1.5.w : 3.w,
            right: isDesktop ? 1.5.w : 3.w, bottom: 1.5.h),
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
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        SelectableText(data.user?.name ?? '',
                            style: AllListText().headingText()),
                        SizedBox(width: 0.5.w),
                        if (patient['isJain'] == "1")
                          const CustomerTagIcon(
                            icon: Icons.eco_outlined,
                            tooltip: "Jain Customer",
                          ),
                        if (patient['isJain'] == "1" &&
                            patient['userLabelId'] != "null")
                          SizedBox(width: 0.5.w),
                        if (patient['userLabelId'] != "null")
                          const CustomerTagIcon(
                            icon: Icons.priority_high,
                            tooltip: "Priority",
                          ),
                        if (patient['isManifestSubmitted'] == "1")
                          Padding(
                            padding: EdgeInsets.only(left: 1.w),
                            child: Icon(Icons.check_circle,
                                color: gPrimaryColor, size: 2.5.h),
                          ),
                        if (patient['isRepeat'] == "1")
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
                ),
              ),
              if (order?.shippingId != null &&
                  order!.shippingId!.toString().isNotEmpty)
                LocationLabelsButtons(
                  shipmentIds: _getShipmentIds(order.shippingId),
                  orderId: data.id.toString(),
                  courier: order.courierName ?? '',
                  showSingleLabel: false,
                  onSingleLabel: () {
                    final uri = Uri(
                      path: '/all_orders_label',
                      queryParameters: {
                        'shipmentId': order.shippingId.toString(),
                        'title': data.user?.name ?? '',
                        "tabIndex": widget.tapIndex.toString(),
                        "from": 'program',
                      },
                    );

                    NavigationHelper.goReplace(context, uri.toString());
                  },
                  showTrackIcon: true,
                  tabIndex: widget.tapIndex.toString(),
                  awb: order.awbCode,
                  from: 'shipping',
                  onAddress: (widget.userDetails?.email ==
                          ShippingMemberStorage.debugAdminEmail)
                      ? () {
                          DialogHelper.showCommonDialog(
                            context: context,
                            title: "Address",
                            content: AddressPopup(
                              delivered: data,
                              isDelivered: true,
                            ),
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

  List<int> _getShipmentIds(String? shippingIdStr) {
    if (shippingIdStr == null || shippingIdStr.trim().isEmpty) {
      debugPrint('❌ shippingId is null or empty');
      return [];
    }

    final parsedId = int.tryParse(shippingIdStr.trim());
    if (parsedId != null) {
      return [parsedId];
    } else {
      debugPrint('❌ Invalid shippingId format: "$shippingIdStr"');
      return [];
    }
  }
}

// class DeliveredList extends StatefulWidget {
//   final List<Map<String, dynamic>> deliveredList;
//   final bool isPacked;
//   const DeliveredList({
//     Key? key,
//     required this.deliveredList,
//     this.isPacked = false,
//   }) : super(key: key);
//
//   @override
//   State<DeliveredList> createState() => _DeliveredListState();
// }
//
// class _DeliveredListState extends State<DeliveredList> {
//   Map<String, List<Map<String, dynamic>>> groupedData = {};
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
//     for (var item in widget.deliveredList) {
//       if (item['orders'].isNotEmpty ?? false) {
//         String courierName = item['orders'].first.courierName ?? '';
//         uniqueCouriers.add(courierName);
//         groupedData.putIfAbsent(courierName, () => []).add(item);
//       }
//     }
//
//     // Delay provider call until after widget is mounted
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       final provider =
//       Provider.of<SearchFilterProvider<Map<String, dynamic>>>(context, listen: false);
//       provider.setCourierNames(uniqueCouriers);
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final searchProvider = Provider.of<SearchFilterProvider<Map<String, dynamic>>>(context);
//     final filteredCourier = searchProvider.selectedCourier;
//
//     Map<String, List<Map<String, dynamic>>> filteredData = filteredCourier == "All"
//         ? groupedData
//         : {
//       filteredCourier: groupedData[filteredCourier] ?? [],
//     };
//
//     List<Map<String, dynamic>> searchResults = widget.deliveredList.where((item) {
//       final name = item['patient'].user?.name?.toLowerCase() ?? '';
//       final searchText = searchProvider.searchText.toLowerCase();
//       return name.contains(searchText);
//     }).toList();
//
//     return Column(
//       children: [
//         SearchFilterBar<Map<String, dynamic>>(provider: searchProvider),
//         // Padding(
//         //   padding: EdgeInsets.symmetric(horizontal: 0.w, vertical: 2.h),
//         //   child: Container(
//         //     padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 0.w),
//         //     child: Row(
//         //       // mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         //       children: [
//         //         Expanded(
//         //           child: searchBarTitle,
//         //         ),
//         //         SizedBox(width: 2.w),
//         //         GestureDetector(
//         //           onTap: () {
//         //             setState(() {
//         //               if (searchIcon.icon == Icons.search) {
//         //                 searchIcon = Icon(
//         //                   Icons.close,
//         //                   color: gBlackColor,
//         //                   size: 2.5.h,
//         //                 );
//         //                 searchItem = true;
//         //               } else {
//         //                 searchIcon = Icon(
//         //                   Icons.search,
//         //                   color: gBlackColor,
//         //                   size: 2.5.h,
//         //                 );
//         //                 searchItem = false;
//         //                 searchController.clear();
//         //               }
//         //             });
//         //           },
//         //           child: Container(
//         //             padding: const EdgeInsets.all(5),
//         //             decoration: BoxDecoration(
//         //               color: gWhiteColor,
//         //               shape: BoxShape.circle,
//         //               boxShadow: [
//         //                 BoxShadow(
//         //                   color: Colors.grey.withOpacity(0.5),
//         //                   blurRadius: 8,
//         //                   offset: const Offset(2, 3),
//         //                 ),
//         //               ],
//         //             ),
//         //             child: searchIcon,
//         //           ),
//         //         ),
//         //       ],
//         //     ),
//         //   ),
//         // ),
//         Expanded(
//           child: widget.deliveredList.isNotEmpty
//               ? searchProvider.searchText.isEmpty
//                   ? ListView(
//                       children: filteredData.entries.map((entry) {
//                         List<int> ids = entry.value
//                             .map((data) =>
//                         data["orders"][0].shippingId)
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
//                                 SelectableText(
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
//                               children: entry.value.map<Widget>((patient) {
//                                 return buildMainView(patient, context);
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
//   buildMainView(dynamic patient, BuildContext context,
//       {bool isSearch = false}) {
//     final data = patient['patient'];
//     return GestureDetector(
//       onTap: () {
//         Navigator.of(context).push(
//           MaterialPageRoute(
//             builder: (ct) => ShippingDetailsScreen(
//               isTracking: true,
//               label: patient["orders"] ?? [],
//               userId: data.user?.id.toString() ?? "",
//               patientId: data.id.toString(),
//               userName: data.user?.name ?? "",
//               address: data.address2 ?? "",
//               city: data.city ?? '',
//               state: data.state ?? '',
//               country: data.country ?? '',
//               pincode: data.user?.pincode ?? '',
//               status: data.status ?? "",
//               addressNo: data.user?.address ?? "",
//               finalDiagnosis: patient['csDetails']!.isEmpty
//                   ? ""
//                   : patient['csDetails']?[0].finalDiagnosis ??
//                   '',
//               notes: data.notes ?? '',
//               isManifestSubmitted:
//               patient['isManifestSubmitted'],
//               isJain: patient['isJain'] == "1" ? true : false,
//               isPriority: patient['userLabelId'] != "null"
//                   ? true
//                   : false,
//               isPacked: widget.isPacked,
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
//                           data.user?.name ?? '',
//                           style: AllListText().headingText(),
//                         ),
//                         SizedBox(
//                             width: patient['isManifestSubmitted'] == "1"
//                                 ? 1.w
//                                 : 0.w),
//                         patient['isManifestSubmitted'] == "1"
//                             ? Icon(
//                                 Icons.check_circle,
//                                 color: gPrimaryColor,
//                                 size: 2.5.h,
//                               )
//                             : const SizedBox(),
//                         SizedBox(width: 1.w),
//                         patient['isRepeat'] == "1"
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
//                                 patient['orders']?.first.courierName ?? '',
//                                 style: AllListText().subHeadingText(),
//                               ),
//                             ],
//                           )
//                         : const SizedBox(),
//                     patient['orders'].isEmpty
//                         ? const SizedBox()
//                         : Row(
//                             children: [
//                               Text(
//                                 "Status : ",
//                                 style: AllListText().otherText(),
//                               ),
//                               Text(
//                                 patient['orders']?.first.status ?? '',
//                                 style: AllListText().subHeadingText(),
//                               ),
//                             ],
//                           ),
//                     patient['orders'].isEmpty
//                         ? const SizedBox()
//                         : Row(
//                             children: [
//                               Text(
//                                 "Pickup Scheduled Date : ",
//                                 style: AllListText().otherText(),
//                               ),
//                               Text(
//                                 patient['orders']?.first.pickupScheduledDate ==
//                                         "null"
//                                     ? "Courier not assigned"
//                                     : DateFormat('dd/MM/yyyy').format(
//                                         DateFormat("yyyy-MM-dd hh:mm:ss").parse(
//                                             patient['orders']
//                                                     ?.first
//                                                     .pickupScheduledDate ??
//                                                 '')),
//                                 style: AllListText().pickupScheduledDateText(
//                                     "${patient['orders']?.first.pickupScheduledDate}"),
//                               ),
//                             ],
//                           ),
//                     patient['isJain'] == "1" ? isJainTest() : const SizedBox(),
//                     patient['userLabelId'] != "null"
//                         ? isPriorityText()
//                         : const SizedBox(),
//                   ],
//                 ),
//               ),
//               LocationLabelsButtons(
//                 shipmentIds: [int.parse(patient["orders"][0].shippingId)],
//                 orderId: data.id.toString(),
//                 courier: patient["orders"][0].courierName ?? '',
//                 showSingleLabel: true,
//                 showTrackIcon: true,
//                 awb: patient['orders']?.first.awbCode,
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
