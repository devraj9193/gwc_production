import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../common_widget/list/common_rich_label.dart';
import '../../../controller/model/low_stock_models/get_prod_model.dart';
import '../../../controller/providers/production_day_provider.dart';
import '../../../utils/common_utils.dart';
import '../../../utils/constants.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/action_buttons/common_action_row.dart';
import '../../../widgets/app_bar_widgets/common_app_bar_widget.dart';
import '../../../widgets/common_divider.dart';
import '../../../widgets/common_search_bar.dart';
import '../../../widgets/iamge_picker_widget/thumbnail_view.dart';
import '../../../widgets/no_data.dart';
import 'mark_us_completed_popup.dart';

class IngredientQuantityScreen extends StatefulWidget {
  final GetProd prod;

  const IngredientQuantityScreen({super.key, required this.prod});

  @override
  State<IngredientQuantityScreen> createState() =>
      _IngredientQuantityScreenState();
}

class _IngredientQuantityScreenState extends State<IngredientQuantityScreen> {
  final TextEditingController searchCtrl = TextEditingController();
  int? selectedMealItemId;

  // // STATIC CATEGORY LIST (FOR NOW)
  // final List<String> categories = [
  //   "All Category",
  //   "Raw Material",
  //   "Spices",
  //   "Vegetables",
  // ];
  //
  // String selectedCategory = "All Category";

  @override
  void initState() {
    super.initState();

    // selectedMealItemId = widget.prod.items?.isNotEmpty == true
    //     ? widget.prod.items!.first.mealItemId
    //     : null;

    _filterByMealItem();
  }

  @override
  void dispose() {
    searchCtrl.dispose();
    super.dispose();
  }

  void _applyFilters() {
    final q = searchCtrl.text.toLowerCase();

    setState(() {
      filteredIngredients = baseRawMaterials.where((e) {
        final nameMatch = e.productItemName?.toLowerCase().contains(q) ?? false;

        // final categoryMatch = selectedCategory == "All Category" ||
        //     _getStaticCategory(e) == selectedCategory;

        return nameMatch;
      }).toList();
    });
  }

  // String _getStaticCategory(ProductItems item) {
  //   final name = item.productItemName?.toLowerCase() ?? "";
  //
  //   if (name.contains("oil") || name.contains("flour")) {
  //     return "Raw Material";
  //   } else if (name.contains("chilli") || name.contains("pepper")) {
  //     return "Spices";
  //   } else {
  //     return "Vegetables";
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    final provider = context.watch<ProductionDayProvider>();

    /// 🔥 ALWAYS GET LATEST PROD FROM PROVIDER
    final GetProd prod = provider.getProdList.firstWhere(
      (e) => e.id == widget.prod.id,
      orElse: () => widget.prod,
    );
    return Scaffold(
      backgroundColor: gTapColor,
      appBar: CommonAppBarWidget(
        showLogo: true,
        onBackTap: () => Navigator.pop(context),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CommonDivider(opacity: 0.5, verticalMargin: 0),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  primary: false,
                  physics: const ClampingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Column(
                      children: [
                        selectedDateHeader(prod, responsive),
                        SizedBox(height: 2.h),
                        filteredIngredients.isEmpty
                            ? const SizedBox()
                            : Padding(
                                padding: EdgeInsets.symmetric(horizontal: 2.w),
                                child: Column(
                                  children: [

                                    Text(
                                      "INVENTORY REQUIREMENT",
                                      style: TextStyle(
                                        fontFamily: fontBold,
                                        fontSize: fontSize13,
                                        letterSpacing: 1,
                                        color: gHintTextColor,
                                      ),
                                    ),
                                    Wrap(
                                      spacing: 1.w,
                                      runSpacing: 2.h,
                                      children: filteredIngredients
                                          .map(_ingredientCard)
                                          .toList(),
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
          ),
        ],
      ),
    );
  }

  // ================= HEADER =================
  int hoveredIndex = -1;

  double? getValidQty(String? value) {
    if (value == null ||
        value.trim().isEmpty ||
        value.trim().toLowerCase() == 'null') {
      return null;
    }

    final qty = double.tryParse(value.trim());

    if (qty == null || qty <= 0) {
      return null;
    }

    return qty;
  }

  Widget selectedDateHeader(GetProd prod, ResponsiveHelper responsive) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: responsive.isDesktop ? 2.w : 3.w, vertical: 1.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                SafeString().formatProdDate(prod.prodDate ?? ''),
                style: TextStyle(
                  fontFamily: fontBold,
                  fontSize: fontSize14,
                  color: gBlackColor,
                ),
              ),
              const Spacer(),
              Expanded(
                child: CommonTopActionBar(
                  // dropdown2: CommonDropdown(
                  //   label: "All Category",
                  //   fullWidth: 12.w,
                  //   isFullBorder: true,
                  //   showCheckIcon: false,
                  //   value: selectedCategory,
                  //   priority: categories,
                  //   onChanged: (val) {
                  //     setState(() {
                  //       selectedCategory = val ?? "All Category";
                  //       _applyFilters();
                  //     });
                  //   },
                  // ),
                  searchWidget: CommonSearchBar(
                    topPadding: 0,
                    controller: searchCtrl,
                    onChanged: (_) => _applyFilters(),
                    onClear: () {
                      setState(() {
                        searchCtrl.clear();
                        _applyFilters();
                      });
                    },
                  ),
                  onSearchClose: () {
                    setState(() {
                      searchCtrl.clear();
                      _applyFilters();
                    });
                  },
                ),
              ),
            ],
          ),
          SizedBox(height: 0.5.h),
          Wrap(
            spacing: 1.w,
            runSpacing: 2.h,
            children: prod.items!.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final qty = double.tryParse(item.quantity ?? '0') ?? 0;

              final bool showMarkCompleted = item.outputQty != null &&
                  item.outputQty != "0" &&
                  item.outputQty != "0.0" &&
                  item.outputQty != "null" &&
                  item.outputQty!.trim().isNotEmpty;

              // final isSelected = selectedMealItemId == item.mealItemId;

              final cardWidth = responsive.isDesktop
                  ? 18.w
                  : double.maxFinite;

              final Color statusColor =
                  showMarkCompleted ? Colors.green : gSecondaryColor;

              final Color bgColor = showMarkCompleted
                  ? Colors.green.withAlpha(08)
                  : gSecondaryColor.withAlpha(08);

              final requiredQty = getValidQty(item.quantity);
              final outputQty = getValidQty(item.outputQty);
              final stockAtRequirement = getValidQty(item.stockAtRequirement);

              return MouseRegion(
                cursor: SystemMouseCursors.click,
                onEnter: (_) => setState(() => hoveredIndex = index),
                onExit: (_) => setState(() => hoveredIndex = -1),
                child: TweenAnimationBuilder<double>(
                  duration: const Duration(milliseconds: 200),
                  tween: Tween(
                    begin: 0,
                    end: hoveredIndex == index ? 1 : 0,
                  ),
                  builder: (context, value, child) {
                    return Transform.translate(
                      offset: Offset(0, -2 * value),
                      child: child,
                    );
                  },
                  child: GestureDetector(
                    onTap: () {
                      // setState(() {
                      //   selectedMealItemId = item.mealItemId;
                      //   _filterByMealItem();
                      // });
                    },
                    child: Container(
                      width: cardWidth,
                      padding: EdgeInsets.symmetric(
                        horizontal: responsive.isDesktop ? 1.w : 3.w,
                        vertical: 2.h,
                      ),
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border(
                          left: BorderSide(color: statusColor, width: 5),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: statusColor.withAlpha(12),
                            blurRadius: hoveredIndex == index ? 12 : 6,
                            spreadRadius: hoveredIndex == index ? 1 : 0,
                            offset: Offset(
                              0,
                              hoveredIndex == index ? 4 : 2,
                            ),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          /// TITLE
                          Text(
                            item.mealItemName ?? "",
                            style: TextStyle(
                              fontFamily: fontBold,
                              fontSize: fontSize12,
                              color: statusColor,
                            ),
                          ),

                          SizedBox(height: 0.8.h),

                          // REQUIRED QTY
                          if (requiredQty != null) ...[
                            Row(
                              children: [
                                Text(
                                  "Required - ",
                                  style: TextStyle(
                                    fontFamily: fontMedium,
                                    fontSize: fontSize10,
                                    color: gGreyColor,
                                  ),
                                ),
                                Text(
                                  "${requiredQty.toStringAsFixed(2)} ${item.unitName ?? ''}",
                                  style: TextStyle(
                                    fontFamily: fontBold,
                                    fontSize: fontSize10,
                                    color: gBlackColor,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 0.5.h),
                          ],

// OUTPUT QTY
                          if (outputQty != null) ...[
                            Row(
                              children: [
                                Text(
                                  "Output Qty - ",
                                  style: TextStyle(
                                    fontFamily: fontMedium,
                                    fontSize: fontSize10,
                                    color: gGreyColor,
                                  ),
                                ),
                                Text(
                                  "${outputQty.toStringAsFixed(2)} ${item.unitName ?? ''}",
                                  style: TextStyle(
                                    fontFamily: fontBold,
                                    fontSize: fontSize10,
                                    color: gBlackColor,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 0.5.h),
                          ],

// STOCK AT REQUIREMENT
                          if (stockAtRequirement != null) ...[
                            Row(
                              children: [
                                Text(
                                  "Stock At Requirement - ",
                                  style: TextStyle(
                                    fontFamily: fontMedium,
                                    fontSize: fontSize10,
                                    color: gGreyColor,
                                  ),
                                ),
                                Text(
                                  "${stockAtRequirement.toStringAsFixed(2)} ${item.unitName ?? ''}",
                                  style: TextStyle(
                                    fontFamily: fontBold,
                                    fontSize: fontSize10,
                                    color: gBlackColor,
                                  ),
                                ),
                              ],
                            ),
                          ],

                          if (!showMarkCompleted) ...[
                            SizedBox(height: 1.h),
                            Align(
                              alignment: Alignment.centerRight,
                              child: InkWell(
                                onTap: () {
                                  showDialog(
                                    context: context,
                                    barrierDismissible: false,
                                    builder: (_) => MarkUsCompletedPopup(
                                      item: item,
                                      prod: widget.prod,
                                      mode: DialogMode.create,
                                    ),
                                  );
                                },
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 1.w,
                                    vertical: 0.6.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: gSecondaryColor,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.check,
                                        color: gWhiteColor,
                                        size: 1.8.h,
                                      ),
                                      SizedBox(width: 0.4.w),
                                      Text(
                                        "Mark As Completed",
                                        style: TextStyle(
                                          color: gWhiteColor,
                                          fontSize: fontSize09,
                                          fontFamily: fontMedium,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ]
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  List<ProductItems> baseRawMaterials = [];
  List<ProductItems> filteredIngredients = [];

  void _filterByMealItem() {
    final provider = context.read<ProductionDayProvider>();

    final GetProd prod = provider.getProdList.firstWhere(
      (e) => e.id == widget.prod.id,
      orElse: () => widget.prod,
    );

    final allProducts = prod.calculatedData?.productItems ?? [];

    /// key = rawMaterialId
    final Map<int, ProductItems> mergedMaterials = {};

    for (final product in allProducts) {
      final rawMaterials = product.rawMaterials ?? [];

      for (final rm in rawMaterials) {
        final rawId = rm.rawMaterialId ?? 0;
        final qty = double.tryParse(rm.requiredQuantity ?? "0") ?? 0;

        if (mergedMaterials.containsKey(rawId)) {
          final existingQty = double.tryParse(
                mergedMaterials[rawId]!.requiredQuantity ?? "0",
              ) ??
              0;

          mergedMaterials[rawId]!.requiredQuantity =
              (existingQty + qty).toStringAsFixed(2);
        } else {
          mergedMaterials[rawId] = ProductItems(
            productItemId: rawId,
            productItemName: rm.rawMaterialName,
            requiredQuantity: qty.toStringAsFixed(2),
          );
        }
      }
    }

    baseRawMaterials = mergedMaterials.values.toList();

    _applyFilters();
  }

  final Set<int> selectedIngredientIds = {};

  Widget _ingredientCard(ProductItems item) {
    final bool isSelected = selectedIngredientIds.contains(item.productItemId);

    return GestureDetector(
      onTap: () {
        setState(() {
          if (isSelected) {
            selectedIngredientIds.remove(item.productItemId);
          } else {
            selectedIngredientIds.add(item.productItemId!);
          }
        });
      },
      child: Container(
        width: (MediaQuery.of(context).size.width - 10.w) / 3.3,
        padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 1.2.h),
        decoration: BoxDecoration(
          color: isSelected ? kNumberCircleGreen : gWhiteColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? kNumberCircleGreen
                : gGreyColor.withAlpha(
                    AlphaHelper.fromOpacity(0.15),
                  ),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ThumbnailView(
              context: context,
              imageUrl: "",
              fileName: item.productItemName,
              width: 3.w,
              height: 3.w,
            ),
            SizedBox(width: 0.8.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.productItemName ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: fontMedium,
                      fontSize: fontSize11,
                      color: isSelected ? gWhiteColor : gBlackColor,
                    ),
                  ),
                  SizedBox(height: 0.4.h),
                  CommonRichText.labelValue(
                    label: "Req Qty",
                    value: "${item.requiredQuantity}",
                    fontSize: 11,
                    labelColor: isSelected ? gWhiteColor : gHintTextColor,
                    valueColor: isSelected ? gWhiteColor : gBlackColor,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
