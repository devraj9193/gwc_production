import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../controller/model/low_stock_models/low_raw_material_model.dart';
import '../../../utils/common_utils.dart';
import '../../../utils/constants.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../widgets/common_divider.dart';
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
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Container(
        width: 80.w,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: Colors.white,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---------- TITLE ----------
            Padding(
              padding: EdgeInsets.only(top: 1.5.h, left: 2.w, right: 1.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "PO Details",
                    style: TextStyle(
                      fontFamily: fontMedium,
                      fontSize: fontSize14,
                      color: gBlackColor,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close, color: gBlackColor, size: 3.h),
                  ),
                ],
              ),
            ),
            CommonDivider(),
            if (widget.poDetails.isEmpty)
              const Center(child: NoData())
            else
              Container(
                height: _calculateTableHeight(),
                margin: EdgeInsets.only(bottom: 4.h),
                child: purchaseExpandableTable(),
              ),
              // SingleChildScrollView(
              //   padding: EdgeInsets.only(bottom: 1.h),
              //   child: LayoutBuilder(
              //     builder: (context, constraints) {
              //       final double screenWidth = constraints.maxWidth;
              //
              //       const int nameFlex = 3;
              //       const int priceFlex = 2;
              //       const int unitFlex = 2;
              //       const int deliveryFlex = 2;
              //       const int shelfFlex = 2;
              //       const int moqFlex = 2;
              //       const int actionFlex = 2;
              //
              //       const int totalFlex = nameFlex +
              //           priceFlex +
              //           unitFlex +
              //           deliveryFlex +
              //           shelfFlex + moqFlex +
              //           actionFlex;
              //
              //       final double productWidth =
              //           screenWidth * (nameFlex / totalFlex);
              //       final double categoryWidth =
              //           screenWidth * (priceFlex / totalFlex);
              //       final double thresholdWidth =
              //           screenWidth * (unitFlex / totalFlex);
              //       final double stockWidth =
              //           screenWidth * (deliveryFlex / totalFlex);
              //       final double typeWidth =
              //           screenWidth * (shelfFlex / totalFlex);
              //       final double moqWidth =
              //           screenWidth * (moqFlex / totalFlex);
              //       final double actionWidth =
              //           screenWidth * (actionFlex / totalFlex);
              //
              //       return Card(
              //         color: gWhiteColor,
              //         elevation: 1,
              //         shadowColor:
              //         gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.8)),
              //         margin:
              //         EdgeInsets.symmetric(vertical: 0.h, horizontal: 2.w),
              //         shape: RoundedRectangleBorder(
              //           borderRadius: const BorderRadius.only(
              //             topLeft: Radius.circular(8),
              //             topRight: Radius.circular(8),
              //           ),
              //           side: BorderSide(
              //             color: gGreyColor
              //                 .withAlpha(AlphaHelper.fromOpacity(0.1)),
              //             width: 1,
              //           ),
              //         ),
              //         child: ClipRRect(
              //           borderRadius: BorderRadius.circular(8),
              //           child: SizedBox(
              //             height: _calculateTableHeight(),
              //             child: lowStockExpandableTable(
              //               productWidth: productWidth,
              //               categoryWidth: categoryWidth,
              //               thresholdWidth: thresholdWidth,
              //               stockWidth: stockWidth,
              //               typeWidth: typeWidth,
              //               moqWidth: moqWidth,
              //               actionWidth: actionWidth,
              //             ),
              //           ),
              //         ),
              //       );
              //     },
              //   ),
              // ),
          ],
        ),
      ),
    );
  }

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
              CellWidget(text: SafeString.value(i.priority),),
              CellWidget(text: SafeString.value(i.quantity),),
              CellWidget(text: SafeString.value(i.unit),),
              CellWidget(text: SafeString.value(i.total),),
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
}
