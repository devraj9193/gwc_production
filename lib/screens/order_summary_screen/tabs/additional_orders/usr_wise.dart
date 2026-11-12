import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';
import 'dart:typed_data';

import 'package:excel/excel.dart' as excel;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../../../controller/providers/additional_orders_provider.dart';
import '../../../../../utils/constants.dart';
import '../../../../utils/responsive_helper.dart';
import '../../../../utils/shipping_member_storage.dart';
import '../../../../widgets/action_buttons/icon_button.dart';
import '../../../../widgets/common_empty_state.dart';
import '../../../../widgets/common_search_bar.dart';
import '../../../../widgets/table_widgets/common_table.dart';
import '../../widgets/monthly_total_summary.dart';

class UserWise extends StatefulWidget {
  const UserWise({super.key});

  @override
  State<UserWise> createState() => _UserWiseState();
}

class _UserWiseState extends State<UserWise> {
  final bool isAnita = ShippingMemberStorage.isAnitaUser;

  DateTime selectedMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
  );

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

  String _formatAmount(double amount) {
    return '₹${amount.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AdditionalOrdersProvider>(
      builder: (context, provider, _) {
        final users = provider.getMonthlyUserSummary(selectedMonth);

        final searchText = _searchController.text.trim().toLowerCase();

        final filteredUsers = users.where((user) {
          return user.name.toLowerCase().contains(searchText) ||
              user.mobile.toLowerCase().contains(searchText);
        }).toList();

        return Container(
          color: gBgColor,
          child: Column(
            children: [
              _buildHeader(provider),
              Expanded(
                child: filteredUsers.isEmpty
                    ? CommonEmptyState(
                        title: 'No users found',
                        message: searchText.isNotEmpty
                            ? 'Try another name or mobile number.'
                            : 'There are no users with orders for this month.',
                        icon: Icons.people_outline_rounded,
                      )
                    : ListView.builder(
                        padding: EdgeInsets.symmetric(
                          horizontal: 1.5.w,
                          vertical: 1.h,
                        ),
                        itemCount: filteredUsers.length,
                        itemBuilder: (context, index) {
                          return _buildUserCard(
                            filteredUsers[index],
                            index,
                          );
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
  final TextEditingController _searchController = TextEditingController();
  bool _isSearchMode = false;

  void _toggleSearch() {
    setState(() {
      _isSearchMode = !_isSearchMode;

      if (!_isSearchMode) {
        _searchController.clear();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildHeader(AdditionalOrdersProvider provider) {
    final users = provider.getMonthlyUserSummary(selectedMonth);

    final int totalOrders = users.fold(0, (sum, user) => sum + user.orderCount);

    final int totalItems =
        users.fold(0, (sum, user) => sum + user.totalQuantity);

    final double totalAmount =
        users.fold(0.0, (sum, user) => sum + user.totalAmount);

    final isDesktop = ResponsiveHelper(context).isDesktop;

    // SEARCH MODE: Show only search bar and close button.
    if (_isSearchMode) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
        child: Row(
          children: [
            Expanded(
              child: CommonSearchBar(
                controller: _searchController,
                width: isDesktop ? 35 : 78,
                autoFocus: true,
                hintText: 'Search user name or mobile...',
                fillColor: gWhiteColor,
                onChanged: (_) => setState(() {}),
                onClear: () => setState(() {}),
              ),
            ),
            SizedBox(width: isDesktop ? 1.w : 2.w),
            IconButtonWidget(
              msg: "Close Search",
              icon: Icons.close_rounded,
              onTap: _toggleSearch,
            ),
          ],
        ),
      );
    }

    // NORMAL HEADER
    final summary = MonthlyTotalSummary(
      totalAmount: totalAmount,
      totalOrders: totalOrders,
      totalItems: totalItems,
      totalUsers: users.length,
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

      // SEARCH BUTTON
      IconButtonWidget(
        msg: "Search Users",
        icon: Icons.search_rounded,
        onTap: _toggleSearch,
      ),
    ];

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 2.w,
        vertical: 1.h,
      ),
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
      ):Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: summary,
                ),
                SizedBox(height: 1.h),
                Wrap(
                  alignment: WrapAlignment.end,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 1.w,
                  runSpacing: 0.8.h,
                  children: actions,
                ),
              ],
            )
          ,
    );
  }
  // Widget _buildHeader(AdditionalOrdersProvider provider) {
  //   final users = provider.getMonthlyUserSummary(selectedMonth);
  //
  //   final int totalOrders = users.fold(0, (sum, user) => sum + user.orderCount);
  //
  //   final int totalItems =
  //       users.fold(0, (sum, user) => sum + user.totalQuantity);
  //
  //   final double totalAmount =
  //       users.fold(0.0, (sum, user) => sum + user.totalAmount);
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
  //           totalUsers: users.length,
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

  // MONTH SELECTOR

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

                        final isSelected = selectedMonth.month == month &&
                            selectedMonth.year == selectedYear;

                        final isDisabled = selectedYear > now.year ||
                            (selectedYear == now.year && month > now.month);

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
                          onPressed: () => Navigator.pop(dialogContext),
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
      _expandedUsers.clear();
    });
  }

  // PDF DOWNLOAD
  Future<void> _exportPdf(AdditionalOrdersProvider provider) async {
    final users = provider.getMonthlyUserSummary(selectedMonth);

    if (users.isEmpty) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('No user summary data available to export')),
      );

      return;
    }

    final pdf = pw.Document();

    final int totalUsers = users.length;

    final int totalOrders = users.fold(
      0,
      (sum, user) => sum + user.orderCount,
    );

    final int totalItems = users.fold(
      0,
      (sum, user) => sum + user.totalQuantity,
    );

    final double totalAmount = users.fold(
      0.0,
      (sum, user) => sum + user.totalAmount,
    );

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (context) {
          return [
            pw.Text(
              'USER WISE ORDER SUMMARY',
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

            // ==========================================================
            // OVERALL SUMMARY
            // ==========================================================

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
                    _pdfCell('Users', bold: true),
                    _pdfCell('Orders', bold: true),
                    _pdfCell('Items', bold: true),
                    _pdfCell('Amount', bold: true),
                  ],
                ),
                pw.TableRow(
                  children: [
                    _pdfCell('$totalUsers'),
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

            // ==========================================================
            // USER WISE DETAILS
            // ==========================================================

            pw.Text(
              'User-wise Details',
              style: pw.TextStyle(
                fontSize: 15,
                fontWeight: pw.FontWeight.bold,
              ),
            ),

            pw.SizedBox(height: 8),

            pw.TableHelper.fromTextArray(
              headers: [
                'User',
                'Mobile',
                'Orders',
                'Items',
                'Amount',
              ],
              data: [
                ...users.map(
                  (user) => [
                    user.name.isEmpty ? 'Customer' : user.name,
                    user.mobile,
                    user.orderCount.toString(),
                    user.totalQuantity.toString(),
                    '₹${user.totalAmount.toStringAsFixed(2)}',
                  ],
                ),
                [
                  'TOTAL',
                  '',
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

  // EXCEL DOWNLOAD
  Future<void> _exportExcel(AdditionalOrdersProvider provider) async {
    final users = provider.getMonthlyUserSummary(selectedMonth);

    if (users.isEmpty) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('No user summary data available to export')),
      );

      return;
    }

    final excelFile = excel.Excel.createExcel();
    final defaultSheet = excelFile.getDefaultSheet();

    if (defaultSheet != null) {
      excelFile.delete(defaultSheet);
    }
    final sheet = excelFile['User Wise'];
    final int totalOrders = users.fold(0, (sum, user) => sum + user.orderCount);
    final int totalItems =
        users.fold(0, (sum, user) => sum + user.totalQuantity);
    final double totalAmount =
        users.fold(0.0, (sum, user) => sum + user.totalAmount);

    // ============================================================
    // TITLE
    // ============================================================

    sheet.cell(excel.CellIndex.indexByString('A1')).value =
        excel.TextCellValue('USER WISE ORDER SUMMARY');

    sheet.cell(excel.CellIndex.indexByString('A2')).value = excel.TextCellValue(
        '${_monthName(selectedMonth)} ${selectedMonth.year}');

    // ============================================================
    // HEADERS
    // ============================================================

    sheet.appendRow([
      excel.TextCellValue('User'),
      excel.TextCellValue('Mobile'),
      excel.TextCellValue('Orders'),
      excel.TextCellValue('Items'),
      excel.TextCellValue('Amount'),
    ]);

    // ============================================================
    // USER DATA
    // ============================================================

    for (final user in users) {
      sheet.appendRow([
        excel.TextCellValue(user.name.isEmpty ? 'Customer' : user.name),
        excel.TextCellValue(user.mobile),
        excel.IntCellValue(user.orderCount),
        excel.IntCellValue(user.totalQuantity),
        excel.DoubleCellValue(user.totalAmount),
      ]);
    }

    // ============================================================
    // TOTAL
    // ============================================================

    sheet.appendRow([
      excel.TextCellValue('TOTAL'),
      excel.TextCellValue(''),
      excel.IntCellValue(totalOrders),
      excel.IntCellValue(totalItems),
      excel.DoubleCellValue(totalAmount),
    ]);

    // ============================================================
    // ENCODE
    // ============================================================

    final bytes = excelFile.encode();

    if (bytes == null) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to create Excel file')),
      );

      return;
    }

    // ============================================================
    // DOWNLOAD / SAVE
    // ============================================================

    await Printing.sharePdf(
      bytes: Uint8List.fromList(bytes),
      filename: 'user_wise_${selectedMonth.year}_${selectedMonth.month}.xlsx',
    );
  }

  ///

  final Set<String> _expandedUsers = {};

  Widget _buildUserCard(UserOrderSummary user, int index) {
    final isExpanded = _expandedUsers.contains(user.mobile);

    return Container(
      margin: EdgeInsets.only(bottom: 1.h),
      decoration: BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey.withAlpha(35),
        ),
      ),
      child: Column(
        children: [
          // ==========================================================
          // USER HEADER
          // ==========================================================

          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              setState(() {
                if (isExpanded) {
                  _expandedUsers.remove(user.mobile);
                } else {
                  _expandedUsers.add(user.mobile);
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
                  // ==================================================
                  // RANK
                  // ==================================================

                  Container(
                    width: 4.h,
                    height: 4.h,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: gSecondaryColor.withAlpha(15),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        fontSize: fontSize10,
                        fontFamily: fontBold,
                        color: gSecondaryColor,
                      ),
                    ),
                  ),

                  SizedBox(width: 1.w),

                  // ==================================================
                  // USER
                  // ==================================================

                  Expanded(
                    child: Text(
                      user.name.isEmpty ? 'Customer' : user.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: fontSize12,
                        fontFamily: fontBold,
                        color: gBlackColor,
                      ),
                    ),
                  ),

                  // ==================================================
                  // ORDERS
                  // ==================================================

                  _valueColumn(
                    '${user.orderCount}',
                    user.orderCount == 1 ? 'Order' : 'Orders',
                  ),

                  SizedBox(width: 2.w),

                  // ==================================================
                  // ITEMS
                  // ==================================================

                  _valueColumn(
                    '${user.totalQuantity}',
                    'Items',
                  ),

                  SizedBox(width: 2.w),

                  // ==================================================
                  // TOTAL
                  // ==================================================
                  if (!isAnita) ...[
                    SizedBox(
                      width: 8.w,
                      child: Column(
                        children: [
                          Text(
                            'Total',
                            style: TextStyle(
                              fontSize: fontSize09,
                              fontFamily: fontBook,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          SizedBox(height: .3.h),
                          Text(
                            _formatAmount(
                              user.totalAmount,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: fontSize12,
                              fontFamily: fontBold,
                              color: gSecondaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 1.w),
                  ],

                  // ==================================================
                  // EXPAND ICON
                  // ==================================================

                  AnimatedRotation(
                    turns: isExpanded ? .5 : 0,
                    duration: const Duration(
                      milliseconds: 250,
                    ),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 2.5.h,
                      color: gHintTextColor,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ==========================================================
          // EXPANDED PRODUCTS
          // ==========================================================

          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: _buildOrderedProducts(user),
            crossFadeState: isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(
              milliseconds: 250,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderedProducts(UserOrderSummary user) {
    if (user.products.isEmpty) {
      return Column(
        children: [
          Divider(height: 1, color: Colors.grey.withAlpha(50)),
          Padding(
            padding: EdgeInsets.all(2.h),
            child: Text(
              'No product details available',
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
    final tableRowCount = user.products.length + 2;
    final tableHeight = tableRowCount * 52.0;
    return Column(
      children: [
        Divider(height: 1, thickness: 1, color: Colors.grey.withAlpha(50)),
        SizedBox(height: 1.h),
        SizedBox(
          height: tableHeight.clamp(0, 600),
          child: IntrinsicWidth(
            child: CommonTable(
              headers: [
                'Product',
                'Qty',
                if (!isAnita) 'Price',
              ],
              columnWidths: [
                250,
                100,
                if (!isAnita) 140,
              ],
              rowHeight: 52,
              border: false,
              rows: [
                ...user.products.map(
                  (product) {
                    return [
                      Text(
                        product.productName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: fontMedium,
                          fontSize: fontSize11,
                          color: gBlackColor,
                        ),
                      ),
                      Text(
                        product.quantity.toString(),
                        style: TextStyle(
                          fontFamily: fontMedium,
                          fontSize: fontSize11,
                          color: gBlackColor,
                        ),
                      ),
                      if (!isAnita)
                        Text(
                          _formatAmount(product.totalAmount),
                          style: TextStyle(
                            fontFamily: fontMedium,
                            fontSize: fontSize11,
                            color: gBlackColor,
                          ),
                        ),
                    ];
                  },
                ),
                [
                  Text(
                    'Total',
                    style: TextStyle(
                      fontFamily: fontBold,
                      fontSize: fontSize11,
                      color: gBlackColor,
                    ),
                  ),
                  Text(
                    '${user.totalQuantity}',
                    style: TextStyle(
                      fontFamily: fontBold,
                      fontSize: fontSize11,
                      color: gBlackColor,
                    ),
                  ),
                  if (!isAnita)
                    Text(
                      _formatAmount(user.totalAmount),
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

  Widget _valueColumn(String value, String label) {
    return SizedBox(
      width: 5.w,
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: fontSize09,
              fontFamily: fontBook,
              color: Colors.grey.shade600,
            ),
          ),
          SizedBox(height: .3.h),
          Text(
            value,
            style: TextStyle(
              fontSize: fontSize12,
              fontFamily: fontBold,
              color: gBlackColor,
            ),
          ),
        ],
      ),
    );
  }
}
