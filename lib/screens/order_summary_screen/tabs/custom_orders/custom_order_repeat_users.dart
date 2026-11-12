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
import '../../../../widgets/table_widgets/common_table.dart';
import '../../widgets/monthly_total_summary.dart';

class CustomOrderRepeatUsers extends StatefulWidget {
  const CustomOrderRepeatUsers({super.key});

  @override
  State<CustomOrderRepeatUsers> createState() => _CustomOrderRepeatUsersState();
}

class _CustomOrderRepeatUsersState extends State<CustomOrderRepeatUsers> {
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

  String _formatAmount(double amount) => '₹${amount.toStringAsFixed(2)}';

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

  bool _isRepeatOrder(String? value) {
    final repeat = (value ?? '').trim().toLowerCase();

    return repeat == '1' || repeat == 'true' || repeat == 'yes';
  }

  double _getAmount(dynamic order) {
    return double.tryParse(order.adjustedPrice ?? '') ??
        double.tryParse(order.price ?? '') ??
        0;
  }

  List<RepeatUserSummary> _getRepeatUsers(CustomOrderTempProviders provider) {
    final Map<String, RepeatUserSummary> grouped = {};

    debugPrint(
      'Custom Orders API records: ${provider.customData.length}',
    );

    for (final order in provider.customData) {
      final date = _parseDate(order.createdAt);

      if (date == null) continue;

      // Keep the selected-month filter, matching User Wise.
      if (date.year != selectedMonth.year ||
          date.month != selectedMonth.month) {
        continue;
      }

      final phone = (order.phone ?? '').trim();

      if (phone.isEmpty || phone.toLowerCase() == 'null') {
        continue;
      }

      // IMPORTANT:
      // Do not filter by order.isRepeat here.
      // Count orders using the actual API records instead.
      final user = grouped.putIfAbsent(
        phone,
            () => RepeatUserSummary(
          name: (order.name ?? '').trim(),
          phone: phone,
          email: (order.email ?? '').trim(),
        ),
      );

      final name = (order.name ?? '').trim();
      final email = (order.email ?? '').trim();

      if (user.name.isEmpty && name.isNotEmpty && name != 'null') {
        user.name = name;
      }

      if (user.email.isEmpty && email.isNotEmpty && email != 'null') {
        user.email = email;
      }

      user.orderCount++;
      user.totalItems++;

      final amount = _getAmount(order);
      user.totalAmount += amount;

      final itemName = (order.itemName ?? '').trim();
      final productName =
      itemName.isEmpty || itemName == 'null' ? 'Unknown Product' : itemName;

      final options = (order.itemOptions ?? '').trim();
      final flavorName = options.isEmpty || options == 'null' ? '' : options;

      RepeatUserProductSummary? existingProduct;

      for (final product in user.products) {
        if (product.productName == productName &&
            product.flavorName == flavorName) {
          existingProduct = product;
          break;
        }
      }

      if (existingProduct != null) {
        existingProduct.quantity++;
        existingProduct.totalAmount += amount;
      } else {
        user.products.add(
          RepeatUserProductSummary(
            productName: productName,
            flavorName: flavorName,
            quantity: 1,
            totalAmount: amount,
          ),
        );
      }
    }

    // Only users with multiple orders in the selected month.
    final repeatUsers =
    grouped.values.where((user) => user.orderCount >= 2).toList();

    repeatUsers.sort((a, b) {
      final orderCompare = b.orderCount.compareTo(a.orderCount);

      if (orderCompare != 0) return orderCompare;

      return b.totalAmount.compareTo(a.totalAmount);
    });

    debugPrint('Grouped users: ${grouped.length}');
    debugPrint('Repeat users: ${repeatUsers.length}');

    return repeatUsers;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CustomOrderTempProviders>(
      builder: (context, provider, _) {
        final users = _getRepeatUsers(provider);

        return Container(
          color: gBgColor,
          child: Column(
            children: [
              _buildHeader(provider, users),
              Expanded(
                child: users.isEmpty
                    ? const CommonEmptyState(
                  title: 'No repeat users found',
                  message: 'There are no repeat users for this month.',
                  icon: Icons.people_outline_rounded,
                )
                    : ListView.builder(
                  padding: EdgeInsets.symmetric(
                    horizontal: 2.w,
                    vertical: 1.h,
                  ),
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    return _buildUserCard(
                      users[index],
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

  // ==========================================================
  // HEADER
  // ==========================================================

  Widget _buildHeader(
      CustomOrderTempProviders provider,
      List<RepeatUserSummary> users,
      ) {
    final totalOrders =
    users.fold<int>(0, (sum, user) => sum + user.orderCount);

    final totalItems =
    users.fold<int>(0, (sum, user) => sum + user.totalItems);

    final totalAmount =
    users.fold<double>(0, (sum, user) => sum + user.totalAmount);

    final isDesktop = ResponsiveHelper(context).isDesktop;

    final actions = [
      _buildMonthSelector(),
      if (!isAnita) ...[
        IconButtonWidget(
          msg: 'Export PDF',
          icon: Icons.picture_as_pdf_outlined,
          onTap: () => _exportPdf(users),
        ),
        IconButtonWidget(
          msg: 'Export Excel',
          icon: Icons.table_chart_outlined,
          onTap: () => _exportExcel(users),
        ),
      ],
      IconButtonWidget(
        msg: 'Refresh',
        icon: Icons.refresh,
        onTap: () => provider.fetchOrdersList(),
      ),
    ];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
      child: isDesktop
          ? Row(
        children: [
          MonthlyTotalSummary(
            totalAmount: totalAmount,
            totalOrders: totalOrders,
            totalItems: totalItems,
            totalUsers: users.length,
          ),
          const Spacer(),
          ...actions.map(
                (action) => Padding(
              padding: EdgeInsets.only(left: .7.w),
              child: action,
            ),
          ),
        ],
      ):Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.topLeft,
            child: MonthlyTotalSummary(
              totalAmount: totalAmount,
              totalOrders: totalOrders,
              totalItems: totalItems,
              totalUsers: users.length,
            ),
          ),
          SizedBox(height: 1.h),
          Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 2.w,
            runSpacing: 1.h,
            children: actions,
          ),
        ],
      )
          ,
    );
  }

  // ==========================================================
  // MONTH SELECTOR
  // ==========================================================

  Widget _buildMonthSelector() {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: _selectMonth,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 1.2.w,
          vertical: .9.h,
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
              size: 2.2.h,
              color: gSecondaryColor,
            ),
            SizedBox(width: .6.w),
            Text(
              '${_monthName(selectedMonth)} ${selectedMonth.year}',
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
                              ? () => setDialogState(
                                () => selectedYear--,
                          )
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
                              ? () => setDialogState(
                                () => selectedYear++,
                          )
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

                        final isSelected =
                            selectedMonth.year == selectedYear &&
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
                          onPressed: () =>
                              Navigator.pop(dialogContext),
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

    if (picked == null || !mounted) return;

    setState(() {
      selectedMonth = DateTime(picked.year, picked.month);
    });
  }

  // ==========================================================
  // USER CARD
  // ==========================================================

  Widget _buildUserCard(RepeatUserSummary user, int index) {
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name.isEmpty ? 'Customer' : user.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: fontSize12,
                          fontFamily: fontBold,
                          color: gBlackColor,
                        ),
                      ),
                      SizedBox(height: .3.h),
                      Text(
                        user.phone,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: fontSize09,
                          fontFamily: fontBook,
                          color: gHintTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
                _valueColumn(
                  user.orderCount.toString(),
                  'Orders',
                ),
                SizedBox(width: 2.w),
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
                          _formatAmount(user.totalAmount),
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
            children: [
              _buildProductTable(user),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // EXPANDED PRODUCT TABLE
  // ==========================================================

  Widget _buildProductTable(RepeatUserSummary user) {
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

  // ==========================================================
  // PDF EXPORT
  // ==========================================================

  Future<void> _exportPdf(List<RepeatUserSummary> users) async {
    if (users.isEmpty) {
      _showMessage('No repeat user data available to export');
      return;
    }

    final pdf = pw.Document();

    final totalOrders =
    users.fold<int>(0, (sum, user) => sum + user.orderCount);

    final totalItems = users.fold<int>(0, (sum, user) => sum + user.totalItems);

    final totalAmount = users.fold<double>(
      0,
          (sum, user) => sum + user.totalAmount,
    );

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(24),
        build: (context) => [
          pw.Text(
            'CUSTOM ORDER - REPEAT USERS SUMMARY',
            style: pw.TextStyle(
              fontSize: 19,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 5),
          pw.Text(
            '${_monthName(selectedMonth)} ${selectedMonth.year}',
          ),
          pw.SizedBox(height: 18),
          pw.TableHelper.fromTextArray(
            headers: [
              'Users',
              'Orders',
              'Items',
              'Amount',
            ],
            data: [
              [
                users.length.toString(),
                totalOrders.toString(),
                totalItems.toString(),
                _formatAmount(totalAmount),
              ],
            ],
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
            ),
            headerDecoration: const pw.BoxDecoration(
              color: PdfColors.grey200,
            ),
          ),
          pw.SizedBox(height: 20),
          pw.Text(
            'Repeat User Details',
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
              ...users.asMap().entries.map((entry) {
                final user = entry.value;

                return [
                  '${entry.key + 1}',
                  user.name.isEmpty ? 'Customer' : user.name,
                  user.phone,
                  user.orderCount.toString(),
                  user.totalItems.toString(),
                  _formatAmount(user.totalAmount),
                ];
              }),
              [
                'TOTAL',
                '',
                '',
                totalOrders.toString(),
                totalItems.toString(),
                _formatAmount(totalAmount),
              ],
            ],
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
            ),
            headerDecoration: const pw.BoxDecoration(
              color: PdfColors.grey200,
            ),
            cellPadding: const pw.EdgeInsets.all(6),
            cellStyle: const pw.TextStyle(fontSize: 8),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
    );
  }

  // ==========================================================
  // EXCEL EXPORT
  // ==========================================================

  Future<void> _exportExcel(List<RepeatUserSummary> users) async {
    if (users.isEmpty) {
      _showMessage('No repeat user data available to export');
      return;
    }

    final workbook = excel.Excel.createExcel();
    final defaultSheet = workbook.getDefaultSheet();

    if (defaultSheet != null) {
      workbook.delete(defaultSheet);
    }

    final sheet = workbook['Repeat Users'];

    final totalOrders =
    users.fold<int>(0, (sum, user) => sum + user.orderCount);

    final totalItems = users.fold<int>(0, (sum, user) => sum + user.totalItems);

    final totalAmount = users.fold<double>(
      0,
          (sum, user) => sum + user.totalAmount,
    );

    sheet.cell(excel.CellIndex.indexByString('A1')).value =
        excel.TextCellValue('CUSTOM ORDER - REPEAT USERS SUMMARY');

    sheet.cell(excel.CellIndex.indexByString('A2')).value = excel.TextCellValue(
      '${_monthName(selectedMonth)} ${selectedMonth.year}',
    );

    sheet.appendRow([
      excel.TextCellValue('Rank'),
      excel.TextCellValue('User'),
      excel.TextCellValue('Mobile'),
      excel.TextCellValue('Email'),
      excel.TextCellValue('Orders'),
      excel.TextCellValue('Items'),
      excel.TextCellValue('Amount'),
    ]);

    for (int index = 0; index < users.length; index++) {
      final user = users[index];

      sheet.appendRow([
        excel.IntCellValue(index + 1),
        excel.TextCellValue(
          user.name.isEmpty ? 'Customer' : user.name,
        ),
        excel.TextCellValue(user.phone),
        excel.TextCellValue(user.email),
        excel.IntCellValue(user.orderCount),
        excel.IntCellValue(user.totalItems),
        excel.DoubleCellValue(user.totalAmount),
      ]);
    }

    sheet.appendRow([
      excel.TextCellValue('TOTAL'),
      excel.TextCellValue(''),
      excel.TextCellValue(''),
      excel.TextCellValue(''),
      excel.IntCellValue(totalOrders),
      excel.IntCellValue(totalItems),
      excel.DoubleCellValue(totalAmount),
    ]);

    final bytes = workbook.encode();

    if (bytes == null) {
      _showMessage('Failed to create Excel file');
      return;
    }

    await FileSaver.instance.saveFile(
      name: 'custom_order_repeat_users_'
          '${selectedMonth.year}_'
          '${selectedMonth.month}',
      bytes: Uint8List.fromList(bytes),
      mimeType: MimeType.microsoftExcel,
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

// ==========================================================
// REPEAT USER MODELS
// ==========================================================

class RepeatUserSummary {
  String name;
  final String phone;
  String email;

  int orderCount;
  int totalItems;
  double totalAmount;

  final List<RepeatUserProductSummary> products;

  RepeatUserSummary({
    required this.name,
    required this.phone,
    required this.email,
    this.orderCount = 0,
    this.totalItems = 0,
    this.totalAmount = 0,
    List<RepeatUserProductSummary>? products,
  }) : products = products ?? [];
}

class RepeatUserProductSummary {
  final String productName;
  final String flavorName;

  int quantity;
  double totalAmount;

  RepeatUserProductSummary({
    required this.productName,
    this.flavorName = '',
    this.quantity = 0,
    this.totalAmount = 0,
  });
}