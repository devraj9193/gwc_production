import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/button/button_widget.dart';
import '../../../../controller/model/low_stock_models/get_prod_model.dart';
import '../../../../controller/model/supply_chain_models/raw_materials_model.dart';
import '../../../../controller/providers/production_day_provider.dart';
import '../../../../utils/constants.dart';
import '../../../../utils/responsive_helper.dart';
import '../../../../widgets/common_search_bar.dart';
import '../../../../widgets/table_widgets/cell_widget.dart';
import '../../../../widgets/table_widgets/common_table.dart';
import '../../../../widgets/text_field_widgets/custom_date_text_field.dart';
import '../../../../widgets/text_field_widgets/text_field_title.dart';

class SelectedRawMaterial {
  final int id;
  final String category;
  final String name;
  final String unit;

  final TextEditingController qtyController = TextEditingController();

  SelectedRawMaterial({
    required this.id,
    required this.category,
    required this.name,
    required this.unit,
  });
}

class ProgramConsumptionTab extends StatefulWidget {
  final GetProd product;

  const ProgramConsumptionTab({super.key, required this.product});

  @override
  State<ProgramConsumptionTab> createState() => _ProgramConsumptionTabState();
}

class _ProgramConsumptionTabState extends State<ProgramConsumptionTab> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  /// Provider
  late ProductionDayProvider provider;

  /// Category
  String? selectedCategory;

  /// Category wise items
  List<SubItems> categoryItems = [];

  /// Selected checkbox ids
  final Set<int> checkedIds = {};

  /// Final selected materials
  final List<SelectedRawMaterial> selectedMaterials = [];
  List<SubItems> selectedRawMaterials = [];

  @override
  void initState() {
    super.initState();
  }

  /// Category names
  List<String> get categories => provider.rawMaterials?.keys.toList() ?? [];

  /// Change Category
  void onCategoryChanged(String? value) {
    setState(() {
      selectedCategory = value;

      categoryItems = provider.rawMaterials?[value] ?? [];

      checkedIds.clear();
    });
  }

  /// Add selected materials
  void addSelectedMaterials() {
    for (final item in categoryItems) {
      if (!checkedIds.contains(item.id)) continue;

      final exists = selectedMaterials.any(
        (e) => e.id == item.id,
      );

      if (!exists) {
        selectedMaterials.add(
          SelectedRawMaterial(
            id: item.id!,
            category: selectedCategory ?? "",
            name: item.rawMaterialName ?? "",
            unit: item.weightType?.unit ?? "",
          ),
        );
      }
    }

    checkedIds.clear();

    setState(() {});
  }

  /// Remove Row
  void removeMaterial(int id) {
    /// Remove from table
    selectedMaterials.removeWhere((e) => e.id == id);

    /// Remove from dropdown selection
    selectedRawMaterials.removeWhere((e) => e.id == id);

    setState(() {});
  }

  @override
  void dispose() {
    for (final e in selectedMaterials) {
      e.qtyController.dispose();
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    provider = context.watch<ProductionDayProvider>();
    final isDesktop = ResponsiveHelper(context).isDesktop;
    return Form(
      key: formKey,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 2.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LabelWidget(
              text: "Select Raw Materials",
              isRequired: true,
              child: SizedBox(
                width: isDesktop ? 25.w : double.infinity,
                child: RawMaterialDropdown(
                  rawMaterials: provider.rawMaterials ?? {},
                  selectedItems: selectedRawMaterials,
                  onChanged: (value) {
                    selectedRawMaterials = value;
                  },
                  onAdd: () {
                    selectedMaterials.clear();

                    for (final item in selectedRawMaterials) {
                      selectedMaterials.add(
                        SelectedRawMaterial(
                          id: item.id!,
                          category: item.category?.categoryName ?? "",
                          name: item.rawMaterialName ?? "",
                          unit: item.weightType?.unit ?? "",
                        ),
                      );
                    }

                    setState(() {});
                  },
                ),
              ),
            ),
            if (selectedMaterials.isNotEmpty) ...[
              SizedBox(height: 2.h),
              Expanded(
                child: LabelWidget(
                  text: "Added Raw Materials",
                  isRequired: true,
                  child: purchaseExpandableTable(context),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: ButtonWidget(
                  text: "Submit",
                  onPressed:
                      provider.isLoading(LoadingType.deductRawMaterialStock)
                          ? null
                          : () async {
                              if (!formKey.currentState!.validate()) {
                                return;
                              }

                              final body = {
                                "flag": "deductRawMaterialStock",
                                "prod_requirement_id": widget.product.id,
                                "items": selectedMaterials.map((e) {
                                  return {
                                    "raw_material_id": e.id,
                                    "qty": double.parse(e.qtyController.text),
                                  };
                                }).toList(),
                              };

                              await provider.submitDeductRawMaterialStock(
                                  context: context,
                                  deductDetails: body,
                                  id: widget.product.id.toString());
                            },
                  isLoading:
                      provider.isLoading(LoadingType.deductRawMaterialStock),
                  radius: 8,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  final double rowHeight = 55;

  Widget purchaseExpandableTable(BuildContext context) {
    final items = selectedMaterials;

    const double maxTableHeight = 55 * 6 + 56;

    final tableHeight = (items.length * rowHeight) + 56;

    return SizedBox(
      height: tableHeight > maxTableHeight ? maxTableHeight : tableHeight,
      child: IntrinsicWidth(
        child: CommonTable(
          headers: const [
            "Category",
            "Raw Material",
            "Enter Qty",
            "Unit",
            "Action"
          ],
          columnWidths: const [
            300,
            200,
            160,
            160,
            120,
          ],
          rowHeight: rowHeight,
          rows: items.map((item) {
            return [
              CellWidget(text: item.category),
              CellWidget(text: item.name),

              /// 🔹 Editable Field
              CellWidget(
                showWidget: true,
                customWidget: SizedBox(
                  height: 50,
                  child: Center(
                    child: CustomTextField(
                      hintText: "Enter Qty",
                      controller: item.qtyController,
                      keyboardType: TextInputType.number,
                      borderType: TextFieldBorderType.full,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Please enter qty';
                        }
                        return null;
                      },
                    ),
                  ),
                ),
              ),
              CellWidget(text: item.unit),
              IconButton(
                onPressed: () {
                  removeMaterial(item.id);
                },
                icon: Icon(
                  Icons.delete_outline,
                  color: gSecondaryColor,
                  size: 2.5.h,
                ),
              ),
            ];
          }).toList(),
        ),
      ),
    );
  }
}

class RawMaterialDropdown extends StatefulWidget {
  final Map<String, List<SubItems>> rawMaterials;

  final List<SubItems> selectedItems;

  final ValueChanged<List<SubItems>> onChanged;
  final VoidCallback onAdd;
  const RawMaterialDropdown({
    super.key,
    required this.rawMaterials,
    required this.selectedItems,
    required this.onChanged,
    required this.onAdd,
  });

  @override
  State<RawMaterialDropdown> createState() => _RawMaterialDropdownState();
}

class _RawMaterialDropdownState extends State<RawMaterialDropdown> {
  final LayerLink _layerLink = LayerLink();

  OverlayEntry? _overlayEntry;

  final TextEditingController searchController = TextEditingController();

  late Map<String, List<SubItems>> filteredData;

  List<SubItems> get selectedItems => widget.selectedItems;

  bool isOpen = false;

  @override
  void initState() {
    super.initState();
    filteredData = widget.rawMaterials;

    searchController.addListener(_filterItems);
  }

  @override
  void didUpdateWidget(covariant RawMaterialDropdown oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.selectedItems != widget.selectedItems) {
      _overlayEntry?.markNeedsBuild();
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    _removeOverlay();
    super.dispose();
  }

  void _filterItems() {
    final keyword = searchController.text.trim().toLowerCase();

    if (keyword.isEmpty) {
      setState(() {
        filteredData = widget.rawMaterials;
      });

      _overlayEntry?.markNeedsBuild();

      return;
    }

    final Map<String, List<SubItems>> map = {};

    widget.rawMaterials.forEach((category, items) {
      final result = items.where((e) {
        return (e.rawMaterialName ?? "").toLowerCase().contains(keyword);
      }).toList();

      if (result.isNotEmpty) {
        map[category] = result;
      }
    });

    setState(() {
      filteredData = map;
    });

    _overlayEntry?.markNeedsBuild();
  }

  bool isSelected(SubItems item) {
    return selectedItems.any((e) => e.id == item.id);
  }

  void toggleItem(SubItems item) {
    if (isSelected(item)) {
      selectedItems.removeWhere((e) => e.id == item.id);
    } else {
      selectedItems.add(item);
    }

    widget.onChanged(selectedItems);

    setState(() {});

    _overlayEntry?.markNeedsBuild();
  }

  void _toggleDropdown() {
    if (isOpen) {
      _removeOverlay();
    } else {
      _showOverlay();
    }
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    isOpen = false;
  }

  void _showOverlay() {
    _overlayEntry = _createOverlay();

    Overlay.of(context).insert(_overlayEntry!);

    setState(() {
      isOpen = true;
    });
  }

  OverlayEntry _createOverlay() {
    final RenderBox renderBox = context.findRenderObject() as RenderBox;

    final Size size = renderBox.size;

    final screenHeight = MediaQuery.of(context).size.height;

    final availableHeight = screenHeight -
        renderBox.localToGlobal(Offset.zero).dy -
        size.height -
        20;

    return OverlayEntry(
      builder: (context) {
        return Stack(
          children: [
            /// CLOSE WHEN CLICK OUTSIDE
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _removeOverlay,
                child: Container(
                  color: Colors.transparent,
                ),
              ),
            ),

            /// DROPDOWN
            CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              offset: Offset(0, size.height + 5),
              child: Material(
                elevation: 8,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: size.width,
                  height: availableHeight.clamp(300.0, screenHeight * .8),
                  decoration: BoxDecoration(
                    color: gWhiteColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: borderColor,
                    ),
                  ),
                  child: Column(
                    children: [
                      /// SEARCH
                      Padding(
                        padding: EdgeInsets.all(1.w),
                        child: CommonSearchBar(
                          controller: searchController,
                          width: double.infinity,
                          autoFocus: true,
                          hintText: "Search Raw Material",
                          align: Alignment.center,
                          onChanged: (_) => _filterItems(),
                          onClear: _filterItems,
                        ),
                      ),
                      const Divider(height: 1),
                      Expanded(
                        child: ListView.builder(
                          padding: EdgeInsets.zero,
                          itemCount: filteredData.keys.length,
                          itemBuilder: (context, index) {
                            final category = filteredData.keys.elementAt(index);

                            final items = filteredData[category]!;

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                /// CATEGORY HEADER
                                Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  color: Colors.grey.shade100,
                                  child: Text(
                                    category,
                                    style: TextStyle(
                                      fontSize: fontSize13,
                                      fontWeight: FontWeight.bold,
                                      color: gSecondaryColor,
                                    ),
                                  ),
                                ),

                                ...items.map(
                                  (item) {
                                    final selected = isSelected(item);

                                    return CheckboxListTile(
                                      dense: true,
                                      value: selected,
                                      controlAffinity:
                                          ListTileControlAffinity.leading,
                                      activeColor: gSecondaryColor,
                                      title: Column(crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.rawMaterialName ?? "",
                                            style: TextStyle(
                                              fontSize: fontSize12,
                                              fontFamily: fontMedium,
                                            ),
                                          ),
                                          Row(
                                            children: [
                                              Text(
                                                "Current Stock : ",
                                                style: TextStyle(
                                                  fontSize: fontSize08,
                                                  fontFamily: fontBook,
                                                ),
                                              ),Text(
                                                "${item.currentStock} ${item.weightType?.unit}",
                                                style: TextStyle(
                                                  fontSize: fontSize09,
                                                  fontFamily: fontBold,
                                                ),
                                              ),

                                            ],
                                          )
                                        ],
                                      ),
                                      onChanged: (_) {
                                        toggleItem(item);
                                      },
                                    );
                                  },
                                ).toList(),

                                Divider(
                                  height: 1,
                                  color: Colors.grey.shade300,
                                ),
                              ],
                            );
                          },
                        ),
                      ),

                      if (selectedItems.isNotEmpty)
                        Align(
                          alignment: Alignment.bottomRight,
                          child: Padding(
                            padding: EdgeInsets.only(right: 1.w, bottom: 1.w),
                            child: ButtonWidget(
                              text:
                                  "Add (${selectedItems.length}) Raw Material${selectedItems.length > 1 ? "s" : ""}",
                              onPressed: () {
                                widget.onChanged(selectedItems);

                                widget.onAdd();

                                _removeOverlay();
                              },
                              isLoading: false,
                              icon: Icons.playlist_add_check_circle_outlined,
                              radius: 8,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: InkWell(
        onTap: _toggleDropdown,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 6.h,
          padding: EdgeInsets.symmetric(
            horizontal: 1.w,
          ),
          decoration: BoxDecoration(
            color: gWhiteColor,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: borderColor,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  selectedItems.isEmpty
                      ? "Select Raw Materials"
                      : "${selectedItems.length} Raw Material(s) Selected",
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: selectedItems.isEmpty ? fontSize10 : fontSize12,
                    fontFamily: fontMedium,
                    color: selectedItems.isEmpty ? gHintTextColor : gBlackColor,
                  ),
                ),
              ),
              AnimatedRotation(
                turns: isOpen ? .5 : 0,
                duration: const Duration(
                  milliseconds: 250,
                ),
                child: Icon(
                  Icons.keyboard_arrow_down,
                  color: gGreyColor,
                  size: 3.h,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
