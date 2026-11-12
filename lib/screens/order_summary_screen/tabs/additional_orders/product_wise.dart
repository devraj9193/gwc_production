import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/utils/responsive_helper.dart';
import 'package:provider/provider.dart';

import 'package:excel/excel.dart' as excel;
import 'package:file_saver/file_saver.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../../../controller/providers/additional_orders_provider.dart';
import '../../../../../utils/constants.dart';
import '../../../../../widgets/action_buttons/icon_button.dart';
import '../../../../../widgets/table_widgets/common_table.dart';
import '../../../../utils/shipping_member_storage.dart';
import '../../../../widgets/common_empty_state.dart';
import '../../widgets/monthly_total_summary.dart';

class ProductWise extends StatefulWidget {
  const ProductWise({super.key});

  @override
  State<ProductWise> createState() => _ProductWiseState();
}

class _ProductWiseState extends State<ProductWise> {
  final bool isAnita = ShippingMemberStorage.isAnitaUser;

  DateTime selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);

  final Set<String> expandedProducts = {};

  String _productKey(String itemName, String? flavorName) {
    return flavorName == null || flavorName.isEmpty
        ? itemName
        : '$itemName|$flavorName';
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

    return '${date.day.toString().padLeft(2, '0')} '
        '${months[date.month - 1]} ${date.year}';
  }

  String _formatAmount(double amount) {
    return '₹${amount.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AdditionalOrdersProvider>(
      builder: (context, provider, child) {
        final products = provider.getMonthlyProductSummary(selectedMonth);

        return Container(
          color: gBgColor,
          child: Column(
            children: [
              _buildHeaders(provider),
              Expanded(
                child: products.isEmpty
                    ? const CommonEmptyState(
                        title: 'No products found',
                        message:
                            'There are no products recorded for this month.',
                        icon: Icons.inventory_2_outlined,
                      )
                    : ListView.builder(
                        padding: EdgeInsets.all(1.5.w),
                        itemCount: products.length,
                        itemBuilder: (context, index) {
                          final product = products[index];
                          final key =
                              _productKey(product.itemName, product.flavorName);
                          final isExpanded = expandedProducts.contains(key);
                          final daily = provider.getProductDailySummary(
                              selectedMonth,
                              product.itemName,
                              product.flavorName);
                          return _buildProductCard(product, daily, isExpanded);
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// HEADER

  Widget _buildHeaders(AdditionalOrdersProvider provider) {
    final orderSummaries = provider.getMonthlyOrderSummary(selectedMonth);

    final double totalAmount =
        orderSummaries.fold(0.0, (sum, item) => sum + item.totalAmount);

    final int totalOrders =
        orderSummaries.fold(0, (sum, item) => sum + item.orderCount);

    final products = provider.getMonthlyProductSummary(selectedMonth);

    final int totalItems =
        products.fold(0, (sum, product) => sum + product.totalQuantity);

    final bool isDesktop = ResponsiveHelper(context).isDesktop;

    final summary = MonthlyTotalSummary(
      totalAmount: totalAmount,
      totalOrders: totalOrders,
      totalItems: totalItems,
    );

    final actions = [
      _buildMonthSelector(),
      if (!isAnita)
        IconButtonWidget(
          msg: "Export PDF",
          icon: Icons.picture_as_pdf_outlined,
          onTap: () => _exportProductWisePdf(provider),
        ),
      if (!isAnita)
        IconButtonWidget(
          msg: "Export Excel",
          icon: Icons.table_chart_outlined,
          onTap: () => _exportProductWiseExcel(provider),
        ),
      IconButtonWidget(
        msg: "Refresh",
        icon: Icons.refresh,
        onTap: () {
          provider.getShipmentList();
        },
      ),
    ];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
      child: isDesktop
          ? Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                summary,
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (int i = 0; i < actions.length; i++) ...[
                      if (i != 0) SizedBox(width: 0.7.w),
                      actions[i],
                    ],
                  ],
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Monthly summary at top
                Align(
                  alignment: Alignment.centerLeft,
                  child: summary,
                ),

                SizedBox(height: 1.h),

                // All actions aligned right
                Wrap(
                  alignment: WrapAlignment.end,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 1.w,
                  runSpacing: 0.8.h,
                  children: actions,
                ),
              ],
            ),
    );
  }

  // Widget _buildHeader(AdditionalOrdersProvider provider) {
  //   final orderSummaries = provider.getMonthlyOrderSummary(selectedMonth);
  //
  //   final double totalAmount =
  //       orderSummaries.fold(0.0, (sum, item) => sum + item.totalAmount);
  //
  //   final int totalOrders =
  //       orderSummaries.fold(0, (sum, item) => sum + item.orderCount);
  //
  //   final products = provider.getMonthlyProductSummary(selectedMonth);
  //
  //   final int totalItems =
  //       products.fold(0, (sum, product) => sum + product.totalQuantity);
  //
  //   return Padding(
  //     padding: EdgeInsets.only(right: 2.w, top: 1.h, left: 2.w),
  //     child: Row(
  //       mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //       children: [
  //         MonthlyTotalSummary(
  //           totalAmount: totalAmount,
  //           totalOrders: totalOrders,
  //           totalItems: totalItems,
  //         ),
  //         Row(
  //           mainAxisSize: MainAxisSize.min,
  //           children: [
  //             _buildMonthSelector(),
  //             if (!isAnita) ...[
  //               SizedBox(width: 1.w),
  //               IconButtonWidget(
  //                 msg: "Export PDF",
  //                 icon: Icons.picture_as_pdf_outlined,
  //                 onTap: () => _exportProductWisePdf(provider),
  //               ),
  //               SizedBox(width: 0.7.w),
  //               IconButtonWidget(
  //                 msg: "Export Excel",
  //                 icon: Icons.table_chart_outlined,
  //                 onTap: () => _exportProductWiseExcel(provider),
  //               ),
  //             ],
  //             SizedBox(width: 0.7.w),
  //             IconButtonWidget(
  //               msg: "Refresh",
  //               icon: Icons.refresh,
  //               onTap: () {
  //                 provider.getShipmentList();
  //               },
  //             ),
  //           ],
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildMonthSelector() {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: _selectMonth,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 1.2.w, vertical: 1.h),
        decoration: BoxDecoration(
          color: gSecondaryColor.withAlpha(18),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: gSecondaryColor.withAlpha(50)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.calendar_month_rounded,
              size: 2.2.h,
              color: gSecondaryColor,
            ),
            SizedBox(width: 0.6.w),
            Text(
              '${_monthName(selectedMonth)} ${selectedMonth.year}',
              style: TextStyle(
                fontSize: fontSize12,
                fontFamily: fontMedium,
                color: gBlackColor,
              ),
            ),
            SizedBox(width: 0.5.w),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 2.2.h,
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

    if (!mounted) return;

    setState(() {
      selectedMonth = DateTime(picked.year, picked.month);
      expandedProducts.clear();
    });
  }

  // PDF DOWNLOAD
  Future<void> _exportProductWisePdf(AdditionalOrdersProvider provider) async {
    final products = provider.getMonthlyProductSummary(selectedMonth);

    if (products.isEmpty) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No product data available to export')),
      );

      return;
    }

    final pdf = pw.Document();

    // ============================================================
    // TOTALS
    // ============================================================

    int totalQuantity = 0;
    double totalAmount = 0;

    for (final product in products) {
      totalQuantity += product.totalQuantity;
      totalAmount += product.totalAmount;
    }

    // ============================================================
    // PDF
    // ============================================================

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (context) {
          return [
            // ======================================================
            // TITLE
            // ======================================================

            pw.Text(
              'PRODUCT WISE SHIPPING SUMMARY',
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

            // ======================================================
            // OVERALL TOTAL
            // ======================================================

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
                    _productPdfCell(
                      'Total Products',
                      bold: true,
                    ),
                    _productPdfCell(
                      'Total Qty',
                      bold: true,
                    ),
                    _productPdfCell(
                      'Total Amount',
                      bold: true,
                    ),
                  ],
                ),
                pw.TableRow(
                  children: [
                    _productPdfCell(
                      products.length.toString(),
                    ),
                    _productPdfCell(
                      totalQuantity.toString(),
                    ),
                    _productPdfCell(
                      '₹${totalAmount.toStringAsFixed(2)}',
                    ),
                  ],
                ),
              ],
            ),

            pw.SizedBox(height: 22),

            // ======================================================
            // PRODUCT SUMMARY
            // ======================================================

            pw.Text(
              'Product Summary',
              style: pw.TextStyle(
                fontSize: 15,
                fontWeight: pw.FontWeight.bold,
              ),
            ),

            pw.SizedBox(height: 8),

            pw.TableHelper.fromTextArray(
              headers: [
                'Product',
                'Flavor',
                'Qty',
                'Days',
                'Amount',
              ],
              data: [
                ...products.map(
                  (product) {
                    final daily = provider.getProductDailySummary(
                      selectedMonth,
                      product.itemName,
                      product.flavorName,
                    );

                    return [
                      product.itemName,
                      product.flavorName ?? '-',
                      product.totalQuantity.toString(),
                      daily.length.toString(),
                      '₹${product.totalAmount.toStringAsFixed(2)}',
                    ];
                  },
                ),
                [
                  'TOTAL',
                  '',
                  totalQuantity.toString(),
                  '',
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
                fontSize: 8,
              ),
            ),

            pw.SizedBox(height: 25),

            // ======================================================
            // DAILY DETAILS
            // ======================================================

            pw.Text(
              'Product Daily Details',
              style: pw.TextStyle(
                fontSize: 15,
                fontWeight: pw.FontWeight.bold,
              ),
            ),

            pw.SizedBox(height: 8),

            ...products.map(
              (product) {
                final daily = provider.getProductDailySummary(
                  selectedMonth,
                  product.itemName,
                  product.flavorName,
                );

                if (daily.isEmpty) {
                  return pw.SizedBox();
                }

                return pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.SizedBox(height: 10),
                    pw.Text(
                      product.flavorName == null || product.flavorName!.isEmpty
                          ? product.itemName
                          : '${product.itemName} - ${product.flavorName}',
                      style: pw.TextStyle(
                        fontSize: 11,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 5),
                    pw.TableHelper.fromTextArray(
                      headers: [
                        'Date',
                        'Qty',
                        'Amount',
                      ],
                      data: [
                        ...daily.map(
                          (day) => [
                            _formatDate(day.date),
                            day.quantity.toString(),
                            '₹${day.totalAmount.toStringAsFixed(2)}',
                          ],
                        ),
                        [
                          'Product Total',
                          product.totalQuantity.toString(),
                          '₹${product.totalAmount.toStringAsFixed(2)}',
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
              },
            ),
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

  pw.Widget _productPdfCell(String text, {bool bold = false}) {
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

  // EXCEL DOWNLOAD
  Future<void> _exportProductWiseExcel(
      AdditionalOrdersProvider provider) async {
    final products = provider.getMonthlyProductSummary(selectedMonth);

    if (products.isEmpty) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No product data available to export')),
      );

      return;
    }

    // ============================================================
    // CREATE EXCEL
    // ============================================================

    final excelFile = excel.Excel.createExcel();

    // Remove default sheet.
    final defaultSheet = excelFile.getDefaultSheet();

    if (defaultSheet != null) {
      excelFile.delete(defaultSheet);
    }

    // ============================================================
    // PRODUCT SUMMARY SHEET
    // ============================================================

    final summarySheet = excelFile['Product Summary'];

    int totalQuantity = 0;
    double totalAmount = 0;

    for (final product in products) {
      totalQuantity += product.totalQuantity;
      totalAmount += product.totalAmount;
    }

    // ============================================================
    // TITLE
    // ============================================================

    summarySheet
        .cell(
          excel.CellIndex.indexByString('A1'),
        )
        .value = excel.TextCellValue(
      'PRODUCT WISE SHIPPING SUMMARY',
    );

    summarySheet
        .cell(
          excel.CellIndex.indexByString('A2'),
        )
        .value = excel.TextCellValue(
      '${_monthName(selectedMonth)} ${selectedMonth.year}',
    );

    // ============================================================
    // HEADERS
    // ============================================================

    summarySheet.appendRow([
      excel.TextCellValue('Product'),
      excel.TextCellValue('Flavor'),
      excel.TextCellValue('Qty'),
      excel.TextCellValue('Days'),
      excel.TextCellValue('Amount'),
    ]);

    // ============================================================
    // PRODUCT DATA
    // ============================================================

    for (final product in products) {
      final daily = provider.getProductDailySummary(
        selectedMonth,
        product.itemName,
        product.flavorName,
      );

      summarySheet.appendRow([
        excel.TextCellValue(product.itemName),
        excel.TextCellValue(product.flavorName ?? '-'),
        excel.IntCellValue(product.totalQuantity),
        excel.IntCellValue(daily.length),
        excel.DoubleCellValue(product.totalAmount),
      ]);
    }

    // ============================================================
    // TOTAL
    // ============================================================

    summarySheet.appendRow([
      excel.TextCellValue('TOTAL'),
      excel.TextCellValue(''),
      excel.IntCellValue(totalQuantity),
      excel.TextCellValue(''),
      excel.DoubleCellValue(totalAmount),
    ]);

    // ============================================================
    // DAILY DETAILS SHEET
    // ============================================================

    final dailySheet = excelFile['Daily Details'];

    dailySheet.appendRow([
      excel.TextCellValue('Product'),
      excel.TextCellValue('Flavor'),
      excel.TextCellValue('Date'),
      excel.TextCellValue('Qty'),
      excel.TextCellValue('Amount'),
    ]);

    // ============================================================
    // DAILY DATA
    // ============================================================

    for (final product in products) {
      final daily = provider.getProductDailySummary(
        selectedMonth,
        product.itemName,
        product.flavorName,
      );

      for (final day in daily) {
        dailySheet.appendRow([
          excel.TextCellValue(product.itemName),
          excel.TextCellValue(product.flavorName ?? '-'),
          excel.TextCellValue(_formatDate(day.date)),
          excel.IntCellValue(day.quantity),
          excel.DoubleCellValue(day.totalAmount),
        ]);
      }

      // Product total
      dailySheet.appendRow([
        excel.TextCellValue(product.itemName),
        excel.TextCellValue(product.flavorName ?? '-'),
        excel.TextCellValue('Product Total'),
        excel.IntCellValue(product.totalQuantity),
        excel.DoubleCellValue(product.totalAmount),
      ]);
    }

    // ============================================================
    // ENCODE
    // ============================================================

    final bytes = excelFile.encode();

    if (bytes == null) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to create Excel file')));

      return;
    }

    // ============================================================
    // DOWNLOAD XLSX
    // ============================================================

    await FileSaver.instance.saveFile(
      name: 'product_wise_summary_${selectedMonth.year}_${selectedMonth.month}',
      bytes: Uint8List.fromList(bytes),
      fileExtension: 'xlsx',
      mimeType: MimeType.microsoftExcel,
    );
  }

  ///

  Widget _buildProductCard(ProductOrderSummary product,
      List<ProductDailySummary> daily, bool isExpanded) {
    final key = _productKey(product.itemName, product.flavorName);

    return Container(
      margin: EdgeInsets.only(bottom: 1.2.h),
      decoration: BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey.withAlpha(25),
        ),
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              setState(() {
                if (isExpanded) {
                  expandedProducts.remove(key);
                } else {
                  expandedProducts.add(key);
                }
              });
            },
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 1.5.w,
                vertical: 1.3.h,
              ),
              child: Row(
                children: [
                  // ─────────────────────────────
                  // PRODUCT ICON
                  // ─────────────────────────────
                  Container(
                    width: 4.8.h,
                    height: 4.8.h,
                    decoration: BoxDecoration(
                      color: gSecondaryColor.withAlpha(15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.inventory_2_outlined,
                      color: gSecondaryColor,
                      size: 2.2.h,
                    ),
                  ),

                  SizedBox(width: 1.1.w),

                  // ─────────────────────────────
                  // PRODUCT NAME + DETAILS
                  // ─────────────────────────────
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          product.itemName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: fontSize13,
                            fontFamily: fontBold,
                            color: gBlackColor,
                          ),
                        ),
                        SizedBox(height: 0.35.h),
                        Row(
                          children: [
                            Text(
                              '${product.totalQuantity} Qty',
                              style: TextStyle(
                                fontSize: fontSize10,
                                fontFamily: fontBook,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 0.5.w,
                              ),
                              child: Text(
                                '•',
                                style: TextStyle(
                                  fontSize: fontSize10,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ),
                            Text(
                              '${daily.length} Days',
                              style: TextStyle(
                                fontSize: fontSize10,
                                fontFamily: fontBook,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // ─────────────────────────────
                  // AMOUNT + VIEW DAYS
                  // ─────────────────────────────
                  SizedBox(width: 1.w),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (!isAnita) ...[
                        Text(
                          _formatAmount(product.totalAmount),
                          style: TextStyle(
                            fontSize: fontSize13,
                            fontFamily: fontBold,
                            color: gSecondaryColor,
                          ),
                        ),
                        SizedBox(height: 0.35.h),
                      ],
                      Text(
                        isExpanded ? 'Hide Days' : 'View Days',
                        style: TextStyle(
                          fontSize: fontSize09,
                          fontFamily: fontMedium,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(width: 1.w),

                  // ─────────────────────────────
                  // ARROW
                  // ─────────────────────────────
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    size: 2.5.h,
                    color: gBlackColor,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded)
            _buildProductDailySection(
              daily,
              product,
            ),
        ],
      ),
    );
  }

  Widget _buildProductDailySection(
      List<ProductDailySummary> daily, ProductOrderSummary product) {
    if (daily.isEmpty) {
      return Column(
        children: [
          Divider(
            height: 1,
            color: Colors.grey.withAlpha(50),
          ),
          Padding(
            padding: EdgeInsets.all(2.h),
            child: Text(
              'No sales details available',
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

    // Header + dates + product total
    final tableRowCount = daily.length + 2;

    final tableHeight = tableRowCount * 52.0;

    return Column(
      children: [
        // 🔹 Divider before expanded table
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
                'Date',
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
                ...daily.map(
                  (day) {
                    return [
                      Text(
                        _formatDate(day.date),
                        style: TextStyle(
                          fontFamily: fontMedium,
                          fontSize: fontSize11,
                          color: gBlackColor,
                        ),
                      ),
                      Text(
                        day.quantity.toString(),
                        style: TextStyle(
                          fontFamily: fontMedium,
                          fontSize: fontSize11,
                          color: gBlackColor,
                        ),
                      ),
                      if (!isAnita)
                        Text(
                          _formatAmount(
                            day.totalAmount,
                          ),
                          style: TextStyle(
                            fontFamily: fontMedium,
                            fontSize: fontSize11,
                            color: gBlackColor,
                          ),
                        ),
                    ];
                  },
                ),

                // 🔹 LAST ROW = PRODUCT TOTAL
                [
                  Text(
                    'Product Total',
                    style: TextStyle(
                      fontFamily: fontBold,
                      fontSize: fontSize11,
                      color: gBlackColor,
                    ),
                  ),
                  Text(
                    product.totalQuantity.toString(),
                    style: TextStyle(
                      fontFamily: fontBold,
                      fontSize: fontSize11,
                      color: gBlackColor,
                    ),
                  ),
                  if (!isAnita)
                    Text(
                      _formatAmount(
                        product.totalAmount,
                      ),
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
}
