import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'package:excel/excel.dart' as excel;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../../controller/model/additional_order_models/get_additional_order_model.dart';
import '../../../../controller/providers/additional_orders_provider.dart';
import '../../../../utils/common_screen_widget.dart';
import '../../../../utils/constants.dart';
import '../../../../utils/shipping_member_storage.dart';
import '../../../../widgets/action_buttons/icon_button.dart';
import '../../../../widgets/common_empty_state.dart';
import '../../../additional_order_screens/widgets/order_flags_timeline.dart';
import '../../widgets/monthly_total_summary.dart';

class OrientationAnalytics extends StatefulWidget {
  const OrientationAnalytics({super.key});

  @override
  State<OrientationAnalytics> createState() => _OrientationAnalyticsState();
}

class _OrientationAnalyticsState extends State<OrientationAnalytics> {
  final bool isAnita = ShippingMemberStorage.isAnitaUser;

  DateTime selectedMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
  );

  String? _expandedOrderId;

  static const Color _primary = Color(0xFF5146E5);
  static const Color _secondary = Color(0xFF0891B2);
  static const Color _surface = Color(0xFFF7F8FC);
  static const Color _textColor = Color(0xFF20243A);
  static const Color _muted = Color(0xFF7B8196);

  // ----------------------------------------------------------
  // HELPERS
  // ----------------------------------------------------------

  String _safe(String? value, [String fallback = 'Not available']) {
    final text = value?.trim() ?? '';

    if (text.isEmpty || text.toLowerCase() == 'null') {
      return fallback;
    }

    return text;
  }

  DateTime? _parseDate(String? value) {
    if (value == null ||
        value.trim().isEmpty ||
        value.toLowerCase() == 'null') {
      return null;
    }

    try {
      return DateTime.parse(value).toLocal();
    } catch (_) {
      return null;
    }
  }

  String _formatDate(String? value) {
    final date = _parseDate(value);

    if (date == null) return 'Date unavailable';

    return DateFormat('dd MMM yyyy').format(date);
  }

  // ----------------------------------------------------------
  // TOTAL ITEMS
  // ----------------------------------------------------------

  int getTotalItems(List<AdditionalOrders> orders) {
    int total = 0;

    for (final order in orders) {
      final products = order.productDetails ?? [];

      for (final product in products) {
        total += int.tryParse(product.itemQty ?? '0') ?? 0;
      }
    }

    return total;
  }

  List<AdditionalOrders> _getOrientationOrdersForExport(
    AdditionalOrdersProvider provider,
  ) {
    final orders = provider.orders.where((order) {
      if (order.isOrientationUser != 1) return false;

      final date = _parseDate(order.createdAt);

      return date != null &&
          date.year == selectedMonth.year &&
          date.month == selectedMonth.month;
    }).toList();

    orders.sort((a, b) {
      final dateA = _parseDate(a.createdAt);
      final dateB = _parseDate(b.createdAt);

      if (dateA == null) return 1;
      if (dateB == null) return -1;

      return dateA.compareTo(dateB);
    });

    return orders;
  }

  String _formatExportDate(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date);
  }

  Map<String, List<AdditionalOrders>> _groupOrientationOrdersByDate(
    List<AdditionalOrders> orders,
  ) {
    final Map<String, List<AdditionalOrders>> grouped = {};

    for (final order in orders) {
      final date = _parseDate(order.createdAt);
      if (date == null) continue;

      final key = DateFormat('yyyy-MM-dd').format(date);

      grouped.putIfAbsent(key, () => []);
      grouped[key]!.add(order);
    }

    return grouped;
  }

  int _getExportTotalItems(List<AdditionalOrders> orders) {
    return getTotalItems(orders);
  }

  double _getExportTotalAmount(List<AdditionalOrders> orders) {
    return orders.fold<double>(
      0,
      (sum, order) => sum + (double.tryParse(order.totalAmount ?? '0') ?? 0),
    );
  }

  pw.Widget _pdfCell(
    String value, {
    bool bold = false,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(
        value,
        style: pw.TextStyle(
          fontSize: 9,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AdditionalOrdersProvider>(
      builder: (context, provider, _) {
        // Only orientation-completed users for selected month
        final List<AdditionalOrders> completedOrders =
            provider.orders.where((order) {
          if (order.isOrientationUser != 1) return false;

          final date = _parseDate(order.createdAt);

          return date != null &&
              date.year == selectedMonth.year &&
              date.month == selectedMonth.month;
        }).toList();

        // Latest users first
        completedOrders.sort((a, b) {
          final dateA = _parseDate(a.createdAt);
          final dateB = _parseDate(b.createdAt);

          if (dateA == null) return 1;
          if (dateB == null) return -1;

          return dateB.compareTo(dateA);
        });

        return Column(
          children: [
            _buildHeader(provider),
            Expanded(
              child: completedOrders.isEmpty
                  ? const CommonEmptyState(
                      title: 'No completed orientations',
                      message:
                          'There are no completed orientations for this month.',
                      icon: Icons.calendar_view_day_rounded,
                    )
                  : ListView.builder(
                      padding: EdgeInsets.symmetric(
                        horizontal: 1.5.w,
                        vertical: 1.h,
                      ),
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: completedOrders.length,
                      itemBuilder: (context, index) {
                        final order = completedOrders[index];

                        final orderId =
                            order.id?.toString() ?? 'orientation-$index';

                        final isExpanded = _expandedOrderId == orderId;

                        return _buildUserCard(
                          order,
                          index,
                          orderId,
                          isExpanded,
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  // ----------------------------------------------------------
  // SUMMARY HEADER
  // ----------------------------------------------------------
  List<AdditionalOrders> _getOrientationOrdersForMonth(
      AdditionalOrdersProvider provider) {
    return provider.orders.where((order) {
      if (order.isOrientationUser != 1) return false;

      final orderDate = _parseDate(order.createdAt);
      if (orderDate == null) return false;

      return orderDate.year == selectedMonth.year &&
          orderDate.month == selectedMonth.month;
    }).toList();
  }

  Widget _buildHeader(AdditionalOrdersProvider provider) {
    final monthOrders = _getOrientationOrdersForMonth(provider);

    final double monthlyTotal = monthOrders.fold<double>(
      0.0,
      (sum, order) => sum + (double.tryParse(order.totalAmount ?? '0') ?? 0.0),
    );

    final int totalOrders = monthOrders.length;
    final int totalItems = getTotalItems(monthOrders);

    final bool isMobile = MediaQuery.of(context).size.width < 600;

    final summary = MonthlyTotalSummary(
      totalAmount: monthlyTotal,
      totalOrders: totalOrders,
      totalItems: totalItems,
    );

    final actions = [
      _buildMonthSelector(),
      if (!isAnita)
        IconButtonWidget(
          msg: "Export PDF",
          icon: Icons.picture_as_pdf_outlined,
          onTap: () => _exportPdf(provider),
        ),
      if (!isAnita)
        IconButtonWidget(
          msg: "Export Excel",
          icon: Icons.table_chart_outlined,
          onTap: () => _exportExcel(provider),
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
      padding: EdgeInsets.symmetric(
        horizontal: 2.w,
        vertical: 1.h,
      ),
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // SUMMARY TOP
                Align(
                  alignment: Alignment.centerLeft,
                  child: summary,
                ),

                SizedBox(height: 1.h),

                // ACTIONS BOTTOM - RIGHT
                Wrap(
                  alignment: WrapAlignment.end,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 1.w,
                  runSpacing: 0.8.h,
                  children: actions,
                ),
              ],
            )
          : Row(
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
            ),
    );
  }

  // Widget _buildHeader(AdditionalOrdersProvider provider) {
  //   final monthOrders = _getOrientationOrdersForMonth(provider);
  //
  //   final monthlyTotal = monthOrders.fold<double>(
  //     0.0,
  //     (sum, order) {
  //       final amount = double.tryParse(
  //             order.totalAmount?.toString() ?? '0',
  //           ) ??
  //           0.0;
  //
  //       return sum + amount;
  //     },
  //   );
  //
  //   final totalOrders = monthOrders.length;
  //
  //   final totalItems = getTotalItems(monthOrders);
  //
  //   return Padding(
  //     padding: EdgeInsets.only(
  //       right: 2.w,
  //       top: 1.h,
  //       left: 2.w,
  //     ),
  //     child: Row(
  //       mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //       children: [
  //         MonthlyTotalSummary(
  //           totalAmount: monthlyTotal,
  //           totalOrders: totalOrders,
  //           totalItems: totalItems,
  //         ),
  //         Row(
  //           children: [
  //             _buildMonthSelector(),
  //             if (!isAnita) ...[
  //               SizedBox(width: 1.w),
  //               IconButtonWidget(
  //                 msg: "Export PDF",
  //                 icon: Icons.picture_as_pdf_outlined,
  //                 onTap: () => _exportPdf(provider),
  //               ),
  //               SizedBox(width: .7.w),
  //               IconButtonWidget(
  //                 msg: "Export Excel",
  //                 icon: Icons.table_chart_outlined,
  //                 onTap: () => _exportExcel(provider),
  //               ),
  //             ],
  //             SizedBox(width: .7.w),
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

  Future<void> _exportPdf(AdditionalOrdersProvider provider) async {
    // Anita should not export
    if (isAnita) return;

    final orders = _getOrientationOrdersForExport(provider);

    if (orders.isEmpty) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No orientation data available to export'),
        ),
      );
      return;
    }

    final groupedOrders = _groupOrientationOrdersByDate(orders);

    final totalOrders = orders.length;
    final totalItems = _getExportTotalItems(orders);
    final totalAmount = _getExportTotalAmount(orders);

    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (context) {
          return [
            // TITLE
            pw.Text(
              'ORIENTATION USER REPORT',
              style: pw.TextStyle(
                fontSize: 20,
                fontWeight: pw.FontWeight.bold,
              ),
            ),

            pw.SizedBox(height: 5),

            pw.Text(
              DateFormat('MMMM yyyy').format(selectedMonth),
              style: const pw.TextStyle(fontSize: 12),
            ),

            pw.SizedBox(height: 18),

            // OVERALL SUMMARY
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
                    _pdfCell('Total Users', bold: true),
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

            pw.SizedBox(height: 22),

            // DATE-WISE CUSTOMER DETAILS
            pw.Text(
              'Date-wise Orientation Details',
              style: pw.TextStyle(
                fontSize: 15,
                fontWeight: pw.FontWeight.bold,
              ),
            ),

            pw.SizedBox(height: 10),

            ...groupedOrders.entries.map((entry) {
              final dateOrders = entry.value;

              final date = _parseDate(
                dateOrders.first.createdAt,
              );

              final dateItems = _getExportTotalItems(dateOrders);

              final dateAmount = _getExportTotalAmount(dateOrders);

              return pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.SizedBox(height: 12),
                  pw.Container(
                    width: double.infinity,
                    padding: const pw.EdgeInsets.all(8),
                    color: PdfColors.grey200,
                    child: pw.Text(
                      '${date == null ? entry.key : _formatExportDate(date)}'
                      '  |  ${dateOrders.length} Users'
                      '  |  $dateItems Items'
                      '  |  ₹${dateAmount.toStringAsFixed(2)}',
                      style: pw.TextStyle(
                        fontSize: 11,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                  pw.SizedBox(height: 8),
                  ...dateOrders.map((order) {
                    final products = order.productDetails ?? [];

                    return pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          _safe(order.name, 'Unknown Customer'),
                          style: pw.TextStyle(
                            fontSize: 11,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.Text(
                          'Phone: ${_safe(order.phone)}',
                          style: const pw.TextStyle(fontSize: 9),
                        ),
                        pw.Text(
                          'Email: ${_safe(order.email)}',
                          style: const pw.TextStyle(fontSize: 9),
                        ),
                        pw.SizedBox(height: 5),
                        if (products.isNotEmpty)
                          pw.TableHelper.fromTextArray(
                            headers: [
                              'Product',
                              'Flavor',
                              'Qty',
                              'Price',
                            ],
                            data: products.map((product) {
                              final qty = int.tryParse(
                                    product.itemQty ?? '0',
                                  ) ??
                                  0;

                              final price = double.tryParse(
                                    product.itemPrice ?? '0',
                                  ) ??
                                  0;

                              return [
                                _safe(
                                  product.itemName,
                                  'Unknown Product',
                                ),
                                _safe(product.flavorName, '-'),
                                qty.toString(),
                                '₹${(price * qty).toStringAsFixed(2)}',
                              ];
                            }).toList(),
                            headerStyle: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold,
                            ),
                            headerDecoration: const pw.BoxDecoration(
                              color: PdfColors.grey100,
                            ),
                            cellPadding: const pw.EdgeInsets.all(5),
                            cellStyle: const pw.TextStyle(
                              fontSize: 8,
                            ),
                          )
                        else
                          pw.Text(
                            'No product details available',
                            style: const pw.TextStyle(
                              fontSize: 9,
                            ),
                          ),
                        pw.SizedBox(height: 5),
                        pw.Align(
                          alignment: pw.Alignment.centerRight,
                          child: pw.Text(
                            'Order Total: ₹${(double.tryParse(order.totalAmount ?? '0') ?? 0).toStringAsFixed(2)}',
                            style: pw.TextStyle(
                              fontSize: 9,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                        ),
                        pw.Divider(
                          color: PdfColors.grey300,
                        ),
                        pw.SizedBox(height: 8),
                      ],
                    );
                  }),
                ],
              );
            }),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
    );
  }

  Future<void> _exportExcel(AdditionalOrdersProvider provider) async {
    // Anita should not export
    if (isAnita) return;

    final orders = _getOrientationOrdersForExport(provider);

    if (orders.isEmpty) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No orientation data available to export'),
        ),
      );
      return;
    }

    final groupedOrders = _groupOrientationOrdersByDate(orders);

    final excelFile = excel.Excel.createExcel();

    // REMOVE DEFAULT SHEET
    final defaultSheet = excelFile.getDefaultSheet();

    if (defaultSheet != null) {
      excelFile.delete(defaultSheet);
    }

    // ============================================================
    // SUMMARY SHEET
    // ============================================================

    final summarySheet = excelFile['Summary'];

    final totalOrders = orders.length;
    final totalItems = _getExportTotalItems(orders);
    final totalAmount = _getExportTotalAmount(orders);

    summarySheet
        .cell(
          excel.CellIndex.indexByString('A1'),
        )
        .value = excel.TextCellValue(
      'ORIENTATION USER REPORT',
    );

    summarySheet
        .cell(
          excel.CellIndex.indexByString('A2'),
        )
        .value = excel.TextCellValue(
      DateFormat('MMMM yyyy').format(selectedMonth),
    );

    summarySheet.appendRow([
      excel.TextCellValue('Date'),
      excel.TextCellValue('Users'),
      excel.TextCellValue('Items'),
      excel.TextCellValue('Amount'),
    ]);

    // DATE-WISE SUMMARY
    for (final entry in groupedOrders.entries) {
      final dateOrders = entry.value;

      final date = _parseDate(dateOrders.first.createdAt);

      summarySheet.appendRow([
        excel.TextCellValue(
          date == null ? entry.key : _formatExportDate(date),
        ),
        excel.IntCellValue(dateOrders.length),
        excel.IntCellValue(
          _getExportTotalItems(dateOrders),
        ),
        excel.DoubleCellValue(
          _getExportTotalAmount(dateOrders),
        ),
      ]);
    }

    // GRAND TOTAL
    summarySheet.appendRow([
      excel.TextCellValue('TOTAL'),
      excel.IntCellValue(totalOrders),
      excel.IntCellValue(totalItems),
      excel.DoubleCellValue(totalAmount),
    ]);

    // ============================================================
    // PRODUCT DETAILS SHEET
    // ============================================================

    final productSheet = excelFile['Product Details'];

    productSheet.appendRow([
      excel.TextCellValue('Date'),
      excel.TextCellValue('Customer Name'),
      excel.TextCellValue('Phone'),
      excel.TextCellValue('Email'),
      excel.TextCellValue('Product'),
      excel.TextCellValue('Flavor'),
      excel.TextCellValue('Qty'),
      excel.TextCellValue('Price'),
      excel.TextCellValue('Order Total'),
    ]);

    for (final entry in groupedOrders.entries) {
      final dateOrders = entry.value;

      for (final order in dateOrders) {
        final date = _parseDate(order.createdAt);

        final formattedDate =
            date == null ? entry.key : _formatExportDate(date);

        final products = order.productDetails ?? [];

        if (products.isEmpty) {
          productSheet.appendRow([
            excel.TextCellValue(formattedDate),
            excel.TextCellValue(
              _safe(order.name, 'Unknown Customer'),
            ),
            excel.TextCellValue(_safe(order.phone)),
            excel.TextCellValue(_safe(order.email)),
            excel.TextCellValue('No products'),
            excel.TextCellValue('-'),
            excel.IntCellValue(0),
            excel.DoubleCellValue(0),
            excel.DoubleCellValue(
              double.tryParse(order.totalAmount ?? '0') ?? 0,
            ),
          ]);

          continue;
        }

        for (final product in products) {
          final qty = int.tryParse(
                product.itemQty ?? '0',
              ) ??
              0;

          final price = double.tryParse(
                product.itemPrice ?? '0',
              ) ??
              0;

          productSheet.appendRow([
            excel.TextCellValue(formattedDate),
            excel.TextCellValue(
              _safe(order.name, 'Unknown Customer'),
            ),
            excel.TextCellValue(_safe(order.phone)),
            excel.TextCellValue(_safe(order.email)),
            excel.TextCellValue(
              _safe(product.itemName, 'Unknown Product'),
            ),
            excel.TextCellValue(
              _safe(product.flavorName, '-'),
            ),
            excel.IntCellValue(qty),
            excel.DoubleCellValue(price),
            excel.DoubleCellValue(price * qty),
          ]);
        }
      }
    }

    // ============================================================
    // ENCODE
    // ============================================================

    final bytes = excelFile.encode();

    if (bytes == null) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to create Excel file'),
        ),
      );

      return;
    }

    // ============================================================
    // DOWNLOAD / SHARE
    // ============================================================

    await Printing.sharePdf(
      bytes: Uint8List.fromList(bytes),
      filename:
          'orientation_report_${selectedMonth.year}_${selectedMonth.month}.xlsx',
    );
  }
  // ----------------------------------------------------------
  // SUMMARY ITEM
  // ----------------------------------------------------------

  Widget _buildSummaryItem(String title, String value, IconData icon) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 1.2.w,
        vertical: 0.9.h,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Colors.grey.withAlpha(35),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: gSecondaryColor,
            size: 2.h,
          ),
          SizedBox(width: 0.5.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: fontSize09,
                  color: Colors.grey.shade600,
                  fontFamily: fontBook,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: fontSize11,
                  color: gBlackColor,
                  fontFamily: fontBold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  // MONTH SELECTOR
  // ----------------------------------------------------------
  Widget _buildMonthSelector() {
    final bool isMobile = MediaQuery.of(context).size.width < 600;

    return InkWell(
      borderRadius: BorderRadius.circular(9),
      onTap: _selectMonth,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 2.w : 1.2.w,
          vertical: isMobile ? 0.9.h : 0.8.h,
        ),
        decoration: BoxDecoration(
          color: gWhiteColor,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: gSecondaryColor.withAlpha(65),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.calendar_month_rounded,
              size: 2.h,
              color: gSecondaryColor,
            ),
            SizedBox(width: 0.7.w),
            Text(
              DateFormat('MMM yyyy').format(selectedMonth),
              style: TextStyle(
                fontSize: fontSize11,
                fontFamily: fontMedium,
                color: gBlackColor,
              ),
            ),
            SizedBox(width: 0.5.w),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 2.h,
              color: gSecondaryColor,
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
      'Jan', 'Feb', 'Mar',
      'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep',
      'Oct', 'Nov', 'Dec',
    ];

    final picked = await showDialog<DateTime>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, dialogSetState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Container(
                width: 340,
                padding: EdgeInsets.all(2.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // HEADER
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Select Month',
                          style: TextStyle(
                            fontSize: fontSize14,
                            fontFamily: fontBold,
                            color: gBlackColor,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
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
                                fontSize: fontSize13,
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

                    // MONTH GRID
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

                        final isDisabled =
                            selectedYear > now.year ||
                                (selectedYear == now.year &&
                                    month > now.month);

                        return InkWell(
                          borderRadius: BorderRadius.circular(9),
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
                              borderRadius: BorderRadius.circular(9),
                              border: Border.all(
                                color: isSelected
                                    ? gSecondaryColor
                                    : Colors.grey.withAlpha(40),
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

                    SizedBox(height: 1.5.h),

                    // FOOTER
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(dialogContext);
                          },
                          child: const Text('Cancel'),
                        ),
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

    if (picked == null || !mounted) return;

    setState(() {
      selectedMonth = DateTime(picked.year, picked.month);
      _expandedOrderId = null;
    });
  }

  // ----------------------------------------------------------
  // USER CARD
  // ----------------------------------------------------------

  Widget _buildUserCard(
      AdditionalOrders order, int index, String orderId, bool isExpanded) {
    final name = _safe(order.name, 'Unknown Customer');
    final phone = _safe(order.phone);
    final email = _safe(order.email);

    final initial =
        name == 'Unknown Customer' ? '?' : name.substring(0, 1).toUpperCase();

    return TweenAnimationBuilder<double>(
      key: ValueKey('orientation-$orderId'),
      tween: Tween(begin: 0, end: 1),
      duration: Duration(
        milliseconds: 300 + (index.clamp(0, 8) * 40).toInt(),
      ),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 1.3.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: isExpanded
                ? _primary.withValues(alpha: 0.45)
                : const Color(0xFFEAECF3),
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1E293B).withValues(alpha: 0.035),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(17),
              onTap: () {
                setState(() {
                  // Only one user can expand at a time
                  _expandedOrderId = isExpanded ? null : orderId;
                });
              },
              child: Padding(
                padding: EdgeInsets.all(1.6.w),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 5.5.h,
                      height: 5.5.h,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF6366F1),
                            Color(0xFF8B5CF6),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Center(
                        child: Text(
                          initial,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 19.dp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 1.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: TextStyle(
                              color: _textColor,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 0.8.h),
                          SelectableText(
                            '$phone | $email',
                            style: AllListText().otherText(),
                          ),
                          SizedBox(height: 0.8.h),
                          _buildUserOrderSummary(order),
                          SizedBox(height: 0.8.h),
                          OrderUserFlagsTimeline(
                            isProgramUser: order.isProgramUser,
                            isOrientationUser: order.isOrientationUser,
                            isFeedbackUser: order.isFeedbackUser,
                            signupDate: order.signupDate,
                            orientationDate: order.orientationDate,
                            feedbackCallDate: order.feedbackCallDate,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 1.w),
                    AnimatedRotation(
                      turns: isExpanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 250),
                      child: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: _primary,
                        size: 24,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Product details only when expanded
            AnimatedSize(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeInOutCubic,
              alignment: Alignment.topCenter,
              child: isExpanded
                  ? Column(
                      children: [
                        const Divider(
                          height: 1,
                          color: Color(0xFFEAECF3),
                        ),
                        _buildProductDetails(order),
                      ],
                    )
                  : const SizedBox(
                      width: double.infinity,
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserOrderSummary(AdditionalOrders order) {
    final itemCount = getTotalItems([order]);

    final amount = double.tryParse(
          order.totalAmount?.toString() ?? '0',
        ) ??
        0.0;

    return Padding(
      padding: EdgeInsets.only(top: 0.8.h),
      child: Wrap(
        spacing: 0.6.w,
        runSpacing: 0.5.h,
        children: [
          _buildSummaryItem(
            'Orders',
            '1',
            Icons.receipt_long_outlined,
          ),
          _buildSummaryItem(
            'Items',
            itemCount.toString(),
            Icons.shopping_bag_outlined,
          ),
          _buildSummaryItem(
            'Amount',
            '₹${NumberFormat('#,##,##0.##').format(amount)}',
            Icons.currency_rupee_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildUserStat({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          icon,
          size: 17,
          color: color,
        ),
        SizedBox(width: 0.5.w),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 8.5.sp,
                  color: _muted,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 0.2.h),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5.sp,
                  color: _textColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ----------------------------------------------------------
  // PRODUCT DETAILS
  // ----------------------------------------------------------

  Widget _buildProductDetails(AdditionalOrders order) {
    final products = order.productDetails ?? [];
    final amount = double.tryParse(order.totalAmount ?? '0') ?? 0;

    return Padding(
      padding: EdgeInsets.all(1.6.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.shopping_bag_outlined,
                color: _secondary,
                size: 18,
              ),
              SizedBox(width: 0.6.w),
              Text(
                'Products (${products.length})',
                style: TextStyle(
                  color: _textColor,
                  fontSize: 10.5.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Text(
                _formatDate(order.createdAt),
                style: TextStyle(
                  color: _muted,
                  fontSize: 9.sp,
                ),
              ),
            ],
          ),
          SizedBox(height: 1.h),

          if (products.isEmpty)
            _buildNoProducts()
          else
            ...List.generate(
              products.length,
              (productIndex) {
                final product = products[productIndex];

                final productName = _safe(product.itemName, 'Unknown Product');

                final flavor = _safe(product.flavorName, '');

                final quantity = int.tryParse(product.itemQty ?? '0') ?? 0;

                final price = double.tryParse(product.itemPrice ?? '0') ?? 0;

                return Container(
                  margin: EdgeInsets.only(bottom: 0.8.h),
                  padding: EdgeInsets.all(1.1.w),
                  decoration: BoxDecoration(
                    color: _surface,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 3.5.h,
                        height: 3.5.h,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: const Icon(
                          Icons.inventory_2_outlined,
                          color: _primary,
                          size: 18,
                        ),
                      ),
                      SizedBox(width: 1.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              productName,
                              style: TextStyle(
                                color: _textColor,
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (flavor.isNotEmpty) ...[
                              SizedBox(height: 0.3.h),
                              Text(
                                flavor,
                                style: TextStyle(
                                  color: _muted,
                                  fontSize: 8.5.sp,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 0.9.w,
                          vertical: 0.6.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(0xFFEAECF3),
                          ),
                        ),
                        child: Text(
                          'Qty $quantity',
                          style: TextStyle(
                            color: _textColor,
                            fontSize: 9.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      SizedBox(width: 1.w),
                      SizedBox(
                        width: 8.w,
                        child: Text(
                          '₹${NumberFormat('#,##,##0.##').format(price * quantity)}',
                          textAlign: TextAlign.end,
                          style: TextStyle(
                            color: _textColor,
                            fontSize: 9.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

          SizedBox(height: 0.8.h),

          // Order total
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: 1.4.w,
              vertical: 1.2.h,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFEEF2FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.receipt_long_rounded,
                  color: _primary,
                  size: 19,
                ),
                SizedBox(width: 0.7.w),
                Text(
                  'Order Total',
                  style: TextStyle(
                    color: _textColor,
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Text(
                  '₹${NumberFormat('#,##,##0.##').format(amount)}',
                  style: TextStyle(
                    color: _primary,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  // NO PRODUCTS
  // ----------------------------------------------------------

  Widget _buildNoProducts() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(1.5.w),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        'No product details available for this order.',
        style: TextStyle(
          color: _muted,
          fontSize: 9.5.sp,
        ),
      ),
    );
  }
}
