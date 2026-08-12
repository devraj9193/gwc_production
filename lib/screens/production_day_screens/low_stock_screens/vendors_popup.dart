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
                    "Vendor Details",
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
            const CommonDivider(),
            if (widget.vendors.isEmpty)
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
            //             gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.8)),
            //         margin:
            //             EdgeInsets.symmetric(vertical: 0.h, horizontal: 2.w),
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
}
