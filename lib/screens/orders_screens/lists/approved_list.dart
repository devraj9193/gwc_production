import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/controller/model/shipping_orders_model/order_lists_model.dart';
import 'package:gwc_shipping_web/utils/responsive_helper.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../common_widget/button/pack_action_row.dart';
import '../../../common_widget/list/group_divider.dart';
import '../../../common_widget/list/group_title_row.dart';
import '../../../common_widget/list/search_and_filter.dart';
import '../../../controller/model/login_model/login_model.dart';
import '../../../controller/providers/order_lists_provider.dart';
import '../../../controller/providers/search_filter_provider.dart';
import '../../../controller/providers/shipping_orders_provider.dart';
import '../../../utils/constants.dart';
import '../../../utils/dialog_helper.dart';
import '../../../utils/navigation_helper.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/shipping_member_storage.dart';
import '../../../widgets/custom_tag_icon.dart';
import '../../../widgets/no_data.dart';
import '../../custom_orders_temp/widgets/order_time_line.dart';
import '../../summary_screens/summary_screen.dart';
import '../common_screen/address_popup.dart';
import '../common_screen/packed_details_dialog.dart';

class ApprovedList extends StatefulWidget {
  final String? tapIndex;
  final UserDetails? userDetails;
  final List<PendingList> pendingList;

  const ApprovedList({
    Key? key,
    required this.pendingList,
    this.userDetails,
    this.tapIndex,
  }) : super(key: key);

  @override
  State<ApprovedList> createState() => _ApprovedListState();
}

class _ApprovedListState extends State<ApprovedList> {
  DateTime? getToBePackedDate(PendingList item) {
    final deliveryDateStr = item.patient?.shippingDeliveryDate;
    final updatedAtStr = item.patient?.updatedAt;

    if (deliveryDateStr == null || deliveryDateStr.isEmpty) return null;

    try {
      /// DELIVERY DATE
      final deliveryDate = DateFormat("dd/MM/yyyy").parse(deliveryDateStr);

      final etd = int.tryParse(item.patient?.estimatedDeliveryDays ?? '0') ?? 0;

      /// STEP 1 → BASE PACKED DATE
      DateTime packedDate = deliveryDate.subtract(Duration(days: etd));

      /// 🔥 NEW FIX:
      /// If updatedAt == packedDate → add +1 day
      if (updatedAtStr != null && updatedAtStr.isNotEmpty) {
        final updatedAt = DateTime.parse(updatedAtStr);

        final isSameDay = updatedAt.year == packedDate.year &&
            updatedAt.month == packedDate.month &&
            updatedAt.day == packedDate.day;

        if (isSameDay) {
          packedDate = packedDate.add(const Duration(days: 1));
        }
      }

      /// 🔥 SUNDAY FIX:
      /// If Sunday → move to Saturday
      if (packedDate.weekday == DateTime.sunday) {
        packedDate = packedDate.subtract(const Duration(days: 1));
      }

      return packedDate;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final searchProvider =
        Provider.of<SearchFilterProvider<PendingList>>(context);

    List<PendingList> filteredList = widget.pendingList.where((item) {
      final matchesSearch = item.patient?.user?.name
              ?.toLowerCase()
              .contains(searchProvider.searchText.toLowerCase()) ??
          false;

      final packedDate = getToBePackedDate(item);

      final matchesDate = searchProvider.selectedDate == null
          ? true
          : packedDate != null &&
              DateFormat('dd/MM/yyyy').format(packedDate) ==
                  DateFormat('dd/MM/yyyy').format(searchProvider.selectedDate!);

      return matchesSearch && matchesDate;
    }).toList();

    // ---------- SORT ----------
    filteredList.sort((a, b) {
      final dateA = a.patient?.shippingDeliveryDate;
      final dateB = b.patient?.shippingDeliveryDate;

      if (dateA == null || dateA.isEmpty) return 1;
      if (dateB == null || dateB.isEmpty) return -1;

      return DateFormat("dd/MM/yyyy")
          .parse(dateA)
          .compareTo(DateFormat("dd/MM/yyyy").parse(dateB));
    });

    return Column(
      children: [
        SearchFilterBar<PendingList>(
          provider: searchProvider,
          isPending: true,
          isOnSummary: () {
            NavigationHelper.push(context, const SummaryScreen());
          },
        ),
        Expanded(
          child: SingleChildScrollView(
            child: filteredList.isNotEmpty
                ? buildGroupedList(filteredList)
                : const NoData(),
          ),
        ),
      ],
    );
  }

  Widget buildGroupedList(List<PendingList> list) {
    // ================= PRIORITY CHECK =================
    final priorityItems = list.where((item) {
      return item.userLabelId != null &&
          item.userLabelId!.isNotEmpty &&
          item.userLabelId != "null";
    }).toList();

    // ================= NON PRIORITY ITEMS =================
    final normalItems = list.where((item) {
      return item.userLabelId == null ||
          item.userLabelId!.isEmpty ||
          item.userLabelId == "null";
    }).toList();

    // ================= DATE GROUPING =================
    Map<String, List<PendingList>> groupByPackedDate(List<PendingList> items) {
      final Map<String, List<PendingList>> grouped = {};

      for (var item in items) {
        final packedDate = getToBePackedDate(item);

        if (packedDate == null) continue;

        final dateKey = DateFormat("dd MMM yyyy").format(packedDate);

        grouped.putIfAbsent(dateKey, () => []).add(item);
      }

      return grouped;
    }

    // IMPORTANT:
    // Only normal users are grouped by date.
    // Priority users are shown separately at the top.
    final grouped = groupByPackedDate(normalItems);

    // ================= SORT DATE GROUPS =================
    final sortedEntries = grouped.entries.toList()
      ..sort((a, b) {
        final d1 = DateFormat("dd MMM yyyy").parse(a.key);
        final d2 = DateFormat("dd MMM yyyy").parse(b.key);

        return d1.compareTo(d2);
      });

    return ListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        // =================================================
        // PRIORITY GROUP
        // =================================================
        if (priorityItems.isNotEmpty) ...[
          DateCountSummaryRow(
            date: "Priority",
            count: priorityItems.length,
          ),
          ListView.builder(
            itemCount: priorityItems.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              return buildMainView(
                priorityItems[index],
                isLastInGroup: index == priorityItems.length - 1,
              );
            },
          ),
          const CustomGroupDivider(
            isLastInGroup: true,
          ),
          SizedBox(height: 1.h),
        ],

        // =================================================
        // NORMAL DATE GROUPS
        // =================================================
        ...sortedEntries.map((entry) {
          final date = entry.key;
          final items = entry.value;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DateCountSummaryRow(
                date: date,
                count: items.length,
              ),
              ListView.builder(
                itemCount: items.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) {
                  return buildMainView(
                    items[index],
                    isLastInGroup: index == items.length - 1,
                  );
                },
              ),
              const CustomGroupDivider(isLastInGroup: true),
              SizedBox(height: 1.h),
            ],
          );
        }).toList(),
      ],
    );
  }

  Widget buildMainView(PendingList data, {bool isLastInGroup = false}) {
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
        shadowColor: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
        margin: EdgeInsets.only(
            left: isDesktop ? 1.5.w : 3.w,
            right: isDesktop ? 1.5.w : 3.w,
            bottom: 1.5.h),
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
                        SelectableText(
                          data.patient?.user?.name ?? '',
                          style: TextStyle(
                            fontSize: fontSize13,
                            color: gBlackColor,
                            fontFamily: fontMedium,
                          ),
                        ),
                        if (data.isJain == "1") ...[
                          SizedBox(width: 0.5.w),
                          const CustomerTagIcon(
                            icon: Icons.eco_outlined,
                            tooltip: "Jain Customer",
                          ),
                        ],
                        if (data.userLabelId != "null") ...[
                          SizedBox(width: 0.5.w),
                          const CustomerTagIcon(
                            icon: Icons.priority_high,
                            tooltip: "Priority",
                          ),
                        ],
                      ],
                    ),
                    SelectableText(
                      "${data.patient?.city ?? ''}, ${data.patient?.state ?? ''}",
                      style: TextStyle(
                        fontSize: fontSize12,
                        color: gBlackColor,
                        fontFamily: fontBook,
                      ),
                    ),
                    SizedBox(height: 0.4.h),
                    OrderTimeline(
                      createdAt: data.patient?.updatedAt,
                      shippingDeliveryDate: data.patient?.shippingDeliveryDate,
                      approvedDate: "",
                      packedDate: "",
                      dispatchedDate: "",
                      isPendingList: true,
                    ),
                  ],
                ),
              ),
              buildCell(data),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildCell(PendingList data) {
    final provider = Provider.of<ShippingOrdersProvider>(context);

    return PackActionsRow(
      isPacking:
          provider.isPacking && provider.packingItemId == data.id.toString(),
      isCourier: true,
      pinCode: data.patient?.user?.pincode ?? '',
      weight: provider.weightController.text,
      onAddress:
          (widget.userDetails?.email == ShippingMemberStorage.debugAdminEmail)
              ? () {
                  DialogHelper.showCommonDialog(
                    context: context,
                    title: data.patient?.user?.name ?? '',
                    content: AddressPopup(pending: data),
                  );
                }
              : null,
      onPack: provider.isPacking
          ? () {}
          : () async {
              provider.packOrder(
                context: context,
                id: data.id.toString(),
                status: "packed",
                reason: "",
                userId: data.patient?.user?.id.toString() ?? '',
                pinCode: data.patient?.user?.pincode ?? '',
                weight: double.parse(provider.weightController.text),
                length: provider.lengthController.text,
                breadth: provider.breadthController.text,
                height: provider.heightController.text,
              );
            },
      onEditAndPack: () async {
        buildPackedDetails(
          data.patient?.user?.id.toString() ?? '',
          data.patient?.user?.pincode ?? '',
          data.id.toString(),
        );
      },
    );
  }

  // ================= PACK DIALOG =================
  void buildPackedDetails(String userId, String pinCode, String id) {
    showDialog(
      context: context,
      builder: (_) {
        return Consumer<ShippingOrdersProvider>(
          builder: (_, provider, __) => PackedDetailsDialog(
            id: id,
            pinCode: pinCode,
            weightController: provider.weightController,
            lengthController: provider.lengthController,
            breadthController: provider.breadthController,
            heightController: provider.heightController,
            isPacking: provider.isPacking,
            onSubmit: () {
              provider.packOrder(
                context: context,
                id: id,
                status: "packed",
                reason: "",
                userId: userId,
                pinCode: pinCode,
                weight: double.parse(provider.weightController.text),
                length: provider.lengthController.text,
                breadth: provider.breadthController.text,
                height: provider.heightController.text,
                isDialog: true,
              );
            },
          ),
        );
      },
    );
  }
}
