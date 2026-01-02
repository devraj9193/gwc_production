import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/utils/navigation_helper.dart';
import 'package:gwc_shipping_web/utils/opacity_to_alpha.dart';
import 'package:gwc_shipping_web/widgets/common_divider.dart';
import 'package:gwc_shipping_web/widgets/no_data.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../common_widget/button/pack_action_row.dart';
import '../../../common_widget/list/group_divider.dart';
import '../../../common_widget/list/search_and_filter.dart';
import '../../../controller/model/login_model/login_model.dart';
import '../../../controller/providers/custom_order_temp_providers.dart';
import '../../../controller/providers/search_filter_provider.dart';
import '../../../controller/model/custom_orders_temp_models/get_custom_orders_temp_model.dart';
import '../../../utils/app_config.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/constants.dart';
import '../../../utils/gwc_apis.dart';
import '../../../utils/shipping_member_storage.dart';
import '../../../widgets/common_dialog.dart';
import '../../../widgets/common_tooltip_widget.dart';
import '../../ship_rocket_order_list_screens/widget/weight_calculation_data.dart';
import '../../shipping_orders/common_screen/packed_details_dialog.dart';
import '../../summary_screens/custom_order_summary_screen.dart';
import '../../summary_screens/widgets/custom_order_count.dart';
import 'order_time_line.dart';
import 'previous_order_card.dart';

class PendingListView extends StatefulWidget {
  final List<CustomOrdersTempList> item;
  final UserDetails? userDetails;
  const PendingListView({
    Key? key,
    required this.item,
    this.userDetails,
  }) : super(key: key);

  @override
  State<PendingListView> createState() => _PendingListViewState();
}

class _PendingListViewState extends State<PendingListView> {
  String formatItemName(String? name) {
    if (name == null) return '-';

    const replacements = {
      "Acid Healer Combo 1kg":
          "500g Ash gourd Drink Mix + 500g Pomegranate Podi",
      "Gas, Bloat & Indigestion Combo 480g":
          "500g Cumin Podi Drink + 500g Kalonji Mix",
      "Constipation Healer Combo 1kg":
          "500g Dry Fruit blend + 500 g Flax seed podi",
    };

    String result = name;
    replacements.forEach((key, value) {
      result = result.replaceFirst(key, value);
    });

    return result;
  }

  @override
  Widget build(BuildContext context) {
    final searchProvider =
        Provider.of<SearchFilterProvider<CustomOrdersTempList>>(context);

    final isAdmin =
        widget.userDetails?.email == ShippingMemberStorage.adminEmail;

    List<CustomOrdersTempList> filteredList = widget.item.where((item) {
      final searchText = searchProvider.searchText.toLowerCase();

      final nameMatch = (item.name ?? '').toLowerCase().contains(searchText);

      final phoneMatch = isAdmin
          ? (item.phone ?? '').toLowerCase().contains(searchText)
          : false;

      final matchesSearch =
          searchText.isEmpty ? true : (nameMatch || phoneMatch);

      final matchesDate = searchProvider.selectedDate == null
          ? true
          : DateFormat('dd/MM/yyyy')
                  .format(DateTime.parse(item.createdAt ?? '')) ==
              DateFormat('dd/MM/yyyy').format(searchProvider.selectedDate!);

      return matchesSearch && matchesDate;
    }).toList();

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          SearchFilterBar<CustomOrdersTempList>(
            provider: searchProvider,
            isPending: true,
            isOnSummary: () {
              showDateRangeSummariesPopup(context, widget.item);
              // NavigationHelper.push(
              //     context, CustomOrderSummaryScreen(item: widget.item));
            },
          ),
          filteredList.isNotEmpty
              ? buildGroupedList(filteredList)
              : const NoData(),

          // filteredList.isNotEmpty ? buildList(filteredList) : const NoData(),
        ],
      ),
    );
  }

  Widget buildGroupedList(List<CustomOrdersTempList> list) {
    Map<String, List<CustomOrdersTempList>> groupByDate(
        List<CustomOrdersTempList> list) {
      final Map<String, List<CustomOrdersTempList>> grouped = {};

      for (var item in list) {
        if (item.createdAt == null) continue;

        DateTime? date = DateTime.tryParse(item.createdAt!);
        if (date == null) continue;

        String dateKey = DateFormat("dd MMM yyyy").format(date);

        if (!grouped.containsKey(dateKey)) {
          grouped[dateKey] = [];
        }

        grouped[dateKey]!.add(item);
      }

      return grouped;
    }

    final grouped = groupByDate(list);

    return ListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: grouped.entries.map((entry) {
        final date = entry.key;
        final items = entry.value;
        final count = items.length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(bottom: 1.h, left: 2.w),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    date,
                    style: TextStyle(
                      fontSize: fontSize14,
                      fontFamily: fontMedium,
                      color: Colors.blue,
                    ),
                  ),
                  SizedBox(width: 0.5.w),
                  count == 0
                      ? const SizedBox()
                      : Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: kNumberCircleRed,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            count.toString(),
                            style: TextStyle(
                              fontSize: fontSize09,
                              fontFamily: fontMedium,
                              color: gWhiteColor,
                            ),
                          ),
                        ),
                  InkWell(
                    onTap: () {
                      final itemCounts = buildItemCount(
                        entry.value.map((e) => e.itemName).toList(),
                      );
                      showItemSummariesPopup(context, itemCounts, date,count.toString());
                    },
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      margin: EdgeInsets.only(left: 0.5.w),
                      decoration: BoxDecoration(
                          color: gWhiteColor,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                              color: newLightGreyColor
                                  .withAlpha(AlphaHelper.fromOpacity(0.5)))),
                      child: CommonTooltipWidget(
                        message: "Summary",
                        iconColor: gSecondaryColor,
                        size: 2.5.h,
                        isIcon: true,
                        iconData: Icons.summarize_outlined,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // ITEMS UNDER THIS DATE
            ListView.builder(
              itemCount: items.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, index) {
                final isLastItem = index == items.length - 1;
                return buildMainView(items[index], isLastInGroup: isLastItem);
              },
            ),

            SizedBox(height: 1.h),
          ],
        );
      }).toList(),
    );
  }

  Widget buildMainView(CustomOrdersTempList data,
      {bool isLastInGroup = false}) {
    // final updatedDate = DateTime.tryParse(data.createdAt ?? '');

    final parsedPrice = double.tryParse(data.price ?? '0') ?? 0.0;
    final matched = subtotalMapping[parsedPrice];
    // final isCourier = matched != null;
    final weight = matched?['weight'] ?? 0;

    return GestureDetector(
      onTap: () {
        // Optional: Navigate to details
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
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              data.name ?? "",
                              style: AllListText().headingText(),
                            ),
                            SizedBox(width: 0.5.w),
                            if (data.previousOrders != null &&
                                data.previousOrders!.isNotEmpty)
                              Tooltip(
                                message: "Previous Orders",
                                child: GestureDetector(
                                  onTap: () {
                                    showPreviousOrdersPopup(
                                      context,
                                      orders: data.previousOrders!,
                                      title: data.name ?? '',
                                    );
                                  },
                                  child: Icon(
                                    Icons.history,
                                    size: 2.5.h,
                                    color: gSecondaryColor,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        Text(
                          formatItemName(data.itemName),
                          style: AllListText()
                              .subHeadingText(clr: gSecondaryColor),
                        ),
                        Text(
                          "${data.city ?? "-"}, ${data.state ?? "-"} - ${data.pincode}.",
                          style: AllListText().subHeadingText(),
                        ),
                        if (widget.userDetails?.email ==
                            ShippingMemberStorage.adminEmail)
                          Text(
                            data.phone ?? "-",
                            style: AllListText().subHeadingText(),
                          ),
                      ],
                    ),
                  ),
                  PackActionsRow(
                    isPacking: false,
                    isCourier: false,
                    pinCode: data.pincode ?? '',
                    weight: weight.toString(),
                    onPack: () => buildPackedDetails(data),
                  ),
                ],
              ),
              const CommonDivider(),
              OrderTimeline(
                createdAt: data.createdAt,
                approvedDate: data.approvedDate,
                packedDate: data.packedDate,
                dispatchedDate: data.dispatchedDate,
                isPendingList: true,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void showDateRangeSummariesPopup(
    BuildContext context,
    List<CustomOrdersTempList> item,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => CommonDialog(
        title: "Date Range Summary",
        content: CustomOrderSummaryScreen(item: item),
      ),
    );
  }

  void showItemSummariesPopup(
      BuildContext context,
      Map<String, int> itemCounts,
      String groupedDate,
      String count,
      ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => CommonDialog(
        title: groupedDate,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            /// 🔹 TOTAL COUNT (TOP)
            Center(
              child: Padding(
                padding: EdgeInsets.only(bottom: 1.5.h),
                child: Text(
                  "Total Orders : $count",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: fontMedium,
                    fontSize: fontSize14,
                    color: gBlackColor,
                  ),
                ),
              ),
            ),

            /// 🔹 TABLE
            SingleChildScrollView(
              child: Center(
                child: Container(
                  margin: EdgeInsets.only(bottom: 2.h),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Colors.grey.shade300,
                      width: 1,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: DataTable(
                      headingRowColor:
                      WidgetStateProperty.all(gBgColor),
                      headingTextStyle: TextStyle(
                        fontFamily: fontMedium,
                        fontSize: fontSize14,
                        color: gBlackColor,
                      ),
                      dataTextStyle: TextStyle(
                        fontFamily: fontBook,
                        fontSize: fontSize12,
                        color: gBlackColor,
                      ),
                      columns: const [
                        DataColumn(label: Text("Item Name")),
                        DataColumn(label: Text("Nos")),
                      ],
                      rows: itemCounts.entries.map((e) {
                        return DataRow(
                          cells: [
                            DataCell(Text(e.key)),
                            DataCell(Text(e.value.toString())),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void buildPackedDetails(CustomOrdersTempList data) {
    final provider =
        Provider.of<CustomOrderTempProviders>(context, listen: false);

    // ✅ Auto-fill fields based on subtotal (if mapped), or clear if not found
    provider.setFieldsBySubtotal(double.tryParse(data.price.toString()) ?? 0);
    showDialog(
      context: context,
      builder: (_) {
        return Consumer<CustomOrderTempProviders>(
          builder: (_, provider, __) => PackedDetailsDialog(
            id: data.id.toString(),
            pinCode: data.pincode ?? '',
            weightController: provider.weightController,
            lengthController: provider.lengthController,
            breadthController: provider.breadthController,
            heightController: provider.heightController,
            isPacking: provider.isCourierPacking,
            onSubmit: () {
              if (provider.weightController.text.isNotEmpty &&
                  provider.lengthController.text.isNotEmpty &&
                  provider.breadthController.text.isNotEmpty &&
                  provider.heightController.text.isNotEmpty) {
                provider.sendStatus(
                  context,
                  data.id.toString(),
                  data.pincode.toString(),
                  isDialog: true,
                );
              } else {
                GwcApi().showSnackBar(
                  context,
                  "Please enter all dimensions",
                  isError: true,
                );
              }
            },
          ),
        );
      },
    );
  }
}
