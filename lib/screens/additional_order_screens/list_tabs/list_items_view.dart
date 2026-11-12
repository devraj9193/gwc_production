import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../common_widget/awb_popup/awb_popup.dart';
import '../../../common_widget/list/group_divider.dart';
import '../../../common_widget/list/group_title_row.dart';
import '../../../common_widget/button/pack_action_row.dart';
import '../../../common_widget/list/search_and_filter.dart';
import '../../../controller/providers/additional_orders_provider.dart';
import '../../../controller/providers/search_filter_provider.dart';
import '../../../controller/model/additional_order_models/get_additional_order_model.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/constants.dart';
import '../../../utils/gwc_apis.dart';
import '../../../utils/navigation_helper.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/responsive_helper.dart';
import '../../../utils/shipping_member_storage.dart';
import '../../../widgets/common_dialog.dart';
import '../../../widgets/common_tooltip_widget.dart';
import '../../../widgets/no_data.dart';
import '../../custom_orders_temp/widgets/notes_popup.dart';
import '../../custom_orders_temp/widgets/order_time_line.dart';
import '../../custom_orders_temp/widgets/update_pin_code_popup.dart';
import '../../orders_screens/common_screen/packed_details_dialog.dart';
import '../widgets/additional_summary.dart';
import '../widgets/manual_assigned_popup.dart';
import '../widgets/order_flags_timeline.dart';
import '../widgets/summary_calculation.dart';

class ListItemsView extends StatefulWidget {
  final String? tapIndex;
  final List<AdditionalOrders> item;
  final bool isPacked;
  final bool isIncorrectUsers;
  final bool hideButtons;
  const ListItemsView({
    Key? key,
    required this.item,
    this.isPacked = false,
    this.isIncorrectUsers = false,
    this.tapIndex,
    this.hideButtons = false,
  }) : super(key: key);

  @override
  State<ListItemsView> createState() => _ListItemsViewState();
}

class _ListItemsViewState extends State<ListItemsView> {
  final showPrice = ShippingMemberStorage.isShowPriceUser;
  final anitaUser =
      ShippingMemberStorage.isAnitaUser || ShippingMemberStorage.isDivyaUser;

  @override
  Widget build(BuildContext context) {
    final searchProvider =
        Provider.of<SearchFilterProvider<AdditionalOrders>>(context);

    final filteredList = widget.item.where((order) {
      final searchMatch = order.name
              ?.toLowerCase()
              .contains(searchProvider.searchText.toLowerCase()) ??
          false;
      final dateMatch = searchProvider.selectedDate == null ||
          DateFormat('dd/MM/yyyy')
                  .format(DateTime.parse(order.updatedAt.toString())) ==
              DateFormat('dd/MM/yyyy').format(searchProvider.selectedDate!);

      return searchMatch && dateMatch;
    }).toList();

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          SearchFilterBar<AdditionalOrders>(
            provider: searchProvider,
            isPending: true,
            isOnSummary: () {
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (_) => CommonDialog(
                  title: "Date Range Summary",
                  width: 40,
                  content: AdditionalSummary(item: widget.item),
                ),
              );
            },
          ),
          filteredList.isEmpty
              ? const NoData()
              : buildGroupedList(filteredList),
        ],
      ),
    );
  }

  Widget buildGroupedList(List<AdditionalOrders> list) {
    Map<String, List<AdditionalOrders>> groupByDate(
        List<AdditionalOrders> list) {
      final Map<String, List<AdditionalOrders>> grouped = {};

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
        final date = entry.key.toUpperCase();
        final items = entry.value;

        final totalAmount = items.fold<double>(
          0,
          (sum, order) =>
              sum +
              (double.tryParse(order.totalAmount?.toString() ?? "0") ?? 0),
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DateCountSummaryRow(
              date: date,
              count: entry.value.length,
              totalAmount: showPrice ? totalAmount : 0,
              child: InkWell(
                onTap: () {
                  showGroupedSummaryPopup(context, entry.key, entry.value);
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
            ListView.builder(
              itemCount: items.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, index) {
                return buildMainView(items[index]);
              },
            ),
            const CustomGroupDivider(isLastInGroup: true),
            SizedBox(height: 1.h),
          ],
        );
      }).toList(),
    );
  }

  Widget buildMainView(AdditionalOrders data) {
    final isDesktop = ResponsiveHelper(context).isDesktop;

    final employeeAmount = data.employeeAmount?.toString().trim();

    final isEmployeeOrder = employeeAmount != null &&
        employeeAmount.isNotEmpty &&
        employeeAmount.toLowerCase() != "null" &&
        employeeAmount != "0" &&
        employeeAmount != "0.00";

    return GestureDetector(
      onTap: () {
        final provider = context.read<AdditionalOrdersProvider>();

        provider.setSelectedOrder(data);

        final uri = Uri(
          path: '/additional_details',
          queryParameters: {
            'orderId': data.id.toString(),
            'tapIndex': widget.tapIndex ?? '0',
          },
        );

        NavigationHelper.goReplace(context, uri.toString());
      },
      // onTap: () {
      //   final provider = context.read<AdditionalOrdersProvider>();
      //   provider.setSelectedOrder(data);
      //
      //   final uri = Uri(
      //     path: '/additional_details',
      //     queryParameters: {
      //       'tapIndex': widget.tapIndex,
      //     },
      //   );
      //
      //   NavigationHelper.goReplace(context, uri.toString());
      //
      //   // NavigationHelper.push(context,
      //   //       OrderDetailsScreen(item: data, isPacked: widget.isPacked));
      // },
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
          padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 1.5.w : 2.w, vertical: 1.5.h),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(child: buildDetailsColumn(data)),
                  Column(
                    mainAxisAlignment: isEmployeeOrder
                        ? MainAxisAlignment.spaceBetween
                        : MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (ShippingMemberStorage.isShowPriceUser &&
                          isEmployeeOrder) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color: gSecondaryColor.withAlpha(20),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: gSecondaryColor),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.badge_rounded,
                                size: 13,
                                color: gSecondaryColor,
                              ),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    "EMPLOYEE",
                                    style: TextStyle(
                                      fontSize: fontSize08,
                                      color: gSecondaryColor,
                                      fontFamily: fontMedium,
                                    ),
                                  ),
                                  Text(
                                    "₹${data.employeeAmount}",
                                    style: TextStyle(
                                      fontSize: fontSize10,
                                      fontFamily: fontBold,
                                      color: gSecondaryColor,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        // Container(
                        //   padding: const EdgeInsets.symmetric(
                        //       horizontal: 8, vertical: 10),
                        //   decoration: BoxDecoration(
                        //     gradient: const LinearGradient(
                        //         colors: [Color(0xFF1E88E5), Color(0xFF1565C0)]),
                        //     borderRadius: BorderRadius.circular(12),
                        //   ),
                        //   child: Column(
                        //     children: [
                        //       Row(
                        //         mainAxisSize: MainAxisSize.min,
                        //         children: [
                        //           const Icon(
                        //             Icons.verified_user_rounded,
                        //             color: Colors.white,
                        //             size: 14,
                        //           ),
                        //           const SizedBox(width: 5),
                        //           Text(
                        //             "Employee Order",
                        //             style: TextStyle(
                        //               color: gWhiteColor,
                        //               fontSize: fontSize10,
                        //               fontFamily: fontMedium,
                        //             ),
                        //           ),
                        //         ],
                        //       ),
                        //       Text("₹${data.totalAmount}",
                        //           style: AllListText()
                        //               .subHeadingText(clr: gWhiteColor)),
                        //     ],
                        //   ),
                        // ),
                        SizedBox(height: 1.5.h),
                      ],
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
                                type: "additional",
                                invalidUsers: widget.isIncorrectUsers,
                              ),
                            );
                          },
                          onUploadPdf: widget.isIncorrectUsers
                              ? () {
                                  showDialog(
                                    context: context,
                                    barrierDismissible: false,
                                    builder: (_) => ManualAssignedPopup(
                                      name: data.name ?? "Manual Assign",
                                      id: data.additionalOrderDetails
                                              ?.additionalRazorpayId
                                              .toString() ??
                                          '',
                                      awbNumber: data.additionalOrderDetails
                                              ?.awbCode ??
                                          '',
                                      tabIndex: widget.tapIndex.toString(),
                                    ),
                                  );
                                }
                              : null,
                        )
                      else
                        PackActionsRow(
                          isPacking: false,
                          isCourier: true,
                          pinCode: data.pincode.toString(),
                          isIncorrectUsers: widget.isIncorrectUsers,
                          weight: ProductCalculationHelper.totalWeightInKg(
                                  data.productDetails)
                              .toStringAsFixed(2),
                          onPack: () {
                            debugPrint("Pack");
                            buildPackedDetails(data);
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
                                      type: "additional",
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
                                      from: "additional",
                                      invalidUsers: widget.isIncorrectUsers,
                                    ),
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
                                from: "additional",
                              ),
                            );
                          },
                          onUploadPdf: widget.isIncorrectUsers
                              ? () {
                                  showDialog(
                                    context: context,
                                    barrierDismissible: false,
                                    builder: (_) => ManualAssignedPopup(
                                      name: data.name ?? "Manual Assign",
                                      id: data.additionalOrderDetails
                                              ?.additionalRazorpayId
                                              .toString() ??
                                          '',
                                      awbNumber: data.additionalOrderDetails
                                              ?.awbCode ??
                                          '',
                                      tabIndex: widget.tapIndex.toString(),
                                    ),
                                  );
                                }
                              : null,
                        ),
                    ],
                  ),
                ],
              ),
              OrderUserFlagsTimeline(
                isProgramUser: data.isProgramUser,
                isOrientationUser: data.isOrientationUser,
                isFeedbackUser: data.isFeedbackUser,
                signupDate: data.signupDate,
                orientationDate: data.orientationDate,
                feedbackCallDate: data.feedbackCallDate,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildDetailsColumn(AdditionalOrders data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SelectableText(data.name ?? "", style: AllListText().headingText()),
        SelectableText("${data.city ?? ""}, ${data.state ?? ""}.",
            style: AllListText().subHeadingText()),
        if (anitaUser) ...[
          const SizedBox(height: 3),
          SelectableText("${data.phone ?? ""} | ${data.email ?? ""}.",
              style: AllListText().otherText()),
        ],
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
                  text: "₹${data.totalAmount}",
                  style: AllListText().subHeadingText().copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                ),
              ],
            ),
          ),
        SizedBox(height: 0.5.h),
        OrderTimeline(
          createdAt: data.createdAt,
          approvedDate: "",
          packedDate: "",
          dispatchedDate: "",
          isPendingList: true,
        ),
        if (widget.isPacked) buildPackedInfo(data),
        if (data.notes != null &&
            data.notes!.toLowerCase() != "null" &&
            data.notes!.trim().isNotEmpty)
          SelectableText(
            data.notes!,
            style: AllListText().subHeadingText(clr: Colors.orange),
          ),
      ],
    );
  }

  Widget buildDateRow(AdditionalOrders data) {
    final updatedAt = DateTime.parse(data.updatedAt.toString());
    return Row(
      children: [
        Text("Date : ", style: AllListText().otherText()),
        Text(
          "${DateFormat('dd MMM yyyy').format(updatedAt)}, ${DateFormat('hh : mm aa').format(updatedAt)}",
          style: AllListText().subHeadingText(),
        ),
      ],
    );
  }

  Widget buildPackedInfo(AdditionalOrders data) {
    final details = data.additionalOrderDetails;
    if (details == null) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text("Pickup Scheduled Date : ", style: AllListText().otherText()),
            Text(
              details.pickupScheduledDate == "null"
                  ? "Courier not assigned"
                  : DateFormat('dd/MM/yyyy').format(
                      DateFormat("yyyy-MM-dd hh:mm:ss")
                          .parse(details.pickupScheduledDate ?? ''),
                    ),
              style: AllListText().subHeadingText(),
            ),
          ],
        ),
        if (details.etd != null)
          Row(
            children: [
              Text("Shipping Delivery Date : ",
                  style: AllListText().otherText()),
              Text(details.etd ?? '', style: AllListText().subHeadingText()),
            ],
          ),
      ],
    );
  }

  // double getTotalWeightInKg(List<ProductDetail> products) {
  //   double totalGrams = 0.0;
  //   for (var item in products) {
  //     final match =
  //         RegExp(r'(\d+(?:\.\d+)?)\s*g').firstMatch(item.itemWeight ?? '');
  //     if (match != null) {
  //       totalGrams += double.tryParse(match.group(1) ?? '0') ?? 0.0;
  //     }
  //   }
  //   return totalGrams / 1000;
  // }

  buildPackedDetails(AdditionalOrders data) {
    showDialog(
      context: context,
      builder: (_) {
        return Consumer<AdditionalOrdersProvider>(builder: (_, provider, __) {
          final weight =
              ProductCalculationHelper.totalWeightInKg(data.productDetails);

          provider.weightController.text = weight.toStringAsFixed(2);

          return PackedDetailsDialog(
            id: data.id.toString(),
            pinCode: data.pincode ?? '',
            weightController: provider.weightController,
            lengthController: provider.lengthController,
            breadthController: provider.breadthController,
            heightController: provider.heightController,
            isPacking: provider.isPacking,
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
                GwcApi().showSnackBar(context, "Please Enter Valid Input",
                    isError: true);
              }
            },
          );
        });
      },
    );
  }

  // double calculateWeightFromProducts(List<ProductDetail>? products) {
  //   double totalKg = 0.0;
  //
  //   if (products == null) return 0.0;
  //
  //   for (var item in products) {
  //     final text = item.itemWeight?.toLowerCase() ?? '';
  //
  //     // Match grams: 100g or 100 g
  //     final gramMatch = RegExp(r'(\d+(?:\.\d+)?)\s*g').firstMatch(text);
  //
  //     // Match kilograms: 1kg or 1 kg
  //     final kgMatch = RegExp(r'(\d+(?:\.\d+)?)\s*kg').firstMatch(text);
  //
  //     if (gramMatch != null) {
  //       double grams = double.tryParse(gramMatch.group(1) ?? '0') ?? 0;
  //       totalKg += grams / 1000; // convert g → kg
  //     } else if (kgMatch != null) {
  //       double kg = double.tryParse(kgMatch.group(1) ?? '0') ?? 0;
  //       totalKg += kg; // already in kg
  //     }
  //   }
  //
  //   // 🔥 Add extra 100g = 0.1kg
  //   totalKg += 0.1;
  //
  //   return totalKg;
  // }

  void showGroupedSummaryPopup(
      BuildContext context, String groupedDate, List<AdditionalOrders> orders) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < 600;
    final isDesktop = ResponsiveHelper(context).isDesktop;

    final summary = ProductCalculationHelper.mergedItemSummary(orders);

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => CommonDialog(
        width: isMobile ? 94 : (isDesktop ? 50 : 50),
        title: groupedDate,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Padding(
              padding: EdgeInsets.only(bottom: 1.5.h),
              child: SelectableText(
                "Total Orders : ${orders.length}",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: fontBold,
                  fontSize: fontSize12,
                  color: gBlackColor,
                ),
              ),
            ),
            Center(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Container(
                  margin: EdgeInsets.only(bottom: 2.h),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(gBgColor),
                      headingTextStyle: TextStyle(
                        fontFamily: fontBold,
                        fontSize: fontSize12,
                        color: gBlackColor,
                      ),
                      dataTextStyle: TextStyle(
                        fontFamily: fontMedium,
                        fontSize: fontSize10,
                        color: gBlackColor,
                      ),
                      columns: const [
                        DataColumn(label: SelectableText("Item Name")),
                        DataColumn(label: SelectableText("Qty")),
                        DataColumn(label: SelectableText("Weight")),
                      ],
                      rows: summary.entries.map((e) {
                        final data = e.value;

                        final weight = data['weight'] ?? '-';
                        final unit = data['unit'] ?? '';
                        final servings = data['servings'] ?? '';

                        final weightText = [
                          if (weight.toString().isNotEmpty && weight != '-')
                            weight,
                          if (unit.toString().isNotEmpty && unit != '-')
                            unit == 'nos.' ? 'nos.' : unit,
                        ].join(' ');

                        final displayWeight = [
                          weightText,
                          if (servings.toString().isNotEmpty)
                            servings.toString().toLowerCase().contains('serv')
                                ? servings
                                : '$servings Servings',
                        ].join(' | ');

                        return DataRow(
                          cells: [
                            DataCell(SelectableText(e.key)),
                            DataCell(
                              SelectableText(
                                (data['qty'] as double).toInt().toString(),
                              ),
                            ),
                            DataCell(SelectableText(displayWeight)),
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
}
