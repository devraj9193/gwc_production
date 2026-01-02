import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';
import '../../../common_widget/list/search_and_filter.dart';
import '../../../controller/providers/additional_orders_provider.dart';
import '../../../controller/providers/search_filter_provider.dart';
import '../../../controller/model/additional_order_models/get_additional_order_model.dart';
import '../../../utils/app_config.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/constants.dart';
import '../../../utils/navigation_helper.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../widgets/customers_list_widgets.dart';
import '../../../widgets/location_labels_buttons.dart';
import '../../../widgets/no_data.dart';
import '../order_detils_screen.dart';

class PackedListItemsView extends StatefulWidget {
  final String? tapIndex;
  final List<AdditionalOrders> item;
  final bool isPacked, isNotPending, isDispatched, isDeliveredAndCancelled;

  const PackedListItemsView({
    Key? key,
    required this.item,
    this.isPacked = false,
    this.isDispatched = false,
    this.isNotPending = false,
    this.isDeliveredAndCancelled = false, this.tapIndex,
  }) : super(key: key);

  @override
  State<PackedListItemsView> createState() => _PackedListItemsViewState();
}

class _PackedListItemsViewState extends State<PackedListItemsView> {
  final Map<String, List<AdditionalOrders>> groupedData = {};
  final Set<String> uniqueCouriers = {};

  @override
  void initState() {
    super.initState();
    for (var item in widget.item) {
      final courierName =
          item.additionalOrderDetails?.courierName ?? 'Unknown Courier';
      uniqueCouriers.add(courierName);
      groupedData.putIfAbsent(courierName, () => []).add(item);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<SearchFilterProvider<AdditionalOrders>>(context,
              listen: false)
          .setCourierNames(uniqueCouriers);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider =
        Provider.of<SearchFilterProvider<AdditionalOrders>>(context);
    final filteredCourier = provider.selectedCourier;
    final searchText = provider.searchText.toLowerCase();

    final filteredData = filteredCourier == "All"
        ? groupedData
        : {filteredCourier: groupedData[filteredCourier] ?? []};

    final searchResults = widget.item.where((e) {
      return (e.name ?? '').toLowerCase().contains(searchText);
    }).toList();

    return Column(
      children: [
        SearchFilterBar<AdditionalOrders>(provider: provider),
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
                  : ListView(
                      padding:
                          EdgeInsets.symmetric(horizontal: 1.w, vertical: 1.h),
                      children: filteredData.entries.map((entry) {
                        final ids = entry.value
                            .map((e) => e.additionalOrderDetails?.shippingId)
                            .where(
                                (id) => id != null && id.toString().isNotEmpty)
                            .map((id) => int.parse(id.toString()))
                            .toList();

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  entry.key == ''
                                      ? 'Courier Not Assigned'
                                      : entry.key.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: fontSize13,
                                    fontFamily: fontBold,
                                    color: Colors.blue,
                                  ),
                                ),
                                LocationLabelsButtons(
                                  shipmentIds: ids,
                                  showAllLabels: true,
                                  orderId: entry.key,
                                  courier: entry.key,
                                  tabIndex: widget.tapIndex.toString(),
                                ),
                              ],
                            ),
                            SizedBox(height: 1.h),
                            ...entry.value.map((e) => _buildMainView(e)),
                            SizedBox(height: 1.5.h),
                          ],
                        );
                      }).toList(),
                    ),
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
      child: Container(
        color: gWhiteColor,
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: gWhiteColor,
                    border: Border.all(
                        color:
                            gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.5))),
                  ),
                  child: Icon(Icons.person,
                      color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
                      size: 4.h),
                ),
                SizedBox(width: 2.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(data.name ?? "", style: AllListText().headingText()),
                      Text("${data.city ?? ''}, ${data.state ?? ''}.",
                          style: AllListText().subHeadingText()),
                      if (widget.isDeliveredAndCancelled)
                        buildInfoRow("Date : ", formatDateTime(data.updatedAt)),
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
                      if (widget.isPacked)
                        buildInfoRow("PickUp Scheduled : ",
                            formatPickup(order?.pickupScheduledDate)),
                      if (widget.isDispatched)
                        buildInfoRow("Estimated Delivery : ", order?.etd ?? ''),
                      if (isSearch)
                        buildInfoRow(
                            "Courier Name : ", order?.courierName ?? ''),
                    ],
                  ),
                ),
                LocationLabelsButtons(
                  shipmentIds: [int.tryParse(order?.shippingId ?? '') ?? 0],
                  orderId: data.id.toString(),
                  courier: order?.courierName,
                  showSingleLabel: true,
                  showTrackIcon: true,
                  awb: order?.awbCode,tabIndex: widget.tapIndex.toString(),
                ),
              ],
            ),
            Divider(
                height: 5.h,
                color: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.5))),
          ],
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
