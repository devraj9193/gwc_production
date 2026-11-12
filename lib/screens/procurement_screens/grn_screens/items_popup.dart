import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../controller/model/procurement_models/dl_model.dart';
import '../../../utils/constants.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/table_widgets/cell_widget.dart';
import '../../../widgets/table_widgets/common_table.dart';

class ItemsPopup extends StatefulWidget {
  final List<Items> order;
  const ItemsPopup({super.key, required this.order});

  @override
  State<ItemsPopup> createState() => _ItemsPopupState();
}

class _ItemsPopupState extends State<ItemsPopup> {
  final double rowHeight = 60;
  @override
  Widget build(BuildContext context) {
    final items = widget.order;
    final isDesktop = ResponsiveHelper(context).isDesktop;

    if (items.isEmpty) {
      return const SizedBox(
        height: 200,
        child: Center(child: Text("No Items Available")),
      );
    }

    if (!isDesktop) {
      return _buildMobileItemsList(items);
    }

    final tableHeight = (items.length * rowHeight) + rowHeight;

    // Existing desktop table — unchanged
    return SizedBox(
      height: tableHeight.clamp(0, 400).toDouble(),
      child: Padding(
        padding: EdgeInsets.only(bottom: 2.h),
        child: Center(
          child: IntrinsicWidth(
            child: CommonTable(
              headerColor: gSecondaryColor.withAlpha(
                AlphaHelper.fromOpacity(0.1),
              ),
              headers: const [
                "Item",
                "Order Quantity",
                "Received Quantity",
                "Unit",
              ],
              columnWidths: const [300, 160, 160, 150],
              rows: items.map((item) {
                return [
                  CellWidget(text: item.name ?? ''),
                  CellWidget(text: item.quantity ?? ''),
                  CellWidget(text: item.receivedQty ?? ''),
                  CellWidget(text: item.unit ?? ''),
                ];
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }

  // @override
  // Widget build(BuildContext context) {
  //   final items = widget.order;
  //
  //   if (items.isEmpty) {
  //     return const SizedBox(
  //       height: 200,
  //       child: Center(child: Text("No Items Available")),
  //     );
  //   }
  //
  //   final tableHeight = (items.length * rowHeight) + rowHeight;
  //
  //   return SizedBox(
  //     height: tableHeight.clamp(0, 400).toDouble(),
  //     child: Padding(
  //       padding: EdgeInsets.only(bottom: 2.h),
  //       child: Center(
  //         child: IntrinsicWidth(
  //           child: CommonTable(
  //             headerColor: gSecondaryColor.withAlpha(
  //               AlphaHelper.fromOpacity(0.1),
  //             ),
  //             headers: const [
  //               "Item",
  //               "Order Quantity",
  //               "Received Quantity",
  //               "Unit",
  //             ],
  //             columnWidths: const [
  //               300,
  //               160,
  //               160,
  //               150,
  //             ],
  //             rows: items.map((item) {
  //               return [
  //                 CellWidget(text: item.name ?? ''),
  //                 CellWidget(text: item.quantity ?? ''),
  //                 CellWidget(text: item.receivedQty ?? ''),
  //                 CellWidget(text: item.unit ?? ''),
  //               ];
  //             }).toList(),
  //           ),
  //         ),
  //       ),
  //     ),
  //   );
  // }

  Widget _buildMobileItemsList(List<Items> items) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.65,
      ),
      child: ListView.separated(
        shrinkWrap: true,
        padding: EdgeInsets.fromLTRB(3.w, 1.h, 3.w, 2.h),
        itemCount: items.length,
        separatorBuilder: (_, __) => SizedBox(height: 1.2.h),
        itemBuilder: (context, index) {
          final item = items[index];

          return TweenAnimationBuilder<double>(
            key: ValueKey('order-item-$index-${item.name}'),
            tween: Tween(begin: 0, end: 1),
            duration: Duration(milliseconds: 220 + index * 45),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, 8 * (1 - value)),
                  child: child,
                ),
              );
            },
            child: Container(
              padding: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(
                  color: gSecondaryColor.withAlpha(35),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(8),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Item name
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
                          Icons.inventory_2_outlined,
                          color: gSecondaryColor,
                          size: 22,
                        ),
                      ),
                      SizedBox(width: 3.w),
                      Expanded(
                        child: Text(
                          item.name?.trim().isNotEmpty == true
                              ? item.name!
                              : 'Unnamed item',
                          style: TextStyle(
                            fontFamily: fontMedium,
                            fontSize: fontSize12,
                            color: gBlackColor,
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 1.5.h),
                  Divider(
                    height: 1,
                    color: gGreyColor.withAlpha(30),
                  ),
                  SizedBox(height: 1.5.h),

                  // Quantity comparison
                  Row(
                    children: [
                      Expanded(
                        child: _quantityInfo(
                          label: 'ORDER QUANTITY',
                          value: item.quantity ?? '-',
                          icon: Icons.shopping_cart_outlined,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 42,
                        color: gGreyColor.withAlpha(35),
                      ),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(left: 3.w),
                          child: _quantityInfo(
                            label: 'RECEIVED',
                            value: item.receivedQty ?? '-',
                            icon: Icons.inventory_outlined,
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 1.5.h),

                  // Unit
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 3.w,
                      vertical: 1.h,
                    ),
                    decoration: BoxDecoration(
                      color: gBgColor.withAlpha(160),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.straighten_rounded,
                          size: 16,
                          color: gHintTextColor,
                        ),
                        SizedBox(width: 2.w),
                        Text(
                          'Unit',
                          style: TextStyle(
                            fontFamily: fontBook,
                            fontSize: fontSize10,
                            color: gHintTextColor,
                          ),
                        ),
                        const Spacer(),
                        Flexible(
                          child: Text(
                            item.unit ?? '-',
                            textAlign: TextAlign.end,
                            style: TextStyle(
                              fontFamily: fontMedium,
                              fontSize: fontSize11,
                              color: gBlackColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _quantityInfo({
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
            fontSize: fontSize12,
            color: gBlackColor,
          ),
        ),
      ],
    );
  }
}
