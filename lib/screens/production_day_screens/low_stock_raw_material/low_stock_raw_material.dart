import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../controller/model/low_stock_models/low_raw_material_model.dart';
import '../../../controller/providers/production_day_provider.dart';
import '../../../utils/constants.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/action_buttons/common_action_row.dart';
import '../../../widgets/common_dialog.dart';
import '../../../widgets/common_search_bar.dart';
import '../../../widgets/text_field_widgets/common_drop_down.dart';
import 'raw_material_page.dart';

class LowStockRawMaterial extends StatefulWidget {
  const LowStockRawMaterial({super.key});

  @override
  State<LowStockRawMaterial> createState() => _LowStockRawMaterialState();
}

class _LowStockRawMaterialState extends State<LowStockRawMaterial> {
  final GlobalKey<RawMaterialPageState> rawMaterialKey =
  GlobalKey<RawMaterialPageState>();

  int selectedVendorIndex = 0;

  List<String> vendorSegments = [];
  List<int> vendorCounts = [];

  final TextEditingController searchCtrl = TextEditingController();

  String selectedCategory = "All Category";
  String selectedRawType = "All Type";

  late List<LowRawMaterial> allRawMaterials;
  List<LowRawMaterial> filteredRawMaterials = [];

  List<String> categories = ["All Category"];

  void buildVendorSegments() {
    Map<String, int> vendorMap = {};
    int othersCount = 0;

    for (var raw in allRawMaterials) {
      bool hasPrimary = false;

      if (raw.vendors != null) {
        for (var v in raw.vendors!) {
          if (v.isPrimary == "1") {
            hasPrimary = true;

            vendorMap[v.vendorName ?? "Unknown"] =
                (vendorMap[v.vendorName ?? "Unknown"] ?? 0) + 1;
          }
        }
      }

      /// If no primary vendor
      if (!hasPrimary) {
        othersCount++;
      }
    }

    vendorSegments = [...vendorMap.keys];

    vendorCounts = [...vendorMap.values];

    /// Add Others tab
    if (othersCount > 0) {
      vendorSegments.add("Others");
      vendorCounts.add(othersCount);
    }
  }

  @override
  void initState() {
    super.initState();

    final provider = Provider.of<ProductionDayProvider>(context, listen: false);

    allRawMaterials = provider.lowRawMaterialList;
    filteredRawMaterials = allRawMaterials;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      DefaultTabController.of(context).animateTo(selectedVendorIndex);
    });

    categories = [
      "All Category",
      ...{
        for (var e in allRawMaterials)
          if (e.category != null && e.category!.isNotEmpty) e.category!
      }
    ];

    buildVendorSegments();

    /// 🔥 IMPORTANT
    if (vendorSegments.isNotEmpty) {
      _applyFilters();
    }
  }

  void _applyFilters() {
    if (vendorSegments.isEmpty) return;

    setState(() {
      final query = searchCtrl.text.toLowerCase();

      filteredRawMaterials = allRawMaterials.where((r) {
        final matchesSearch =
            (r.rawMaterialName ?? '').toLowerCase().contains(query) ||
                (r.category ?? '').toLowerCase().contains(query);

        final matchesCategory =
            selectedCategory == "All Category" || r.category == selectedCategory;

        final matchesType =
            selectedRawType == "All Type" || r.typeText == selectedRawType;

        final selectedVendor = vendorSegments[selectedVendorIndex];

        bool matchesVendor = false;

        if (selectedVendor == "Others") {
          matchesVendor = r.vendors == null ||
              !r.vendors!.any((v) => v.isPrimary == "1");
        } else {
          matchesVendor = r.vendors != null &&
              r.vendors!.any(
                    (v) => v.isPrimary == "1" && v.vendorName == selectedVendor,
              );
        }

        return matchesSearch &&
            matchesCategory &&
            matchesType &&
            matchesVendor;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Container(
      color: gTapColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.h),
            child: responsive.isDesktop
                ? Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: _segmentWidget()),
                SizedBox(width: 1.w),
                searchAndFilters(responsive),
              ],
            )
                : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _segmentWidget(),
                SizedBox(height: 1.h),
                searchAndFilters(responsive),
              ],
            ),
          ),
          Expanded(
            child: RawMaterialPage( key: rawMaterialKey,
              filteredRawMaterials: filteredRawMaterials,
              currentTabIndex: selectedVendorIndex,
              hasSelection: () => rawMaterialKey.currentState?.hasAnySelection() ?? false,
              clearSelections: () => rawMaterialKey.currentState?.clearAllSelections(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _segmentWidget() {
    return DefaultTabController(
      length: vendorSegments.length,
      initialIndex: selectedVendorIndex,
      child: Builder(
        builder: (context) {
          final controller = DefaultTabController.of(context);

          return SizedBox(
            height: 44,
            child: Card(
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
              child: TabBar(
                controller: controller,
                isScrollable: true,
                dividerColor: Colors.transparent,
                tabAlignment: TabAlignment.start,
                indicator: BoxDecoration(
                  color: gSecondaryColor,
                  borderRadius: BorderRadius.circular(6),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                labelColor: gWhiteColor,
                unselectedLabelColor: gBlackColor,
                labelStyle: TextStyle(
                  fontSize: fontSize12,
                  fontFamily: fontMedium,
                ),
                unselectedLabelStyle: TextStyle(
                  fontSize: fontSize10,
                  fontFamily: fontBook,
                ),
                onTap: (index) async {

                  /// If clicking same tab → allow
                  if (index == selectedVendorIndex) return;

                  /// If rows already selected
                  if (rawMaterialKey.currentState?.hasAnySelection() ?? false) {

                    final allow = await _showVendorChangeDialog();

                    if (!allow) {
                      /// stay on current tab
                      controller.animateTo(selectedVendorIndex);
                      return;
                    }

                    /// clear selections
                    rawMaterialKey.currentState?.clearAllSelections();
                  }

                  setState(() {
                    selectedVendorIndex = index;
                    _applyFilters();
                  });
                },
                tabs: List.generate(vendorSegments.length, (i) {
                  return Tab(
                    child: Text(
                      "${vendorSegments[i]} (${vendorCounts[i]})",
                    ),
                  );
                }),
              ),
            ),
          );
        },
      ),
    );
  }
  
  Widget searchAndFilters(ResponsiveHelper responsive) {
    return CommonTopActionBar(
      dropdown2: CommonDropdown(
        label: "All Category",
        fullWidth: responsive.isDesktop ? 20.w : 30.w,
        isFullBorder: true,
        showCheckIcon: false,
        value: selectedCategory,
        priority: categories,
        onChanged: (v) {
          selectedCategory = v!;
          _applyFilters();
        },
      ),
      dropdown1: CommonDropdown(
        label: "All Type",
        fullWidth: responsive.isDesktop ? 20.w : 30.w,
        isFullBorder: true,
        showCheckIcon: false,
        value: selectedRawType,
        priority: [
          "All Type",
          ...{
            for (var e in allRawMaterials)
              if (e.typeText != null && e.typeText!.isNotEmpty) e.typeText!
          }
        ],
        onChanged: (v) {
          selectedRawType = v!;
          _applyFilters();
        },
      ),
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
    );
  }

  Future<bool> _showVendorChangeDialog() async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return CommonDialog(
          title: "Vendor Change",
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
          content: const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: Text(
                "You already have selected items from another vendor.\nDo you wish to clear that?",
                textAlign: TextAlign.center,
              ),
            ),
          ),
        );
      },
    );

    return result ?? false;
  }
}
