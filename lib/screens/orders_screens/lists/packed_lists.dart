import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/common_widget/awb_popup/awb_popup.dart';
import 'package:gwc_shipping_web/controller/model/shipping_orders_model/order_lists_model.dart';
import 'package:gwc_shipping_web/widgets/common_divider.dart';
import 'package:intl/intl.dart';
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
import '../../custom_orders_temp/widgets/order_time_line.dart';
import '../common_screen/address_popup.dart';

class PackedLists extends StatefulWidget {
  final String? tapIndex;
  final List<PendingList> packedList;
  final UserDetails? userDetails;

  final bool isPacked;
  final bool isReadyToDispatch;
  final bool hideButtons;
  const PackedLists({
    super.key,
    required this.packedList,
    this.isPacked = false,
    this.userDetails,
    this.tapIndex,
    this.isReadyToDispatch = false,
    this.hideButtons = false,
  });

  @override
  State<PackedLists> createState() => _PackedListsState();
}

class _PackedListsState extends State<PackedLists> {
  final Set<String> uniqueCouriers = {};

  @override
  void initState() {
    super.initState();
    _groupData();
  }

  void _groupData() {
    for (final item in widget.packedList) {
      final courier = _getCourierName(item);
      uniqueCouriers.add(courier);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context
          .read<SearchFilterProvider<PendingList>>()
          .setCourierNames(uniqueCouriers);
    });
  }

  String _getCourierName(PendingList item) {
    if (item.orders == null || item.orders!.isEmpty) {
      return "Courier Not Assigned";
    }

    final name = item.orders!.first.courierName;

    return (name == null || name.isEmpty || name == "null")
        ? "Courier Not Assigned"
        : name;
  }

  Map<String, Map<String, List<PendingList>>> getGroupedDataFromList(
      List<PendingList> list) {
    final Map<String, Map<String, List<PendingList>>> grouped = {};

    for (var item in list) {
      final packed = item.orders?.isNotEmpty == true
          ? item.orders!.first.pickupScheduledDate
          : null;

      String dateKey;
      if (packed == null || packed.isEmpty || packed == "null") {
        dateKey = "No Packed Date";
      } else {
        final date = DateTime.tryParse(packed);
        dateKey = date != null
            ? DateFormat("dd MMM yyyy").format(date)
            : "Invalid Date";
      }

      final courier = _getCourierName(item);

      grouped.putIfAbsent(dateKey, () => {});
      grouped[dateKey]!.putIfAbsent(courier, () => []);
      grouped[dateKey]![courier]!.add(item);
    }

    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SearchFilterProvider<PendingList>>();
    final searchText = provider.searchText.toLowerCase();
    final selectedCourier = provider.selectedCourier;

    final filteredList = widget.packedList.where((item) {
      if (selectedCourier == "All Couriers") return true;

      final courier = _getCourierName(item);
      return courier == selectedCourier;
    }).toList();

    final groupedData = getGroupedDataFromList(filteredList);

    final searchResults = widget.packedList
        .where((e) =>
            (e.patient?.user?.name ?? '').toLowerCase().contains(searchText))
        .toList();

    if (widget.packedList.isEmpty) return const NoData();

    final sortedEntries = groupedData.entries.toList()
      ..sort((a, b) => b.key.compareTo(a.key));

    return Column(
      children: [
        SearchFilterBar<PendingList>(provider: provider),
        Expanded(
          child: searchText.isNotEmpty
              ? ListView.builder(
                  itemCount: searchResults.length,
                  itemBuilder: (_, i) =>
                      _buildItem(searchResults[i], isSearch: true),
                )
              : ListView(
                  children: sortedEntries.map((dateEntry) {
                    final date = dateEntry.key;
                    final courierMap = dateEntry.value;

                    final totalCount = courierMap.values
                        .fold<int>(0, (sum, list) => sum + list.length);

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// 📅 DATE HEADER (NO EXTRA PADDING)
                        DateCountSummaryRow(
                          date: date,
                          count: totalCount,
                          textColor: gSecondaryColor,
                          textSize: fontSize14,
                          textFamily: fontBold,
                        ),

                        /// 🚚 COURIERS
                        ...courierMap.entries
                            .toList()
                            .asMap()
                            .entries
                            .map((entry) {
                          final courierEntry = entry.value;

                          final courier = courierEntry.key;
                          final list = courierEntry.value;

                          final ids = list
                              .map((e) {
                                final orders = e.orders;

                                if (orders == null || orders.isEmpty)
                                  return null;

                                final rawId = orders.first.shippingId;

                                if (rawId == null ||
                                    rawId == "null" ||
                                    rawId.trim().isEmpty) {
                                  return null;
                                }

                                return int.tryParse(rawId);
                              })
                              .whereType<int>() // 🔥 better than where + cast
                              .toList();

                          return Container(
                            margin: EdgeInsets.only(
                                bottom: 2.h, left: 2.w, right: 2.w),
                            padding: EdgeInsets.symmetric(
                                vertical: 2.h, horizontal: 0.w),
                            decoration: BoxDecoration(
                              color: gWhiteColor,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.grey.shade300),
                              boxShadow: [
                                BoxShadow(
                                  color: gBlackColor
                                      .withAlpha(AlphaHelper.fromOpacity(0.04)),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                /// 🚚 COURIER NAME
                                DateCountSummaryRow(
                                  date: courier,
                                  count: list.length,
                                  child: widget.hideButtons
                                      ? const SizedBox()
                                      : LocationLabelsButtons(
                                          shipmentIds: ids,
                                          showAllLabels: true,
                                          orderId: courier,
                                          courier: courier,
                                          tabIndex: widget.tapIndex.toString(),
                                          from: 'shipping',
                                        ),
                                ),

                                /// 📦 ITEMS
                                ...list.map((item) => _buildItem(item)),
                              ],
                            ),
                          );
                        }).toList(),
                        Padding(
                          padding: EdgeInsets.only(bottom: 1.h),
                          child: const CommonDivider(
                              color: gSecondaryColor, opacity: 0.5),
                        ),
                      ],
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }

  Widget _buildItem(PendingList data, {bool isSearch = false}) {
    final user = data.patient?.user;
    final order = data.orders?.isNotEmpty == true ? data.orders!.first : null;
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
      },
      child: Card(
        color: gWhiteColor,
        elevation: 1,
        margin: EdgeInsets.only(left: isDesktop ? 1.5.w : 3.w,
            right: isDesktop ? 1.5.w : 3.w,bottom: 1.5.h),
        shadowColor: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        SelectableText(
                          user?.name ?? '',
                          style: AllListText().headingText(),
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
                            child: Icon(Icons.check_circle,
                                color: gPrimaryColor, size: 2.5.h),
                          ),
                        if (data.isRepeat == "1") ...[
                          SizedBox(width: 0.3.w),
                          const CustomerTagIcon(
                            icon: Icons.repeat,
                            tooltip: "Repeat Customer",
                          ),
                        ],
                      ],
                    ),
                    if (isSearch) buildInfoRow("", order?.courierName ?? ''),
                    buildInfoRow("", order?.status ?? ''),
                    if (order?.awbCode != null &&
                        order?.awbCode != "null" &&
                        order!.awbCode!.trim().isNotEmpty)
                      AwbCopyRow(awb: order.awbCode),
                    SizedBox(height: 0.5.h),
                    OrderTimeline(
                      createdAt: "",
                      approvedDate: "",
                      packedDate: order?.pickupScheduledDate,
                      dispatchedDate: "",
                    ),
                  ],
                ),
              ),
              if (widget.hideButtons)
                const SizedBox()
              else
                LocationLabelsButtons(
                  onAddress: (widget.userDetails?.email ==
                          ShippingMemberStorage.debugAdminEmail)
                      ? () {
                          DialogHelper.showCommonDialog(
                            context: context,
                            title: "Address",
                            content: AddressPopup(pending: data),
                          );
                        }
                      : null,
                  onAwb: (ShippingMemberStorage.isAnitaUser)
                      ? widget.isReadyToDispatch
                          ? () {
                              showDialog(
                                context: context,
                                barrierDismissible: false,
                                builder: (_) => AwbPopup(
                                  parentContext: context,
                                  id: data.id.toString(),
                                  name: data.patient?.user?.name ?? '',
                                  type: "order",
                                  invalidUsers: true,
                                ),
                              );
                            }
                          : null
                      : null,
                  shipmentIds: [int.tryParse(order?.shippingId ?? '') ?? 0],
                  orderId: data.id.toString(),
                  onSingleLabel: () {
                    final uri = Uri(
                      path: '/all_orders_label',
                      queryParameters: {
                        'shipmentId': data.orders?.first.shippingId.toString(),
                        'title': user?.name.toString(),
                        "tabIndex": widget.tapIndex.toString(),
                        "from": 'program',
                      },
                    );

                    NavigationHelper.goReplace(context, uri.toString());
                  },
                  courier: order?.courierName ?? '',
                  awb: order?.awbCode,
                  showTrackIcon: true,
                  tabIndex: widget.tapIndex.toString(),
                  from: 'shipping',
                ),
            ],
          ),
        ),
      ),
    );
  }
}
