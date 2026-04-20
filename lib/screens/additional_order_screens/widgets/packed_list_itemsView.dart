import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';
import '../../../common_widget/awb_popup/awb_popup.dart';
import '../../../common_widget/list/awb_copy_row.dart';
import '../../../common_widget/list/group_divider.dart';
import '../../../common_widget/list/group_title_row.dart';
import '../../../common_widget/list/search_and_filter.dart';
import '../../../controller/model/login_model/login_model.dart';
import '../../../controller/providers/additional_orders_provider.dart';
import '../../../controller/providers/search_filter_provider.dart';
import '../../../controller/model/additional_order_models/get_additional_order_model.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/constants.dart';
import '../../../utils/navigation_helper.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/shipping_member_storage.dart';
import '../../../widgets/customers_list_widgets.dart';
import '../../../widgets/location_labels_buttons.dart';
import '../../../widgets/no_data.dart';
import '../../custom_orders_temp/widgets/group_toggle_widget.dart';
import '../../custom_orders_temp/widgets/notes_popup.dart';
import '../../custom_orders_temp/widgets/order_time_line.dart';
import '../../custom_orders_temp/widgets/packed_list_view.dart';

class PackedListItemsView extends StatefulWidget {
  final String? tapIndex;
  final List<AdditionalOrders> item;
  final UserDetails? userDetails;

  final bool isPacked, isDispatched, isDeliveredAndCancelled;

  const PackedListItemsView({
    Key? key,
    required this.item,
    this.isPacked = false,
    this.isDispatched = false,
    this.isDeliveredAndCancelled = false,
    this.tapIndex,
    this.userDetails,
  }) : super(key: key);

  @override
  State<PackedListItemsView> createState() => _PackedListItemsViewState();
}

class _PackedListItemsViewState extends State<PackedListItemsView> {
  GroupType selectedGroup = GroupType.courier;

  Map<String, List<AdditionalOrders>>? cachedGrouped;
  GroupType? lastGroupType;

  final Set<String> uniqueCouriers = {};
  final Set<String> uniqueStatus = {};

  String getDropdownStatus(String? status) {
    if (status == "1") return "NEW";
    return status ?? "-";
  }

  /// 🔥 GROUPING
  Map<String, List<AdditionalOrders>> getGroupedData() {
    if (cachedGrouped != null && lastGroupType == selectedGroup) {
      return cachedGrouped!;
    }

    final Map<String, List<AdditionalOrders>> map = {};

    for (var item in widget.item) {
      String key;

      if (selectedGroup == GroupType.courier) {
        String courier =
        (item.additionalOrderDetails?.courierName ?? '').trim();

        if (courier.isEmpty || courier.toLowerCase() == 'null') {
          courier = 'Unassigned';
        }

        key = courier;
      } else {
        final packed = item.additionalOrderDetails?.pickupScheduledDate ?? '';

        if (packed.isEmpty || packed == "null") {
          key = "No Packed Date";
        } else {
          final date = DateTime.tryParse(packed);
          key = date != null
              ? "${date.day}/${date.month}/${date.year}"
              : "Invalid Date";
        }
      }

      map.putIfAbsent(key, () => []).add(item);
    }

    cachedGrouped = map;
    lastGroupType = selectedGroup;

    return map;
  }

  /// 🔥 FLATTEN (NO LAG)
  List<dynamic> buildFlatList(
      Map<String, List<AdditionalOrders>> groupedData) {
    final List<dynamic> flatList = [];

    groupedData.forEach((key, list) {
      flatList.add({"type": "header", "key": key, "list": list});

      for (var item in list) {
        flatList.add({"type": "item", "data": item});
      }

      flatList.add({"type": "divider"});
    });

    return flatList;
  }

  @override
  void initState() {
    super.initState();

    for (var item in widget.item) {
      String courier =
      (item.additionalOrderDetails?.courierName ?? '').trim();

      if (courier.isEmpty || courier.toLowerCase() == 'null') {
        courier = 'Unassigned';
      }

      final status = getDropdownStatus(item.additionalOrderDetails?.status);

      uniqueCouriers.add(courier);
      uniqueStatus.add(status);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider =
      Provider.of<SearchFilterProvider<AdditionalOrders>>(context,
          listen: false);

      provider.setCourierNames(uniqueCouriers);
      provider.setStatusNames(uniqueStatus);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider =
    Provider.of<SearchFilterProvider<AdditionalOrders>>(context);

    final filteredCourier = provider.selectedCourier;
    final filterStatus = provider.selectedStatus;
    final searchText = provider.searchText.toLowerCase();

    final grouped = widget.isPacked ? getGroupedData() : getGroupedData();

    final Map<String, List<AdditionalOrders>> filteredData = {};

    grouped.forEach((groupKey, list) {
      if (selectedGroup == GroupType.courier &&
          filteredCourier != "All Couriers" &&
          groupKey != filteredCourier) return;

      final filteredList = list.where((order) {
        final status =
        getDropdownStatus(order.additionalOrderDetails?.status);

        if (filterStatus != "All Status" && status != filterStatus) {
          return false;
        }

        return true;
      }).toList();

      if (filteredList.isNotEmpty) {
        filteredData[groupKey] = filteredList;
      }
    });

    final flatList = buildFlatList(filteredData);

    final searchResults = widget.item.where((e) {
      return (e.name ?? '').toLowerCase().contains(searchText);
    }).toList();

    return Column(
      children: [
        SearchFilterBar<AdditionalOrders>(
          provider: provider,
          showStatusFilter: widget.isDeliveredAndCancelled ? false : true,
          child: widget.isPacked
              ? GroupToggleWidget(
            selectedGroup: selectedGroup,
            onChanged: (index) {
              setState(() {
                selectedGroup =
                index == 0 ? GroupType.courier : GroupType.date;
                cachedGrouped = null;
              });
            },
          )
              : null,
        ),
        Expanded(
          child: widget.item.isEmpty
              ? const NoData()
              : searchText.isNotEmpty
                  ? ListView.builder(
                      padding:
                          EdgeInsets.symmetric(horizontal: 1.w, vertical: 1.h),
                      itemCount: searchResults.length,
                      itemBuilder: (context, i) =>
                          _buildMainView(searchResults[i], isSearch: true),
                    )
                  : ListView.builder(
                      itemCount: flatList.length,
                      itemBuilder: (context, index) {
                        final item = flatList[index];

                        /// 🔹 HEADER
                        if (item["type"] == "header") {
                          final key = item["key"];
                          final list = item["list"];

                          /// 🔥 FIXED TYPE SAFE
                          final ids = list
                              .map((e) => int.tryParse(
                              e.additionalOrderDetails?.shippingId ?? ''))
                              .where((id) => id != null)
                              .cast<int>()
                              .toList();

                          return SizedBox(
                            width: double.infinity,
                            child: DateCountSummaryRow(
                              date: selectedGroup == GroupType.courier
                                  ? key.toUpperCase()
                                  : key,
                              count: list.length,
                              child: LocationLabelsButtons(
                                shipmentIds: ids,
                                showAllLabels: true,
                                orderId: key,
                                courier: key,
                                from: 'additional',
                                tabIndex: widget.tapIndex.toString(),
                              ),
                            ),
                          );
                        }

                        /// ITEM
                        if (item["type"] == "item") {
                          return SizedBox(
                            width: double.infinity,
                            child: _buildMainView(item["data"]),
                          );
                        }

                        /// DIVIDER
                        if (item["type"] == "divider") {
                          return Column(
                            children: [
                              const CustomGroupDivider(isLastInGroup: true),
                              SizedBox(height: 1.h),
                            ],
                          );
                        }

                        return const SizedBox.shrink();
                      },
                    ),
          // ListView(
          //             children: filteredData.entries.map((entry) {
          //               final ids = entry.value
          //                   .map((e) => e.additionalOrderDetails?.shippingId)
          //                   .where(
          //                       (id) => id != null && id.toString().isNotEmpty)
          //                   .map((id) => int.parse(id.toString()))
          //                   .toList();
          //
          //               return Column(
          //                 crossAxisAlignment: CrossAxisAlignment.start,
          //                 children: [
          //                   DateCountSummaryRow(
          //                     date: entry.key.toUpperCase(),
          //                     count: entry.value.length,
          //                     child: LocationLabelsButtons(
          //                       shipmentIds: ids,
          //                       showAllLabels: true,
          //                       orderId: entry.key,
          //                       courier: entry.key,
          //                       from: 'additional',
          //                       tabIndex: widget.tapIndex.toString(),
          //                     ),
          //                   ),
          //                   ...entry.value.map((e) => _buildMainView(e)),
          //                   const CustomGroupDivider(isLastInGroup: true),
          //                   SizedBox(height: 1.h),
          //                 ],
          //               );
          //             }).toList(),
          //           ),
        ),
      ],
    );
  }

  Widget _buildMainView(AdditionalOrders data, {bool isSearch = false}) {
    final order = data.additionalOrderDetails;

    return GestureDetector(
      onTap: () {
        final provider = context.read<AdditionalOrdersProvider>();
        provider.setSelectedOrder(data);

        final uri = Uri(
          path: '/additional_details',
          queryParameters: {
            'tapIndex': widget.tapIndex,
          },
        );

        NavigationHelper.goReplace(context, uri.toString());
        // final uri = Uri(
        //   path: '/additional_details',
        //   queryParameters: {
        //     "tapIndex": widget.tapIndex,
        //   },
        // );
        // NavigationHelper.goReplace(
        //   context,
        //   uri.toString(),
        //   extra: {
        //     "item": data,
        //     "isPacked": widget.isPacked,
        //     "isNotPending": widget.isNotPending,
        //   },
        // );
        // Navigator.push(
        //   context,
        //   MaterialPageRoute(
        //     builder: (_) => OrderDetailsScreen(
        //       item: data,
        //       isPacked: widget.isPacked,
        //       isNotPending: widget.isNotPending,
        //     ),
        //   ),
        // );
      },
      child: Card(
        color: gWhiteColor,
        elevation: 1,
        shadowColor: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
        margin: EdgeInsets.only(left: 1.5.w, right: 1.5.h, bottom: 1.5.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: BorderSide(
            color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
            width: 1,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 1.5.w, vertical: 2.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(data.name ?? "", style: AllListText().headingText()),
                    Text("${data.city ?? ''}, ${data.state ?? ''}.",
                        style: AllListText().subHeadingText()),
                    Text(order?.status ?? '', style: AllListText().otherText()),
                    AwbCopyRow(awb: order?.awbCode),
                    SizedBox(height: 0.5.h),
                    if (widget.isDeliveredAndCancelled)
                      OrderTimeline(
                        createdAt: data.updatedAt,
                        approvedDate: "",
                        packedDate: "",
                        dispatchedDate: "",
                      ),
                    if (widget.isPacked)
                      OrderTimeline(
                        createdAt: data.createdAt,
                        approvedDate: "",
                        packedDate: order?.pickupScheduledDate,
                        dispatchedDate: "",
                      ),
                    if (widget.isDispatched)
                      OrderTimeline(
                        createdAt: data.createdAt,
                        approvedDate: "",
                        packedDate: "",
                        dispatchedDate: order?.etd,
                      ),
                    if (isSearch)
                      buildInfoRow("Courier Name : ", order?.courierName ?? ''),
                    if (data.notes != null &&
                        data.notes!.toLowerCase() != "null" &&
                        data.notes!.trim().isNotEmpty)
                      SelectableText(
                        data.notes!,
                        style: AllListText().subHeadingText(clr: Colors.orange),
                      ),
                  ],
                ),
              ),
              LocationLabelsButtons(
                shipmentIds: [int.tryParse(order?.shippingId ?? '') ?? 0],
                orderId: data.id.toString(),
                courier: order?.courierName,
                from: 'additional',
                showSingleLabel: true,
                showTrackIcon: true,
                awb: order?.awbCode,
                tabIndex: widget.tapIndex.toString(),
                onAwb: (widget.userDetails?.email ==
                        ShippingMemberStorage.adminEmail)
                    ? widget.isPacked
                        ? () {
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (_) => AwbPopup(
                                parentContext: context,
                                id: data.additionalOrderDetails?.id.toString(),
                                name: data.name ?? '',
                                type: "additional",
                              ),
                            );
                          }
                        : null
                    : null,
                onNotes: widget.isPacked
                    ? () {
                        showDialog(
                          context: context,
                          barrierDismissible: false,
                          builder: (_) => NotesPopup(
                            id: data.id.toString(),
                            name: data.name ?? '',
                            note: data.notes ?? '',
                            tabIndex: 1,
                            from: "additional",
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
}

// class PackedListItemsView extends StatefulWidget {
//   final List<AdditionalOrders> item;
//   final bool isPacked;
//   final bool isNotPending;
//   final bool isDispatched;
//   final bool isDeliveredAndCancelled;
//   const PackedListItemsView({
//     Key? key,
//     required this.item,
//     this.isPacked = false,
//     this.isDispatched = false,
//     this.isNotPending = false,
//     this.isDeliveredAndCancelled = false,
//   }) : super(key: key);
//
//   @override
//   State<PackedListItemsView> createState() => _PackedListItemsViewState();
// }
//
// class _PackedListItemsViewState extends State<PackedListItemsView> {
//   Map<String, List<AdditionalOrders>> groupedData = {};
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
//     for (var item in widget.item) {
//       if (item.additionalOrderDetails?.courierName?.isNotEmpty ?? false) {
//         String courierName = item.additionalOrderDetails?.courierName ?? '';
//         uniqueCouriers.add(courierName);
//         groupedData.putIfAbsent(courierName, () => []).add(item);
//       }
//     }
//
//     // Delay provider call until after widget is mounted
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       final provider = Provider.of<SearchFilterProvider<AdditionalOrders>>(
//           context,
//           listen: false);
//       provider.setCourierNames(uniqueCouriers);
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final searchProvider =
//         Provider.of<SearchFilterProvider<AdditionalOrders>>(context);
//     final filteredCourier = searchProvider.selectedCourier;
//
//     Map<String, List<AdditionalOrders>> filteredData = filteredCourier == "All"
//         ? groupedData
//         : {
//             filteredCourier: groupedData[filteredCourier] ?? [],
//           };
//
//     List<AdditionalOrders> searchResults = widget.item.where((item) {
//       final name = item.name?.toLowerCase() ?? '';
//       final searchText = searchProvider.searchText.toLowerCase();
//       return name.contains(searchText);
//     }).toList();
//
//     return Column(
//       children: [
//         SearchFilterBar<AdditionalOrders>(provider: searchProvider),
//         Expanded(
//           child: widget.item.isNotEmpty
//               ? searchProvider.searchText.isEmpty
//                   ? ListView(
//                       children: filteredData.entries.map((entry) {
//                         List<int> ids = entry.value
//                             .map((data) =>
//                                 data.additionalOrderDetails?.shippingId)
//                             .where(
//                                 (id) => id != null && id.toString().isNotEmpty)
//                             .map((id) => int.parse(id.toString()))
//                             .toList();
//                         return Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             // Display courier name as a section title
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
//   buildList(List pendingList) {
//     return ListView.builder(
//       scrollDirection: Axis.vertical,
//       padding: EdgeInsets.only(left: 1.w, right: 1.w, top: 1.h),
//       physics: const ScrollPhysics(),
//       shrinkWrap: true,
//       itemCount: pendingList.length,
//       itemBuilder: ((context, index) {
//         var data = pendingList[index];
//         return buildMainView(data, context, isSearch: true);
//       }),
//     );
//   }
//
//   buildMainView(dynamic data, BuildContext context, {bool isSearch = false}) {
//     return GestureDetector(
//       onTap: () {
//         Navigator.of(context).push(
//           MaterialPageRoute(
//             builder: (ct) => OrderDetailsScreen(
//               item: data,
//               isPacked: widget.isPacked,
//               isNotPending: widget.isNotPending,
//             ),
//           ),
//         );
//       },
//       child: Container(
//         decoration: const BoxDecoration(color: gWhiteColor),
//         child: Column(
//           children: [
//             Row(
//               crossAxisAlignment: CrossAxisAlignment.center,
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(8),
//                   decoration: BoxDecoration(
//                       color: gWhiteColor,
//                       shape: BoxShape.circle,
//                       border: Border.all(color: gGreyColor.withOpacity(0.5))),
//                   child: Icon(
//                     Icons.person,
//                     color: gGreyColor.withOpacity(0.5),
//                     size: 4.h,
//                   ),
//                 ),
//                 SizedBox(width: 2.w),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         data.name ?? "",
//                         style: AllListText().headingText(),
//                       ),
//                       Text(
//                         "${data.city ?? " "},${data.state ?? " "}.",
//                         style: AllListText().subHeadingText(),
//                       ),
//                       widget.isDeliveredAndCancelled
//                           ? Row(
//                               children: [
//                                 Text(
//                                   "Date : ",
//                                   style: AllListText().otherText(),
//                                 ),
//                                 Text(
//                                   "${DateFormat('dd MMM yyyy').format(DateTime.parse((data.updatedAt.toString()))).toString()}, ${DateFormat('hh : mm aa').format(DateTime.parse((data.updatedAt.toString()))).toString()}",
//                                   style: AllListText().subHeadingText(),
//                                 ),
//                               ],
//                             )
//                           : const SizedBox(),
//                       widget.isPacked
//                           ? Row(
//                               children: [
//                                 Text(
//                                   "PickUp Scheduled : ",
//                                   style: AllListText().otherText(),
//                                 ),
//                                 Text(
//                                   data.additionalOrderDetails
//                                               ?.pickupScheduledDate ==
//                                           "null"
//                                       ? "Courier not assigned"
//                                       : DateFormat('dd/MM/yyyy').format(
//                                           DateFormat("yyyy-MM-dd hh:mm:ss")
//                                               .parse(data.additionalOrderDetails
//                                                       ?.pickupScheduledDate ??
//                                                   '')),
//                                   style: AllListText().subHeadingText(),
//                                 ),
//                               ],
//                             )
//                           : const SizedBox(),
//                       widget.isDispatched
//                           ? Row(
//                               children: [
//                                 Text(
//                                   "Estimated Delivery : ",
//                                   style: AllListText().otherText(),
//                                 ),
//                                 Text(
//                                   data.additionalOrderDetails?.etd ?? '',
//                                   style: AllListText().subHeadingText(),
//                                 ),
//                               ],
//                             )
//                           : const SizedBox(),
//                     ],
//                   ),
//                 ),
//                 LocationLabelsButtons(
//                   shipmentIds: [
//                     int.tryParse(data.additionalOrderDetails?.shippingId) ?? 0
//                   ],
//                   orderId: data.id.toString(),
//                   courier: data.additionalOrderDetails?.courierName,
//                   showSingleLabel: true,
//                   showTrackIcon: true,
//                   awb: data.additionalOrderDetails.awbCode,
//                 ),
//               ],
//             ),
//             Divider(height: 5.h, color: gBlackColor.withAlpha(80)),
//           ],
//         ),
//       ),
//     );
//   }
// }
