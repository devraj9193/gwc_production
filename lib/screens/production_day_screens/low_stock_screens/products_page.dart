import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/utils/gwc_apis.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../common_widget/button/button_widget.dart';
import '../../../controller/model/low_stock_models/low_stock_model.dart';
import '../../../controller/model/supply_chain_models/raw_materials_model.dart';
import '../../../controller/providers/production_day_provider.dart';
import '../../../utils/app_config.dart';
import '../../../utils/constants.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/action_buttons/common_item_buttons.dart';
import '../../../widgets/common_dialog.dart';
import '../../../widgets/iamge_picker_widget/thumbnail_view.dart';
import '../../../widgets/no_data.dart';
import '../../../widgets/table_widgets/cell_widget.dart';
import '../../../widgets/table_widgets/common_table.dart';
import '../../../widgets/text_field_widgets/common_drop_down.dart';
import '../../../widgets/text_field_widgets/custom_date_text_field.dart';
import 'existing_req_popup.dart';

class ProductsPage extends StatefulWidget {
  final List<LowStock> filteredProducts;
  const ProductsPage({super.key, required this.filteredProducts});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  List<bool> selectedRows = [];
  bool selectAll = false;

  List<TextEditingController> qtyControllers = [];
  List<WeightTypeList?> selectedUnits = [];

  final double rowHeight = 48;
  final int itemsPerPage = 10;
  int currentPage = 1;

  bool isInitialized = false;

  int get selectedItemCount => selectedRows.where((e) => e).length;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final provider = context.read<ProductionDayProvider>();

    // ✅ Run ONLY when data is ready
    if (!isInitialized && provider.weightTypeList.isNotEmpty) {
      _initStateLists();
      isInitialized = true;
    }
  }

  @override
  void didUpdateWidget(covariant ProductsPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    // 🔥 IMPORTANT: when filter changes
    if (oldWidget.filteredProducts.length != widget.filteredProducts.length) {
      _initStateLists();
    }
  }

  void _initStateLists() {
    final provider = context.read<ProductionDayProvider>();

    selectedRows = List.generate(widget.filteredProducts.length, (_) => false);

    qtyControllers = List.generate(
        widget.filteredProducts.length, (_) => TextEditingController());

    selectedUnits = List.generate(widget.filteredProducts.length, (index) {
      final product = widget.filteredProducts[index];

      final existing = product.existingRequirement;

      try {
        // ✅ 1. Match by unitId (MOST ACCURATE)
        if (existing?.unitId != null) {
          return provider.weightTypeList.firstWhere(
            (e) => e.id == existing!.unitId,
          );
        }

        // ✅ 2. Fallback → match by unitName
        if (existing?.unitName != null && existing!.unitName!.isNotEmpty) {
          return provider.weightTypeList.firstWhere(
            (e) =>
                (e.unit ?? '').toLowerCase().trim() ==
                existing.unitName!.toLowerCase().trim(),
          );
        }

        return null;
      } catch (e) {
        debugPrint("Unit match failed for ${product.name}");
        return null;
      }
    });

    selectAll = false;
    currentPage = 1;
  }

  int get pageStart => (currentPage - 1) * itemsPerPage;

  int get pageEnd {
    final end = pageStart + itemsPerPage;
    return end > widget.filteredProducts.length
        ? widget.filteredProducts.length
        : end;
  }

  bool _isCurrentPageFullySelected() {
    for (int i = pageStart; i < pageEnd; i++) {
      if (!selectedRows[i]) return false;
    }
    return true;
  }

  List<LowStock> get paginatedData =>
      widget.filteredProducts.sublist(pageStart, pageEnd);

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveHelper(context).isDesktop;
    final provider = context.watch<ProductionDayProvider>();
    final totalPages = (widget.filteredProducts.length / itemsPerPage).ceil();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: widget.filteredProducts.isEmpty
              ? const Center(child: NoData())
              : LayoutBuilder(
                  builder: (context, constraints) {
                    // final double screenWidth = constraints.maxWidth;
                    //
                    // const int productFlex = 3;
                    // const int categoryFlex = 2;
                    // const int thresholdFlex = 2;
                    // const int stockFlex = 2;
                    // const int viewFlex = 2;
                    // const int actionFlex = 5;
                    //
                    // const int totalFlex = productFlex +
                    //     categoryFlex +
                    //     thresholdFlex +
                    //     stockFlex +
                    //     viewFlex +
                    //     actionFlex;
                    //
                    // final double productWidth =
                    //     screenWidth * (productFlex / totalFlex);
                    // final double categoryWidth =
                    //     screenWidth * (categoryFlex / totalFlex);
                    // final double thresholdWidth =
                    //     screenWidth * (thresholdFlex / totalFlex);
                    // final double stockWidth =
                    //     screenWidth * (stockFlex / totalFlex);
                    // final double viewWidth =
                    //     screenWidth * (viewFlex / totalFlex);
                    // final double actionWidth =
                    //     screenWidth * (actionFlex / totalFlex);

                    return Card(
                      color: gWhiteColor,
                      elevation: 1,
                      shadowColor:
                          gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.8)),
                      margin:
                          EdgeInsets.symmetric(vertical: 0.h, horizontal: 2.w),
                      shape: RoundedRectangleBorder(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(8),
                          topRight: Radius.circular(8),
                        ),
                        side: BorderSide(
                          color: gGreyColor
                              .withAlpha(AlphaHelper.fromOpacity(0.1)),
                          width: 1,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: CommonTable(
                          headers: const [
                            "Product",
                            "Category",
                            "Threshold",
                            "Stock",
                            "Existing Details",
                            "Enter Qty",
                          ],
                          columnWidths: [
                            isDesktop ? 280 : 240,
                            isDesktop ? 180 : 160,
                            isDesktop ? 160 : 120,
                            isDesktop ? 160 : 120,
                            isDesktop ? 160 : 120,
                            isDesktop ? 380 : 340,
                          ],
                          rowHeight: rowHeight,
                          hasBottomRadius: false,
                          rows: _commonTableRows(provider, isDesktop),
                          cellColorCondition: (rowIndex, columnIndex, child) {
                            // final globalIndex = pageStart + rowIndex;
                            final product = paginatedData[rowIndex];
                            final hasExistingReq =
                                product.existingRequirement != null;

                            if (columnIndex == 0 || hasExistingReq) {
                              return gSecondaryColor
                                  .withAlpha(AlphaHelper.fromOpacity(0.1));
                            }
                            return Colors.transparent;
                          },
                        ),
                        // child: lowStockExpandableTable(
                        //   provider: provider,
                        //   productWidth: productWidth,
                        //   categoryWidth: categoryWidth,
                        //   thresholdWidth: thresholdWidth,
                        //   stockWidth: stockWidth,
                        //   viewWidth: viewWidth,
                        //   actionWidth: actionWidth,
                        // ),
                      ),
                    );
                  },
                ),
        ),
        pagination(totalPages),
      ],
    );
  }

  List<List<Widget>> _commonTableRows(
      ProductionDayProvider provider, bool isDesktop) {
    return List.generate(paginatedData.length, (i) {
      final product = paginatedData[i];
      final globalIndex = pageStart + i;

      final double stockQty =
          double.tryParse(product.currentStock?.toString() ?? '0') ?? 0;

      final double thresholdQty =
          double.tryParse(product.thresholdQty?.toString() ?? '0') ?? 0;

      final isLow = stockQty <= thresholdQty;
      final statusColor = isLow ? gSecondaryColor : gPrimaryColor;
      final hasExistingReq = product.existingRequirement != null;

      return [
        Row(
          children: [
            Transform.scale(
              scale: 0.75,
              child: Checkbox(
                value: selectedRows[globalIndex],
                activeColor: gSecondaryColor,
                onChanged: (v) async {
                  if (v == true && hasExistingReq) {
                    final prodDate =
                        product.existingRequirement?.requirement?.prodDate ??
                            "";
                    final allow = await _showExistingProdDialog(
                      product.name ?? '',
                      prodDate,
                    );
                    if (!allow) return;
                  }

                  setState(() {
                    selectedRows[globalIndex] = v!;
                    if (!v) {
                      qtyControllers[globalIndex].clear();
                      selectedUnits[globalIndex] = null;
                    }
                    selectAll = _isCurrentPageFullySelected();
                  });
                },
              ),
            ),
            Padding(
              padding: EdgeInsets.only(bottom: 1.h),
              child: ThumbnailView(
                context: context,
                imageUrl: product.itemPhoto,
                fileName: product.name,
                width: 20,
                height: 20,
              ),
            ),
            SizedBox(width: 0.5.w),
            Expanded(
              child: Text(
                product.name ?? '',
                style: TextStyle(
                  fontFamily: fontMedium,
                  fontSize: fontSize10,
                ),
              ),
            ),
          ],
        ),
        CellWidget(text: product.category ?? ''),
        CellWidget(text: "$thresholdQty Kg"),
        Row(
          children: [
            Text(
              "$stockQty Kg",
              style: TextStyle(
                fontFamily: fontBook,
                fontSize: fontSize10,
                color: statusColor,
              ),
            ),
            SizedBox(width: 0.5.w),
            _statusChip(isLow ? "LOW" : "STABLE", statusColor),
          ],
        ),
        hasExistingReq
            ? CommonItemButtons(
                existingReqDetails: () {
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (_) => ExistingReqPopup(req: product),
                  );
                },
              )
            : const SizedBox(),
        Row(
          children: [
            SizedBox(
              width: isDesktop ? 10.w : 30.w,
              child: CustomTextField(
                height: 5.h,
                controller: qtyControllers[globalIndex],
                hintText: "Enter Qty",
                enable: selectedRows[globalIndex],
                prefixIcon: Icons.production_quantity_limits,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                borderType: TextFieldBorderType.full,
                fillColor: selectedRows[globalIndex] ? gWhiteColor : gTapColor,
                borderClr: selectedRows[globalIndex] ? kLineColor : gTapColor,
              ),
            ),
            SizedBox(width: 1.w),
            SizedBox(
              width: isDesktop ? 10.w : 25.w,
              child: CommonDropdown(
                label: 'Unit',
                value: selectedUnits[globalIndex]?.unit,
                priority:
                    provider.weightTypeList.map((e) => e.unit ?? '').toList(),
                enable: selectedRows[globalIndex],
                fillColor: selectedRows[globalIndex] ? gWhiteColor : gTapColor,
                borderClr: selectedRows[globalIndex] ? kLineColor : gTapColor,
                isFullBorder: true,
                showCheckIcon: false,
                onChanged: (val) {
                  setState(() {
                    selectedUnits[globalIndex] =
                        provider.weightTypeList.firstWhere(
                      (e) => e.unit == val,
                    );
                  });
                },
              ),
            ),
          ],
        ),
      ];
    });
  }

  Widget _statusChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(AlphaHelper.fromOpacity(0.1)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: fontMedium,
          fontSize: fontSize09,
          color: color,
        ),
      ),
    );
  }

  // ================= PAGINATION =================
  bool get hasAnySelection => selectedRows.any((e) => e);

  Widget pagination(int totalPages) {
    return Card(
      color: gBgColor,
      elevation: 1,
      shadowColor: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.8)),
      margin: EdgeInsets.only(bottom: 1.h, left: 2.w, right: 2.w),
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(8),
          bottomRight: Radius.circular(8),
        ),
        side: BorderSide(
          color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
          width: 1,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 1.h),
        child: Row(
          children: [
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  RichText(
                    text: TextSpan(
                      style: TextStyle(
                        fontFamily: fontBook,
                        fontSize: fontSize11,
                        color: gBlackColor,
                      ),
                      children: [
                        const TextSpan(text: 'Showing '),
                        TextSpan(
                          text: '${pageStart + 1}',
                          style: TextStyle(fontFamily: fontMedium),
                        ),
                        const TextSpan(text: ' to '),
                        TextSpan(
                          text: '$pageEnd',
                          style: TextStyle(fontFamily: fontMedium),
                        ),
                        const TextSpan(text: ' of '),
                        TextSpan(
                          text: '${widget.filteredProducts.length}',
                          style: TextStyle(fontFamily: fontMedium),
                        ),
                        const TextSpan(text: ' entries'),
                      ],
                    ),
                  ),
                  Row(
                    children: List.generate(totalPages, (i) {
                      final page = i + 1;
                      return InkWell(
                        onTap: () {
                          setState(() {
                            currentPage = page;
                            selectAll = _isCurrentPageFullySelected();
                          });
                        },
                        child: Container(
                          height: 4.h,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            color: currentPage == page
                                ? gSecondaryColor
                                : gWhiteColor,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: Center(
                            child: Text(
                              "$page",
                              style: TextStyle(
                                fontFamily: fontMedium,
                                fontSize: fontSize12,
                                color: currentPage == page
                                    ? gWhiteColor
                                    : gBlackColor,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
            SizedBox(width: 1.w),
            ButtonWidget(
              text: "Submit ($selectedItemCount Selected)",
              onPressed: selectedItemCount < 2
                  ? null
                  : () {
                      final items = [];

                      for (int i = 0; i < selectedRows.length; i++) {
                        if (selectedRows[i]) {
                          if (qtyControllers[i].text.isEmpty ||
                              selectedUnits[i] == null) {
                            GwcApi().showSnackBar(context,
                                "Enter quantity & unit for all selected items",
                                isError: true);
                            return;
                          }

                          items.add({
                            "id": widget.filteredProducts[i].id,
                            "quantity": double.parse(qtyControllers[i].text),
                            "unit_id": selectedUnits[i]!.id,
                          });
                        }
                      }

                      _openDatePopup(items);
                    },
              isLoading: false,
              radius: 8,
            ),
          ],
        ),
      ),
    );
  }

  void _openDatePopup(List items) {
    DateTime? selectedDate;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Consumer<ProductionDayProvider>(
              builder: (context, provider, _) {
                final isLoading = provider.isLoading(
                  LoadingType.submitProdRequirements,
                );

                return CommonDialog(
                  title: "Choose Production Date",
                  primaryButtonText: 'Submit',
                  isButtons: true,
                  isLoading: isLoading,

                  // 🔒 Disable submit if no date or loading
                  onPrimaryPressed: isLoading
                      ? null
                      : () async {
                          if (selectedDate == null) {
                            GwcApi().showSnackBar(
                                context, "Please select a production date",
                                isError: true);
                            return;
                          }

                          final payload = {
                            "prod_date":
                                DateFormat('yyyy-MM-dd').format(selectedDate!),
                            "items": items,
                          };

                          debugPrint("FINAL PAYLOAD: $payload");

                          final success = await provider.submitProd(
                              context: dialogContext, prodDetails: payload);

                          if (success) {
                            Navigator.of(dialogContext).pop();

                            setState(() {
                              selectedRows = List.generate(
                                  widget.filteredProducts.length, (_) => false);

                              qtyControllers = List.generate(
                                  widget.filteredProducts.length,
                                  (_) => TextEditingController());

                              selectedUnits = List.generate(
                                  widget.filteredProducts.length, (_) => null);

                              selectAll = false;
                              currentPage = 1;
                            });
                          }
                        },
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CalendarDatePicker(
                        initialDate: selectedDate ??
                            DateTime.now().add(const Duration(days: 1)),
                        firstDate: DateTime.now().add(const Duration(days: 1)),
                        lastDate: DateTime(2100),
                        onDateChanged: (date) {
                          setDialogState(() {
                            selectedDate = date;
                          });
                        },
                      ),

                      const SizedBox(height: 12),

                      // 📄 SELECTED DATE DISPLAY (BOTTOM)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: gTapColor,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          selectedDate == null
                              ? "No date selected"
                              : "Selected Date : ${DateFormat('yyyy-MM-dd').format(selectedDate!)}",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: fontMedium,
                            color:
                                selectedDate == null ? gGreyColor : gBlackColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  final reasons = [
    "Additional Quantity Required",
    "Previous PO Quantity Insufficient",
    "Urgent Requirement",
    "Replacement Order",
    "Stock Replenishment",
    "Production Demand Increased",
    "Other",
  ];

  String selectedReason = "";

  Future<bool> _showExistingProdDialog(String name, String? prodDate) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return CommonDialog(
          title: name,
          isButtons: true,
          primaryButtonText: "Yes",
          secondaryButtonText: "No",
          alignment: Alignment.bottomCenter,
          onPrimaryPressed: () {
            Navigator.pop(context, true);
          },
          onSecondaryPressed: () {
            Navigator.pop(context, false);
          },
          content: Padding(
            padding: EdgeInsets.only(top: 1.h, bottom: 2.h),
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.all(1.5.h),
                  decoration: BoxDecoration(
                    color: Colors.orange.withAlpha(20),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: Colors.orange.withAlpha(80),
                    ),
                  ),
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: TextStyle(
                        fontFamily: fontBook,
                        fontSize: fontSize12,
                        color: gBlackColor,
                        height: 1.5,
                      ),
                      children: [
                        const TextSpan(
                          text:
                              "This Item has already been added for Production on ",
                        ),
                        TextSpan(
                          text: prodDate,
                          style: TextStyle(
                            fontFamily: fontBold,
                            color: gSecondaryColor,
                            fontSize: fontSize12,
                          ),
                        ),
                        const TextSpan(
                          text: ". Please select a reason before continuing.",
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 2.h),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Choose Reason For Ordering :",
                    style: TextStyle(
                      fontFamily: fontMedium,
                      fontSize: fontSize13,
                      color: gBlackColor,
                    ),
                  ),
                ),
                SizedBox(height: 1.h),
                CommonDropdown(
                  label: "Select Reason",
                  value: selectedReason,
                  priority: reasons,
                  fullWidth: double.infinity,
                  isFullBorder: true,
                  onChanged: (value) {
                    setState(() {
                      selectedReason = value!;
                    });
                  },
                ),
              ],
            ),
          ),
        );
      },
    );

    return result ?? false;
  }

// Widget lowStockExpandableTable({
//   required ProductionDayProvider provider,
//   required double productWidth,
//   required double categoryWidth,
//   required double thresholdWidth,
//   required double stockWidth,
//   required double viewWidth,
//   required double actionWidth,
// }) {
//   return ExpandableTable(
//     controller: ExpandableTableController(
//       headerHeight: 7.h,
//       firstColumnWidth: productWidth,
//       defaultsRowHeight: rowHeight,
//       firstHeaderCell: _productHeader(productWidth),
//       headers: _rightHeaders(
//         categoryWidth,
//         thresholdWidth,
//         stockWidth,
//         viewWidth,
//         actionWidth,
//       ),
//       rows: _tableRows(
//         provider,
//         categoryWidth,
//         thresholdWidth,
//         stockWidth,
//         viewWidth,
//         actionWidth,
//       ),
//     ),
//   );
// }
//
// ExpandableTableCell _productHeader(double width) {
//   return ExpandableTableCell(
//     child: Container(
//       height: rowHeight,
//       padding: const EdgeInsets.symmetric(horizontal: 10),
//       decoration: BoxDecoration(
//         color: gBgColor,
//         border: Border(
//           bottom: BorderSide(color: gHintTextColor.withAlpha(40)),
//         ),
//       ),
//       child: Row(
//         children: [
//           Transform.scale(
//             scale: 0.75,
//             child: Checkbox(
//               value: selectAll,
//               activeColor: gSecondaryColor,
//               onChanged: (v) {
//                 setState(() {
//                   selectAll = v!;
//                   for (int i = pageStart; i < pageEnd; i++) {
//                     selectedRows[i] = v;
//                   }
//                 });
//               },
//             ),
//           ),
//           Text(
//             "Product",
//             style: TextStyle(
//               fontFamily: fontMedium,
//               fontSize: fontSize13,
//               color: gBlackColor,
//             ),
//           ),
//         ],
//       ),
//     ),
//   );
// }
//
// List<ExpandableTableHeader> _rightHeaders(
//   double category,
//   double threshold,
//   double stock,
//   double view,
//   double action,
// ) {
//   return [
//     _headerCell("Category", category),
//     _headerCell("Threshold", threshold),
//     _headerCell("Stock", stock),
//     _headerCell("Existing Details", view),
//     _headerCell("Enter Qty", action),
//   ];
// }
//
// ExpandableTableHeader _headerCell(String text, double width) {
//   return ExpandableTableHeader(
//     width: width,
//     cell: ExpandableTableCell(
//       child: Container(
//         height: rowHeight,
//         padding: const EdgeInsets.symmetric(horizontal: 10),
//         decoration: BoxDecoration(
//           color: gBgColor,
//           border: Border(
//             bottom: BorderSide(color: gHintTextColor.withAlpha(40)),
//           ),
//         ),
//         alignment: Alignment.centerLeft,
//         child: Text(
//           text,
//           style: TextStyle(
//             fontFamily: fontMedium,
//             fontSize: fontSize13,
//             color: gBlackColor,
//           ),
//         ),
//       ),
//     ),
//   );
// }
//
// List<ExpandableTableRow> _tableRows(
//   ProductionDayProvider provider,
//   double category,
//   double threshold,
//   double stock,
//   double view,
//   double action,
// ) {
//   return List.generate(paginatedData.length, (i) {
//     final product = paginatedData[i];
//     final globalIndex = pageStart + i;
//
//     final double stockQty =
//         double.tryParse(product.currentStock?.toString() ?? '0') ?? 0;
//
//     final double thresholdQty =
//         double.tryParse(product.thresholdQty?.toString() ?? '0') ?? 0;
//
//     final isLow = stockQty <= thresholdQty;
//     final statusColor = isLow ? gSecondaryColor : gPrimaryColor;
//
//     final hasExistingReq = product.existingRequirement != null;
//
//     print("Stock Qty : ${stockQty}");
//     print("Product: ${product.name}");
//     print("unitId: ${product.existingRequirement?.unitId}");
//     print("unitName: ${product.existingRequirement?.unitName}");
//     print("weightTypeList: ${provider.weightTypeList.length}");
//
//     return ExpandableTableRow(
//       firstCell: ExpandableTableCell(
//         child: Container(
//           height: rowHeight,
//           padding: const EdgeInsets.symmetric(horizontal: 10),
//           decoration: BoxDecoration(
//             color: hasExistingReq
//                 ? gSecondaryColor.withAlpha(AlphaHelper.fromOpacity(0.1))
//                 : Colors.transparent,
//             border: Border(
//               bottom: BorderSide(color: gHintTextColor.withAlpha(40)),
//             ),
//           ),
//           child: Row(
//             children: [
//               Transform.scale(
//                 scale: 0.75,
//                 child: Checkbox(
//                   value: selectedRows[globalIndex],
//                   activeColor: gSecondaryColor,
//                   onChanged: (v) async {
//                     // 🔥 If selecting AND item already exists → ask confirmation
//                     if (v == true && hasExistingReq) {
//                       final prodDate = product
//                               .existingRequirement?.requirement?.prodDate ??
//                           "";
//
//                       final allow = await _showExistingProdDialog(
//                           product.name ?? '', prodDate);
//
//                       if (!allow) return; // ❌ user clicked NO
//                     }
//
//                     setState(() {
//                       selectedRows[globalIndex] = v!;
//
//                       if (!v) {
//                         qtyControllers[globalIndex].clear();
//                         selectedUnits[globalIndex] = null;
//                       }
//
//                       selectAll = _isCurrentPageFullySelected();
//                     });
//                   },
//                 ),
//               ),
//               Padding(
//                 padding: EdgeInsets.only(bottom: 1.h),
//                 child: ThumbnailView(
//                   context: context,
//                   imageUrl: product.itemPhoto,
//                   fileName: product.name,
//                   width: 2.5.w,
//                   height: 2.5.w,
//                 ),
//               ),
//               SizedBox(width: 0.5.w),
//               Expanded(
//                 child: Text(
//                   product.name ?? '',
//                   style: TextStyle(
//                     fontFamily: fontMedium,
//                     fontSize: fontSize10,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//       cells: [
//         ExpandableTableCell(
//           child: _cell(
//             category,
//             Text(
//               product.category ?? '',
//               style: TextStyle(
//                 fontFamily: fontBook,
//                 fontSize: fontSize10,
//                 color: gBlackColor,
//               ),
//             ),
//             highlight: hasExistingReq,
//           ),
//         ),
//         ExpandableTableCell(
//           child: _cell(
//             threshold,
//             Text(
//               "$thresholdQty Kg",
//               style: TextStyle(
//                 fontFamily: fontBook,
//                 fontSize: fontSize10,
//                 color: gBlackColor,
//               ),
//             ),
//             highlight: hasExistingReq,
//           ),
//         ),
//         ExpandableTableCell(
//           child: _cell(
//             stock,
//             Row(
//               children: [
//                 Text(
//                   "$stockQty Kg",
//                   style: TextStyle(
//                     fontFamily: fontBook,
//                     fontSize: fontSize10,
//                     color: statusColor,
//                   ),
//                 ),
//                 SizedBox(width: 0.5.w),
//                 _statusChip(isLow ? "LOW" : "STABLE", statusColor),
//               ],
//             ),
//             highlight: hasExistingReq,
//           ),
//         ),
//         ExpandableTableCell(
//           child: _cell(
//             action,
//             hasExistingReq
//                 ? CommonItemButtons(
//                     existingReqDetails: () {
//                       showDialog(
//                         context: context,
//                         barrierDismissible: false,
//                         builder: (_) => ExistingReqPopup(req: product),
//                       );
//                     },
//                   )
//                 : SizedBox(),
//             highlight: hasExistingReq,
//           ),
//         ),
//         ExpandableTableCell(
//           child: _cell(
//             action,
//             Row(
//               children: [
//                 // ===== QTY FIELD =====
//                 SizedBox(
//                   width: 10.w,
//                   child: CustomTextField(
//                     height: 5.h,
//                     controller: qtyControllers[globalIndex],
//                     hintText: "Enter Qty",
//                     enable: selectedRows[globalIndex],
//                     prefixIcon: Icons.production_quantity_limits,
//                     keyboardType: TextInputType.number,
//                     inputFormatters: [FilteringTextInputFormatter.digitsOnly],
//                     borderType: TextFieldBorderType.full,
//                     fillColor:
//                         selectedRows[globalIndex] ? gWhiteColor : gTapColor,
//                     borderClr:
//                         selectedRows[globalIndex] ? kLineColor : gTapColor,
//                   ),
//                 ),
//
//                 SizedBox(width: 1.w),
//
//                 // ===== UNIT DROPDOWN (SAME CONDITION + SAME COLORS) =====
//                 SizedBox(
//                   width: 10.w,
//                   child: CommonDropdown(
//                     label: 'Unit',
//                     value: selectedUnits[globalIndex]?.unit,
//                     priority: provider.weightTypeList
//                         .map((e) => e.unit ?? '')
//                         .toList(),
//
//                     // 🔑 SAME CONDITION AS TEXTFIELD
//                     enable: selectedRows[globalIndex],
//
//                     // 🎨 SAME COLORS AS TEXTFIELD
//                     fillColor:
//                         selectedRows[globalIndex] ? gWhiteColor : gTapColor,
//                     borderClr:
//                         selectedRows[globalIndex] ? kLineColor : gTapColor,
//
//                     isFullBorder: true,
//                     showCheckIcon: false,
//
//                     onChanged: (val) {
//                       setState(() {
//                         selectedUnits[globalIndex] =
//                             provider.weightTypeList.firstWhere(
//                           (e) => e.unit == val,
//                         );
//                       });
//                     },
//                   ),
//                 ),
//               ],
//             ),
//             highlight: hasExistingReq,
//           ),
//         ),
//       ],
//     );
//   });
// }
//
// Widget _cell(double width, Widget child,
//     {bool showDivider = false, bool highlight = false}) {
//   return Container(
//     width: width,
//     height: rowHeight,
//     padding: const EdgeInsets.symmetric(horizontal: 10),
//     decoration: BoxDecoration(
//       color: highlight
//           ? gSecondaryColor.withAlpha(AlphaHelper.fromOpacity(0.1))
//           : Colors.transparent,
//       border: Border(
//         bottom: BorderSide(color: gHintTextColor.withAlpha(40)),
//         right: showDivider
//             ? BorderSide(color: gHintTextColor.withAlpha(40))
//             : BorderSide.none,
//       ),
//     ),
//     alignment: Alignment.centerLeft,
//     child: child,
//   );
// }
}
