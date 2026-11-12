import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../controller/model/low_stock_models/low_raw_material_model.dart';
import '../../../utils/common_utils.dart';
import '../../../utils/constants.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/common_dialog.dart';
import '../../../widgets/common_divider.dart';
import '../../../widgets/no_data.dart';
import '../../../widgets/table_widgets/cell_widget.dart';
import '../../../widgets/table_widgets/common_table.dart';

class VendorsPopup extends StatefulWidget {
  final List<Vendors> vendors;
  const VendorsPopup({super.key, required this.vendors});

  @override
  State<VendorsPopup> createState() => _VendorsPopupState();
}

class _VendorsPopupState extends State<VendorsPopup>
    with SingleTickerProviderStateMixin {
  final double rowHeight = 56;

  double _calculateTableHeight() {
    const double headerHeight = 56; // same as rowHeight
    return headerHeight + (widget.vendors.length * rowHeight);
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveHelper(context).isDesktop;

    return CommonDialog(
      title: 'Vendor Details',
      width: isDesktop ? 90 : 95,
      isButtons: false,
      content: widget.vendors.isEmpty
          ? const Center(child: NoData())
          : Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.72,
        ),
        child: isDesktop
            ? Container(
          height: _calculateTableHeight(),
          margin: EdgeInsets.only(bottom: 3.h),
          child: purchaseExpandableTable(),
        )
            : _buildVendorList(),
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
  //                   "Vendor Details",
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
  //           const CommonDivider(),
  //           if (widget.vendors.isEmpty)
  //             const Center(child: NoData())
  //           else
  //             Container(
  //               constraints: BoxConstraints(
  //                 maxHeight: MediaQuery.sizeOf(context).height * 0.72,
  //               ),
  //               margin: EdgeInsets.only(bottom: 2.h),
  //               child: ResponsiveHelper(context).isDesktop
  //                   ? SizedBox(
  //                 height: _calculateTableHeight(),
  //                 child: purchaseExpandableTable(),
  //               )
  //                   : _buildVendorList(),
  //             ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  Widget purchaseExpandableTable() {
    final vendors = [...widget.vendors];

    vendors.sort((a, b) {
      if (a.isPrimary == "1") return -1;
      if (b.isPrimary == "1") return 1;
      return 0;
    });

    return Center(
      child: IntrinsicWidth(
        child: CommonTable(
          headerColor: gSecondaryColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
          headers: const [
            "Vendor Name",
            "Price/Unit",
            "Unit",
            "Delivery Days",
            "Shelf Life",
            "MOQ",
            "Action",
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
          rows: vendors.map((i) {
            return [
              CellWidget(text: i.vendorName ?? ""),
              CellWidget(text: SafeString.value(i.pricePerUnit)),
              CellWidget(text: SafeString.value(i.mappingUnit)),
              CellWidget(
                text: SafeString.value(i.deliveryDays),
              ),
              CellWidget(
                text: SafeString.value(i.shelfLife),
              ),
              CellWidget(
                text: SafeString.value(i.moq),
              ),
              CellWidget(
                onCall: () {},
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

  Widget _buildVendorList() {
    final vendors = [...widget.vendors];

    vendors.sort((a, b) {
      if (a.isPrimary == "1" && b.isPrimary != "1") return -1;
      if (b.isPrimary == "1" && a.isPrimary != "1") return 1;
      return 0;
    });

    return ListView.separated(
      shrinkWrap: true,
      padding: EdgeInsets.fromLTRB(3.w, 0.h, 3.w, 2.h),
      itemCount: vendors.length,
      separatorBuilder: (_, __) => SizedBox(height: 1.2.h),
      itemBuilder: (context, index) {
        final vendor = vendors[index];
        final isPrimary = vendor.isPrimary == "1";

        return TweenAnimationBuilder<double>(
          key: ValueKey('vendor-${vendor.vendorName}-$index'),
          tween: Tween(begin: 0, end: 1),
          duration: Duration(milliseconds: 250 + (index * 55)),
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
                color: isPrimary
                    ? gPrimaryColor.withAlpha(100)
                    : gGreyColor.withAlpha(35),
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
                // Vendor identity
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
                        Icons.storefront_rounded,
                        color: gSecondaryColor,
                        size: 23,
                      ),
                    ),
                    SizedBox(width: 3.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            vendor.vendorName ?? 'Unnamed vendor',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: fontMedium,
                              fontSize: fontSize12,
                              color: gBlackColor,
                            ),
                          ),
                          SizedBox(height: 0.5.h),
                          if (isPrimary)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: gPrimaryColor.withAlpha(18),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'PRIMARY VENDOR',
                                style: TextStyle(
                                  fontFamily: fontMedium,
                                  fontSize: fontSize08,
                                  color: gPrimaryColor,
                                ),
                              ),
                            )
                          else
                            Text(
                              'Supplier',
                              style: TextStyle(
                                fontFamily: fontBook,
                                fontSize: fontSize09,
                                color: gHintTextColor,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),

               CommonDivider(),

                // Price and unit highlight
                Row(
                  children: [
                    Expanded(
                      child: _vendorInfo(
                        icon: Icons.currency_rupee_rounded,
                        label: 'PRICE / UNIT',
                        value: SafeString.value(vendor.pricePerUnit),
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
                        child: _vendorInfo(
                          icon: Icons.straighten_rounded,
                          label: 'UNIT',
                          value: SafeString.value(vendor.mappingUnit),
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 1.8.h),

                // Delivery details
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 3.w,
                    vertical: 1.2.h,
                  ),
                  decoration: BoxDecoration(
                    color: gBgColor.withAlpha(160),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      _vendorDetailRow(
                        'Delivery days',
                        SafeString.value(vendor.deliveryDays),
                        Icons.local_shipping_outlined,
                      ),
                      SizedBox(height: 1.h),
                      _vendorDetailRow(
                        'Shelf life',
                        SafeString.value(vendor.shelfLife),
                        Icons.hourglass_bottom_rounded,
                      ),
                      SizedBox(height: 1.h),
                      _vendorDetailRow(
                        'Minimum order',
                        SafeString.value(vendor.moq),
                        Icons.inventory_2_outlined,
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

  Widget _vendorInfo({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: gHintTextColor),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: fontMedium,
                  fontSize: fontSize08,
                  color: gHintTextColor,
                  letterSpacing: 0.3,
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
            fontSize: fontSize12,
            color: gBlackColor,
          ),
        ),
      ],
    );
  }

  Widget _vendorDetailRow(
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
