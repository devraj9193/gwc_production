import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/controller/model/shipping_orders_model/order_lists_model.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../common_widget/list/group_divider.dart';
import '../../../common_widget/list/search_and_filter.dart';
import '../../../controller/providers/order_lists_provider.dart';
import '../../../controller/providers/search_filter_provider.dart';
import '../../../utils/app_config.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/constants.dart';
import '../../../utils/navigation_helper.dart';
import '../../../widgets/customers_list_widgets.dart';
import '../../../widgets/location_labels_buttons.dart';
import '../../../widgets/no_data.dart';
import '../../../widgets/shipping_grid_view_data.dart';

class PackedLists extends StatefulWidget {
  final String? tapIndex;
  final List<PendingList> packedList;
  final bool isPacked;

  const PackedLists({
    Key? key,
    required this.packedList,
    this.isPacked = false,
    this.tapIndex,
  }) : super(key: key);

  @override
  State<PackedLists> createState() => _PackedListsState();
}

class _PackedListsState extends State<PackedLists> {
  final Map<String, List<PendingList>> groupedData = {};
  final Set<String> uniqueCouriers = {};

  @override
  void initState() {
    super.initState();
    print("Courier Name : ${widget.packedList}");
    groupData();
  }

  void groupData() {
    for (var item in widget.packedList) {
      print("Courier Name : ${item.patient?.user?.name}");

      if ((item.orders?.isNotEmpty ?? false)) {
        String courier = item.orders!.first.courierName ?? '';

        print("Courier Name : $courier");

        if (courier.isEmpty || courier.toLowerCase() == "null") {
          courier = "Courier Not Assigned";
        }

        uniqueCouriers.add(courier);
        groupedData.putIfAbsent(courier, () => []).add(item);
      } else {
        String courier = "Courier Not Assigned";
        uniqueCouriers.add(courier);
        groupedData.putIfAbsent(courier, () => []).add(item);
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<SearchFilterProvider<PendingList>>(context, listen: false)
          .setCourierNames(uniqueCouriers);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<SearchFilterProvider<PendingList>>(context);
    final filtered = provider.selectedCourier == "All Couriers"
        ? groupedData
        : {
            provider.selectedCourier:
                groupedData[provider.selectedCourier] ?? []
          };
    final searchResults = widget.packedList
        .where((e) => (e.patient?.user?.name?.toLowerCase() ?? '')
            .contains(provider.searchText.toLowerCase()))
        .toList();

    return widget.packedList.isEmpty
        ? const NoData()
        : Column(
            children: [
              SearchFilterBar<PendingList>(provider: provider),
              Expanded(
                child: provider.searchText.isNotEmpty
                    ? ListView.builder(
                        padding: EdgeInsets.all(1.w),
                        itemCount: searchResults.length,
                        itemBuilder: (_, i) =>
                            buildItem(searchResults[i], isSearch: true),
                      )
                    : ListView(
                        children: filtered.entries.map((entry) {
                          final ids = entry.value
                              .map((e) => (e.orders != null &&
                                      e.orders!.isNotEmpty)
                                  ? int.tryParse(
                                          e.orders!.first.shippingId ?? '') ??
                                      0
                                  : 0)
                              .toList();
                          return Padding(
                            padding: EdgeInsets.symmetric(vertical: 1.h),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding:
                                      EdgeInsets.symmetric(horizontal: 4.w),
                                  child: Row(
                                    children: [
                                      Text(entry.key.toUpperCase(),
                                          style: TextStyle(
                                              fontSize: fontSize13,
                                              fontFamily: fontBold,
                                              color: Colors.blue)),
                                      LocationLabelsButtons(
                                        shipmentIds: ids,
                                        showAllLabels: true,
                                        orderId: entry.key,
                                        tabIndex: widget.tapIndex.toString(),
                                        courier: entry.key,
                                        from: 'shipping',
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 1.h),
                                ...entry.value.asMap().entries.map((entryMap) {
                                  final index = entryMap.key;
                                  final item = entryMap.value;
                                  final isLast =
                                      index == entry.value.length - 1;
                                  return buildItem(item, isLastInGroup: isLast);
                                }).toList(),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
              ),
            ],
          );
  }

  Widget buildItem(PendingList data,
      {bool isSearch = false, bool isLastInGroup = false}) {
    final patient = data.patient;
    final user = patient?.user;
    final order = (data.orders != null && data.orders!.isNotEmpty)
        ? data.orders!.first
        : null;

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
        //       label: data.orders ?? [],
        //       userId: user?.id.toString() ?? "",
        //       patientId: patient?.id.toString(),
        //       userName: user?.name ?? "",
        //       address: patient?.address2 ?? "",
        //       city: patient?.city ?? '',
        //       state: patient?.state ?? '',
        //       country: patient?.country ?? '',
        //       pinCode: user?.pincode ?? '',
        //       status: data.orders?.first.status,
        //       addressNo: user?.address ?? "",
        //       finalDiagnosis: data.csDetails?.first.finalDiagnosis ?? '',
        //       notes: '',
        //       isManifestSubmitted: data.isManifestSubmitted,
        //       isPacked: widget.isPacked,
        //       isJain: data.isJain == "1",
        //       isPriority: data.userLabelId != "null",
        //     ),
        //   ),
        // );
      },
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(user?.name ?? '',
                              style: AllListText().headingText()),
                          if (data.isManifestSubmitted == "1") ...[
                            SizedBox(width: 1.w),
                            Icon(Icons.check_circle,
                                color: gPrimaryColor, size: 2.5.h),
                          ],
                          if (data.isRepeat == "1") isRepeatIcon(),
                        ],
                      ),
                      if (isSearch)
                        buildInfoRow(
                            "Courier Name : ", order?.courierName ?? ''),
                      buildInfoRow("Status : ", order?.status ?? ''),
                      Row(
                        children: [
                          Text("Awb Number: ",
                              style: AllListText().otherText()),
                          Text(
                            order?.awbCode ?? '',
                            style: AllListText().subHeadingText(),
                          ),
                          SizedBox(width: 0.5.w),
                          GestureDetector(
                            onTap: () {
                              Clipboard.setData(
                                  ClipboardData(text: order?.awbCode ?? ''));
                              AppConfig()
                                  .showSnackbar(context, "AWB Number Copied");
                            },
                            child: Icon(
                              Icons.copy_sharp,
                              size: 2.h,
                              color: gHintTextColor,
                            ),
                          ),
                        ],
                      ),
                      if ((order?.pickupScheduledDate ?? '').isNotEmpty)
                        buildInfoRow(
                          "Pickup Scheduled Date : ",
                          order?.pickupScheduledDate == "null"
                              ? "Courier not assigned"
                              : DateFormat('dd/MM/yyyy').format(
                                  DateFormat("yyyy-MM-dd hh:mm:ss")
                                      .parse(order?.pickupScheduledDate ?? '')),
                          isDate: true,
                        ),
                      if (data.isJain == "1") isJainTest(),
                      if (data.userLabelId != "null") isPriorityText(),
                    ],
                  ),
                ),
                LocationLabelsButtons(
                  shipmentIds: [int.tryParse(order?.shippingId ?? '') ?? 0],
                  orderId: data.id.toString(),
                  courier: order?.courierName ?? '',
                  showSingleLabel: true,
                  showTrackIcon: true,
                  tabIndex: widget.tapIndex.toString(),
                  awb: order?.awbCode,
                  from: 'shipping',
                ),
              ],
            ),
          ),
          CustomGroupDivider(isLastInGroup: isLastInGroup),
        ],
      ),
    );
  }
}

// class PackedLists extends StatefulWidget {
//   final String? tapIndex;
//   final List<Approved> packedList;
//   final bool isPacked;
//   const PackedLists(
//       {Key? key,
//       required this.packedList,
//       this.isPacked = false,
//       this.tapIndex})
//       : super(key: key);
//
//   @override
//   State<PackedLists> createState() => _PackedListsState();
// }
//
// class _PackedListsState extends State<PackedLists> {
//   Map<String, List<Approved>> groupedData = {};
//   Set<String> uniqueCouriers = {};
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
//       Provider.of<SearchFilterProvider<Approved>>(context, listen: false);
//       provider.setCourierNames(uniqueCouriers);
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final searchProvider = Provider.of<SearchFilterProvider<Approved>>(context);
//     final filteredCourier = searchProvider.selectedCourier;
//
//     Map<String, List<Approved>> filteredData = filteredCourier == "All"
//         ? groupedData
//         : {
//       filteredCourier: groupedData[filteredCourier] ?? [],
//     };
//
//     List<Approved> searchResults = widget.packedList.where((item) {
//       final name = item.patient?.user?.name?.toLowerCase() ?? '';
//       final searchText = searchProvider.searchText.toLowerCase();
//       return name.contains(searchText);
//     }).toList();
//
//     return Column(
//       children: [
//         SearchFilterBar<Approved>(provider: searchProvider),
//         Expanded(
//           child: widget.packedList.isEmpty
//               ? Center(
//                   child:
//                       Image.asset("assets/images/Group 5295.png", height: 40.h))
//               : searchProvider.searchText.isNotEmpty
//                   ? buildList(searchResults)
//                   : ListView(
//                       children: filteredData.entries.map((entry) {
//                         List<int> ids = entry.value
//                             .map((e) =>
//                         e.orders?[0].shippingId)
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
//                                 Text(entry.key.toUpperCase(),
//                                     style: TextStyle(
//                                         fontSize: fontSize13,
//                                         fontFamily: fontBold,
//                                         color: Colors.blue)),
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
//                               children: [
//                                 ...entry.value
//                                     .map((data) => buildMainView(data, context))
//                                     .toList(),
//                               ],
//                             ),
//                             SizedBox(height: 1.5.h),
//                           ],
//                         );
//                       }).toList(),
//                     ),
//         ),
//       ],
//     );
//   }
//
//   buildList(List packedList) {
//     return ListView.builder(
//       scrollDirection: Axis.vertical,
//       padding: EdgeInsets.only(left: 1.w,right: 1.w,top: 1.h),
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
//         Navigator.of(context).push(
//           MaterialPageRoute(
//             builder: (ct) => ShippingDetailsScreen(
//               isTracking: true,
//               label: data.orders,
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
