import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/widgets/common_divider.dart';

import '../../../controller/model/low_stock_models/low_raw_material_model.dart';
import '../../../utils/common_utils.dart';
import '../../../utils/constants.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/common_dialog.dart';
import '../../../widgets/no_data.dart';
import '../../../widgets/table_widgets/cell_widget.dart';
import '../../../widgets/table_widgets/common_table.dart';

class PoDetailsPopup extends StatefulWidget {
  final List<ExistingPo> poDetails;
  const PoDetailsPopup({super.key, required this.poDetails});

  @override
  State<PoDetailsPopup> createState() => _PoDetailsPopupState();
}

class _PoDetailsPopupState extends State<PoDetailsPopup>
    with SingleTickerProviderStateMixin {
  final double rowHeight = 56;

  double _calculateTableHeight() {
    const double headerHeight = 56; // same as rowHeight
    return headerHeight + (widget.poDetails.length * rowHeight);
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveHelper(context).isDesktop;

    return CommonDialog(
      title: 'PO Details',
      width: isDesktop ? 90 : 95,
      isButtons: false,
      content: widget.poDetails.isEmpty
          ? const Center(child: NoData())
          : Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.72,
              ),
              child: isDesktop
                  ? SizedBox(
                      height: _calculateTableHeight(),
                      child: purchaseExpandableTable(),
                    )
                  : _buildPoList(),
            ),
    );
  }

  // @override
  // Widget build(BuildContext context) {
  //   return Dialog(
  //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
  //     child: Container(
  //       width: 80.w,
  //       decoration: BoxDecoration(
  //         borderRadius: BorderRadius.circular(8),
  //         color: Colors.white,
  //       ),
  //       child: Column(
  //         mainAxisSize: MainAxisSize.min,
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           // ---------- TITLE ----------
  //           Padding(
  //             padding: EdgeInsets.only(top: 1.5.h, left: 2.w, right: 1.w),
  //             child: Row(
  //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //               children: [
  //                 Text(
  //                   "PO Details",
  //                   style: TextStyle(
  //                     fontFamily: fontMedium,
  //                     fontSize: fontSize14,
  //                     color: gBlackColor,
  //                   ),
  //                 ),
  //                 IconButton(
  //                   onPressed: () => Navigator.pop(context),
  //                   icon: Icon(Icons.close, color: gBlackColor, size: 3.h),
  //                 ),
  //               ],
  //             ),
  //           ),
  //           CommonDivider(),
  //           if (widget.poDetails.isEmpty)
  //             const Center(child: NoData())
  //           else
  //             Container(
  //               height: _calculateTableHeight(),
  //               margin: EdgeInsets.only(bottom: 4.h),
  //               child: purchaseExpandableTable(),
  //             ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  Widget purchaseExpandableTable() {
    return Center(
      child: IntrinsicWidth(
        child: CommonTable(
          headerColor: gSecondaryColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
          headers: const [
            "Po Number",
            "Expiry Date",
            "Required Date",
            "Priority",
            "Quantity",
            "Unit",
            "Total",
          ],
          columnWidths: const [
            260,
            260,
            140,
            120,
            120,
            120,
            120,
          ],
          rows: widget.poDetails.map((i) {
            return [
              CellWidget(text: i.pONo ?? ""),
              CellWidget(text: SafeString.value(i.poExpiryDate)),
              CellWidget(text: SafeString.value(i.requiredByDate)),
              CellWidget(
                text: SafeString.value(i.priority),
              ),
              CellWidget(
                text: SafeString.value(i.quantity),
              ),
              CellWidget(
                text: SafeString.value(i.unit),
              ),
              CellWidget(
                text: SafeString.value(i.total),
              ),
            ];
          }).toList(),
          // cellColorCondition: (row, col, cell) {
          //   final item = provider.rawMaterialVendorsList![row];
          //
          //   if (item.isPrimary == "1") {
          //     return kNumberCircleGreen; // light green
          //   }
          //
          //   return gWhiteColor;
          // },
        ),
      ),
    );
  }

  Widget _buildPoList() {
    return ListView.separated(
      shrinkWrap: true,
      padding: EdgeInsets.fromLTRB(3.w, 1.h, 3.w, 2.h),
      itemCount: widget.poDetails.length,
      separatorBuilder: (_, __) => SizedBox(height: 1.2.h),
      itemBuilder: (context, index) {
        final po = widget.poDetails[index];

        return TweenAnimationBuilder<double>(
          key: ValueKey('po-${po.pONo}-$index'),
          tween: Tween(begin: 0, end: 1),
          duration: Duration(milliseconds: 250 + index * 55),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) => Opacity(
            opacity: value,
            child: Transform.translate(
              offset: Offset(0, 10 * (1 - value)),
              child: child,
            ),
          ),
          child: Container(
            padding: EdgeInsets.all(3.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: gGreyColor.withAlpha(35),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(8),
                  blurRadius: 9,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // PO header
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: gSecondaryColor.withAlpha(18),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(
                        Icons.receipt_long_rounded,
                        color: gSecondaryColor,
                        size: 22,
                      ),
                    ),
                    SizedBox(width: 3.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            SafeString.value(po.pONo),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: fontMedium,
                              fontSize: fontSize12,
                              color: gBlackColor,
                            ),
                          ),
                          SizedBox(height: 0.5.h),
                          Text(
                            'Purchase order',
                            style: TextStyle(
                              fontFamily: fontBook,
                              fontSize: fontSize09,
                              color: gHintTextColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 2.5.w,
                        vertical: 0.8.h,
                      ),
                      decoration: BoxDecoration(
                        color: gSecondaryColor.withAlpha(15),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Text(
                        SafeString.value(po.priority),
                        style: TextStyle(
                          fontFamily: fontMedium,
                          fontSize: fontSize09,
                          color: gSecondaryColor,
                        ),
                      ),
                    ),
                  ],
                ),

                CommonDivider(),

                // Quantity and total
                Row(
                  children: [
                    Expanded(
                      child: _poMetric(
                        label: 'QUANTITY',
                        value: SafeString.value(po.quantity),
                        icon: Icons.inventory_2_outlined,
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 38,
                      color: gGreyColor.withAlpha(35),
                    ),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(left: 3.w),
                        child: _poMetric(
                          label: 'UNIT',
                          value: SafeString.value(po.unit),
                          icon: Icons.straighten_rounded,
                        ),
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 38,
                      color: gGreyColor.withAlpha(35),
                    ),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(left: 3.w),
                        child: _poMetric(
                          label: 'TOTAL',
                          value: SafeString.value(po.total),
                          icon: Icons.payments_outlined,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 1.5.h),

                // Dates
                Container(
                  padding: EdgeInsets.all(3.w),
                  decoration: BoxDecoration(
                    color: gBgColor.withAlpha(160),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      _poDetailRow(
                        'Expiry date',
                        SafeString.value(po.poExpiryDate),
                        Icons.event_busy_outlined,
                      ),
                      SizedBox(height: 1.2.h),
                      _poDetailRow(
                        'Required date',
                        SafeString.value(po.requiredByDate),
                        Icons.event_available_outlined,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _poMetric({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 13, color: gHintTextColor),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: fontMedium,
                  fontSize: fontSize08,
                  color: gHintTextColor,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 0.6.h),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: fontMedium,
            fontSize: fontSize11,
            color: gBlackColor,
          ),
        ),
      ],
    );
  }

  Widget _poDetailRow(
    String label,
    String value,
    IconData icon,
  ) {
    return Row(
      children: [
        Icon(icon, size: 15, color: gHintTextColor),
        SizedBox(width: 2.w),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontFamily: fontBook,
              fontSize: fontSize10,
              color: gHintTextColor,
            ),
          ),
        ),
        SizedBox(width: 2.w),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontFamily: fontMedium,
              fontSize: fontSize10,
              color: gBlackColor,
            ),
          ),
        ),
      ],
    );
  }
}
