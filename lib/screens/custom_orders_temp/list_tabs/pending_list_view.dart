import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../common_widget/awb_popup/awb_popup.dart';
import '../../../common_widget/button/pack_action_row.dart';
import '../../../common_widget/list/group_divider.dart';
import '../../../common_widget/list/group_title_row.dart';
import '../../../common_widget/list/search_and_filter.dart';
import '../../../controller/model/login_model/login_model.dart';
import '../../../controller/providers/custom_order_temp_providers.dart';
import '../../../controller/providers/search_filter_provider.dart';
import '../../../controller/model/custom_orders_temp_models/get_custom_orders_temp_model.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/common_utils.dart';
import '../../../utils/constants.dart';
import '../../../utils/gwc_apis.dart';
import '../../../utils/navigation_helper.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/responsive_helper.dart';
import '../../../utils/shipping_member_storage.dart';
import '../../../widgets/common_dialog.dart';
import '../../../widgets/common_divider.dart';
import '../../../widgets/common_tooltip_widget.dart';
import '../../../widgets/no_data.dart';
import '../../../widgets/widgets.dart';
import '../../orders_screens/common_screen/packed_details_dialog.dart';
import '../../summary_screens/custom_order_month_summary.dart';
import '../../summary_screens/custom_order_summary_screen.dart';
import '../../summary_screens/widgets/custom_order_count.dart';
import '../upload_package_photos/upload_package_photo.dart';
import '../widgets/notes_popup.dart';
import '../widgets/order_time_line.dart';
import '../widgets/previous_order_card.dart';
import '../widgets/update_pin_code_popup.dart';
import '../widgets/upload_pdf_popup.dart';
import '../widgets/weight_calculation_data.dart';

class PendingListView extends StatefulWidget {
  final List<CustomOrdersTempList> item;
  final UserDetails? userDetails;
  final bool isIncorrectUsers;
  final String tabIndex;
  final bool hideButtons;
  const PendingListView({
    Key? key,
    required this.item,
    this.userDetails,
    this.isIncorrectUsers = false,
    required this.tabIndex,
    this.hideButtons = false,
  }) : super(key: key);

  @override
  State<PendingListView> createState() => _PendingListViewState();
}

class _PendingListViewState extends State<PendingListView> {
  final showPrice = ShippingMemberStorage.isShowPriceUser;

  final Set<String> uniqueItemNames = {};

  @override
  void initState() {
    super.initState();

    final provider = Provider.of<SearchFilterProvider<CustomOrdersTempList>>(
        context,
        listen: false);

    final isAdmin = (ShippingMemberStorage.isAnitaUser);

    provider.searchFieldExtractor = (item) {
      // Incorrect Users: search by name, phone, and email
      if (widget.isIncorrectUsers) {
        return '${item.name ?? ''} '
            '${item.phone ?? ''} '
            '${item.email ?? ''}';
      }

      // Existing admin search behavior
      if (isAdmin) {
        return '${item.name ?? ''} ${item.phone ?? ''}';
      }

      // Other users: search by name only
      return item.name ?? '';
    };

    provider.updatedDateExtractor = (item) {
      final dateStr = item.approvedDate;

      if (dateStr == null || dateStr == "null" || dateStr.isEmpty) {
        return DateTime(1970);
      }

      return DateTime.tryParse(dateStr) ?? DateTime(1970);
    };

    /// ✅ FIX HERE (populate item names)
    for (var item in widget.item) {
      final name = ItemNameFormatter.format(item.itemName);

      if (name.isNotEmpty) {
        uniqueItemNames.add(name);
      }
    }

    /// ✅ extractor
    provider.itemNameExtractor =
        (item) => ItemNameFormatter.format(item.itemName);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      provider.setItemNames(uniqueItemNames);

      /// 🔥 FORCE UPDATE WITH CLEAN LIST
      final cleanList = removeDuplicates(widget.item);

      provider.setOriginalList(cleanList);
      provider.applyAllFilters();
    });
  }

  List<CustomOrdersTempList> removeDuplicates(List<CustomOrdersTempList> list) {
    final map = <String, CustomOrdersTempList>{};

    for (var item in list) {
      final id = item.id?.toString() ?? "";
      if (id.isNotEmpty) {
        map[id] = item;
      }
    }

    return map.values.toList();
  }

  @override
  Widget build(BuildContext context) {
    final searchProvider =
        Provider.of<SearchFilterProvider<CustomOrdersTempList>>(context);
    final responsive = ResponsiveHelper(context);

    return Column(
      children: [
        SearchFilterBar<CustomOrdersTempList>(
          provider: searchProvider,
          isPending: true,
          itemNameFilter: true,
          isOnSummary: () {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (_) => CommonDialog(
                title: "Date Range Summary",
                content: CustomOrderSummaryScreen(item: widget.item),
              ),
            );
          },
          isMonthSummary: () {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (_) => CommonDialog(
                title: "Month Wise Summary",
                width: responsive.isMobile ? double.maxFinite : 60,
                content: CustomOrderMonthSummary(item: widget.item),
              ),
            );
          },
        ),
        Expanded(
          child: Consumer<SearchFilterProvider<CustomOrdersTempList>>(
            builder: (_, provider, __) {
              if (widget.item.isEmpty) {
                return const NoData();
              }

              /// ⏳ Initial state (before filters applied)
              if (provider.filteredList.isEmpty &&
                  provider.originalList.isEmpty) {
                return Center(child: buildCircularIndicator());
              }

              /// 🔍 Filter applied but no results
              if (provider.filteredList.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.search_off,
                          size: 40, color: Colors.grey),
                      const SizedBox(height: 8),
                      const Text("No results found"),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () {
                          provider.clearFilters();
                        },
                        child: const Text("Clear Filters"),
                      )
                    ],
                  ),
                );
              }

              final cleanList = removeDuplicates(provider.filteredList);

              return buildGroupedList(cleanList);
            },
          ),
        ),
      ],
    );
  }

  Widget buildGroupedList(List<CustomOrdersTempList> list) {
    final Map<String, List<CustomOrdersTempList>> grouped = {};

    for (var item in list) {
      if (item.approvedDate == null || item.approvedDate == "null") {
        grouped.putIfAbsent("PENDING_APPROVAL", () => []).add(item);
        continue;
      }

      final date = DateTime.tryParse(item.approvedDate!);
      if (date == null) continue;

      final key = DateFormat("dd MMM yyyy").format(date);
      grouped.putIfAbsent(key, () => []).add(item);
    }

    final entries = grouped.entries.toList();

    return ListView.builder(
      itemCount: entries.length,
      itemBuilder: (context, i) {
        final entry = entries[i];

        final totalAmount = entry.value.fold<double>(
          0,
          (sum, order) =>
              sum + (double.tryParse(order.price?.toString() ?? "0") ?? 0),
        );

        final isPending = entry.key == "PENDING_APPROVAL";
        final title = isPending ? "Approval Pending" : entry.key;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DateCountSummaryRow(
              date: title,
              count: entry.value.length,
              totalAmount: showPrice ? totalAmount : 0,
              child: InkWell(
                onTap: () {
                  final itemCounts = buildItemCount(
                    entry.value.map((e) => e.itemName).toList(),
                  );
                  showItemSummariesPopup(
                    context,
                    itemCounts,
                    title,
                    entry.value.length.toString(),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(2),
                  margin: EdgeInsets.only(left: 0.5.w),
                  decoration: BoxDecoration(
                    color: gWhiteColor,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: newLightGreyColor
                          .withAlpha(AlphaHelper.fromOpacity(0.5)),
                    ),
                  ),
                  child: const CommonTooltipWidget(
                    message: "Summary",
                    isIcon: true,
                    iconData: Icons.summarize_outlined,
                    iconColor: gSecondaryColor,
                    size: 20,
                  ),
                ),
              ),
            ),
            ...entry.value.map((e) => buildMainView(e)).toList(),
            const CustomGroupDivider(isLastInGroup: true),
            SizedBox(height: 1.h),
          ],
        );
      },
    );
  }

  Widget buildMainView(CustomOrdersTempList data) {
    final isDesktop = ResponsiveHelper(context).isDesktop;

    final parsedPrice = double.tryParse(data.price ?? '0') ?? 0.0;
    final matched = subtotalMapping[parsedPrice];
    final weight = matched?['weight'] ?? 0;

    return Card(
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
        padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 1.5.w : 2.w, vertical: 1.5.h),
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
                          SelectableText(
                            data.name ?? "",
                            style: AllListText().headingText(),
                          ),

                          // 🔴 Missing mobile number warning
                          if (data.phone == null ||
                              data.phone!.trim().isEmpty ||
                              data.phone!.trim().toLowerCase() == "null") ...[
                            SizedBox(width: 0.5.w),
                            Tooltip(
                              message: "Mobile number is missing",
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  color:
                                      gSecondaryColor.withValues(alpha: 0.08),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.phone_disabled_outlined,
                                  color: Colors.red,
                                  size: 2.h,
                                ),
                              ),
                            ),
                          ],

                          if (data.isRepeat == "1") ...[
                            SizedBox(width: 0.5.w),
                            Tooltip(
                              message: "Previous Orders",
                              child: GestureDetector(
                                onTap: () {
                                  showPreviousOrdersPopup(
                                    context,
                                    title: data.name ?? '',
                                    phone: data.phone ?? '',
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
                        ],
                      ),
                      SelectableText(
                        ItemNameFormatter.format(data.itemName),
                        style:
                            AllListText().subHeadingText(clr: gSecondaryColor),
                      ),
                      SelectableText(
                        "${data.city ?? "-"}, ${data.state ?? "-"} - ${data.pincode}.",
                        style: AllListText().subHeadingText(),
                      ),
                      if (showPrice)
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: "Price : ",
                                style: AllListText().otherText().copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                              TextSpan(
                                text: "₹${data.price}",
                                style: AllListText().subHeadingText().copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      if (ShippingMemberStorage.isAnitaUser ||
                          ShippingMemberStorage.isDivyaUser) ...[
                        SelectableText(
                          data.phone ?? "-",
                          style: AllListText().subHeadingText(),
                        ),
                        SelectableText(
                          data.email ?? "-",
                          style: AllListText().subHeadingText(),
                        ),
                      ],
                      if (data.notes != null &&
                          data.notes!.toLowerCase() != "null" &&
                          data.notes!.trim().isNotEmpty)
                        SelectableText(
                          data.notes!,
                          style:
                              AllListText().subHeadingText(clr: Colors.orange),
                        ),
                    ],
                  ),
                ),
                if (widget.hideButtons)
                  PackActionsRow(
                    onAwb: () {
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (_) => AwbPopup(
                          parentContext: context,
                          id: data.id.toString(),
                          name: data.name ?? '',
                          type: "custom",
                          invalidUsers: widget.isIncorrectUsers,
                        ),
                      );
                    },
                    onUploadPdf: widget.isIncorrectUsers
                        ? () {
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (_) => UploadPdfPopup(
                                  name: data.name ?? "Manual Assign",
                                  id: data.id.toString(),
                                  awbNumber: data.awbNumber ?? '',
                                  tabIndex: widget.tabIndex),
                            );
                          }
                        : null,
                  )
                else
                  PackActionsRow(
                    isPacking: false,
                    isCourier: false,
                    isIncorrectUsers: widget.isIncorrectUsers,
                    pinCode: data.pincode ?? '',
                    weight: weight.toString(),
                    onPack: () => buildPackedDetails(data),
                    onUploadPhotos: () {
                      NavigationHelper.push(
                          context, UploadPackagePhoto(order: data));
                    },
                    onUploadPdf: widget.isIncorrectUsers
                        ? () {
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (_) => UploadPdfPopup(
                                  name: data.name ?? "Manual Assign",
                                  id: data.id.toString(),
                                  awbNumber: data.awbNumber ?? '',
                                  tabIndex: widget.tabIndex),
                            );
                          }
                        : null,
                    onNotes: () {
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (_) => NotesPopup(
                          id: data.id.toString(),
                          name: data.name ?? '',
                          note: data.notes ?? '',
                          tabIndex: 0,
                          from: "custom",
                        ),
                      );
                    },
                    onAwb: (ShippingMemberStorage.isAnitaUser)
                        ? () {
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (_) => AwbPopup(
                                parentContext: context,
                                id: data.id.toString(),
                                name: data.name ?? '',
                                type: "custom",
                                invalidUsers: widget.isIncorrectUsers,
                              ),
                            );
                          }
                        : null,
                    onUpdatePinCode: (widget.isIncorrectUsers &&
                            data.notes != null &&
                            data.notes!
                                .toLowerCase()
                                .contains("invalid pincode"))
                        ? () {
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (_) => UpdatePinCodePopup(
                                id: data.id.toString(),
                                name: data.name ?? '',
                                note: data.notes ?? '',
                                pinCode: data.pincode ?? '',
                                tabIndex: 6,
                                from: "custom",
                                invalidUsers: widget.isIncorrectUsers,
                              ),
                            );
                          }
                        : null,
                  ),
              ],
            ),
            const CommonDivider(),
            OrderTimeline(
              createdAt: data.createdAt,
              approvedDate: data.approvedDate,
              packedDate: data.packedDate,
              dispatchedDate: data.dispatchedDate,
              reassignedDate: data.reassignedDate,
              isPendingList: true,
            ),
          ],
        ),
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
                child: SelectableText(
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
                      headingRowColor: WidgetStateProperty.all(gBgColor),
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
                        DataColumn(label: SelectableText("Item Name")),
                        DataColumn(label: SelectableText("Nos")),
                      ],
                      rows: itemCounts.entries.map((e) {
                        return DataRow(
                          cells: [
                            DataCell(SelectableText(e.key)),
                            DataCell(SelectableText(e.value.toString())),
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
            isPacking: provider.isLoading(LoadingType.getCourier),
            onSubmit: () {
              if (provider.isLoading(LoadingType.getCourier)) return;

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
