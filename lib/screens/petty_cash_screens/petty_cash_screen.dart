import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/common_widget/button/button_widget.dart';
import 'package:gwc_shipping_web/controller/providers/petty_cash_provider.dart';
import 'package:gwc_shipping_web/screens/daily_check_screens/widgets/hover_scale_widget.dart';
import 'package:gwc_shipping_web/widgets/iamge_picker_widget/thumbnail_view.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

import '../../controller/model/petty_cash_models/get_petty_cash_model.dart';
import '../../utils/common_screen_widget.dart';
import '../../utils/constants.dart';
import '../../utils/opacity_to_alpha.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/action_buttons/common_action_row.dart';
import '../../widgets/action_buttons/icon_button.dart';
import '../../widgets/common_dialog.dart';
import '../../widgets/common_empty_state.dart';
import '../../widgets/customers_list_widgets.dart';
import '../../widgets/iamge_picker_widget/common_file_picker.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/text_field_widgets/custom_date_text_field.dart';
import '../../widgets/text_field_widgets/text_field_title.dart';
import 'balance_card.dart';

class PettyCashScreen extends StatefulWidget {
  const PettyCashScreen({super.key});

  @override
  State<PettyCashScreen> createState() => _PettyCashScreenState();
}

class _PettyCashScreenState extends State<PettyCashScreen>
    with SingleTickerProviderStateMixin {
  TabController? tabController;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  DateTime? fromDate;
  DateTime? toDate;
  bool isCustomDateSelected = false;

  @override
  void initState() {
    super.initState();

    tabController = TabController(length: 2, initialIndex: 0, vsync: this);

    final today = DateTime.now();
    fromDate = DateTime(today.year, today.month - 1, today.day);
    toDate = DateTime(today.year, today.month, today.day);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = Provider.of<PettyCashProvider>(context, listen: false);

      await provider.fetchPettyCash(context,
          fromDate: fromDate!, toDate: toDate!);

      await provider.fetchWalletBalance(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PettyCashProvider>();

    final isDesktop = ResponsiveHelper(context).isDesktop;

    return isDesktop
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 4,
                child: Container(
                  height: double.maxFinite,
                  decoration: const BoxDecoration(
                    color: gWhiteColor,
                    border: Border(right: BorderSide(color: borderColor)),
                  ),
                  child: SingleChildScrollView(
                      child: pettyCashForm(provider, isDesktop)),
                ),
              ),
              Container(width: 2, color: gBgColor),
              Expanded(
                flex: 8,
                child: provider.isLoading(PettyCashLoadingType.getPettyCash)
                    ? const Center(child: LoadingIndicator())
                    : pettyCashHistory(provider, true),
              ),
            ],
          )
        : SingleChildScrollView(
            child: Column(
              children: [
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
                  decoration: BoxDecoration(
                      color: gWhiteColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: borderColor)),
                  child: pettyCashForm(provider, isDesktop),
                ),
                provider.isLoading(PettyCashLoadingType.getPettyCash)
                    ? const Center(child: LoadingIndicator())
                    : SizedBox(
                        height: 75.h,
                        child: pettyCashHistory(provider, false),
                      ),
              ],
            ),
          );
  }

  Widget pettyCashForm(PettyCashProvider provider, bool isDesktop) {
    return Form(
      key: formKey,
      child: Padding(
        padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 1.w : 3.w, vertical: 2.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.account_balance_wallet,
                    color: Colors.green.shade700,
                    size: 2.5.h,
                  ),
                ),
                SizedBox(width: isDesktop ? 1.w : 1.5.w),
                Expanded(
                  child: Text(
                    "Petty Cash Request",
                    style: TextStyle(
                      fontSize: fontSize14,
                      fontFamily: fontBold,
                      color: gBlackColor,
                    ),
                  ),
                ),
                WalletBalanceCard(wallet: provider.walletBalance),
              ],
            ),
            SizedBox(height: 3.h),
            Row(
              children: [
                Expanded(
                  child: LabelWidget(
                    text: "Select Date",
                    isRequired: true,
                    child: CustomTextField(
                      controller: provider.dateController,
                      hintText: "Select Date",
                      suffixIcon: Icons.calendar_today,
                      onTap: () async {
                        final pickedDate = await showDatePicker(
                          context: context,
                          firstDate: DateTime(2023),
                          lastDate: DateTime(2100),
                          initialDate: DateTime.now(),
                        );

                        if (pickedDate != null) {
                          provider.dateController.text =
                              DateFormat('yyyy-MM-dd').format(pickedDate);
                        }
                      },
                      borderType: TextFieldBorderType.full,
                      validator: (val) =>
                          val!.isEmpty ? "Select Select Date" : null,
                    ),
                  ),
                ),
                SizedBox(width: 1.w),
                Expanded(
                  child: LabelWidget(
                    text: "Time",
                    isRequired: true,
                    child: CustomTextField(
                      controller: provider.timeController,
                      hintText: "Time",
                      suffixIcon: Icons.timer_outlined,
                      borderType: TextFieldBorderType.full,
                      onTap: () async {
                        final pickedTime = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.now(),
                        );

                        if (pickedTime != null) {
                          final now = DateTime.now();

                          final dateTime = DateTime(
                            now.year,
                            now.month,
                            now.day,
                            pickedTime.hour,
                            pickedTime.minute,
                          );

                          provider.timeController.text =
                              DateFormat('HH:mm').format(dateTime);
                        }
                      },
                      validator: (val) => val!.isEmpty ? "Select Time" : null,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),
            LabelWidget(
              text: "Title",
              isRequired: true,
              child: CustomTextField(
                controller: provider.titleController,
                hintText: "Title",
                prefixIcon: Icons.title,
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.next,
                borderType: TextFieldBorderType.full,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please Enter Title';
                  }
                  return null;
                },
              ),
            ),
            SizedBox(height: 2.h),
            LabelWidget(
              text: "Description",
              isRequired: true,
              child: CustomTextField(
                controller: provider.descriptionController,
                hintText: "Description",
                prefixIcon: Icons.description_outlined,
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.next,
                borderType: TextFieldBorderType.full,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please Enter Description';
                  }
                  return null;
                },
              ),
            ),
            SizedBox(height: 2.h),
            LabelWidget(
              text: "Amount",
              isRequired: true,
              child: CustomTextField(
                controller: provider.amountController,
                hintText: "Amount",
                prefixIcon: Icons.price_change_outlined,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                borderType: TextFieldBorderType.full,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please Enter Amount';
                  }
                  return null;
                },
              ),
            ),
            SizedBox(height: 2.h),
            LabelWidget(
              text: "Upload Photos",
              isRequired: true,
              child: CommonFilePicker(
                onFilesSelected: (files) {
                  provider.setSelectedFiles(files);
                },
              ),
            ),
            SizedBox(height: 6.h),
            Center(
              child: ButtonWidget(
                text: "Submit Request",
                onPressed:
                    provider.isLoading(PettyCashLoadingType.submitPettyCash)
                        ? null
                        : () async {
                            if (!formKey.currentState!.validate()) return;
                            if (!provider.validate(context)) return;
                            await provider.addDailyChecks(context);
                          },
                isLoading:
                    provider.isLoading(PettyCashLoadingType.submitPettyCash),
                radius: 8,
                buttonHeight: 5.h,
                icon: Icons.send,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget recentPettyCashList(PettyCashProvider provider, bool isDesktop) {
  //   final filteredList = selectedFilterDate == null
  //       ? provider.pettyCashList
  //       : provider.pettyCashList.where((item) {
  //           return item.date
  //               .toString()
  //               .contains(selectedFilterDate!.day.toString());
  //         }).toList();
  //
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       SizedBox(height: isDesktop ? 2.h : 0),
  //       Padding(
  //         padding: EdgeInsets.symmetric(horizontal: isDesktop ? 2.w : 3.w),
  //         child: Row(
  //           children: [
  //             Container(
  //               padding: const EdgeInsets.all(8),
  //               decoration: BoxDecoration(
  //                 color: Colors.blue.shade50,
  //                 borderRadius: BorderRadius.circular(8),
  //               ),
  //               child: Icon(
  //                 Icons.receipt_long,
  //                 color: Colors.blue.shade700,
  //                 size: 2.5.h,
  //               ),
  //             ),
  //             SizedBox(width: isDesktop ? 1.w : 1.5.w),
  //             Expanded(
  //               child: Text(
  //                 "Recent Petty Cash",
  //                 style: TextStyle(
  //                   fontSize: fontSize14,
  //                   fontFamily: fontBold,
  //                   color: gBlackColor,
  //                 ),
  //               ),
  //             ),
  //             CommonTopActionBar(
  //               dropdown1: GestureDetector(
  //                 onTap: () {
  //                   openDateRangePicker(provider);
  //                 },
  //                 child: Container(
  //                   padding:
  //                       const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
  //                   decoration: BoxDecoration(
  //                     color: gWhiteColor,
  //                     borderRadius: BorderRadius.circular(6),
  //                     border: Border.all(color: borderColor),
  //                   ),
  //                   child: Row(
  //                     mainAxisSize: MainAxisSize.min,
  //                     children: [
  //                       const Icon(Icons.date_range,
  //                           color: gSecondaryColor, size: 18),
  //                       const SizedBox(width: 8),
  //                       ConstrainedBox(
  //                         constraints: const BoxConstraints(maxWidth: 180),
  //                         child: Text(
  //                           "${fromDate?.year}-${fromDate?.month.toString().padLeft(2, '0')}-${fromDate?.day.toString().padLeft(2, '0')} "
  //                           "to "
  //                           "${toDate?.year}-${toDate?.month.toString().padLeft(2, '0')}-${toDate?.day.toString().padLeft(2, '0')}",
  //                           overflow: TextOverflow.ellipsis,
  //                           style: TextStyle(fontSize: fontSize10),
  //                         ),
  //                       ),
  //                       if (isCustomDateSelected) ...[
  //                         const SizedBox(width: 6),
  //                         GestureDetector(
  //                           onTap: () {
  //                             resetToInitialDate(provider);
  //                           },
  //                           child:
  //                               Icon(Icons.close, size: 16, color: gGreyColor),
  //                         )
  //                       ],
  //                     ],
  //                   ),
  //                 ),
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //       DefaultTabController(
  //         length: 2,
  //         child: Column(
  //           children: [
  //             Container(
  //               margin: EdgeInsets.symmetric(
  //                 horizontal: isDesktop ? 2.w : 3.w,
  //                 vertical: 1.h,
  //               ),
  //               decoration: BoxDecoration(
  //                 color: Colors.grey.shade100,
  //                 borderRadius: BorderRadius.circular(12),
  //               ),
  //               child: TabBar(
  //                 indicator: BoxDecoration(
  //                   color: gSecondaryColor,
  //                   borderRadius: BorderRadius.circular(10),
  //                 ),
  //                 labelColor: Colors.white,
  //                 unselectedLabelColor: Colors.black87,
  //                 dividerColor: Colors.transparent,
  //                 tabs: const [
  //                   Tab(text: "Unpaid"),
  //                   Tab(text: "Paid"),
  //                 ],
  //               ),
  //             ),
  //             SizedBox(
  //               height: MediaQuery.of(context).size.height,
  //               child: TabBarView(
  //                 children: [
  //                   _pettyCashList(provider, false, isDesktop),
  //                   _pettyCashList(provider, true, isDesktop),
  //                 ],
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //       // filteredList.isEmpty
  //       //     ? SizedBox(
  //       //         height: 40.h,
  //       //         child: Center(
  //       //           child: Column(
  //       //             mainAxisAlignment: MainAxisAlignment.center,
  //       //             children: [
  //       //               Icon(
  //       //                 Icons.receipt_long_outlined,
  //       //                 size: 60,
  //       //                 color: Colors.grey.shade400,
  //       //               ),
  //       //               SizedBox(height: 1.h),
  //       //               Text(
  //       //                 "No Petty Cash Records Found",
  //       //                 style: TextStyle(
  //       //                   fontSize: fontSize12,
  //       //                   fontFamily: fontBold,
  //       //                   color: Colors.grey.shade600,
  //       //                 ),
  //       //               ),
  //       //               SizedBox(height: .5.h),
  //       //               Text(
  //       //                 selectedFilterDate == null
  //       //                     ? "No records available"
  //       //                     : "No records found for selected date",
  //       //                 style: TextStyle(
  //       //                   fontSize: fontSize10,
  //       //                   fontFamily: fontMedium,
  //       //                   color: Colors.grey.shade500,
  //       //                 ),
  //       //               ),
  //       //             ],
  //       //           ),
  //       //         ),
  //       //       )
  //       //     : ListView.separated(
  //       //         itemCount: filteredList.length,
  //       //         shrinkWrap: true,
  //       //         physics: isDesktop
  //       //             ? const BouncingScrollPhysics()
  //       //             : const NeverScrollableScrollPhysics(),
  //       //         padding: EdgeInsets.symmetric(
  //       //             horizontal: isDesktop ? 2.w : 3.w, vertical: 2.h),
  //       //         separatorBuilder: (_, __) => SizedBox(height: 1.5.h),
  //       //         itemBuilder: (context, index) {
  //       //           final item = filteredList[index];
  //       //
  //       //           return HoverScaleWidget(
  //       //             child: Container(
  //       //               padding: EdgeInsets.symmetric(
  //       //                   horizontal: isDesktop ? 1.5.w : 2.w, vertical: 2.h),
  //       //               decoration: BoxDecoration(
  //       //                 color: gWhiteColor,
  //       //                 borderRadius: BorderRadius.circular(12),
  //       //                 border: Border.all(
  //       //                   color: borderColor,
  //       //                 ),
  //       //               ),
  //       //               child: Column(
  //       //                 children: [
  //       //                   Row(
  //       //                     children: [
  //       //                       Container(
  //       //                         padding: const EdgeInsets.all(8),
  //       //                         decoration: BoxDecoration(
  //       //                           color: Colors.green.withAlpha(20),
  //       //                           borderRadius: BorderRadius.circular(10),
  //       //                         ),
  //       //                         child: Icon(
  //       //                           Icons.receipt_long,
  //       //                           color: Colors.green,
  //       //                           size: 2.5.h,
  //       //                         ),
  //       //                       ),
  //       //                       SizedBox(width: 1.w),
  //       //                       Expanded(
  //       //                         child: Column(
  //       //                           crossAxisAlignment: CrossAxisAlignment.start,
  //       //                           children: [
  //       //                             Text(
  //       //                               item.title ?? '',
  //       //                               style: TextStyle(
  //       //                                 fontSize: fontSize12,
  //       //                                 fontFamily: fontBold,
  //       //                               ),
  //       //                             ),
  //       //                             Text(
  //       //                               item.description ?? '',
  //       //                               style: TextStyle(
  //       //                                 fontSize: fontSize10,
  //       //                                 fontFamily: fontMedium,
  //       //                                 color: Colors.grey,
  //       //                               ),
  //       //                             ),
  //       //                           ],
  //       //                         ),
  //       //                       ),
  //       //                       Container(
  //       //                         padding: EdgeInsets.symmetric(
  //       //                             horizontal: 1.w, vertical: .5.h),
  //       //                         decoration: BoxDecoration(
  //       //                           color: Colors.green.withAlpha(20),
  //       //                           borderRadius: BorderRadius.circular(20),
  //       //                         ),
  //       //                         child: Text(
  //       //                           "₹ ${item.amount}",
  //       //                           style: TextStyle(
  //       //                             fontSize: fontSize11,
  //       //                             fontFamily: fontBold,
  //       //                             color: Colors.green,
  //       //                           ),
  //       //                         ),
  //       //                       ),
  //       //                     ],
  //       //                   ),
  //       //                   SizedBox(height: 1.h),
  //       //                   Row(
  //       //                     children: [
  //       //                       Icon(
  //       //                         Icons.calendar_month,
  //       //                         size: 16,
  //       //                         color: Colors.grey.shade600,
  //       //                       ),
  //       //                       SizedBox(width: .5.w),
  //       //                       Text(
  //       //                         DateFormat("dd MMM yyyy")
  //       //                             .format(DateTime.parse(item.date ?? '')),
  //       //                         style: TextStyle(
  //       //                           fontSize: fontSize10,
  //       //                           fontFamily: fontBook,
  //       //                           color: Colors.grey.shade700,
  //       //                         ),
  //       //                       ),
  //       //                       SizedBox(width: 2.w),
  //       //                       Icon(
  //       //                         Icons.access_time,
  //       //                         size: 16,
  //       //                         color: Colors.grey.shade600,
  //       //                       ),
  //       //                       SizedBox(width: 0.5.w),
  //       //                       Text(
  //       //                         DateFormat("hh:mm a").format(
  //       //                             DateFormat("HH:mm:ss")
  //       //                                 .parse(item.time ?? "00:00:00")),
  //       //                         style: TextStyle(
  //       //                           fontSize: fontSize10,
  //       //                           fontFamily: fontBook,
  //       //                           color: Colors.grey.shade700,
  //       //                         ),
  //       //                       ),
  //       //                       const Spacer(),
  //       //                       Padding(
  //       //                         padding: EdgeInsets.only(right: 2.w),
  //       //                         child: IconButtonWidget(
  //       //                           msg: "Invoice",
  //       //                           icon: Icons.remove_red_eye,
  //       //                           onTap: () {
  //       //                             showInvoicePreview(item.invoiceUrl ?? '',
  //       //                                 item.title ?? '', isDesktop);
  //       //                           },
  //       //                         ),
  //       //                       ),
  //       //                     ],
  //       //                   )
  //       //                 ],
  //       //               ),
  //       //             ),
  //       //           );
  //       //         },
  //       //       ),
  //     ],
  //   );
  // }

  DateTime? selectedFilterDate;

  void openDateRangePicker(PettyCashProvider provider) {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          backgroundColor: gWhiteColor,
          title: const Text("Select Date Range"),
          content: SizedBox(
            width: 450,
            height: 350,
            child: SfDateRangePicker(
              selectionMode: DateRangePickerSelectionMode.range,
              showActionButtons: true,
              selectionColor: gSecondaryColor,
              rangeSelectionColor:
                  gSecondaryColor.withAlpha(AlphaHelper.fromOpacity(0.2)),
              onSubmit: (value) async {
                if (value is PickerDateRange) {
                  final from = value.startDate!;
                  final to = value.endDate ?? value.startDate!;
                  Navigator.pop(context);

                  setState(() {
                    fromDate = from;
                    toDate = to;
                    isCustomDateSelected = true;
                  });

                  await provider.fetchPettyCash(context,
                      fromDate: from, toDate: to);
                }
              },
              onCancel: () => Navigator.pop(context),
            ),
          ),
        );
      },
    );
  }

  Future<void> resetToInitialDate(PettyCashProvider provider) async {
    final today = DateTime.now();

    setState(() {
      fromDate = DateTime(today.year, today.month - 1, today.day);
      toDate = DateTime(today.year, today.month, today.day);
      isCustomDateSelected = false;
    });

    await provider.fetchPettyCash(context,
        fromDate: fromDate!, toDate: toDate!);
  }

  Widget pettyCashHistory(PettyCashProvider provider, bool isDesktop) {
    return Column(
      children: [
        Container(
          color: gWhiteColor,
          padding: EdgeInsets.only(
              left: isDesktop ? 2.w : 3.w,
              right: isDesktop ? 2.w : 3.w,
              top: isDesktop ? 1.h : 0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.receipt_long,
                  color: Colors.blue.shade700,
                  size: 2.5.h,
                ),
              ),
              SizedBox(width: isDesktop ? 1.w : 1.5.w),
              Expanded(
                child: Text(
                  "Recent Petty Cash",
                  style: TextStyle(
                    fontSize: fontSize14,
                    fontFamily: fontBold,
                    color: gBlackColor,
                  ),
                ),
              ),
              CommonTopActionBar(
                dropdown1: GestureDetector(
                  onTap: () {
                    openDateRangePicker(provider);
                  },
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: gWhiteColor,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: borderColor),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.date_range,
                            color: gSecondaryColor, size: 18),
                        const SizedBox(width: 8),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 180),
                          child: Text(
                            "${fromDate?.year}-${fromDate?.month.toString().padLeft(2, '0')}-${fromDate?.day.toString().padLeft(2, '0')} "
                            "to "
                            "${toDate?.year}-${toDate?.month.toString().padLeft(2, '0')}-${toDate?.day.toString().padLeft(2, '0')}",
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: fontSize10),
                          ),
                        ),
                        if (isCustomDateSelected) ...[
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () {
                              resetToInitialDate(provider);
                            },
                            child: const Icon(Icons.close,
                                size: 16, color: gGreyColor),
                          )
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(
          color: gWhiteColor,
          child: TabBar(
            tabAlignment: TabAlignment.start,
            controller: tabController,
            labelColor: tapSelectedColor,
            unselectedLabelColor:
                gTextColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
            isScrollable: true,
            labelPadding:
                EdgeInsets.only(left: 2.w, right: 2.w, top: 1.h, bottom: 1.5.h),
            // indicatorPadding: EdgeInsets.only(right: 25.w),
            labelStyle: TabBarText(context).selectedText(),
            unselectedLabelStyle: TabBarText(context).unSelectedText(),
            indicatorColor: tapIndicatorColor,
            tabs: [
              buildTapCount("Unpaid", 0),
              buildTapCount("Paid", 0),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: tabController,
            children: [
              _pettyCashList(provider, false, isDesktop),
              _pettyCashList(provider, true, isDesktop),
            ],
          ),
        ),
      ],
    );
  }

  Widget _pettyCashList(PettyCashProvider provider, bool paid, bool isDesktop) {
    List<PettyCash> filteredList = provider.pettyCashList;

    /// Date Filter
    if (selectedFilterDate != null) {
      filteredList = filteredList.where((item) {
        final itemDate = DateTime.tryParse(item.date ?? "");
        if (itemDate == null) return false;

        return itemDate.year == selectedFilterDate!.year &&
            itemDate.month == selectedFilterDate!.month &&
            itemDate.day == selectedFilterDate!.day;
      }).toList();
    }

    /// Paid / Unpaid Filter
    filteredList =
        filteredList.where((e) => (e.isPaid ?? false) == paid).toList();

    if (filteredList.isEmpty) {
      return CommonEmptyState(
        title: paid
            ? 'No Paid Requests'
            : 'No Unpaid Requests',
        message: selectedFilterDate != null
            ? 'No ${paid ? 'paid' : 'unpaid'} requests found for the selected date.'
            : 'There are no ${paid ? 'paid' : 'unpaid'} petty cash requests available right now.',
        icon: paid
            ? Icons.check_circle_outline_rounded
            : Icons.receipt_long_outlined,
      );
    }

    return ListView.separated(
      itemCount: filteredList.length,
      shrinkWrap: true,
      physics: isDesktop
          ? const BouncingScrollPhysics()
          : const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 2.w : 3.w, vertical: 2.h),
      separatorBuilder: (_, __) => SizedBox(height: 1.5.h),
      itemBuilder: (context, index) {
        final item = filteredList[index];

        return HoverScaleWidget(
          child: Container(
            padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? 1.5.w : 2.w, vertical: 2.h),
            decoration: BoxDecoration(
              color: gWhiteColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: borderColor,
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.green.withAlpha(20),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.receipt_long,
                        color: Colors.green,
                        size: 2.5.h,
                      ),
                    ),
                    SizedBox(width: 1.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title ?? '',
                            style: TextStyle(
                              fontSize: fontSize12,
                              fontFamily: fontBold,
                            ),
                          ),
                          Text(
                            item.description ?? '',
                            style: TextStyle(
                              fontSize: fontSize10,
                              fontFamily: fontMedium,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 1.w, vertical: .5.h),
                      decoration: BoxDecoration(
                        color: Colors.green.withAlpha(20),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        "₹ ${item.amount}",
                        style: TextStyle(
                          fontSize: fontSize11,
                          fontFamily: fontBold,
                          color: Colors.green,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 1.h),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_month,
                      size: 16,
                      color: Colors.grey.shade600,
                    ),
                    SizedBox(width: .5.w),
                    Text(
                      DateFormat("dd MMM yyyy")
                          .format(DateTime.parse(item.date ?? '')),
                      style: TextStyle(
                        fontSize: fontSize10,
                        fontFamily: fontBook,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    SizedBox(width: 2.w),
                    Icon(
                      Icons.access_time,
                      size: 16,
                      color: Colors.grey.shade600,
                    ),
                    SizedBox(width: 0.5.w),
                    Text(
                      DateFormat("hh:mm a").format(DateFormat("HH:mm:ss")
                          .parse(item.time ?? "00:00:00")),
                      style: TextStyle(
                        fontSize: fontSize10,
                        fontFamily: fontBook,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const Spacer(),
                    Padding(
                      padding: EdgeInsets.only(right: 2.w),
                      child: IconButtonWidget(
                        msg: "Invoice",
                        icon: Icons.remove_red_eye,
                        onTap: () {
                          showInvoicePreview(item.invoiceUrl ?? '',
                              item.title ?? '', isDesktop);
                        },
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }

  void showInvoicePreview(String image, String title, bool isDesktop) {
    showDialog(
      context: context,
      builder: (context) => CommonDialog(
        title: title,
        radius: 16,
        content: Padding(
          padding: EdgeInsets.only(bottom: 4.h),
          child: Center(
            child: InteractiveViewer(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: 70.h),
                child: ThumbnailView(
                  context: context,
                  imageUrl: image,
                  enablePreview: false,
                  height: double.maxFinite,
                  width: double.maxFinite,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return;
  }
}
