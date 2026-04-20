import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/common_widget/awb_popup/awb_popup.dart';
import 'package:gwc_shipping_web/controller/model/shipping_orders_model/order_lists_model.dart';
import 'package:provider/provider.dart';

import '../../../common_widget/list/awb_copy_row.dart';
import '../../../common_widget/list/group_divider.dart';
import '../../../common_widget/list/group_title_row.dart';
import '../../../common_widget/list/search_and_filter.dart';
import '../../../controller/model/login_model/login_model.dart';
import '../../../controller/providers/order_lists_provider.dart';
import '../../../controller/providers/search_filter_provider.dart';
import '../../../utils/constants.dart';
import '../../../utils/dialog_helper.dart';
import '../../../utils/navigation_helper.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/shipping_member_storage.dart';
import '../../../widgets/custom_tag_icon.dart';
import '../../../widgets/customers_list_widgets.dart';
import '../../../widgets/location_labels_buttons.dart';
import '../../../widgets/no_data.dart';
import '../../custom_orders_temp/widgets/group_toggle_widget.dart';
import '../../custom_orders_temp/widgets/order_time_line.dart';
import '../../custom_orders_temp/widgets/packed_list_view.dart';
import '../common_screen/address_popup.dart';

class PackedLists extends StatefulWidget {
  final String? tapIndex;
  final List<PendingList> packedList;
  final UserDetails? userDetails;

  final bool isPacked;
  final bool isReadyToDispatch;
  const PackedLists({
    super.key,
    required this.packedList,
    this.isPacked = false,
    this.userDetails,
    this.tapIndex,
    this.isReadyToDispatch = false,
  });

  @override
  State<PackedLists> createState() => _PackedListsState();
}

class _PackedListsState extends State<PackedLists> {
  GroupType selectedGroup = GroupType.courier;

  Map<String, List<PendingList>>? cachedGrouped;
  GroupType? lastGroupType;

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
    final name =
        item.orders?.isNotEmpty == true ? item.orders!.first.courierName : null;

    return (name == null || name.isEmpty || name == "null")
        ? "Courier Not Assigned"
        : name;
  }

  /// 🔥 GROUPING (Courier / Date)
  Map<String, List<PendingList>> getGroupedData() {
    if (cachedGrouped != null && lastGroupType == selectedGroup) {
      return cachedGrouped!;
    }

    final Map<String, List<PendingList>> map = {};

    for (var item in widget.packedList) {
      String key;

      if (selectedGroup == GroupType.courier) {
        key = _getCourierName(item);
      } else {
        final packed = item.orders?.isNotEmpty == true
            ? item.orders!.first.pickupScheduledDate
            : null;

        if (packed == null || packed.isEmpty || packed == "null") {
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

  /// 🔥 FLATTEN
  List<dynamic> buildFlatList(Map<String, List<PendingList>> groupedData) {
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
  Widget build(BuildContext context) {
    final provider = context.watch<SearchFilterProvider<PendingList>>();

    final searchText = provider.searchText.toLowerCase();
    final filteredCourier = provider.selectedCourier;

    final grouped = getGroupedData();

    final Map<String, List<PendingList>> filteredData = {};

    grouped.forEach((groupKey, list) {
      if (selectedGroup == GroupType.courier &&
          filteredCourier != "All Couriers" &&
          groupKey != filteredCourier) return;

      if (list.isNotEmpty) {
        filteredData[groupKey] = list;
      }
    });

    final flatList = buildFlatList(filteredData);

    final searchResults = widget.packedList
        .where((e) =>
            (e.patient?.user?.name ?? '').toLowerCase().contains(searchText))
        .toList();

    if (widget.packedList.isEmpty) return const NoData();

    return Column(
      children: [
        SearchFilterBar<PendingList>(
          provider: provider,
          child: GroupToggleWidget(
            selectedGroup: selectedGroup,
            onChanged: (index) {
              setState(() {
                selectedGroup = index == 0 ? GroupType.courier : GroupType.date;
                cachedGrouped = null;
              });
            },
          ),
        ),
        Expanded(
          child: searchText.isNotEmpty
              ? ListView.builder(
                  itemCount: searchResults.length,
                  itemBuilder: (_, i) =>
                      _buildItem(searchResults[i], isSearch: true),
                )
              : ListView.builder(
                  itemCount: flatList.length,
                  itemBuilder: (context, index) {
                    final item = flatList[index];

                    /// 🔹 HEADER
                    if (item["type"] == "header") {
                      final key = item["key"];
                      final list = item["list"];

                      final ids = list
                          .map((e) =>
                              int.tryParse(e.orders?.first.shippingId ?? ''))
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
                            tabIndex: widget.tapIndex.toString(),
                            from: 'shipping',
                          ),
                        ),
                      );
                    }

                    /// 🔹 ITEM
                    if (item["type"] == "item") {
                      return SizedBox(
                        width: double.infinity,
                        child: _buildItem(item["data"]),
                      );
                    }

                    /// 🔹 DIVIDER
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
        ),
      ],
    );
  }

  // Widget _buildCourierGroup(MapEntry<String, List<PendingList>> entry) {
  //   final shipmentIds = entry.value
  //       .map((e) => int.tryParse(e.orders?.first.shippingId ?? '') ?? 0)
  //       .toList();
  //
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       DateCountSummaryRow(
  //         date: entry.key == ''
  //             ? 'Courier Not Assigned'
  //             : entry.key.toUpperCase(),
  //         count: entry.value.length,
  //         child: LocationLabelsButtons(
  //           shipmentIds: shipmentIds,
  //           showAllLabels: true,
  //           orderId: entry.key,
  //           courier: entry.key,
  //           tabIndex: widget.tapIndex.toString(),
  //           from: 'shipping',
  //         ),
  //       ),
  //       ...entry.value.map(_buildItem),
  //       const CustomGroupDivider(isLastInGroup: true),
  //       SizedBox(height: 1.h),
  //     ],
  //   );
  // }

  Widget _buildItem(
    PendingList data, {
    bool isSearch = false,
  }) {
    final user = data.patient?.user;
    final order = data.orders?.isNotEmpty == true ? data.orders!.first : null;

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
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        SelectableText(
                          user?.name ?? '',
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
                            child: Icon(Icons.check_circle,
                                color: gPrimaryColor, size: 2.5.h),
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
                onAwb: (widget.userDetails?.email ==
                        ShippingMemberStorage.adminEmail)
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
                              ),
                            );
                          }
                        : null
                    : null,
                shipmentIds: [int.tryParse(order?.shippingId ?? '') ?? 0],
                orderId: data.id.toString(),
                courier: order?.courierName ?? '',
                awb: order?.awbCode,
                showSingleLabel: true,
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
