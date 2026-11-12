import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/utils/responsive_helper.dart';
import 'package:provider/provider.dart';
import 'dart:typed_data';

import 'package:excel/excel.dart' as excel;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../../../utils/constants.dart';
import '../../../../../widgets/action_buttons/icon_button.dart';
import '../../../../../widgets/table_widgets/common_table.dart';
import '../../../../controller/providers/custom_order_temp_providers.dart';
import '../../../../utils/shipping_member_storage.dart';
import '../../widgets/custom_order_day_wise_graph.dart';
import '../../widgets/monthly_total_summary.dart';

class CustomOrderDayWise extends StatefulWidget {
  const CustomOrderDayWise({super.key});

  @override
  State<CustomOrderDayWise> createState() => _CustomOrderDayWiseState();
}

class _CustomOrderDayWiseState extends State<CustomOrderDayWise> {
  final bool isAnita = ShippingMemberStorage.isAnitaUser;

  DateTime selectedMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
  );

  final Set<String> expandedDates = {};

  String _dateKey(DateTime date) {
    return "${date.year}-${date.month}-${date.day}";
  }

  String _monthName(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return months[date.month - 1];
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return "${date.day.toString().padLeft(2, '0')} "
        "${months[date.month - 1]} ${date.year}";
  }

  String _formatAmount(double amount) {
    return "₹${amount.toStringAsFixed(2)}";
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CustomOrderTempProviders>(
      builder: (context, provider, child) {
        final dailySummary = provider.getMonthlyOrderSummary(selectedMonth);

        return Container(
          color: gBgColor,
          child: Column(
            children: [
              _buildHeader(provider),
              Expanded(
                child: dailySummary.isEmpty
                    ? _buildEmptyState()
                    : _buildDailyList(provider, dailySummary),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(CustomOrderTempProviders provider) {
    final summaries = provider.getMonthlyOrderSummary(selectedMonth);

    final double totalAmount =
    summaries.fold(0.0, (sum, item) => sum + item.totalAmount);

    final int totalOrders =
    summaries.fold(0, (sum, item) => sum + item.orderCount);

    final int totalItems =
    summaries.fold(0, (sum, item) => sum + item.totalQuantity);

    final isDesktop = ResponsiveHelper(context).isDesktop;

    final actions = <Widget>[
      _buildMonthSelector(),
      if (!isAnita) ...[
        IconButtonWidget(
          msg: "Export PDF",
          icon: Icons.picture_as_pdf_outlined,
          onTap: () => _exportPdf(provider),
        ),
        IconButtonWidget(
          msg: "Export Excel",
          icon: Icons.table_chart_outlined,
          onTap: () => _exportExcel(provider),
        ),
      ],
      IconButtonWidget(
        msg: "View Day-wise Analytics",
        icon: Icons.bar_chart_rounded,
        onTap: () => _showCustomOrderAnalytics(provider),
      ),
      IconButtonWidget(
        msg: "Refresh",
        icon: Icons.refresh,
        onTap: () => provider.fetchOrdersList(),
      ),
    ];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
      child: isDesktop
          ?Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          MonthlyTotalSummary(
            totalAmount: totalAmount,
            totalOrders: totalOrders,
            totalItems: totalItems,
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int i = 0; i < actions.length; i++) ...[
                if (i > 0) SizedBox(width: 0.7.w),
                actions[i],
              ],
            ],
          ),
        ],
      ) :Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.topLeft,
            child: MonthlyTotalSummary(
              totalAmount: totalAmount,
              totalOrders: totalOrders,
              totalItems: totalItems,
            ),
          ),
          SizedBox(height: 1.2.h),
          Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: actions,
          ),
        ],
      ),
    );
  }

  // Widget _buildHeader(CustomOrderTempProviders provider) {
  //   // ============================================================
  //   // SELECTED MONTH SUMMARY
  //   // ============================================================
  //
  //   final summaries = provider.getMonthlyOrderSummary(selectedMonth);
  //
  //   // ============================================================
  //   // TOTAL AMOUNT
  //   // ============================================================
  //
  //   final double totalAmount =
  //       summaries.fold(0.0, (sum, item) => sum + item.totalAmount);
  //
  //   // ============================================================
  //   // TOTAL ORDERS
  //   // ============================================================
  //
  //   final int totalOrders =
  //       summaries.fold(0, (sum, item) => sum + item.orderCount);
  //
  //   // ============================================================
  //   // TOTAL ITEMS
  //   // ============================================================
  //
  //   final int totalItems =
  //       summaries.fold(0, (sum, item) => sum + item.totalQuantity);
  //
  //   return Padding(
  //     padding: EdgeInsets.only(right: 2.w, top: 1.h, left: 2.w),
  //     child: Row(
  //       mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //       children: [
  //         // ========================================================
  //         // COMMON MONTHLY SUMMARY
  //         // ========================================================
  //
  //         MonthlyTotalSummary(
  //           totalAmount: totalAmount,
  //           totalOrders: totalOrders,
  //           totalItems: totalItems,
  //         ),
  //
  //         // ========================================================
  //         // RIGHT SIDE
  //         // ========================================================
  //
  //         Row(
  //           mainAxisSize: MainAxisSize.min,
  //           children: [
  //             // ======================================================
  //             // MONTH SELECTOR
  //             // ======================================================
  //
  //             _buildMonthSelector(),
  //
  //             if (!isAnita) ...[
  //               SizedBox(width: 1.w),
  //
  //               // ======================================================
  //               // PDF
  //               // ======================================================
  //
  //               IconButtonWidget(
  //                 msg: "Export PDF",
  //                 icon: Icons.picture_as_pdf_outlined,
  //                 onTap: () => _exportPdf(provider),
  //               ),
  //
  //               SizedBox(width: 0.7.w),
  //
  //               // ======================================================
  //               // EXCEL
  //               // ======================================================
  //
  //               IconButtonWidget(
  //                 msg: "Export Excel",
  //                 icon: Icons.table_chart_outlined,
  //                 onTap: () => _exportExcel(provider),
  //               ),
  //             ],
  //             SizedBox(width: 0.7.w),
  //
  //             IconButtonWidget(
  //               msg: "View Day-wise Analytics",
  //               icon: Icons.bar_chart_rounded,
  //               onTap: () => _showCustomOrderAnalytics(provider),
  //             ),
  //
  //             SizedBox(width: 0.7.w),
  //
  //             // ======================================================
  //             // REFRESH
  //             // ======================================================
  //
  //             IconButtonWidget(
  //               msg: "Refresh",
  //               icon: Icons.refresh,
  //               onTap: () {
  //                 provider.fetchOrdersList();
  //               },
  //             ),
  //           ],
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Future<void> _exportPdf(CustomOrderTempProviders provider) async {
    final summaries = provider.getMonthlyOrderSummary(selectedMonth);

    if (summaries.isEmpty) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No summary data available to export'),
        ),
      );

      return;
    }

    final pdf = pw.Document();

    // ============================================
    // TOTALS
    // ============================================

    int totalOrders = 0;
    int totalItems = 0;
    double totalAmount = 0;

    for (final summary in summaries) {
      totalOrders += summary.orderCount;
      totalItems += summary.totalQuantity;
      totalAmount += summary.totalAmount;
    }

    // ============================================
    // PDF
    // ============================================

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (context) {
          return [
            // ========================================
            // TITLE
            // ========================================

            pw.Text(
              'SHIPPING ORDER SUMMARY',
              style: pw.TextStyle(
                fontSize: 20,
                fontWeight: pw.FontWeight.bold,
              ),
            ),

            pw.SizedBox(height: 5),

            pw.Text(
              '${_monthName(selectedMonth)} ${selectedMonth.year}',
              style: const pw.TextStyle(
                fontSize: 12,
              ),
            ),

            pw.SizedBox(height: 18),

            // ========================================
            // OVERALL SUMMARY
            // ========================================

            pw.Table(
              border: pw.TableBorder.all(
                color: PdfColors.grey300,
              ),
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(
                    color: PdfColors.grey200,
                  ),
                  children: [
                    _pdfCell('Total Orders', bold: true),
                    _pdfCell('Total Items', bold: true),
                    _pdfCell('Total Amount', bold: true),
                  ],
                ),
                pw.TableRow(
                  children: [
                    _pdfCell('$totalOrders'),
                    _pdfCell('$totalItems'),
                    _pdfCell(
                      '₹${totalAmount.toStringAsFixed(2)}',
                    ),
                  ],
                ),
              ],
            ),

            pw.SizedBox(height: 20),

            // ========================================
            // DAY-WISE SUMMARY
            // ========================================

            pw.Text(
              'Day-wise Summary',
              style: pw.TextStyle(
                fontSize: 15,
                fontWeight: pw.FontWeight.bold,
              ),
            ),

            pw.SizedBox(height: 8),

            pw.TableHelper.fromTextArray(
              headers: [
                'Date',
                'Orders',
                'Items',
                'Amount',
              ],
              data: [
                ...summaries.map(
                  (summary) => [
                    _formatDate(summary.date),
                    summary.orderCount.toString(),
                    summary.totalQuantity.toString(),
                    '₹${summary.totalAmount.toStringAsFixed(2)}',
                  ],
                ),
                [
                  'TOTAL',
                  totalOrders.toString(),
                  totalItems.toString(),
                  '₹${totalAmount.toStringAsFixed(2)}',
                ],
              ],
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
              ),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColors.grey200,
              ),
              cellPadding: const pw.EdgeInsets.all(6),
              cellStyle: const pw.TextStyle(
                fontSize: 9,
              ),
            ),

            pw.SizedBox(height: 25),

            // ========================================
            // ITEM-WISE DETAILS
            // ========================================

            pw.Text(
              'Item-wise Details',
              style: pw.TextStyle(
                fontSize: 15,
                fontWeight: pw.FontWeight.bold,
              ),
            ),

            pw.SizedBox(height: 8),

            ...summaries.map((summary) {
              final items = provider.getItemSummaryForDate(
                summary.date,
              );

              if (items.isEmpty) {
                return pw.SizedBox();
              }

              return pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.SizedBox(height: 10),
                  pw.Text(
                    _formatDate(summary.date),
                    style: pw.TextStyle(
                      fontSize: 11,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 5),
                  pw.TableHelper.fromTextArray(
                    headers: [
                      'Item',
                      'Qty',
                      'Amount',
                    ],
                    data: [
                      ...items.map(
                        (item) => [
                          item.itemName,
                          item.quantity.toString(),
                          '₹${item.totalAmount.toStringAsFixed(2)}',
                        ],
                      ),
                      [
                        'Day Total',
                        summary.totalQuantity.toString(),
                        '₹${summary.totalAmount.toStringAsFixed(2)}',
                      ],
                    ],
                    headerStyle: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                    ),
                    headerDecoration: const pw.BoxDecoration(
                      color: PdfColors.grey200,
                    ),
                    cellPadding: const pw.EdgeInsets.all(5),
                    cellStyle: const pw.TextStyle(
                      fontSize: 8,
                    ),
                  ),
                ],
              );
            }),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async {
        return pdf.save();
      },
    );
  }

  pw.Widget _pdfCell(String text, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 9,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }

  Future<void> _exportExcel(CustomOrderTempProviders provider) async {
    final summaries = provider.getMonthlyOrderSummary(selectedMonth);

    if (summaries.isEmpty) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No summary data available to export',
          ),
        ),
      );

      return;
    }

    // ============================================================
    // CREATE EXCEL FILE
    // ============================================================

    final excelFile = excel.Excel.createExcel();

    // ============================================================
    // REMOVE DEFAULT SHEET
    // ============================================================

    final defaultSheet = excelFile.getDefaultSheet();

    if (defaultSheet != null) {
      excelFile.delete(defaultSheet);
    }

    // ============================================================
    // SUMMARY SHEET
    // ============================================================

    final summarySheet = excelFile['Summary'];

    int totalOrders = 0;
    int totalItems = 0;
    double totalAmount = 0;

    for (final summary in summaries) {
      totalOrders += summary.orderCount;
      totalItems += summary.totalQuantity;
      totalAmount += summary.totalAmount;
    }

    // ============================================================
    // TITLE
    // ============================================================

    summarySheet
        .cell(
          excel.CellIndex.indexByString('A1'),
        )
        .value = excel.TextCellValue(
      'SHIPPING ORDER SUMMARY',
    );

    summarySheet
        .cell(
          excel.CellIndex.indexByString('A2'),
        )
        .value = excel.TextCellValue(
      '${_monthName(selectedMonth)} ${selectedMonth.year}',
    );

    // ============================================================
    // SUMMARY HEADERS
    // ============================================================

    summarySheet.appendRow([
      excel.TextCellValue('Date'),
      excel.TextCellValue('Orders'),
      excel.TextCellValue('Items'),
      excel.TextCellValue('Amount'),
    ]);

    // ============================================================
    // DAY-WISE SUMMARY
    // ============================================================

    for (final summary in summaries) {
      summarySheet.appendRow([
        excel.TextCellValue(
          _formatDate(summary.date),
        ),
        excel.IntCellValue(
          summary.orderCount,
        ),
        excel.IntCellValue(
          summary.totalQuantity,
        ),
        excel.DoubleCellValue(
          summary.totalAmount,
        ),
      ]);
    }

    // ============================================================
    // GRAND TOTAL
    // ============================================================

    summarySheet.appendRow([
      excel.TextCellValue('TOTAL'),
      excel.IntCellValue(totalOrders),
      excel.IntCellValue(totalItems),
      excel.DoubleCellValue(totalAmount),
    ]);

    // ============================================================
    // ITEM DETAILS SHEET
    // ============================================================

    final itemSheet = excelFile['Item Details'];

    itemSheet.appendRow([
      excel.TextCellValue('Date'),
      excel.TextCellValue('Item'),
      excel.TextCellValue('Qty'),
      excel.TextCellValue('Amount'),
    ]);

    // ============================================================
    // ITEM-WISE DETAILS
    // ============================================================

    for (final summary in summaries) {
      final items = provider.getItemSummaryForDate(
        summary.date,
      );

      for (final item in items) {
        itemSheet.appendRow([
          excel.TextCellValue(
            _formatDate(summary.date),
          ),
          excel.TextCellValue(
            item.itemName,
          ),
          excel.IntCellValue(
            item.quantity,
          ),
          excel.DoubleCellValue(
            item.totalAmount,
          ),
        ]);
      }

      // ==========================================================
      // DAY TOTAL
      // ==========================================================

      itemSheet.appendRow([
        excel.TextCellValue(
          '${_formatDate(summary.date)} - Day Total',
        ),
        excel.TextCellValue(''),
        excel.IntCellValue(
          summary.totalQuantity,
        ),
        excel.DoubleCellValue(
          summary.totalAmount,
        ),
      ]);
    }

    // ============================================================
    // ENCODE
    // ============================================================

    final bytes = excelFile.encode();

    if (bytes == null) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Failed to create Excel file',
          ),
        ),
      );

      return;
    }

    // ============================================================
    // DOWNLOAD / SAVE
    // ============================================================

    await Printing.sharePdf(
      bytes: Uint8List.fromList(bytes),
      filename:
          'shipping_summary_${selectedMonth.year}_${selectedMonth.month}.xlsx',
    );
  }

  Widget _buildMonthSelector() {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: _selectMonth,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 9,
        ),
        decoration: BoxDecoration(
          color: gSecondaryColor.withAlpha(18),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: gSecondaryColor.withAlpha(50),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.calendar_month_outlined,
              size: 18,
              color: gSecondaryColor,
            ),
            SizedBox(width: 6),
            Text(
              '${_monthName(selectedMonth)} ${selectedMonth.year}',
              style: TextStyle(
                fontSize: fontSize11,
                fontFamily: fontMedium,
                color: gBlackColor,
              ),
            ),
            SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down,
              size: 18,
              color: gBlackColor,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectMonth() async {
    final now = DateTime.now();

    int selectedYear = selectedMonth.year;

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr',
      'May', 'Jun', 'Jul', 'Aug',
      'Sep', 'Oct', 'Nov', 'Dec',
    ];

    final picked = await showDialog<DateTime>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, dialogSetState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: Container(
                width: 340,
                padding: EdgeInsets.all(2.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Select Month',
                          style: TextStyle(
                            fontSize: fontSize15,
                            fontFamily: fontBold,
                            color: gBlackColor,
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              onPressed: selectedYear > 2020
                                  ? () {
                                dialogSetState(() {
                                  selectedYear--;
                                });
                              }
                                  : null,
                              icon: const Icon(
                                Icons.chevron_left_rounded,
                              ),
                            ),
                            Text(
                              '$selectedYear',
                              style: TextStyle(
                                fontSize: fontSize14,
                                fontFamily: fontBold,
                                color: gSecondaryColor,
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              onPressed: selectedYear < now.year
                                  ? () {
                                dialogSetState(() {
                                  selectedYear++;
                                });
                              }
                                  : null,
                              icon: const Icon(
                                Icons.chevron_right_rounded,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    SizedBox(height: 1.5.h),

                    // Month Grid
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 12,
                      gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 2,
                      ),
                      itemBuilder: (context, index) {
                        final month = index + 1;

                        final isSelected =
                            selectedMonth.month == month &&
                                selectedMonth.year == selectedYear;

                        final isDisabled = selectedYear > now.year ||
                            (selectedYear == now.year &&
                                month > now.month);

                        return InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: isDisabled
                              ? null
                              : () {
                            Navigator.pop(
                              dialogContext,
                              DateTime(selectedYear, month),
                            );
                          },
                          child: Container(
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? gSecondaryColor
                                  : isDisabled
                                  ? Colors.grey.shade100
                                  : gSecondaryColor.withAlpha(12),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected
                                    ? gSecondaryColor
                                    : Colors.grey.withAlpha(45),
                              ),
                            ),
                            child: Text(
                              months[index],
                              style: TextStyle(
                                fontSize: fontSize12,
                                fontFamily: fontMedium,
                                color: isSelected
                                    ? Colors.white
                                    : isDisabled
                                    ? Colors.grey.shade400
                                    : gBlackColor,
                              ),
                            ),
                          ),
                        );
                      },
                    ),

                    SizedBox(height: 2.h),

                    // Footer
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(dialogContext),
                          child: const Text('Cancel'),
                        ),
                        SizedBox(width: 1.w),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(
                              dialogContext,
                              DateTime(now.year, now.month),
                            );
                          },
                          child: const Text('Current Month'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (picked == null) return;

    setState(() {
      selectedMonth = DateTime(picked.year, picked.month);
      expandedDates.clear();
    });
  }

  Widget _buildDailyList(
      CustomOrderTempProviders provider, List<DailyOrderSummary> summaries) {
    return ListView.builder(
      padding: EdgeInsets.all(1.5.w),
      itemCount: summaries.length,
      itemBuilder: (context, index) {
        final summary = summaries[index];

        final key = _dateKey(summary.date);

        final isExpanded = expandedDates.contains(key);

        final items = isExpanded
            ? provider.getItemSummaryForDate(
                summary.date,
              )
            : <ItemOrderSummary>[];

        return _buildDayCard(provider, summary, items, isExpanded);
      },
    );
  }

  Widget _buildDayCard(
    CustomOrderTempProviders provider,
    DailyOrderSummary summary,
    List<ItemOrderSummary> items,
    bool isExpanded,
  ) {
    final key = _dateKey(summary.date);

    return Container(
      margin: EdgeInsets.only(bottom: 1.2.h),
      decoration: BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey.withAlpha(35),
        ),
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              setState(() {
                if (isExpanded) {
                  expandedDates.remove(key);
                } else {
                  expandedDates.add(key);
                }
              });
            },
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 1.5.w,
                vertical: 1.5.h,
              ),
              child: Row(
                children: [
                  Container(
                    width: 5.h,
                    height: 5.h,
                    decoration: BoxDecoration(
                      color: gSecondaryColor.withAlpha(18),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.calendar_today_outlined,
                      color: gSecondaryColor,
                      size: 2.4.h,
                    ),
                  ),
                  SizedBox(width: 1.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _formatDate(summary.date),
                          style: TextStyle(
                            fontSize: fontSize13,
                            fontFamily: fontBold,
                            color: gBlackColor,
                          ),
                        ),
                        SizedBox(height: 0.4.h),
                        Text(
                          '${summary.orderCount} '
                          '${summary.orderCount == 1 ? 'Order' : 'Orders'}'
                          '  •  ${summary.totalQuantity} Items',
                          style: TextStyle(
                            fontSize: fontSize10,
                            fontFamily: fontBook,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (!isAnita) ...[
                        Text(
                          _formatAmount(
                            summary.totalAmount,
                          ),
                          style: TextStyle(
                            fontSize: fontSize13,
                            fontFamily: fontBold,
                            color: gSecondaryColor,
                          ),
                        ),
                        SizedBox(height: 0.5.h),
                      ],
                      Text(
                        isExpanded ? 'Hide Items' : 'View Items',
                        style: TextStyle(
                          fontSize: fontSize09,
                          fontFamily: fontMedium,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(width: 0.8.w),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: gBlackColor,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded)
            buildItemSection(
              items,
              summary,
            ),
        ],
      ),
    );
  }

  final double rowHeight = 60;

  Widget buildItemSection(
    List<ItemOrderSummary> items,
    DailyOrderSummary summary,
  ) {
    if (items.isEmpty) {
      return Column(
        children: [
          Divider(
            height: 1,
            color: Colors.grey.withAlpha(50),
          ),
          Padding(
            padding: EdgeInsets.all(2.h),
            child: Text(
              'No item details available',
              style: TextStyle(
                fontSize: fontSize11,
                fontFamily: fontBook,
                color: Colors.grey,
              ),
            ),
          ),
        ],
      );
    }

    // +1 for header +1 for Day Total row
    final tableRowCount = items.length + 2;

    final tableHeight = tableRowCount * 52.0;

    return Column(
      children: [
        // 🔹 Divider when expanded
        Divider(
          height: 1,
          thickness: 1,
          color: Colors.grey.withAlpha(50),
        ),

        SizedBox(height: 1.h),

        SizedBox(
          height: tableHeight.clamp(0, 450),
          child: IntrinsicWidth(
            child: CommonTable(
              headers: [
                'Item',
                'Qty',
                if (!isAnita) 'Amount',
              ],
              columnWidths: [
                250,
                100,
                if (!isAnita) 140,
              ],
              rowHeight: 52,
              border: false,
              rows: [
                // 🔹 Item rows
                ...items.map(
                  (item) {
                    return [
                      Text(
                        item.itemName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: fontMedium,
                          fontSize: fontSize11,
                          color: gBlackColor,
                        ),
                      ),
                      Text(
                        item.quantity.toString(),
                        style: TextStyle(
                          fontFamily: fontMedium,
                          fontSize: fontSize11,
                          color: gBlackColor,
                        ),
                      ),
                      if (!isAnita)
                        Text(
                          _formatAmount(item.totalAmount),
                          style: TextStyle(
                            fontFamily: fontMedium,
                            fontSize: fontSize11,
                            color: gBlackColor,
                          ),
                        ),
                    ];
                  },
                ),

                // 🔹 LAST ROW = DAY TOTAL
                [
                  Text(
                    'Day Total',
                    style: TextStyle(
                      fontFamily: fontBold,
                      fontSize: fontSize11,
                      color: gBlackColor,
                    ),
                  ),
                  Text(
                    '${summary.totalQuantity}',
                    style: TextStyle(
                      fontFamily: fontBold,
                      fontSize: fontSize11,
                      color: gBlackColor,
                    ),
                  ),
                  if (!isAnita)
                    Text(
                      _formatAmount(summary.totalAmount),
                      style: TextStyle(
                        fontFamily: fontBold,
                        fontSize: fontSize11,
                        color: gSecondaryColor,
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),

        SizedBox(height: 1.h),
      ],
    );
  }

  void _showCustomOrderAnalytics(
    CustomOrderTempProviders provider,
  ) {
    final summaries = provider.getMonthlyOrderSummary(selectedMonth);

    final yearlySummaries = provider.getYearlyOrderSummary(selectedMonth.year);

    if (summaries.isEmpty && yearlySummaries.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No data available for analytics',
          ),
        ),
      );

      return;
    }

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.symmetric(
            horizontal: 4.w,
            vertical: 4.h,
          ),
          child: CustomOrderDayWiseGraph(
            summaries: summaries,
            yearlySummaries: yearlySummaries,
            monthName: _monthName(selectedMonth),
            year: selectedMonth.year,
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 7.h,
            color: Colors.grey.shade400,
          ),
          SizedBox(height: 1.5.h),
          Text(
            'No Orders Found',
            style: TextStyle(
              fontSize: fontSize14,
              fontFamily: fontBold,
              color: gBlackColor,
            ),
          ),
          SizedBox(height: 0.5.h),
          Text(
            'No additional orders were placed in '
            '${_monthName(selectedMonth)} ${selectedMonth.year}.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: fontSize10,
              fontFamily: fontBook,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}
