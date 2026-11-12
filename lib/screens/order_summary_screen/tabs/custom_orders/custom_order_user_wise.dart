import 'dart:typed_data';

import 'package:excel/excel.dart' as excel;
import 'package:file_saver/file_saver.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';

import '../../../../controller/providers/custom_order_temp_providers.dart';
import '../../../../utils/constants.dart';
import '../../../../utils/responsive_helper.dart';
import '../../../../utils/shipping_member_storage.dart';
import '../../../../widgets/action_buttons/icon_button.dart';
import '../../../../widgets/common_empty_state.dart';
import '../../../../widgets/common_search_bar.dart';
import '../../../../widgets/table_widgets/common_table.dart';
import '../../widgets/monthly_total_summary.dart';

class CustomOrderUserWise extends StatefulWidget {
  const CustomOrderUserWise({super.key});

  @override
  State<CustomOrderUserWise> createState() => _CustomOrderUserWiseState();
}

class _CustomOrderUserWiseState extends State<CustomOrderUserWise> {
  final bool isAnita = ShippingMemberStorage.isAnitaUser;

  DateTime selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);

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

  List<CustomUserSummary> _getUsers(CustomOrderTempProviders provider) {
    final Map<String, CustomUserSummary> grouped = {};

    for (final order in provider.customData) {
      final createdAt = _parseDate(order.createdAt);

      if (createdAt == null) continue;

      if (createdAt.year != selectedMonth.year ||
          createdAt.month != selectedMonth.month) {
        continue;
      }

      final phone = (order.phone ?? '').trim();

      // Phone is the unique user identifier.
      if (phone.isEmpty || phone.toLowerCase() == 'null') {
        continue;
      }

      final key = phone;

      final user = grouped.putIfAbsent(
        key,
        () => CustomUserSummary(
          name: (order.name ?? '').trim(),
          phone: phone,
          email: (order.email ?? '').trim(),
        ),
      );

      // Keep name/email if first record was empty.
      if (user.name.isEmpty && (order.name ?? '').trim().isNotEmpty) {
        user.name = (order.name ?? '').trim();
      }

      if (user.email.isEmpty && (order.email ?? '').trim().isNotEmpty) {
        user.email = (order.email ?? '').trim();
      }

      // One CustomOrdersTempList = one order.
      user.orderCount++;

      // One CustomOrdersTempList = one item.
      user.totalItems++;

      // Adjusted price first, normal price fallback.
      final amount = double.tryParse(order.adjustedPrice ?? '') ??
          double.tryParse(order.price ?? '') ??
          0;

      user.totalAmount += amount;

      // ==========================================================
// PRODUCT DETAILS
// ==========================================================

      final productName = (order.itemName ?? 'Unknown Product').trim();

      final productPrice = double.tryParse(order.adjustedPrice ?? '') ??
          double.tryParse(order.price ?? '') ??
          0;

      CustomUserProductSummary? existingProduct;

      for (final product in user.products) {
        if (product.productName == productName) {
          existingProduct = product;
          break;
        }
      }

      if (existingProduct != null) {
        existingProduct.quantity++;
        existingProduct.totalAmount += productPrice;
      } else {
        user.products.add(
          CustomUserProductSummary(
            productName: productName,
            quantity: 1,
            totalAmount: productPrice,
          ),
        );
      }
    }

    final result = grouped.values.toList();

    // ============================================================
    // HIGHEST BOUGHT USER FIRST
    // ============================================================

    result.sort((a, b) {
      final itemCompare = b.totalItems.compareTo(a.totalItems);

      if (itemCompare != 0) {
        return itemCompare;
      }

      final amountCompare = b.totalAmount.compareTo(a.totalAmount);

      if (amountCompare != 0) {
        return amountCompare;
      }

      return a.name.toLowerCase().compareTo(
            b.name.toLowerCase(),
          );
    });

    return result;
  }

  DateTime? _parseDate(String? value) {
    if (value == null || value.isEmpty || value.toLowerCase() == 'null') {
      return null;
    }

    try {
      return DateTime.parse(value).toLocal();
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CustomOrderTempProviders>(
      builder: (context, provider, _) {
        final users = _getUsers(provider);

        final searchText = _searchController.text.trim().toLowerCase();

        final filteredUsers = users.where((user) {
          return user.name.toLowerCase().contains(searchText) ||
              user.phone.toLowerCase().contains(searchText) ||
              user.email.toLowerCase().contains(searchText);
        }).toList();

        return Container(
          color: gBgColor,
          child: Column(
            children: [
              _buildHeader(provider, users),
              Expanded(
                child: filteredUsers.isEmpty
                    ? CommonEmptyState(
                        title: 'No users found',
                        message: searchText.isNotEmpty
                            ? 'Try another name, phone number or email.'
                            : 'There are no users with custom orders for this month.',
                        icon: Icons.people_outline_rounded,
                      )
                    : ListView.builder(
                        padding: EdgeInsets.symmetric(
                          horizontal: 2.w,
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

  Widget _buildHeader(
    CustomOrderTempProviders provider,
    List<CustomUserSummary> users,
  ) {
    final totalOrders =
        users.fold<int>(0, (sum, user) => sum + user.orderCount);

    final totalItems = users.fold<int>(0, (sum, user) => sum + user.totalItems);

    final totalAmount =
        users.fold<double>(0, (sum, user) => sum + user.totalAmount);

    final isDesktop = ResponsiveHelper(context).isDesktop;

    // SEARCH MODE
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
                hintText: 'Search user name, phone or email...',
                fillColor: gWhiteColor,
                onChanged: (_) => setState(() {}),
                onClear: () => setState(() {}),
              ),
            ),
            SizedBox(width: isDesktop ? 1.w : 2.w),
            IconButtonWidget(
              msg: 'Close Search',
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
          msg: 'Export PDF',
          icon: Icons.picture_as_pdf_outlined,
          onTap: () => _exportPdf(users),
        ),

      if (!isAnita)
        IconButtonWidget(
          msg: 'Export Excel',
          icon: Icons.table_chart_outlined,
          onTap: () => _exportExcel(users),
        ),

      IconButtonWidget(
        msg: 'Refresh',
        icon: Icons.refresh,
        onTap: () => provider.fetchOrdersList(),
      ),

      // SEARCH BUTTON
      IconButtonWidget(
        msg: 'Search Users',
        icon: Icons.search_rounded,
        onTap: _toggleSearch,
      ),
    ];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
      child: isDesktop
          ? Row(
              children: [
                summary,
                const Spacer(),
                ...actions.map(
                  (action) => Padding(
                    padding: EdgeInsets.only(left: .7.w),
                    child: action,
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.topLeft,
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
            ),
    );
  }

  // MONTH SELECTOR
  Widget _buildMonthSelector() {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: _selectMonth,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 1.2.w, vertical: .9.h),
        decoration: BoxDecoration(
            color: gSecondaryColor.withAlpha(18),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: gSecondaryColor.withAlpha(50))),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.calendar_month_outlined,
              size: 2.2.h,
              color: gSecondaryColor,
            ),
            SizedBox(width: .6.w),
            Text(
              '${_monthName(selectedMonth)} '
              '${selectedMonth.year}',
              style: TextStyle(
                fontSize: fontSize10,
                fontFamily: fontMedium,
                color: gBlackColor,
              ),
            ),
            SizedBox(width: .4.w),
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

    final picked = await showDialog<DateTime>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Container(
                width: 340,
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Select Month',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: selectedYear > 2020
                              ? () => setDialogState(() => selectedYear--)
                              : null,
                          icon: const Icon(Icons.chevron_left),
                        ),
                        Text(
                          '$selectedYear',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          onPressed: selectedYear < now.year
                              ? () => setDialogState(() => selectedYear++)
                              : null,
                          icon: const Icon(Icons.chevron_right),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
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
                        final isFuture = DateTime(
                          selectedYear,
                          month,
                        ).isAfter(DateTime(now.year, now.month));

                        final isSelected = selectedMonth.year == selectedYear &&
                            selectedMonth.month == month;

                        return InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: isFuture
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
                                  : isFuture
                                      ? Colors.grey.withAlpha(15)
                                      : gSecondaryColor.withAlpha(15),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isSelected
                                    ? gSecondaryColor
                                    : Colors.grey.withAlpha(40),
                              ),
                            ),
                            child: Text(
                              _monthName(DateTime(selectedYear, month))
                                  .substring(0, 3),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isSelected
                                    ? Colors.white
                                    : isFuture
                                        ? Colors.grey
                                        : gBlackColor,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          child: const Text('Cancel'),
                        ),
                        const Spacer(),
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
    });
  }

  // PDF DOWNLOAD
  Future<void> _exportPdf(List<CustomUserSummary> users) async {
    if (users.isEmpty) {
      _showNoDataMessage();
      return;
    }

    final pdf = pw.Document();

    final totalOrders =
        users.fold<int>(0, (sum, user) => sum + user.orderCount);

    final totalItems = users.fold<int>(0, (sum, user) => sum + user.totalItems);

    final totalAmount =
        users.fold<double>(0, (sum, user) => sum + user.totalAmount);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (context) {
          return [
            pw.Text(
              'CUSTOM ORDER - USER WISE SUMMARY',
              style: pw.TextStyle(
                fontSize: 19,
                fontWeight: pw.FontWeight.bold,
              ),
            ),

            pw.SizedBox(height: 5),

            pw.Text(
              '${_monthName(selectedMonth)} '
              '${selectedMonth.year}',
              style: const pw.TextStyle(
                fontSize: 11,
              ),
            ),

            pw.SizedBox(height: 18),

            // ======================================================
            // SUMMARY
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
                    _pdfCell(
                      'Users',
                      bold: true,
                    ),
                    _pdfCell(
                      'Orders',
                      bold: true,
                    ),
                    _pdfCell(
                      'Items',
                      bold: true,
                    ),
                    _pdfCell(
                      'Amount',
                      bold: true,
                    ),
                  ],
                ),
                pw.TableRow(
                  children: [
                    _pdfCell(
                      users.length.toString(),
                    ),
                    _pdfCell(
                      totalOrders.toString(),
                    ),
                    _pdfCell(
                      totalItems.toString(),
                    ),
                    _pdfCell(
                      '₹${totalAmount.toStringAsFixed(2)}',
                    ),
                  ],
                ),
              ],
            ),

            pw.SizedBox(height: 20),

            pw.Text(
              'User-wise Details',
              style: pw.TextStyle(
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
              ),
            ),

            pw.SizedBox(height: 8),

            pw.TableHelper.fromTextArray(
              headers: [
                'Rank',
                'User',
                'Mobile',
                'Orders',
                'Items',
                'Amount',
              ],
              data: [
                ...users.asMap().entries.map(
                  (entry) {
                    final index = entry.key;
                    final user = entry.value;

                    return [
                      '${index + 1}',
                      user.name.isEmpty ? 'Customer' : user.name,
                      user.phone,
                      user.orderCount.toString(),
                      user.totalItems.toString(),
                      '₹${user.totalAmount.toStringAsFixed(2)}',
                    ];
                  },
                ),
                [
                  'TOTAL',
                  '',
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
                fontSize: 8,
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
  Future<void> _exportExcel(List<CustomUserSummary> users) async {
    if (users.isEmpty) {
      _showNoDataMessage();
      return;
    }

    final workbook = excel.Excel.createExcel();

    final defaultSheet = workbook.getDefaultSheet();

    if (defaultSheet != null) {
      workbook.delete(defaultSheet);
    }

    final sheet = workbook['User Wise'];

    final totalOrders =
        users.fold<int>(0, (sum, user) => sum + user.orderCount);

    final totalItems = users.fold<int>(0, (sum, user) => sum + user.totalItems);

    final totalAmount =
        users.fold<double>(0, (sum, user) => sum + user.totalAmount);

    // ============================================================
    // TITLE
    // ============================================================

    sheet
        .cell(
          excel.CellIndex.indexByString('A1'),
        )
        .value = excel.TextCellValue(
      'CUSTOM ORDER - USER WISE SUMMARY',
    );

    sheet
        .cell(
          excel.CellIndex.indexByString('A2'),
        )
        .value = excel.TextCellValue(
      '${_monthName(selectedMonth)} '
      '${selectedMonth.year}',
    );

    // ============================================================
    // HEADER
    // ============================================================

    sheet.appendRow([
      excel.TextCellValue('Rank'),
      excel.TextCellValue('User'),
      excel.TextCellValue('Mobile'),
      excel.TextCellValue('Email'),
      excel.TextCellValue('Orders'),
      excel.TextCellValue('Items'),
      excel.TextCellValue('Amount'),
    ]);

    // ============================================================
    // DATA
    // ============================================================

    for (int index = 0; index < users.length; index++) {
      final user = users[index];

      sheet.appendRow([
        excel.IntCellValue(index + 1),
        excel.TextCellValue(
          user.name.isEmpty ? 'Customer' : user.name,
        ),
        excel.TextCellValue(
          user.phone,
        ),
        excel.TextCellValue(
          user.email,
        ),
        excel.IntCellValue(
          user.orderCount,
        ),
        excel.IntCellValue(
          user.totalItems,
        ),
        excel.DoubleCellValue(
          user.totalAmount,
        ),
      ]);
    }

    // ============================================================
    // TOTAL
    // ============================================================

    sheet.appendRow([
      excel.TextCellValue('TOTAL'),
      excel.TextCellValue(''),
      excel.TextCellValue(''),
      excel.TextCellValue(''),
      excel.IntCellValue(totalOrders),
      excel.IntCellValue(totalItems),
      excel.DoubleCellValue(totalAmount),
    ]);

    // ============================================================
    // ENCODE
    // ============================================================

    final bytes = workbook.encode();

    if (bytes == null) {
      _showErrorMessage(
        'Failed to create Excel file',
      );
      return;
    }

    // ============================================================
    // SAVE
    // ============================================================

    await FileSaver.instance.saveFile(
      name: 'custom_order_user_wise_'
          '${selectedMonth.year}_'
          '${selectedMonth.month}',
      bytes: Uint8List.fromList(bytes),
      mimeType: MimeType.microsoftExcel,
    );
  }

  void _showNoDataMessage() {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('No user data available to export')),
    );
  }

  void _showErrorMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  ///

  Widget _buildUserCard(CustomUserSummary user, int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: .96, end: 1),
      duration: Duration(
        milliseconds: 250 + (index * 35),
      ),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: child,
        );
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 1.h),
        decoration: BoxDecoration(
          color: gWhiteColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Colors.grey.withAlpha(30),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(5),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Theme(
          data: Theme.of(context).copyWith(
            dividerColor: Colors.transparent,
          ),
          child: ExpansionTile(
            tilePadding: EdgeInsets.symmetric(
              horizontal: 1.4.w,
              vertical: .5.h,
            ),
            childrenPadding: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            collapsedShape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),

            // ======================================================
            // USER HEADER
            // ======================================================

            title: Row(
              children: [
                Container(
                  width: 4.2.h,
                  height: 4.2.h,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: gSecondaryColor.withAlpha(15),
                    border: Border.all(
                      color: gSecondaryColor.withAlpha(25),
                    ),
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

                // USER NAME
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

                // ORDERS
                _valueColumn(
                  user.orderCount.toString(),
                  user.orderCount == 1 ? 'Order' : 'Orders',
                ),

                SizedBox(width: 2.w),

                // ITEMS
                _valueColumn(
                  user.totalItems.toString(),
                  'Items',
                ),

                SizedBox(width: 2.w),

                if (!isAnita)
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
                            fontSize: fontSize11,
                            fontFamily: fontBold,
                            color: gSecondaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),

            // ======================================================
            // EXPANDED PRODUCT TABLE
            // ======================================================

            children: [_buildProductTable(user)],
          ),
        ),
      ),
    );
  }

  Widget _buildProductTable(CustomUserSummary user) {
    if (user.products.isEmpty) {
      return Padding(
        padding: EdgeInsets.all(2.h),
        child: Text(
          'No product details available',
          style: TextStyle(
            fontSize: fontSize10,
            fontFamily: fontBook,
            color: gHintTextColor,
          ),
        ),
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
                300,
                100,
                if (!isAnita) 140,
              ],
              rowHeight: 48,
              border: false,
              rows: [
                // ========================================================
                // PRODUCTS
                // ========================================================

                ...user.products.map(
                  (product) {
                    return [
                      Text(
                        product.productName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: fontSize10,
                          fontFamily: fontMedium,
                          color: gBlackColor,
                        ),
                      ),
                      Text(
                        product.quantity.toString(),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: fontSize10,
                          fontFamily: fontMedium,
                          color: gBlackColor,
                        ),
                      ),
                      if (!isAnita)
                        Text(
                          _formatAmount(product.totalAmount),
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontSize: fontSize10,
                            fontFamily: fontMedium,
                            color: gSecondaryColor,
                          ),
                        ),
                    ];
                  },
                ),

                // ========================================================
                // TOTAL
                // ========================================================

                [
                  Text(
                    'Total',
                    style: TextStyle(
                      fontSize: fontSize10,
                      fontFamily: fontBold,
                      color: gBlackColor,
                    ),
                  ),
                  Text(
                    user.totalItems.toString(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: fontSize10,
                      fontFamily: fontBold,
                      color: gBlackColor,
                    ),
                  ),
                  if (!isAnita)
                    Text(
                      _formatAmount(user.totalAmount),
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: fontSize10,
                        fontFamily: fontBold,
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
              fontSize: fontSize11,
              fontFamily: fontBold,
              color: gBlackColor,
            ),
          ),
        ],
      ),
    );
  }
}

class CustomUserSummary {
  String name;
  final String phone;
  String email;

  int orderCount;
  int totalItems;
  double totalAmount;

  final List<CustomUserProductSummary> products;

  CustomUserSummary({
    required this.name,
    required this.phone,
    required this.email,
    this.orderCount = 0,
    this.totalItems = 0,
    this.totalAmount = 0,
    List<CustomUserProductSummary>? products,
  }) : products = products ?? [];
}

class CustomUserProductSummary {
  final String productName;
  int quantity;
  double totalAmount;

  CustomUserProductSummary({
    required this.productName,
    this.quantity = 0,
    this.totalAmount = 0,
  });
}
