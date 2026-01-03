import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/screens/ship_rocket_order_list_screens/widget/weight_calculation_data.dart';
import 'package:gwc_shipping_web/utils/opacity_to_alpha.dart';
import 'package:gwc_shipping_web/widgets/no_data.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../common_widget/list/search_and_filter.dart';
import '../../../controller/providers/search_filter_provider.dart';
import '../../../controller/model/shiprocket_auth_model/ship_rocket_order_list_model.dart';
import '../../../utils/app_config.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/constants.dart';
import '../../../widgets/customers_list_widgets.dart';
import '../../../widgets/location_labels_buttons.dart';
import '../order_list_item_details.dart';

class PackedOrderListItemsView extends StatefulWidget {
  final String tapIndex;
  final List<OrderList> item;
  final bool isPacked, isDispatched, isDeliveredAndCancelled, isNotPending;

  const PackedOrderListItemsView({
    Key? key,
    required this.item,
    this.isPacked = false,
    this.isDispatched = false,
    this.isDeliveredAndCancelled = false,
    this.isNotPending = false,
    required this.tapIndex,
  }) : super(key: key);

  @override
  State<PackedOrderListItemsView> createState() =>
      _PackedOrderListItemsViewState();
}

class _PackedOrderListItemsViewState extends State<PackedOrderListItemsView> {
  final Map<String, List<OrderList>> groupedData = {};
  final Set<String> uniqueCouriers = {};
  final Map<String, bool> isLoadingMap = {"Amazon": false, "Other": false};
  List<int> amazonShipmentIds = [], otherShipmentIds = [];

  @override
  void initState() {
    super.initState();
    for (var order in widget.item) {
      final courier = order.shipments?.first.courier ?? '';
      if (courier.isNotEmpty) {
        uniqueCouriers.add(courier);
        groupedData.putIfAbsent(courier, () => []).add(order);
      } else {
        uniqueCouriers.add(courier);
        groupedData.putIfAbsent(courier, () => []).add(order);
      }
      final shipment = order.shipments?.first;
      final id = shipment?.id;
      if (id != null) {
        (courier.toLowerCase().contains("amazon")
                ? amazonShipmentIds
                : otherShipmentIds)
            .add(id);
      }
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<SearchFilterProvider<OrderList>>(context, listen: false)
          .setCourierNames(uniqueCouriers);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<SearchFilterProvider<OrderList>>(context);
    final searchText = provider.searchText.toLowerCase();
    final filteredCourier = provider.selectedCourier;
    final filteredData = filteredCourier == "All"
        ? groupedData
        : {filteredCourier: groupedData[filteredCourier] ?? []};

    final searchResults = widget.item
        .where((e) => (e.customerName ?? '').toLowerCase().contains(searchText))
        .toList();

    return Column(
      children: [
        SizedBox(height: 1.h),
        Row(children: [
          LocationLabelsButtons(
            shipmentIds: amazonShipmentIds,
            showAmazonLabel: true,
            tabIndex: widget.tapIndex.toString(),from: 'shipping',
          ),
          LocationLabelsButtons(
            shipmentIds: otherShipmentIds,from: 'shipping',
            showOtherLabel: true,
            tabIndex: widget.tapIndex.toString(),
          ),
        ]),
        SearchFilterBar<OrderList>(provider: provider),
        Expanded(
          child: widget.item.isEmpty
              ? const NoData()
              : searchText.isNotEmpty
                  ? ListView.builder(
                      padding:
                          EdgeInsets.symmetric(horizontal: 1.w, vertical: 2.h),
                      itemCount: searchResults.length,
                      itemBuilder: (_, i) =>
                          _buildMainView(searchResults[i], isSearch: true),
                    )
                  : ListView(
                      children: filteredData.entries.map((entry) {
                        final ids = entry.value
                            .map((e) => e.shipments?.first.id)
                            .whereType<int>()
                            .toList();

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              Text(entry.key.toUpperCase(),
                                  style: TextStyle(
                                      fontSize: fontSize13,
                                      fontFamily: fontBold,
                                      color: Colors.blue)),
                              LocationLabelsButtons(
                                  shipmentIds: ids,from: 'shipping',
                                  showAllLabels: true,
                                  orderId: entry.key,
                                  tabIndex: widget.tapIndex.toString(),
                                  courier: entry.key),
                            ]),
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

  Widget _buildMainView(OrderList data, {bool isSearch = false}) {
    final shipment = data.shipments?.first;
    final courier = shipment?.courier ?? '';
    final weight = shipment?.weight ?? '';
    final updatedAt =
        DateFormat("d MMM yyyy, hh:mm a").parse(data.updatedAt ?? '');
    final price = double.tryParse(data.total?.split('.').first ?? '0') ?? 0;
    final isMismatch = !subtotalMapping.containsKey(price);

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => OrderListItemDetails(
            item: data,
            isPacked: widget.isPacked,
            isNotPending: widget.isNotPending,
          ),
        ),
      ),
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
                      Row(children: [
                        Text(data.customerName ?? '',
                            style: AllListText().headingText()),
                        if (weight == '0' || weight.isEmpty)
                          _warningIcon(gSecondaryColor),
                        if (isMismatch) _warningIcon(Colors.orangeAccent),
                      ]),
                      Text(
                          "${data.customerCity ?? ''}, ${data.customerState ?? ''}.",
                          style: AllListText().subHeadingText()),
                      buildInfoRow("Status : ", data.status.toString()),
                      if (widget.isDeliveredAndCancelled)
                        buildInfoRow("Date : ", _formatDate(updatedAt)),
                      Row(
                        children: [
                          Text("Awb Number: ",
                              style: AllListText().otherText()),
                          Text(
                            data.shipments?.first.awb ?? '',
                            style: AllListText().subHeadingText(),
                          ),
                          SizedBox(width: 0.5.w),
                          GestureDetector(
                            onTap: () {
                              Clipboard.setData(ClipboardData(
                                  text: data.shipments?.first.awb ?? ''));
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
                      if (widget.isPacked &&
                          shipment?.pickupScheduledDate != null)
                        buildInfoRow("PickUp Scheduled : ",
                            _formatDateTime(shipment!.pickupScheduledDate!)),
                      if (widget.isDispatched && data.etdDate != null)
                        buildInfoRow(
                            "Estimated Delivery : ",
                            _formatDateTime(data.etdDate!,
                                inputFormat: "dd-MM-yyyy hh:mm:ss")),
                      if (isSearch) buildInfoRow("Courier Name : ", courier),
                    ],
                  ),
                ),
                LocationLabelsButtons(
                  shipmentIds: [shipment?.id ?? 0],
                  orderId: data.id.toString(),
                  courier: courier,
                  showSingleLabel: true,from: 'shipping',
                  tabIndex: widget.tapIndex.toString(),
                  showTrackIcon: true,
                  awb: shipment?.awb,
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

  Widget _warningIcon(Color color) => Padding(
        padding: EdgeInsets.only(left: 0.5.w, bottom: 0.5.h),
        child: Icon(Icons.error_sharp, color: color, size: 2.5.h),
      );

  String _formatDate(DateTime date) =>
      "${DateFormat('dd MMM yyyy').format(date)}, ${DateFormat('hh : mm aa').format(date)}";

  String _formatDateTime(String dateStr,
      {String inputFormat = "yyyy-MM-dd hh:mm:ss"}) {
    final dt = DateFormat(inputFormat).parse(dateStr);
    return _formatDate(dt);
  }
}

// class PackedOrderListItemsView extends StatefulWidget {
//   final List<OrderList> item;
//   final bool isPacked;
//   final bool isDispatched;
//   final bool isDeliveredAndCancelled;
//   final bool isNotPending;
//   const PackedOrderListItemsView({
//     Key? key,
//     required this.item,
//     this.isPacked = false,
//     this.isDispatched = false,
//     this.isDeliveredAndCancelled = false,
//     this.isNotPending = false,
//   }) : super(key: key);
//
//   @override
//   State<PackedOrderListItemsView> createState() =>
//       _PackedOrderListItemsViewState();
// }
//
// class _PackedOrderListItemsViewState extends State<PackedOrderListItemsView> {
//   List<int> amazonShipmentIds = [];
//   List<int> otherShipmentIds = [];
//
//   @override
//   void initState() {
//     super.initState();
//     groupPackedData();
//     filterShipmentIds(widget.item);
//     isLoadingMap["Amazon"] = false;
//     isLoadingMap["Other"] = false;
//   }
//
//   void filterShipmentIds(List<OrderList> orders) {
//     amazonShipmentIds.clear();
//     otherShipmentIds.clear();
//
//     for (var order in orders) {
//       if (order.shipments != null && order.shipments!.isNotEmpty) {
//         final shipment = order.shipments!.first;
//         final courierName = shipment.courier?.toLowerCase() ?? '';
//         final shipmentId = shipment.id;
//
//         if (shipmentId != null) {
//           if (courierName.contains("amazon")) {
//             amazonShipmentIds.add(shipmentId);
//             debugPrint("Amazon Ids : $amazonShipmentIds");
//           } else {
//             otherShipmentIds.add(shipmentId);
//             debugPrint("Other Ids : $otherShipmentIds");
//           }
//         }
//       }
//     }
//   }
//
//   Map<String, List<OrderList>> groupedData = {};
//   Set<String> uniqueCouriers = {};
//   Map<String, bool> isLoadingMap = {};
//
//
//   void groupPackedData() {
//     for (var item in widget.item) {
//       if (item.shipments?.first.courier?.isNotEmpty ?? false) {
//         String courierName = item.shipments?.first.courier ?? '';
//         uniqueCouriers.add(courierName);
//         groupedData.putIfAbsent(courierName, () => []).add(item);
//       }
//     }
//
//     // Delay provider call until after widget is mounted
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       final provider =
//       Provider.of<SearchFilterProvider<OrderList>>(context, listen: false);
//       provider.setCourierNames(uniqueCouriers);
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final searchProvider = Provider.of<SearchFilterProvider<OrderList>>(context);
//     final filteredCourier = searchProvider.selectedCourier;
//
//     Map<String, List<OrderList>> filteredData = filteredCourier == "All"
//         ? groupedData
//         : {
//       filteredCourier: groupedData[filteredCourier] ?? [],
//     };
//
//     List<OrderList> searchResults = widget.item.where((item) {
//       final name = item.customerName?.toLowerCase() ?? '';
//       final searchText = searchProvider.searchText.toLowerCase();
//       return name.contains(searchText);
//     }).toList();
//
//     return Column(
//       children: [
//         SizedBox(height: 1.h),
//         Row(
//           children: [
//             LocationLabelsButtons(
//               shipmentIds: amazonShipmentIds,
//               showAmazonLabel: true,
//             ),
//             LocationLabelsButtons(
//               shipmentIds: otherShipmentIds,
//               showOtherLabel: true,
//             ),
//           ],
//         ),
//         SearchFilterBar<OrderList>(provider: searchProvider),
//         Expanded(
//           child: widget.item.isNotEmpty
//               ? searchProvider.searchText.isEmpty
//                   ? ListView(
//                       children: filteredData.entries.map((entry) {
//                         List<int> ids = entry.value
//                             .map((data) =>
//                         data.shipments?.first.id)
//                             .where((id) =>
//                         id != null &&
//                             id.toString().isNotEmpty)
//                             .map((id) =>
//                             int.parse(id.toString()))
//                             .toList();
//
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
//       padding: EdgeInsets.only(left: 1.w,right: 1.w,top: 2.h),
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
//
//     DateFormat inputFormat = DateFormat("d MMM yyyy, hh:mm a");
//     DateTime dateTime = inputFormat.parse(data.updatedAt.toString());
//     double price = double.tryParse(data.total?.split('.').first ?? "0") ?? 0;
//     bool isMismatch = !subtotalMapping.containsKey(price);
//     return GestureDetector(
//       onTap: () {
//         Navigator.of(context).push(
//           MaterialPageRoute(
//             builder: (ct) => OrderListItemDetails(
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
//                       border: Border.all(color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.5)))),
//                   child: Icon(
//                     Icons.person,
//                     color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
//                     size: 4.h,
//                   ),
//                 ),
//                 SizedBox(width: 2.w),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         crossAxisAlignment: CrossAxisAlignment.center,
//                         children: [
//                           Text(
//                             data.customerName ?? "",
//                             style: AllListText().headingText(),
//                           ),
//                           (data.shipments?.first.weight == "0" ||
//                                   data.shipments!.first.weight!.isEmpty)
//                               ? Padding(
//                                   padding: EdgeInsets.only(
//                                       left: 0.5.w, bottom: 0.5.h),
//                                   child: Icon(
//                                     Icons.error_sharp,
//                                     color: gSecondaryColor,
//                                     size: 2.5.h,
//                                   ),
//                                 )
//                               : const SizedBox(),
//                           (isMismatch)
//                               ? Padding(
//                                   padding: EdgeInsets.only(
//                                       left: 0.5.w, bottom: 0.5.h),
//                                   child: Icon(
//                                     Icons.error_sharp,
//                                     color: Colors.orangeAccent,
//                                     size: 2.5.h,
//                                   ),
//                                 )
//                               : const SizedBox(),
//                         ],
//                       ),
//                       Text(
//                         "${data.customerCity ?? " "},${data.customerState ?? " "}.",
//                         style: AllListText().subHeadingText(),
//                       ),
//                       Row(
//                         children: [
//                           Text(
//                             "Status : ",
//                             style: AllListText().otherText(),
//                           ),
//                           Text(
//                             data.status ?? '',
//                             style: AllListText().subHeadingText(),
//                           ),
//                         ],
//                       ),
//                       widget.isDeliveredAndCancelled
//                           ? Row(
//                               children: [
//                                 Text(
//                                   "Date : ",
//                                   style: AllListText().otherText(),
//                                 ),
//                                 Text(
//                                   "${DateFormat('dd MMM yyyy').format(dateTime).toString()}, ${DateFormat('hh : mm aa').format(dateTime).toString()}",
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
//                                   "${DateFormat('dd MMM yyyy').format(DateTime.parse("${data.shipments?.first.pickupScheduledDate}")).toString()}, ${DateFormat('hh : mm aa').format(DateTime.parse("${data.shipments?.first.pickupScheduledDate}")).toString()}",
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
//                                   "${DateFormat('dd MMM yyyy').format(DateFormat("dd-MM-yyyy hh:mm:ss").parse("${data.etdDate}")).toString()}, ${DateFormat('hh : mm aa').format(DateFormat("dd-MM-yyyy hh:mm:ss").parse("${data.etdDate}")).toString()}",
//                                   style: AllListText().subHeadingText(),
//                                 ),
//                               ],
//                             )
//                           : const SizedBox(),
//                     ],
//                   ),
//                 ),
//
//                 LocationLabelsButtons(
//                   shipmentIds: [data.shipments?.first.id ?? 0],
//                   orderId: data.id.toString(),
//                   courier: data.shipments?.first.courier ?? '',
//                   showSingleLabel: true,
//                   showTrackIcon: true,
//                   awb: data.shipments?.first.awb,
//                 ),
//               ],
//             ),
//             Container(
//               height: 1,
//               margin: EdgeInsets.symmetric(vertical: 2.5.h),
//               color: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
