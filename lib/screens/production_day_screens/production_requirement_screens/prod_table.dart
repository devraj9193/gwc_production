import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../controller/model/low_stock_models/get_prod_model.dart';
import '../../../utils/constants.dart';
import '../../../utils/navigation_helper.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/common_divider.dart';
import '../../../widgets/iamge_picker_widget/thumbnail_view.dart';
import '../../../widgets/list_widgets/common_rich_label.dart';
import '../../../widgets/list_widgets/group_title_row.dart';
import '../../../widgets/no_data.dart';
import 'deduct_raw_material_stock/deduct_raw_material_stock.dart';
import 'ingredient_quantity_screen.dart';

class ProdRequirementsTable extends StatefulWidget {
  final Map<String, List<GetProd>> groupedData;

  const ProdRequirementsTable({super.key, required this.groupedData});

  @override
  State<ProdRequirementsTable> createState() => _ProdRequirementsTableState();
}

class _ProdRequirementsTableState extends State<ProdRequirementsTable> {
  final TextEditingController searchCtrl = TextEditingController();

  DateTime? fromDate;
  DateTime? toDate;

  Map<String, List<GetProd>> filteredData = {};

  @override
  void initState() {
    super.initState();
    filteredData = widget.groupedData;
  }

  @override
  void didUpdateWidget(covariant ProdRequirementsTable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.groupedData != widget.groupedData) {
      _applyFilters();
    }
  }

  void _applyFilters() {
    final Map<String, List<GetProd>> temp = {};

    widget.groupedData.forEach((date, prodList) {
      final filteredProds = prodList.where((prod) {
        if (searchCtrl.text.isEmpty) return true;

        return prod.items?.any((item) =>
                item.mealItemName
                    ?.toLowerCase()
                    .contains(searchCtrl.text.toLowerCase()) ??
                false) ??
            false;
      }).toList();

      if (filteredProds.isNotEmpty) {
        temp[date] = filteredProds;
      }
    });

    setState(() {
      filteredData = temp;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: filteredData.isEmpty
              ? const NoData()
              : ListView(
                  children: filteredData.entries.map(_dateSection).toList(),
                ),
        ),
      ],
    );
  }

  // ================= DATE SECTION =================
  Widget _dateSection(MapEntry<String, List<GetProd>> entry) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DateCountSummaryRow(
          date: entry.key,
          isDate: true,
          count: entry.value.length,
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 2.w),
          child: Column(
            children: entry.value.asMap().entries.map((e) {
              final index = e.key;
              final prod = e.value;
              final isLast = index == entry.value.length - 1;

              return Column(
                children: [
                  Padding(
                    padding: EdgeInsets.only(bottom: 0.5.h),
                    child: _prodCard(prod, entry.key),
                  ),

                  /// 🔻 DIVIDER
                  CommonDivider(
                    color: isLast
                        ? kNumberCircleRed // last → red
                        : kLineColor.withAlpha(
                            AlphaHelper.fromOpacity(0.2)), // others → grey
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _prodCard(GetProd prod, String key) {
    final hasCalculatedData =
        (int.tryParse(prod.calculatedItemsCount ?? '0') ?? 0) > 0;

    final isDesktop = ResponsiveHelper(context).isDesktop;
    final itemWidth = isDesktop
        ? ((MediaQuery.of(context).size.width - 10.w) / 3.3)
        : double.infinity;

    return Card(
      color: gWhiteColor,
      elevation: 1,
      shadowColor: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.8)),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
          width: 1,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 1.w : 2.w, vertical: 1.5.h),
        child: Row(
          children: [
            Expanded(
              child: Wrap(
                spacing: 1.w,
                runSpacing: 2.h,
                children: prod.items!.map((item) {
                  final qty = double.tryParse(item.quantity ?? '0') ?? 0;
                  final stock = double.tryParse(item.currentStock ?? '0') ?? 0;

                  return Container(
                    width: itemWidth,
                    padding: EdgeInsets.symmetric(
                        horizontal: isDesktop ? 1.w : 2.w, vertical: 1.h),
                    decoration: BoxDecoration(
                      color: gBgColor,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color:
                            gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.15)),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ThumbnailView(
                          context: context,
                          imageUrl: item.mealItemPhoto,
                          fileName: item.mealItemName,
                          width: 20,
                          height: 20,
                        ),
                        SizedBox(width: 0.6.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.mealItemName ?? '',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: fontMedium,
                                  fontSize: fontSize11,
                                ),
                              ),
                              Row(
                                children: [
                                  CommonRichText.labelValue(
                                    label: "Reqd Qty",
                                    value:
                                        "${qty.toStringAsFixed(2)} ${item.unitName}",
                                    fontSize: 9,
                                  ),
                                  Text("  |  "),
                                  CommonRichText.labelValue(
                                    label: "Stock",
                                    value: "$stock",
                                    fontSize: 9,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            SizedBox(width: isDesktop ? 1.w : 2.w),

            /// RIGHT → BUTTON
            if (hasCalculatedData)
              GestureDetector(
                onTap: () {
                  NavigationHelper.push(
                      context, IngredientQuantityScreen(prod: prod));
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: gWhiteColor,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: borderColor),
                  ),
                  child: Icon(
                    Icons.restaurant_menu,
                    color: gSecondaryColor,
                    size: 2.5.h,
                  ),
                ),
              ),
            if (prod.status == "approved") ...[
              SizedBox(width: 1.w),
              GestureDetector(
                onTap: () {
                  NavigationHelper.push(
                      context, DeductRawMaterialStock(product: prod));
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: gWhiteColor,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: borderColor),
                  ),
                  child: Icon(
                    Icons.inventory_2_outlined,
                    color: gSecondaryColor,
                    size: 2.5.h,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ================= ITEM TILE =================
  // Widget _itemTile(Items item) {
  //   final qty = double.tryParse(item.quantity ?? '0') ?? 0;
  //   final stock = double.tryParse(item.currentStock ?? '0') ?? 0;
  //
  //   return Card(
  //     color: gWhiteColor,
  //     elevation: 1,
  //     shadowColor: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.8)),
  //     shape: RoundedRectangleBorder(
  //       borderRadius: BorderRadius.circular(8),
  //       side: BorderSide(
  //         color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
  //         width: 1,
  //       ),
  //     ),
  //     child: Padding(
  //       padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 1.5.h),
  //       child: Row(
  //         children: [
  //           ThumbnailView(
  //             context: context,
  //             imageUrl: item.mealItemPhoto,
  //             fileName: item.mealItemName,
  //             width: 3.w,
  //             height: 3.w,
  //           ),
  //           SizedBox(width: 1.w),
  //           Expanded(
  //             child: Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 Text(
  //                   item.mealItemName ?? '',
  //                   style: TextStyle(
  //                     fontFamily: fontMedium,
  //                     fontSize: fontSize12,
  //                   ),
  //                 ),
  //                 SizedBox(height: 0.5.h),
  //                 CommonRichText.labelValue(
  //                   label: "Qty: ",
  //                   value: "${qty.toStringAsFixed(2)} ${item.unitName}",
  //                   fontSize: 10,
  //                 ),
  //                 SizedBox(height: 0.5.h),
  //                 CommonRichText.labelValue(
  //                   label: "Stock: ",
  //                   value: "$stock",
  //                   fontSize: 09,
  //                 ),
  //               ],
  //             ),
  //           ),
  //           SizedBox(width: 1.w),
  //           ButtonWidget(
  //             text: 'Ingredient',
  //             onPressed: () {
  //               NavigationHelper.push(context, IngredientQuantityScreen(prod: { },));
  //             },
  //             isLoading: false,
  //             radius: 8,
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }
}
