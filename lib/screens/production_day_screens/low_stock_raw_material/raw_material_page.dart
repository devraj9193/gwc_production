import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/widgets/common_divider.dart';
import '../../../common_widget/button/button_widget.dart';
import '../../../utils/common_utils.dart';
import '../../../utils/navigation_helper.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/iamge_picker_widget/thumbnail_view.dart';
import '../../../widgets/table_widgets/cell_widget.dart';
import '../../../widgets/table_widgets/common_table.dart';
import '../../../widgets/text_field_widgets/common_drop_down.dart';
import 'package:provider/provider.dart';

import '../../../controller/model/low_stock_models/low_raw_material_model.dart';
import '../../../controller/providers/production_day_provider.dart';
import '../../../utils/constants.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../widgets/action_buttons/common_item_buttons.dart';
import '../../../widgets/common_dialog.dart';
import '../../../widgets/no_data.dart';
import '../low_stock_screens/po_details_popup.dart';
import '../low_stock_screens/vendors_popup.dart';
import 'create_purchase_request/create_purchase_request.dart';

class RawMaterialPage extends StatefulWidget {
  final List<LowRawMaterial> filteredRawMaterials;
  final int currentTabIndex;

  final bool Function() hasSelection;
  final VoidCallback clearSelections;

  const RawMaterialPage({
    super.key,
    required this.filteredRawMaterials,
    required this.currentTabIndex,
    required this.hasSelection,
    required this.clearSelections,
  });

  @override
  State<RawMaterialPage> createState() => RawMaterialPageState();
}

class RawMaterialPageState extends State<RawMaterialPage> {
  List<bool> selectedRows = [];
  bool selectAll = false;

  final double rowHeight = 48;
  final int itemsPerPage = 10;
  int currentPage = 1;

  @override
  void initState() {
    super.initState();
    _initStateLists();
  }

  @override
  void didUpdateWidget(covariant RawMaterialPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    /// Reset selections when filter or tab changes
    if (oldWidget.filteredRawMaterials != widget.filteredRawMaterials) {
      _initStateLists();
    }
  }

  void _initStateLists() {
    selectedRows =
        List.generate(widget.filteredRawMaterials.length, (_) => false);

    selectAll = false;
    currentPage = 1;
  }

  int get pageStart => (currentPage - 1) * itemsPerPage;

  int get pageEnd {
    final end = pageStart + itemsPerPage;
    return end > widget.filteredRawMaterials.length
        ? widget.filteredRawMaterials.length
        : end;
  }

  bool _isCurrentPageFullySelected() {
    for (int i = pageStart; i < pageEnd; i++) {
      if (!selectedRows[i]) return false;
    }
    return true;
  }

  List<LowRawMaterial> get paginatedData =>
      widget.filteredRawMaterials.sublist(pageStart, pageEnd);

  bool hasAnySelection() {
    return selectedRows.any((e) => e);
  }

  void clearAllSelections() {
    setState(() {
      for (int i = 0; i < selectedRows.length; i++) {
        selectedRows[i] = false;
      }
      selectAll = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveHelper(context).isDesktop;

    final provider = context.watch<ProductionDayProvider>();
    final totalPages =
        (widget.filteredRawMaterials.length / itemsPerPage).ceil();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: widget.filteredRawMaterials.isEmpty
              ? const Center(child: NoData())
              : isDesktop
              ? LayoutBuilder(
            builder: (context, constraints) {
              return Card(
                color: gWhiteColor,
                elevation: 1,
                shadowColor: gBlackColor.withAlpha(
                  AlphaHelper.fromOpacity(0.8),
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
                      "Type",
                      "MOQ",
                      "Delivery Days",
                      "Action",
                    ],
                    columnWidths: [
                      220, 180, 140, 140,
                      140, 140, 140, 140,
                    ],
                    rowHeight: rowHeight,
                    hasBottomRadius: false,
                    rows: _commonTableRows(provider, isDesktop),
                    cellColorCondition:
                        (rowIndex, columnIndex, child) {
                      final product = paginatedData[rowIndex];
                      final hasExistingPo =
                          product.existingPo != null;

                      if (columnIndex == 0 || hasExistingPo) {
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
              : _buildMobileRawMaterialList(),
        ),
        pagination(totalPages,isDesktop),
      ],
    );
  }

  Widget _buildMobileRawMaterialList() {
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(3.w, 1.h, 3.w, 2.h),
      itemCount: paginatedData.length,
      itemBuilder: (context, index) {
        final product = paginatedData[index];
        final globalIndex = pageStart + index;

        final stockQty =
            int.tryParse(product.currentStock ?? '0') ?? 0;
        final thresholdQty =
            int.tryParse(product.thresholdQty ?? '0') ?? 0;

        final isLow = stockQty <= thresholdQty;
        final hasExistingPo = product.existingPo != null;
        final isSelected = selectedRows[globalIndex];

        final statusColor = isLow ? gSecondaryColor : gPrimaryColor;

        final primaryVendors = product.vendors
            ?.where((v) => v.isPrimary == "1")
            .toList() ??
            [];

        final primaryVendor =
        primaryVendors.isNotEmpty ? primaryVendors.first : null;

        final moqValue = primaryVendor?.moq ?? '';
        final deliveryDaysValue = primaryVendor?.deliveryDays ?? '';

        return TweenAnimationBuilder<double>(
          key: ValueKey('raw-material-$globalIndex'),
          tween: Tween<double>(begin: 0, end: 1),
          duration: Duration(milliseconds: 250 + (index * 45)),
          curve: Curves.easeOutCubic,
          builder: (context, animation, child) {
            return Opacity(
              opacity: animation,
              child: Transform.translate(
                offset: Offset(0, 12 * (1 - animation)),
                child: child,
              ),
            );
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            margin: EdgeInsets.only(bottom: 1.5.h),
            decoration: BoxDecoration(
              color: isSelected
                  ? gSecondaryColor.withAlpha(12)
                  : gWhiteColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected
                    ? gSecondaryColor
                    : hasExistingPo
                    ? gSecondaryColor.withAlpha(90)
                    : gGreyColor.withAlpha(35),
                width: isSelected ? 1.5 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: gBlackColor.withAlpha(10),
                  blurRadius: isSelected ? 12 : 7,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product header
                  Padding(
                    padding: EdgeInsets.fromLTRB(2.w, 1.4.h, 2.w, 1.h),
                    child: Row(
                      children: [
                        Transform.scale(
                          scale: 0.9,
                          child: Checkbox(
                            value: isSelected,
                            activeColor: gSecondaryColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5),
                            ),
                            onChanged: (value) async {
                              if (value == true && hasExistingPo) {
                                final allow = await _showExistingPoDialog(
                                  product.rawMaterialName ?? '',
                                  product.existingPo?.pONo ?? '',
                                );

                                if (!allow) return;
                              }

                              if (!mounted) return;

                              setState(() {
                                selectedRows[globalIndex] = value!;
                                selectAll = _isCurrentPageFullySelected();
                              });
                            },
                          ),
                        ),
                        Container(
                          width: 54,
                          height: 54,
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: gBgColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: ThumbnailView(
                            context: context,
                            imageUrl: product.rawMaterialThumbnail,
                            fileName: product.rawMaterialName,
                            width: 12.w,
                            height: 12.w,
                          ),
                        ),
                        SizedBox(width: 3.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.rawMaterialName ?? 'Unnamed product',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: fontMedium,
                                  fontSize: fontSize12,
                                  color: gBlackColor,
                                  height: 1.3,
                                ),
                              ),
                              SizedBox(height: 0.7.h),
                              Row(
                                children: [
                                  Icon(
                                    Icons.inventory_2_outlined,
                                    size: 13,
                                    color: gHintTextColor,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      product.category ?? 'Uncategorized',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontFamily: fontBook,
                                        fontSize: fontSize09,
                                        color: gHintTextColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        CommonItemButtons(
                          vendorDetails: () {
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (_) => VendorsPopup(
                                vendors: product.vendors ?? [],
                              ),
                            );
                          },
                          poDetails: hasExistingPo
                              ? () {
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (_) => PoDetailsPopup(
                                poDetails:
                                product.allExistingPos ?? [],
                              ),
                            );
                          }
                              : null,
                        ),
                      ],
                    ),
                  ),

                 CommonDivider(),

                  // Stock summary
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 3.w,
                      vertical: 1.3.h,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _mobileMetric(
                            label: 'CURRENT STOCK',
                            value:
                            '$stockQty${product.weightUnit ?? ''}',
                            icon: Icons.inventory_outlined,
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 36,
                          color: gGreyColor.withAlpha(35),
                        ),
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(left: 3.w),
                            child: _mobileMetric(
                              label: 'THRESHOLD',
                              value:
                              '$thresholdQty${product.weightUnit ?? ''}',
                              icon: Icons.speed_rounded,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Stock status and existing PO indicator
                  Padding(
                    padding: EdgeInsets.fromLTRB(3.w, 0, 3.w, 1.2.h),
                    child: Row(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withAlpha(20),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: statusColor.withAlpha(65),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: statusColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                isLow ? 'Low stock' : 'Stock stable',
                                style: TextStyle(
                                  fontFamily: fontMedium,
                                  fontSize: fontSize09,
                                  color: statusColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        if (hasExistingPo)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.orange.withAlpha(20),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.receipt_long_outlined,
                                  size: 13,
                                  color: Colors.deepOrange,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Existing PO',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.deepOrange,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),

                  // Additional details
                  Container(
                    margin: EdgeInsets.symmetric(horizontal: 3.w),
                    padding: EdgeInsets.symmetric(
                      horizontal: 3.w,
                      vertical: 1.h,
                    ),
                    decoration: BoxDecoration(
                      color: gBgColor.withAlpha(150),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Column(
                      children: [
                        _mobileDetailRow(
                          'Type',
                          product.typeText ?? '-',
                        ),
                        _mobileDetailRow(
                          'Minimum order',
                          SafeString.value(moqValue),
                        ),
                        _mobileDetailRow(
                          'Delivery time',
                          SafeString.value(deliveryDaysValue),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 1.h),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _mobileMetric({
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
                  letterSpacing: 0.3,
                  color: gHintTextColor,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 0.5.h),
        Text(
          value,
          maxLines: 1,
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

  Widget _mobileDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 0.5.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 30.w,
            child: Text(
              label,
              style: TextStyle(
                fontFamily: fontBook,
                fontSize: fontSize10,
                color: gHintTextColor,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontFamily: fontMedium,
                fontSize: fontSize10,
                color: gBlackColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<List<Widget>> _commonTableRows(
      ProductionDayProvider provider, bool isDesktop) {
    return List.generate(paginatedData.length, (i) {
      final product = paginatedData[i];
      final globalIndex = pageStart + i;

      final int stockQty = int.tryParse(product.currentStock ?? '0') ?? 0;
      final int thresholdQty = int.tryParse(product.thresholdQty ?? '0') ?? 0;

      final isLow = stockQty <= thresholdQty;
      final statusColor = isLow ? gSecondaryColor : gPrimaryColor;

      final hasExistingPo = product.existingPo != null;

      final primaryVendor = product.vendors != null
          ? product.vendors!
                  .where((v) => v.isPrimary == "1")
                  .toList()
                  .isNotEmpty
              ? product.vendors!.where((v) => v.isPrimary == "1").toList().first
              : null
          : null;

      final moqValue = primaryVendor?.moq ?? '';
      final deliveryDaysValue = primaryVendor?.deliveryDays ?? '';

      return [
        // Product
        Row(
          children: [
            Transform.scale(
              scale: 0.75,
              child: Checkbox(
                value: selectedRows[globalIndex],
                activeColor: gSecondaryColor,
                onChanged: (v) async {
                  if (v == true && hasExistingPo) {
                    final poNo = product.existingPo?.pONo ?? "";
                    final allow = await _showExistingPoDialog(
                      product.rawMaterialName ?? '',
                      poNo,
                    );
                    if (!allow) return;
                  }

                  setState(() {
                    selectedRows[globalIndex] = v!;
                    selectAll = _isCurrentPageFullySelected();
                  });
                },
              ),
            ),
            Padding(
              padding: EdgeInsets.only(bottom: 1.h),
              child: ThumbnailView(
                context: context,
                imageUrl: product.rawMaterialThumbnail,
                fileName: product.rawMaterialName,
                width: 20,
                height: 20,
              ),
            ),
            SizedBox(width: 0.5.w),
            Expanded(
              child: Text(
                product.rawMaterialName ?? '',
                style: TextStyle(
                  fontFamily: fontMedium,
                  fontSize: fontSize10,
                ),
              ),
            ),
          ],
        ),
        CellWidget(text: product.category ?? ''),
        CellWidget(
          text: "$thresholdQty${product.weightUnit}",
        ),
        Row(
          children: [
            Text(
              "$stockQty${product.weightUnit}",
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
        CellWidget(text: product.typeText ?? ''),
        CellWidget(text: SafeString.value(moqValue)),
        CellWidget(text: SafeString.value(deliveryDaysValue)),
        // Action
        CommonItemButtons(
          vendorDetails: () {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (_) => VendorsPopup(vendors: product.vendors ?? []),
            );
          },
          poDetails: hasExistingPo
              ? () {
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (_) => PoDetailsPopup(
                      poDetails: product.allExistingPos ?? [],
                    ),
                  );
                }
              : null,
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
  Widget pagination(int totalPages,bool isDesktop) {
    return Card(
      color: gBgColor,
      elevation: 1,
      shadowColor: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.8)),
      margin: EdgeInsets.only(bottom: 1.h, left: 2.w, right: 2.w),
      shape: RoundedRectangleBorder(
        borderRadius: isDesktop? const BorderRadius.only(
          bottomLeft: Radius.circular(8),
          bottomRight: Radius.circular(8),
        ) : BorderRadius.circular(8),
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
                          text: '${widget.filteredRawMaterials.length}',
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
            if (hasAnySelection())
              ButtonWidget(
                text: 'Submit',
                onPressed: () async {
                  final selectedMaterials = <LowRawMaterial>[];

                  for (int i = 0; i < selectedRows.length; i++) {
                    if (selectedRows[i]) {
                      selectedMaterials.add(widget.filteredRawMaterials[i]);
                    }
                  }

                  await context
                      .read<ProductionDayProvider>()
                      .fetchVendorList(context);

                  context
                      .read<ProductionDayProvider>()
                      .setSelectedRawMaterials(selectedMaterials);

                  NavigationHelper.push(context, const CreatePurchaseRequest());
                },
                isLoading: false,
                radius: 8,
              ),
          ],
        ),
      ),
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

  Future<bool> _showExistingPoDialog(String name, String? poNo) async {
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
          content: StatefulBuilder(
            builder: (context, setState) {
              return Padding(
                padding: EdgeInsets.only(top: 1.h, bottom: 2.h),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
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
                              text: "This item already has an existing PO ",
                            ),
                            TextSpan(
                              text: poNo,
                              style: TextStyle(
                                fontFamily: fontBold,
                                color: gSecondaryColor,
                                fontSize: fontSize12,
                              ),
                            ),
                            const TextSpan(
                              text:
                                  ". Please select a reason before continuing.",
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
              );
            },
          ),
          // content: Padding(
          //   padding: EdgeInsets.only(top: 1.h, bottom: 3.h),
          //   child: RichText(
          //     textAlign: TextAlign.center,
          //     text: TextSpan(
          //       style: TextStyle(
          //         fontFamily: fontBook,
          //         fontSize: fontSize13,
          //         color: gBlackColor,
          //         height: 1.5,
          //       ),
          //       children: [
          //         const TextSpan(
          //           text: "This Item already has a existing PO ",
          //         ),
          //         TextSpan(
          //           text: poNo,
          //           style: TextStyle(
          //             fontFamily: fontBold,
          //             color: gBlackColor,
          //           ),
          //         ),
          //         const TextSpan(
          //           text: ". Do you still want to continue ?",
          //         ),
          //       ],
          //     ),
          //   ),
          // ),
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
//   required double typeWidth,
//   required double moqWidth,
//   required double deliveryDaysWidth,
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
//         typeWidth,
//         moqWidth,
//         deliveryDaysWidth,
//         actionWidth,
//       ),
//       rows: _tableRows(
//         provider,
//         categoryWidth,
//         thresholdWidth,
//         stockWidth,
//         typeWidth,
//         moqWidth,
//         deliveryDaysWidth,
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
//   double type,
//   double moq,
//   double deliveryDays,
//   double action,
// ) {
//   return [
//     _headerCell("Category", category),
//     _headerCell("Threshold", threshold),
//     _headerCell("Stock", stock),
//     _headerCell("Type", type),
//     _headerCell("MOQ", moq),
//     _headerCell("Delivery Days", deliveryDays),
//     _headerCell("Action", action),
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
//   double type,
//   double moq,
//   double deliveryDays,
//   double action,
// ) {
//   return List.generate(paginatedData.length, (i) {
//     final product = paginatedData[i];
//     final globalIndex = pageStart + i;
//
//     final int stockQty = int.tryParse(product.currentStock ?? '0') ?? 0;
//     final int thresholdQty = int.tryParse(product.thresholdQty ?? '0') ?? 0;
//
//     final isLow = stockQty <= thresholdQty;
//     final statusColor = isLow ? gSecondaryColor : gPrimaryColor;
//
//     final hasExistingPo = product.existingPo != null;
//
//     final primaryVendor = product.vendors != null
//         ? product.vendors!
//                 .where((v) => v.isPrimary == "1")
//                 .toList()
//                 .isNotEmpty
//             ? product.vendors!.where((v) => v.isPrimary == "1").toList().first
//             : null
//         : null;
//
//     final moqValue = primaryVendor?.moq ?? '';
//     final deliveryDays = primaryVendor?.deliveryDays ?? '';
//
//     return ExpandableTableRow(
//       firstCell: ExpandableTableCell(
//         child: Container(
//           height: rowHeight,
//           padding: const EdgeInsets.symmetric(horizontal: 10),
//           decoration: BoxDecoration(
//             color: hasExistingPo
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
//                     // 🔥 If selecting AND PO exists → show confirmation
//                     if (v == true && hasExistingPo) {
//                       // 👇 adjust field name if your model differs
//                       final poNo = product.existingPo?.pONo ?? "";
//
//                       final allow = await _showExistingPoDialog(
//                           product.rawMaterialName ?? '', poNo);
//
//                       if (!allow) return; // ❌ user clicked NO
//                     }
//
//                     setState(() {
//                       selectedRows[globalIndex] = v!;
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
//                   imageUrl: product.rawMaterialThumbnail,
//                   fileName: product.rawMaterialName,
//                   width: 2.5.w,
//                   height: 2.5.w,
//                 ),
//               ),
//               SizedBox(width: 0.5.w),
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Text(
//                     product.rawMaterialName ?? '',
//                     style: TextStyle(
//                       fontFamily: fontMedium,
//                       fontSize: fontSize10,
//                     ),
//                   ),
//                 ],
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
//             highlight: hasExistingPo,
//           ),
//         ),
//         ExpandableTableCell(
//           child: _cell(
//             threshold,
//             Text(
//               "$thresholdQty${product.weightUnit}",
//               style: TextStyle(
//                 fontFamily: fontBook,
//                 fontSize: fontSize10,
//                 color: gBlackColor,
//               ),
//             ),
//             highlight: hasExistingPo,
//           ),
//         ),
//         ExpandableTableCell(
//           child: _cell(
//             stock,
//             Row(
//               children: [
//                 Text(
//                   "$stockQty${product.weightUnit}",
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
//             highlight: hasExistingPo,
//           ),
//         ),
//         ExpandableTableCell(
//           child: _cell(
//             type,
//             Text(
//               product.typeText ?? '',
//               style: TextStyle(
//                 fontFamily: fontBook,
//                 fontSize: fontSize10,
//                 color: gBlackColor,
//               ),
//             ),
//             highlight: hasExistingPo,
//           ),
//         ),
//         ExpandableTableCell(
//           child: _cell(
//             type,
//             Text(
//               SafeString.value(moqValue),
//               style: TextStyle(
//                 fontFamily: fontBook,
//                 fontSize: fontSize10,
//                 color: gBlackColor,
//               ),
//             ),
//             highlight: hasExistingPo,
//           ),
//         ),
//         ExpandableTableCell(
//           child: _cell(
//             type,
//             Text(
//               SafeString.value(deliveryDays),
//               style: TextStyle(
//                 fontFamily: fontBook,
//                 fontSize: fontSize10,
//                 color: gBlackColor,
//               ),
//             ),
//             highlight: hasExistingPo,
//           ),
//         ),
//         ExpandableTableCell(
//           child: _cell(
//             action,
//             CommonItemButtons(
//               vendorDetails: () {
//                 showDialog(
//                   context: context,
//                   barrierDismissible: false,
//                   builder: (_) =>
//                       VendorsPopup(vendors: product.vendors ?? []),
//                 );
//               },
//               poDetails: hasExistingPo
//                   ? () {
//                       showDialog(
//                         context: context,
//                         barrierDismissible: false,
//                         builder: (_) => PoDetailsPopup(
//                             poDetails: product.allExistingPos ?? []),
//                       );
//                     }
//                   : null,
//             ),
//             highlight: hasExistingPo,
//           ),
//         ),
//       ],
//     );
//   });
// }
//
// Widget _cell(
//   double width,
//   Widget child, {
//   bool showDivider = false,
//   bool highlight = false,
// }) {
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
