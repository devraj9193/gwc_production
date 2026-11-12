import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../controller/model/low_stock_models/get_prod_model.dart';
import '../../../utils/constants.dart';
import '../../../utils/navigation_helper.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/action_buttons/icon_button.dart';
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
  final Set<String> _expandedDates = {};

  Widget _dateSection(MapEntry<String, List<GetProd>> entry) {
    final date = entry.key;
    final products = entry.value;

    // Count actual items across all products for this date
    final totalItems =
        products.fold<int>(0, (sum, prod) => sum + (prod.items?.length ?? 0));

    final isExpanded = _expandedDates.contains(date);

    return Container(
      margin: EdgeInsets.only(left: 2.w, right: 2.w, bottom: 0.8.h),
      padding: EdgeInsets.symmetric(vertical: 1.h),
      decoration: BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(
          color: gGreyColor.withAlpha(
            AlphaHelper.fromOpacity(0.15),
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: gBlackColor.withAlpha(
              AlphaHelper.fromOpacity(0.04),
            ),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // COMPACT DATE HEADER
          InkWell(
            borderRadius: BorderRadius.circular(9),
            onTap: () {
              setState(() {
                if (isExpanded) {
                  _expandedDates.remove(date);
                } else {
                  _expandedDates.add(date);
                }
              });
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 6,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_month_outlined,
                    size: 15,
                    color: gSecondaryColor,
                  ),

                  const SizedBox(width: 6),

                  Expanded(
                    child: Text(
                      date,
                      style: TextStyle(
                        fontFamily: fontMedium,
                        fontSize: fontSize10,
                        color: gSecondaryColor,
                      ),
                    ),
                  ),

                  // ITEM COUNT
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: gSecondaryColor.withOpacity(0.09),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 11,
                          color: gSecondaryColor,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '$totalItems Items',
                          style: TextStyle(
                            fontSize: fontSize09,
                            fontFamily: fontMedium,
                            color: gSecondaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 5),

                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      size: 17,
                      color: gGreyColor,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // EXPANDED PRODUCT LIST
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: !isExpanded
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 1.5.w,
                      vertical: 0.5.h,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CommonDivider(
                          color: gGreyColor.withAlpha(
                            AlphaHelper.fromOpacity(0.2),
                          ),
                        ),
                        ...products.asMap().entries.map((e) {
                          final index = e.key;
                          final prod = e.value;
                          final isLast = index == products.length - 1;

                          return Column(
                            children: [
                              Padding(
                                padding: EdgeInsets.only(
                                  bottom: 0.5.h,
                                  top: 0.5.h,
                                ),
                                child: _prodCard(prod, date),
                              ),
                              if (!isLast)
                                CommonDivider(
                                  color: gGreyColor.withAlpha(
                                    AlphaHelper.fromOpacity(0.2),
                                  ),
                                ),
                            ],
                          );
                        }),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _prodCard(GetProd prod, String key) {
    final hasCalculatedData =
        (int.tryParse(prod.calculatedItemsCount ?? '0') ?? 0) > 0;

    final isDesktop = ResponsiveHelper(context).isDesktop;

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
        child: isDesktop
            ? Row(
                children: [
                  Expanded(child: buildList(prod, isDesktop)),
                  SizedBox(width: 1.w),
                  buildButton(prod, isDesktop),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Align(
                      alignment: Alignment.centerRight,
                      child: buildButton(prod, isDesktop)),
                  SizedBox(height: 1.h),
                  // Row(crossAxisAlignment: CrossAxisAlignment.end,
                  //   mainAxisAlignment: MainAxisAlignment.end,
                  //   children: [
                  //     if (hasCalculatedData && prod.status != "approved")
                  //       IconButtonWidget(
                  //         msg: 'Ingredient Quantity',
                  //         icon: Icons.restaurant_menu,
                  //         onTap: () {
                  //           NavigationHelper.push(
                  //               context, IngredientQuantityScreen(prod: prod));
                  //         },
                  //       ),
                  //     if (prod.status == "approved") ...[
                  //       SizedBox(width: 1.w),
                  //       IconButtonWidget(
                  //         msg: 'Ingredient Quantity',
                  //         icon: Icons.restaurant_menu,
                  //         onTap: () {
                  //           NavigationHelper.push(
                  //               context, IngredientQuantityScreen(prod: prod));
                  //         },
                  //       ),
                  //       SizedBox(width: 1.w),
                  //       IconButtonWidget(
                  //         msg: 'Deduct Raw Material Stock',
                  //         icon: Icons.inventory_2_outlined,
                  //         onTap: () {
                  //           NavigationHelper.push(
                  //               context, DeductRawMaterialStock(product: prod));
                  //         },
                  //       ),
                  //     ],
                  //   ],
                  // ),
                  buildList(prod, isDesktop),
                ],
              ),
      ),
    );
  }

  buildList(GetProd prod, bool isDesktop) {
    final itemWidth = isDesktop
        ? ((MediaQuery.of(context).size.width - 10.w) / 3.3)
        : double.infinity;

    return Wrap(
      spacing: 1.w,
      runSpacing: 2.h,
      children: prod.items!.map((item) {
        final qty = double.tryParse(item.quantity ?? '') ?? 0;
        final stock = double.tryParse(item.currentStock ?? '') ?? 0;
        final stockAtRequirement =
            double.tryParse(item.stockAtRequirement ?? '') ?? 0;

        final hasQty = qty > 0;
        final hasStock = stock > 0;
        final hasStockAtRequirement = stockAtRequirement > 0;

        return Container(
          width: itemWidth,
          padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 1.w : 2.w, vertical: 1.h),
          decoration: BoxDecoration(
            color: gBgColor,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.15)),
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
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (hasQty)
                          CommonRichText.labelValue(
                            label: 'Reqd Qty',
                            value:
                                '${qty.toStringAsFixed(2)} ${item.unitName ?? ''}',
                            fontSize: 9,
                          ),
                        if (hasQty && (hasStock || hasStockAtRequirement))
                          const Text(' | '),
                        if (hasStock)
                          CommonRichText.labelValue(
                            label: 'Stock',
                            value:
                                '${stock.toStringAsFixed(2)} ${item.unitName ?? ''}',
                            fontSize: 9,
                          ),
                        if (hasStock && hasStockAtRequirement)
                          const Text(' | '),
                        if (hasStockAtRequirement)
                          CommonRichText.labelValue(
                            label: 'Stock at Requirement',
                            value:
                                '${stockAtRequirement.toStringAsFixed(2)} ${item.unitName ?? ''}',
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
    );
  }

  buildButton(GetProd prod, bool isDesktop) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (prod.status == "approved")
          IconButtonWidget(
            msg: 'Ingredient Quantity',
            icon: Icons.restaurant_menu,
            size: isDesktop ? 2.5.h : 3.h,
            onTap: () {
              NavigationHelper.push(
                context,
                IngredientQuantityScreen(prod: prod),
              );
            },
          ),
        if (prod.status == "approved") ...[
          SizedBox(width: isDesktop ? 1.w : 3.w),
          IconButtonWidget(
            msg: 'Deduct Raw Material Stock',
            icon: Icons.inventory_2_outlined,
            size: isDesktop ? 2.5.h : 3.h,
            onTap: () {
              NavigationHelper.push(
                context,
                DeductRawMaterialStock(product: prod),
              );
            },
          ),
        ],
      ],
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
