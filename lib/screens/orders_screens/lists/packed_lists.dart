import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/controller/model/shipping_orders_model/order_lists_model.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../common_widget/list/awb_copy_row.dart';
import '../../../common_widget/list/group_divider.dart';
import '../../../common_widget/list/group_title_row.dart';
import '../../../common_widget/list/search_and_filter.dart';
import '../../../controller/providers/order_lists_provider.dart';
import '../../../controller/providers/search_filter_provider.dart';
import '../../../utils/app_config.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/constants.dart';
import '../../../utils/navigation_helper.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../widgets/custom_tag_icon.dart';
import '../../../widgets/customers_list_widgets.dart';
import '../../../widgets/location_labels_buttons.dart';
import '../../../widgets/no_data.dart';
import '../../../widgets/shipping_grid_view_data.dart';
import '../../custom_orders_temp/widgets/order_time_line.dart';

class PackedLists extends StatefulWidget {
  final String? tapIndex;
  final List<PendingList> packedList;
  final bool isPacked;

  const PackedLists({
    super.key,
    required this.packedList,
    this.isPacked = false,
    this.tapIndex,
  });

  @override
  State<PackedLists> createState() => _PackedListsState();
}

class _PackedListsState extends State<PackedLists> {
  final Map<String, List<PendingList>> groupedData = {};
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
      groupedData.putIfAbsent(courier, () => []).add(item);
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

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SearchFilterProvider<PendingList>>();

    final filteredData = provider.selectedCourier == "All Couriers"
        ? groupedData
        : {
            provider.selectedCourier:
                groupedData[provider.selectedCourier] ?? []
          };

    final searchResults = widget.packedList
        .where((e) => (e.patient?.user?.name ?? '')
            .toLowerCase()
            .contains(provider.searchText.toLowerCase()))
        .toList();

    if (widget.packedList.isEmpty) return const NoData();

    return Column(
      children: [
        SearchFilterBar<PendingList>(provider: provider),
        Expanded(
          child: provider.searchText.isNotEmpty
              ? ListView.builder(
                  itemCount: searchResults.length,
                  itemBuilder: (_, i) =>
                      _buildItem(searchResults[i], isSearch: true),
                )
              : ListView(
                  children:
                      filteredData.entries.map(_buildCourierGroup).toList(),
                ),
        ),
      ],
    );
  }

  Widget _buildCourierGroup(MapEntry<String, List<PendingList>> entry) {
    final shipmentIds = entry.value
        .map((e) => int.tryParse(e.orders?.first.shippingId ?? '') ?? 0)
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
            shipmentIds: shipmentIds,
            showAllLabels: true,
            orderId: entry.key,
            courier: entry.key,
            tabIndex: widget.tapIndex.toString(),
            from: 'shipping',
          ),
        ),
        ...entry.value.map(_buildItem),
        const CustomGroupDivider(isLastInGroup: true),
        SizedBox(height: 1.h),
      ],
    );
  }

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
