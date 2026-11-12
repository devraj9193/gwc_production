import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../controller/model/product_models/products_model.dart';
import '../../../utils/constants.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../widgets/common_divider.dart';
import '../../../widgets/no_data.dart';
import '../../../widgets/table_widgets/cell_widget.dart';
import '../../../widgets/table_widgets/common_table.dart';

class ExistingReqPopup extends StatefulWidget {
  final ProductsList req;
  const ExistingReqPopup({super.key, required this.req});

  @override
  State<ExistingReqPopup> createState() => _ExistingReqPopupState();
}

class _ExistingReqPopupState extends State<ExistingReqPopup> {
  final double rowHeight = 56;

  List<ExistingRequirement> get requirements {
    if (widget.req.existingRequirement == null) return [];
    return [widget.req.existingRequirement!]; // single object → list
  }

  double _calculateTableHeight() {
    const double headerHeight = 56;
    return headerHeight + (requirements.length * rowHeight);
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
                    "Existing Requirement Details",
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
            requirements.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(20),
                    child: NoData(),
                  )
                : Container(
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
            //       const int prodDateFlex = 2;
            //       const int qtyFlex = 2;
            //       const int outputFlex = 2;
            //       const int addedFlex = 2;
            //       const int createdFlex = 3;
            //
            //       const int totalFlex = prodDateFlex +
            //           qtyFlex +
            //           outputFlex +
            //           addedFlex +
            //           createdFlex;
            //
            //       final double prodDateWidth =
            //           screenWidth * (prodDateFlex / totalFlex);
            //       final double qtyWidth =
            //           screenWidth * (qtyFlex / totalFlex);
            //       final double outputWidth =
            //           screenWidth * (outputFlex / totalFlex);
            //
            //       final double addedWidth =
            //           screenWidth * (addedFlex / totalFlex);
            //       final double createdWidth =
            //           screenWidth * (createdFlex / totalFlex);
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
            //             child: ExpandableTable(
            //               controller: ExpandableTableController(
            //                 headerHeight: 7.h,
            //                 firstColumnWidth: prodDateWidth,
            //                 defaultsRowHeight: rowHeight,
            //                 firstHeaderCell:
            //                 _productHeader(prodDateWidth),
            //                 headers: [
            //                   _header("Required Qty/Unit", qtyWidth),
            //                   _header("Calculation Status", outputWidth),
            //                   _header("Added By", addedWidth),
            //                   _header("Created At", createdWidth),
            //                 ],
            //                 rows: _rows(
            //                   qtyWidth,
            //                   outputWidth,
            //                   addedWidth,
            //                   createdWidth,
            //                 ),
            //               ),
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
            "Production Date",
            "Required Qty/Unit",
            "Calculation Status",
            "Added By",
            "Created At",
          ],
          columnWidths: const [
            260,
            260,
            140,
            120,
            120,
          ],
          rows: requirements.map((item) {
            return [
              CellWidget(text: item.requirement?.prodDate ?? ""),
              CellWidget(text: "${item.quantityRequired ?? " "} ${item.unitName ?? ""}"),
              CellWidget(text: item.requirement?.calculationStatus ?? ""),
              CellWidget(text: item.requirement?.addedByName ?? ""),
              CellWidget(text: item.createdAt ?? ""),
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
