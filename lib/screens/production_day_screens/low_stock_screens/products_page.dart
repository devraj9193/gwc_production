import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/utils/gwc_apis.dart';
import 'package:gwc_shipping_web/widgets/loading_indicator.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../common_widget/button/button_widget.dart';
import '../../../controller/model/product_models/products_model.dart';
import '../../../controller/model/supply_chain_models/raw_materials_model.dart';
import '../../../controller/providers/production_day_provider.dart';
import '../../../utils/constants.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/action_buttons/common_item_buttons.dart';
import '../../../widgets/common_dialog.dart';
import '../../../widgets/common_empty_state.dart';
import '../../../widgets/common_search_bar.dart';
import '../../../widgets/iamge_picker_widget/thumbnail_view.dart';
import '../../../widgets/no_data.dart';
import '../../../widgets/table_widgets/cell_widget.dart';
import '../../../widgets/table_widgets/common_table.dart';
import '../../../widgets/text_field_widgets/common_drop_down.dart';
import '../../../widgets/text_field_widgets/custom_date_text_field.dart';
import 'existing_req_popup.dart';

class ProductsPage extends StatefulWidget {
  final List<ProductsList> filteredProducts;
  final VoidCallback? onProductsAdded;

  const ProductsPage(
      {super.key, required this.filteredProducts, this.onProductsAdded});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  List<bool> selectedRows = [];
  bool selectAll = false;

  List<TextEditingController> qtyControllers = [];
  List<WeightTypeList?> selectedUnits = [];

  final double rowHeight = 48;

  bool isInitialized = false;

  int get selectedItemCount => selectedRows.where((e) => e).length;

  @override
  void didUpdateWidget(covariant ProductsPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    final oldIds = oldWidget.filteredProducts.map((e) => e.id).toList();
    final newIds = widget.filteredProducts.map((e) => e.id).toList();

    if (oldIds.length != newIds.length ||
        !List.generate(
          oldIds.length,
          (index) => oldIds[index] == newIds[index],
        ).every((same) => same)) {
      _initStateLists();
    }
  }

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

  void _initStateLists() {
    final provider = context.read<ProductionDayProvider>();

    selectedRows = List.generate(widget.filteredProducts.length, (_) => false);

    qtyControllers = List.generate(
        widget.filteredProducts.length, (_) => TextEditingController());

    selectedUnits = List.generate(widget.filteredProducts.length, (index) {
      final product = widget.filteredProducts[index];
      final existing = product.existingRequirement;

      WeightTypeList? matchedUnit;

      // 1. Match existing requirement by unit ID first.
      if (existing?.unitId != null) {
        for (final unit in provider.weightTypeList) {
          if (unit.id == existing!.unitId) {
            matchedUnit = unit;
            break;
          }
        }
      }

      // 2. If not found, match existing requirement by unit name.
      if (matchedUnit == null && (existing?.unitName ?? '').trim().isNotEmpty) {
        final unitName = existing!.unitName!.trim().toLowerCase();

        for (final unit in provider.weightTypeList) {
          if ((unit.unit ?? '').trim().toLowerCase() == unitName) {
            matchedUnit = unit;
            break;
          }
        }
      }

      // 3. Fallback: match the product's current stock unit name.
      if (matchedUnit == null &&
          (product.displayCurrentStockUnitName ?? '').trim().isNotEmpty) {
        final stockUnitName =
            product.displayCurrentStockUnitName!.trim().toLowerCase();

        for (final unit in provider.weightTypeList) {
          if ((unit.unit ?? '').trim().toLowerCase() == stockUnitName) {
            matchedUnit = unit;
            break;
          }
        }
      }

      return matchedUnit;
    });

    selectAll = false;
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveHelper(context).isDesktop;
    final provider = context.watch<ProductionDayProvider>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: widget.filteredProducts.isEmpty
              ? const Center(child: NoData())
              : isDesktop
                  // DESKTOP: KEEP THE EXISTING TABLE
                  ? LayoutBuilder(
                      builder: (context, constraints) {
                        return Card(
                          color: gWhiteColor,
                          elevation: 1,
                          shadowColor: gBlackColor.withAlpha(
                            AlphaHelper.fromOpacity(0.08),
                          ),
                          margin: EdgeInsets.symmetric(
                            vertical: 0.h,
                            horizontal: 2.w,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(8),
                              topRight: Radius.circular(8),
                            ),
                            side: BorderSide(
                              color: gGreyColor.withAlpha(
                                AlphaHelper.fromOpacity(0.1),
                              ),
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: CommonTable(
                              headers: const [
                                "Product",
                                "Category",
                                "Stock",
                                "Threshold",
                                "Input (in Kg)",
                                "Output (in Kg)",
                                "Ratio",
                                "Yield  (in %)",
                                "Existing Details",
                                "Enter Qty",
                              ],
                              columnWidths: [
                                260,
                                180,
                                120,
                                100,
                                100,
                                100,
                                100,
                                100,
                                100,
                                360,
                              ],
                              rowHeight: rowHeight,
                              hasBottomRadius: false,
                              showSelectAll: true,
                              selectAllValue: selectedRows.isNotEmpty &&
                                  selectedRows.every((e) => e),
                              onSelectAllChanged: _toggleSelectAll,
                              rows: _commonTableRows(provider, isDesktop),
                              cellColorCondition:
                                  (rowIndex, columnIndex, child) {
                                final product =
                                    widget.filteredProducts[rowIndex];

                                if (columnIndex == 0 ||
                                    product.existingRequirement != null) {
                                  return gSecondaryColor.withAlpha(
                                    AlphaHelper.fromOpacity(0.1),
                                  );
                                }

                                return Colors.transparent;
                              },
                            ),
                          ),
                        );
                      },
                    )
                  // MOBILE: ANIMATED PRODUCT CARDS
                  : _buildMobileProductList(provider),
        ),
        _submitButton(),
      ],
    );
  }

  Widget _buildMobileProductList(ProductionDayProvider provider) {
    return Column(
      children: [
        // Select all header
        Container(
          margin: EdgeInsets.fromLTRB(3.w, 0.5.h, 3.w, 1.h),
          padding: EdgeInsets.symmetric(
            horizontal: 3.w,
            vertical: 1.h,
          ),
          decoration: BoxDecoration(
            color: gWhiteColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: gGreyColor.withAlpha(
                AlphaHelper.fromOpacity(0.15),
              ),
            ),
          ),
          child: Row(
            children: [
              Checkbox(
                value: selectedRows.isNotEmpty && selectedRows.every((e) => e),
                activeColor: gSecondaryColor,
                onChanged: (value) {
                  _toggleSelectAll(value ?? false);
                },
              ),
              Expanded(
                child: Text(
                  'Select All Products',
                  style: TextStyle(
                    fontFamily: fontMedium,
                    fontSize: fontSize11,
                    color: gBlackColor,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 2.5.w,
                  vertical: 0.6.h,
                ),
                decoration: BoxDecoration(
                  color: gSecondaryColor.withAlpha(
                    AlphaHelper.fromOpacity(0.09),
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${widget.filteredProducts.length} Items',
                  style: TextStyle(
                    fontFamily: fontMedium,
                    fontSize: fontSize09,
                    color: gSecondaryColor,
                  ),
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: ListView.separated(
            padding: EdgeInsets.fromLTRB(3.w, 0, 3.w, 2.h),
            itemCount: widget.filteredProducts.length,
            separatorBuilder: (_, __) => SizedBox(height: 1.2.h),
            itemBuilder: (context, index) {
              return _buildMobileProductCard(provider, index);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMobileProductCard(ProductionDayProvider provider, int index) {
    final product = widget.filteredProducts[index];

    final stock = double.tryParse(
          product.currentStock?.toString() ?? '0',
        ) ??
        0;

    final threshold = double.tryParse(
          product.thresholdQty?.toString() ?? '0',
        ) ??
        0;

    final isLow = stock <= threshold;
    final isSelected = selectedRows[index];
    final hasExistingReq = product.existingRequirement != null;

    final statusColor = isLow ? Colors.deepOrange : Colors.green;

    return TweenAnimationBuilder<double>(
      key: ValueKey('low-stock-${product.id}'),
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 250 + (index % 5) * 60),
      curve: Curves.easeOutCubic,
      builder: (context, animation, child) {
        return Opacity(
          opacity: animation,
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - animation)),
            child: child,
          ),
        );
      },
      child: _MobileProductCardContent(
        product: product,
        isSelected: isSelected,
        hasExistingReq: hasExistingReq,
        stock: stock,
        threshold: threshold,
        isLow: isLow,
        statusColor: statusColor,
        quantityController: qtyControllers[index],
        selectedUnit: selectedUnits[index],
        units: provider.weightTypeList,
        onSelectionChanged: (value) async {
          await _handleMobileSelection(index, value);
        },
        onQuantityChanged: () {
          setState(() {});
        },
        onUnitChanged: (value) {
          setState(() {
            selectedUnits[index] = provider.weightTypeList.firstWhere(
              (unit) => unit.unit == value,
            );
          });
        },
        onExistingDetails: () {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => ExistingReqPopup(req: product),
          );
        },
      ),
    );
  }

  Future<void> _handleMobileSelection(
    int index,
    bool? value,
  ) async {
    if (value == null) return;

    final product = widget.filteredProducts[index];

    if (value && product.existingRequirement != null) {
      final prodDate = product.existingRequirement?.requirement?.prodDate ?? '';

      final allow = await _showExistingProdDialog(
        product.name ?? '',
        prodDate,
      );

      if (!allow || !mounted) return;
    }

    if (!mounted) return;

    setState(() {
      selectedRows[index] = value;

      if (value) {
        // Match the current stock unit when selecting a product.
        final stockUnit =
            (product.displayCurrentStockUnitName ?? '').trim().toLowerCase();

        selectedUnits[index] = context
            .read<ProductionDayProvider>()
            .weightTypeList
            .cast<WeightTypeList?>()
            .firstWhere(
              (unit) => (unit?.unit ?? '').trim().toLowerCase() == stockUnit,
              orElse: () => null,
            );
      } else {
        qtyControllers[index].clear();
        selectedUnits[index] = null;
      }

      selectAll = selectedRows.isNotEmpty && selectedRows.every((e) => e);
    });
  }

  void _toggleSelectAll(bool value) {
    setState(() {
      selectAll = value;

      for (int i = 0; i < selectedRows.length; i++) {
        selectedRows[i] = value;

        if (value) {
          // Auto-fill unit when selecting all.
          final stockUnitName =
              (widget.filteredProducts[i].displayCurrentStockUnitName ?? '')
                  .trim()
                  .toLowerCase();

          selectedUnits[i] = context
              .read<ProductionDayProvider>()
              .weightTypeList
              .cast<WeightTypeList?>()
              .firstWhere(
                (unit) =>
                    (unit?.unit ?? '').trim().toLowerCase() == stockUnitName,
                orElse: () => null,
              );
        } else {
          qtyControllers[i].clear();
          selectedUnits[i] = null;
        }
      }
    });
  }

  List<List<Widget>> _commonTableRows(
      ProductionDayProvider provider, bool isDesktop) {
    return List.generate(widget.filteredProducts.length, (i) {
      final product = widget.filteredProducts[i];
      final globalIndex = i;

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
                    selectAll =
                        selectedRows.isNotEmpty && selectedRows.every((e) => e);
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
        CellWidget(text: product.displayCategoryName ?? ''),
        Row(
          children: [
            Text(
              "$stockQty ${product.displayCurrentStockUnitName}",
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
        CellWidget(
            text: "$thresholdQty ${product.displayCurrentStockUnitName}"),
        CellWidget(text: product.inputKg),
        CellWidget(text: product.outputKg),
        CellWidget(text: product.ratio),
        CellWidget(text: product.yieldPercent),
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
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                ],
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

  // ================= SUBMIT BUTTON =================
  Widget _submitButton() {
    final isDesktop = ResponsiveHelper(context).isDesktop;
    return Card(
      color: gBgColor,
      elevation: 1,
      shadowColor: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.8)),
      margin: EdgeInsets.only(bottom: 1.h, left: 2.w, right: 2.w),
      shape: RoundedRectangleBorder(
        borderRadius: isDesktop
            ? const BorderRadius.only(
                bottomLeft: Radius.circular(8),
                bottomRight: Radius.circular(8),
              )
            : const BorderRadius.all(Radius.circular(8)),
        side: BorderSide(
          color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
          width: 1,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 1.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            ButtonWidget(
              text: "Add More Items",
              onPressed: () {
                debugPrint("Add More Items clicked");
                _showAddMoreItemsDialog();
              },
              isLoading: false,
              radius: 8,
              color: gSecondaryColor,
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
                            GwcApi().showSnackBar(
                              context,
                              "Enter quantity & unit for all selected items",
                              isError: true,
                            );
                            return;
                          }

                          items.add({
                            "id": widget.filteredProducts[i].id,
                            "stock_at_requirement":
                                widget.filteredProducts[i].currentStock,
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

  Future<void> _showAddMoreItemsDialog() async {
    final provider = context.read<ProductionDayProvider>();

    final TextEditingController searchController = TextEditingController();
    final Set<int> selectedIds = <int>{};

    String searchQuery = '';
    int? hoveredId;

    // Start API request, but DO NOT wait for it.
    if (provider.productList.isEmpty &&
        !provider.isLoading(LoadingType.products)) {
      provider.fetchProducts(context);
    }

    try {
      await showGeneralDialog<void>(
        context: context,
        barrierDismissible: true,
        barrierLabel: 'Add More Items',
        barrierColor: Colors.black.withValues(alpha: 0.45),
        transitionDuration: const Duration(milliseconds: 280),
        pageBuilder: (dialogContext, animation, secondaryAnimation) {
          return StatefulBuilder(
            builder: (dialogContext, setDialogState) {
              return Consumer<ProductionDayProvider>(
                builder: (context, provider, child) {
                  final isLoading = provider.isLoading(LoadingType.products);

                  final availableProducts =
                      provider.productList.where((product) {
                    return product.id != null &&
                        !provider.lowStockList.any(
                          (item) => item.id == product.id,
                        );
                  }).toList();

                  final filteredItems = availableProducts.where((product) {
                    final name = (product.name ?? '').toLowerCase();
                    final category =
                        (product.displayCategoryName ?? '').toLowerCase();

                    return name.contains(searchQuery) ||
                        category.contains(searchQuery);
                  }).toList();

                  return CommonDialog(
                    title: 'Add More Items',
                    width: ResponsiveHelper(context).isDesktop ? 58 : 90,
                    radius: 14,
                    centerTitle: false,
                    isButtons: true,
                    primaryButtonText: 'Add Selected (${selectedIds.length})',
                    secondaryButtonText: 'Cancel',
                    alignment: Alignment.centerRight,
                    onSecondaryPressed: () {
                      Navigator.of(dialogContext).pop();
                    },
                    onPrimaryPressed: selectedIds.isEmpty || isLoading
                        ? null
                        : () {
                            final selectedProducts =
                                availableProducts.where((product) {
                              return selectedIds.contains(product.id);
                            }).toList();

                            if (selectedProducts.isEmpty) return;

                            provider.addMoreLowStockProducts(
                              selectedProducts,
                            );

                            Navigator.of(dialogContext).pop();
                            widget.onProductsAdded?.call();
                          },
                    content: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CommonSearchBar(
                          controller: searchController,
                          width: ResponsiveHelper(context).isDesktop ? 20 : 50,
                          topPadding: 0,
                          hintText: 'Search product or category...',
                          fillColor: gWhiteColor,
                          borderColor: gSecondaryColor,
                          onChanged: (value) {
                            setDialogState(() {
                              searchQuery = value.trim().toLowerCase();
                            });
                          },
                          onClear: () {
                            setDialogState(() {
                              searchQuery = '';
                              searchController.clear();
                            });
                          },
                        ),
                        SizedBox(height: 1.5.h),
                        Row(
                          children: [
                            Text(
                              'Available Products',
                              style: TextStyle(
                                fontFamily: fontMedium,
                                fontSize: fontSize11,
                                color: gBlackColor,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              isLoading
                                  ? 'Loading...'
                                  : '${filteredItems.length} items',
                              style: TextStyle(
                                fontFamily: fontBook,
                                fontSize: fontSize10,
                                color: gGreyColor,
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 1.h),

                        // Loading appears ONLY in the product list area.
                        if (isLoading)
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 10.w),
                            child: const LoadingIndicator(),
                          )
                        else if (filteredItems.isEmpty)
                          SizedBox(
                            height: 400,
                            width: double.infinity,
                            child: CommonEmptyState(
                              title: availableProducts.isEmpty
                                  ? 'No Additional Products'
                                  : 'No Products Found',
                              message: availableProducts.isEmpty
                                  ? 'All products have already been added. There are no additional products to display.'
                                  : 'We could not find any products matching your search. Try a different product or category.',
                              icon: availableProducts.isEmpty
                                  ? Icons.inventory_2_outlined
                                  : Icons.search_off_rounded,
                            ),
                          )
                        else
                          SizedBox(
                            height: 400,
                            child: ListView.separated(
                              itemCount: filteredItems.length,
                              separatorBuilder: (_, __) =>
                                  SizedBox(height: 0.8.h),
                              itemBuilder: (context, index) {
                                final product = filteredItems[index];
                                final int id = product.id!;
                                final bool isSelected =
                                    selectedIds.contains(id);
                                final bool isHovered = hoveredId == id;

                                final double stock = double.tryParse(
                                      product.currentStock?.toString() ?? '0',
                                    ) ??
                                    0;

                                final double threshold = double.tryParse(
                                      product.thresholdQty?.toString() ?? '0',
                                    ) ??
                                    0;

                                final String category =
                                    (product.displayCategoryName ?? '').trim();

                                final Color stockColor = stock <= threshold
                                    ? Colors.orange
                                    : Colors.green;

                                return MouseRegion(
                                  onEnter: (_) {
                                    setDialogState(() => hoveredId = id);
                                  },
                                  onExit: (_) {
                                    setDialogState(() => hoveredId = null);
                                  },
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    curve: Curves.easeOut,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? gSecondaryColor.withValues(
                                              alpha: 0.07)
                                          : isHovered
                                              ? gTapColor
                                              : gWhiteColor,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: isSelected
                                            ? gSecondaryColor
                                            : isHovered
                                                ? gSecondaryColor.withValues(
                                                    alpha: 0.35)
                                                : gGreyColor.withValues(
                                                    alpha: 0.18),
                                        width: isSelected ? 1.4 : 1,
                                      ),
                                    ),
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(10),
                                      onTap: () {
                                        setDialogState(() {
                                          if (isSelected) {
                                            selectedIds.remove(id);
                                          } else {
                                            selectedIds.add(id);
                                          }
                                        });
                                      },
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 1.w,
                                          vertical: 1.h,
                                        ),
                                        child: Row(
                                          children: [
                                            Checkbox(
                                              value: isSelected,
                                              activeColor: gSecondaryColor,
                                              onChanged: (value) {
                                                setDialogState(() {
                                                  if (value == true) {
                                                    selectedIds.add(id);
                                                  } else {
                                                    selectedIds.remove(id);
                                                  }
                                                });
                                              },
                                            ),
                                            SizedBox(width: 1.w),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    product.name ??
                                                        'Unnamed product',
                                                    maxLines: 2,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontFamily: fontMedium,
                                                      fontSize: fontSize11,
                                                      color: gBlackColor,
                                                    ),
                                                  ),
                                                  SizedBox(height: 0.5.h),
                                                  Row(
                                                    children: [
                                                      const Icon(
                                                        Icons.category_outlined,
                                                        size: 13,
                                                        color: gGreyColor,
                                                      ),
                                                      SizedBox(width: 0.4.w),
                                                      Expanded(
                                                        child: Text(
                                                          category.isEmpty
                                                              ? 'Uncategorized'
                                                              : category,
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style: TextStyle(
                                                            fontFamily:
                                                                fontBook,
                                                            fontSize:
                                                                fontSize09,
                                                            color: gGreyColor,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                            SizedBox(width: 1.w),
                                            Container(
                                              constraints: const BoxConstraints(
                                                minWidth: 65,
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 7,
                                              ),
                                              decoration: BoxDecoration(
                                                color: stockColor.withValues(
                                                    alpha: 0.10),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Column(
                                                children: [
                                                  Text(
                                                    'STOCK',
                                                    style: TextStyle(
                                                      fontFamily: fontMedium,
                                                      fontSize: fontSize08,
                                                      color: gGreyColor,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 3),
                                                  Text(
                                                    '$stock ${product.displayWeightTypeName ?? ''}',
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                      fontFamily: fontMedium,
                                                      fontSize: fontSize09,
                                                      color: stockColor,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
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
        transitionBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );

          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(
                begin: 0.92,
                end: 1,
              ).animate(curved),
              child: child,
            ),
          );
        },
      );
    } catch (e, stackTrace) {
      debugPrint('Add More Items dialog error: $e');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        searchController.dispose();
      });
    }
  }
}

class _MobileProductCardContent extends StatefulWidget {
  final ProductsList product;
  final bool isSelected;
  final bool hasExistingReq;
  final double stock;
  final double threshold;
  final bool isLow;
  final Color statusColor;
  final TextEditingController quantityController;
  final WeightTypeList? selectedUnit;
  final List<WeightTypeList> units;
  final ValueChanged<bool?> onSelectionChanged;
  final VoidCallback onQuantityChanged;
  final ValueChanged<String?> onUnitChanged;
  final VoidCallback onExistingDetails;

  const _MobileProductCardContent({
    required this.product,
    required this.isSelected,
    required this.hasExistingReq,
    required this.stock,
    required this.threshold,
    required this.isLow,
    required this.statusColor,
    required this.quantityController,
    required this.selectedUnit,
    required this.units,
    required this.onSelectionChanged,
    required this.onQuantityChanged,
    required this.onUnitChanged,
    required this.onExistingDetails,
  });

  @override
  State<_MobileProductCardContent> createState() =>
      _MobileProductCardContentState();
}

class _MobileProductCardContentState extends State<_MobileProductCardContent> {
  bool isHovered = false;

  bool _hasValue(String? value) {
    return value != null &&
        value.trim().isNotEmpty &&
        value.trim().toLowerCase() != 'null';
  }

  List<Map<String, String>> _getProductionMetrics(ProductsList product) {
    final metrics = <Map<String, String>>[];

    if (_hasValue(product.inputKg)) {
      metrics.add({
        'label': 'Input (in Kg)',
        'value': product.inputKg!.trim(),
      });
    }

    if (_hasValue(product.outputKg)) {
      metrics.add({
        'label': 'Output (in Kg)',
        'value': product.outputKg!.trim(),
      });
    }

    if (_hasValue(product.ratio)) {
      metrics.add({
        'label': 'Ratio',
        'value': product.ratio!.trim(),
      });
    }

    if (_hasValue(product.yieldPercent)) {
      metrics.add({
        'label': 'Yield  (in %)',
        'value': product.yieldPercent!.trim(),
      });
    }

    return metrics;
  }

  Widget buildProductionMetrics(ProductsList product,
      {required bool isDesktop}) {
    final metrics = _getProductionMetrics(product);

    if (metrics.isEmpty) {
      return const SizedBox.shrink();
    }

    return Wrap(
      spacing: isDesktop ? 6 : 8,
      runSpacing: isDesktop ? 5 : 7,
      children: metrics.map((metric) {
        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 7 : 10,
            vertical: isDesktop ? 4 : 7,
          ),
          decoration: BoxDecoration(
            color: gSecondaryColor.withAlpha(
              AlphaHelper.fromOpacity(0.07),
            ),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: gSecondaryColor.withAlpha(
                AlphaHelper.fromOpacity(0.15),
              ),
            ),
          ),
          child: RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: '${metric['label']}: ',
                  style: TextStyle(
                    fontFamily: fontBook,
                    fontSize: isDesktop ? fontSize08 : fontSize09,
                    color: gGreyColor,
                  ),
                ),
                TextSpan(
                  text: metric['value'],
                  style: TextStyle(
                    fontFamily: fontBold,
                    fontSize: isDesktop ? fontSize09 : fontSize10,
                    color: gSecondaryColor,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return MouseRegion(
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(
          0,
          isHovered ? -2 : 0,
          0,
        ),
        padding: EdgeInsets.all(3.w),
        decoration: BoxDecoration(
          color: widget.isSelected
              ? gSecondaryColor.withAlpha(
                  AlphaHelper.fromOpacity(0.055),
                )
              : gWhiteColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: widget.isSelected
                ? gSecondaryColor
                : isHovered
                    ? gSecondaryColor.withAlpha(
                        AlphaHelper.fromOpacity(0.45),
                      )
                    : gGreyColor.withAlpha(
                        AlphaHelper.fromOpacity(0.15),
                      ),
            width: widget.isSelected ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: gBlackColor.withAlpha(
                AlphaHelper.fromOpacity(
                  isHovered ? 0.08 : 0.025,
                ),
              ),
              blurRadius: isHovered ? 12 : 5,
              offset: Offset(0, isHovered ? 5 : 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product details
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: widget.isSelected,
                  activeColor: gSecondaryColor,
                  onChanged: widget.onSelectionChanged,
                ),
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: gTapColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: ThumbnailView(
                    context: context,
                    imageUrl: product.itemPhoto,
                    fileName: product.name,
                    width: 58,
                    height: 58,
                  ),
                ),
                SizedBox(width: 2.5.w),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(top: 0.5.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name ?? 'Unnamed product',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: fontMedium,
                            fontSize: fontSize12,
                            color: gBlackColor,
                          ),
                        ),
                        SizedBox(height: 0.5.h),
                        Row(
                          children: [
                            Icon(
                              Icons.category_outlined,
                              size: 14,
                              color: gGreyColor,
                            ),
                            SizedBox(width: 1.w),
                            Expanded(
                              child: Text(
                                (product.displayCategoryName ?? '')
                                        .trim()
                                        .isEmpty
                                    ? 'Uncategorized'
                                    : product.displayCategoryName!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: fontBook,
                                  fontSize: fontSize10,
                                  color: gGreyColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (widget.hasExistingReq) ...[
                          SizedBox(height: 0.5.h),
                          InkWell(
                            onTap: widget.onExistingDetails,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.info_outline,
                                  size: 14,
                                  color: gSecondaryColor,
                                ),
                                SizedBox(width: 1.w),
                                Text(
                                  'Existing requirement',
                                  style: TextStyle(
                                    fontFamily: fontMedium,
                                    fontSize: fontSize09,
                                    color: gSecondaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: 1.5.h),

            // Stock and threshold information
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: 2.5.w,
                vertical: 1.2.h,
              ),
              decoration: BoxDecoration(
                color: gTapColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _infoColumn(
                      'CURRENT STOCK',
                      '${widget.stock} ${product.displayCurrentStockUnitName ?? ''}',
                      widget.statusColor,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 34,
                    color: gGreyColor.withAlpha(
                      AlphaHelper.fromOpacity(0.2),
                    ),
                  ),
                  SizedBox(width: 3.w),
                  Expanded(
                    child: _infoColumn(
                      'THRESHOLD',
                      '${widget.threshold} ${product.displayCurrentStockUnitName ?? ''}',
                      gBlackColor,
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 2.w,
                      vertical: 0.6.h,
                    ),
                    decoration: BoxDecoration(
                      color: widget.statusColor.withAlpha(
                        AlphaHelper.fromOpacity(0.1),
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      widget.isLow ? 'LOW' : 'STABLE',
                      style: TextStyle(
                        fontFamily: fontMedium,
                        fontSize: fontSize09,
                        color: widget.statusColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
// Production Metrics
            if (_getProductionMetrics(product).isNotEmpty) ...[
              SizedBox(height: 1.2.h),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(2.w),
                decoration: BoxDecoration(
                  color: gSecondaryColor.withAlpha(
                    AlphaHelper.fromOpacity(0.045),
                  ),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: gSecondaryColor.withAlpha(
                      AlphaHelper.fromOpacity(0.12),
                    ),
                  ),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _getProductionMetrics(product).map((metric) {
                        return SizedBox(
                          width: (constraints.maxWidth - 8) / 2,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 2.w,
                              vertical: 1.h,
                            ),
                            decoration: BoxDecoration(
                              color: gWhiteColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  metric['label']!,
                                  style: TextStyle(
                                    fontFamily: fontBook,
                                    fontSize: fontSize09,
                                    color: gGreyColor,
                                  ),
                                ),
                                SizedBox(height: 0.4.h),
                                Text(
                                  metric['value']!,
                                  style: TextStyle(
                                    fontFamily: fontBold,
                                    fontSize: fontSize11,
                                    color: gBlackColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ),
            ],
            // Animated quantity and unit inputs
            AnimatedSize(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              child: widget.isSelected
                  ? Padding(
                      padding: EdgeInsets.only(top: 1.5.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Requirement Details',
                            style: TextStyle(
                              fontFamily: fontMedium,
                              fontSize: fontSize11,
                              color: gBlackColor,
                            ),
                          ),
                          SizedBox(height: 1.h),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 5,
                                child: CustomTextField(
                                  height: 5.5.h,
                                  controller: widget.quantityController,
                                  hintText: 'Enter Qty',
                                  enable: true,
                                  prefixIcon: Icons.production_quantity_limits,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(
                                      RegExp(r'^\d*\.?\d*'),
                                    ),
                                  ],
                                  borderType: TextFieldBorderType.full,
                                  fillColor: gWhiteColor,
                                  borderClr: kLineColor,
                                ),
                              ),
                              SizedBox(width: 2.w),
                              Expanded(
                                flex: 4,
                                child: CommonDropdown(
                                  label: 'Unit',
                                  value: widget.selectedUnit?.unit,
                                  priority: widget.units
                                      .map((e) => e.unit ?? '')
                                      .toList(),
                                  enable: true,
                                  fillColor: gWhiteColor,
                                  borderClr: kLineColor,
                                  isFullBorder: true,
                                  showCheckIcon: false,
                                  fullWidth: double.infinity,
                                  onChanged: widget.onUnitChanged,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoColumn(
    String label,
    String value,
    Color valueColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: fontMedium,
            fontSize: fontSize08,
            color: gGreyColor,
          ),
        ),
        SizedBox(height: 0.5.h),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: fontMedium,
            fontSize: fontSize10,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
