import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../controller/model/low_stock_models/low_stock_model.dart';
import '../../../controller/providers/production_day_provider.dart';
import '../../../utils/constants.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/action_buttons/common_action_row.dart';
import '../../../widgets/common_search_bar.dart';
import '../../../widgets/text_field_widgets/common_drop_down.dart';
import 'products_page.dart';

class LowStockScreen extends StatefulWidget {
  const LowStockScreen({super.key});

  @override
  State<LowStockScreen> createState() => _LowStockScreenState();
}

class _LowStockScreenState extends State<LowStockScreen> {
  final TextEditingController searchCtrl = TextEditingController();
  // int selectedIndex = 0;

  String selectedCategory = "All Category";
  String selectedRawType = "All Type";

  late List<LowStock> allProducts;
  List<LowStock> filteredProducts = [];

  // late List<LowRawMaterial> allRawMaterials;
  // List<LowRawMaterial> filteredRawMaterials = [];

  List<String> categories = ["All Category"];

  @override
  void initState() {
    super.initState();

    final provider = Provider.of<ProductionDayProvider>(context, listen: false);

    setState(() {
      // PRODUCTS
      allProducts = provider.lowStockList;
      filteredProducts = allProducts;

      // RAW MATERIALS
      // allRawMaterials = provider.lowRawMaterialList;
      // filteredRawMaterials = allRawMaterials;

      categories = [
        "All Category",
        ...{
          for (var e in allProducts)
            if (e.category != null && e.category!.isNotEmpty) e.category!
        }
      ];
    });
  }

  void _applyFilters() {
    setState(() {
      final query = searchCtrl.text.toLowerCase();

      // if (selectedIndex == 0) {
      //   // 🔹 PRODUCTS FILTER
        filteredProducts = allProducts.where((p) {
          final matchesSearch = (p.name ?? '').toLowerCase().contains(query) ||
              (p.category ?? '').toLowerCase().contains(query);

          final matchesCategory =
              selectedCategory == "All Category" || p.category == selectedCategory;

          return matchesSearch && matchesCategory;
        }).toList();

        categories = [
          "All Category",
          ...{
            for (var e in allProducts)
              if (e.category != null && e.category!.isNotEmpty) e.category!
          }
        ];

      // } else {
      //   // 🔹 RAW MATERIAL FILTER
      //   filteredRawMaterials = allRawMaterials.where((r) {
      //     final matchesSearch =
      //         (r.rawMaterialName ?? '').toLowerCase().contains(query) ||
      //             (r.category ?? '').toLowerCase().contains(query);
      //
      //     final matchesCategory =
      //         selectedCategory == "All Category" || r.category == selectedCategory;
      //
      //     final matchesType =
      //         selectedRawType == "All Type" || r.typeText == selectedRawType;
      //
      //     return matchesSearch && matchesCategory && matchesType;
      //   }).toList();
      //
      //   categories = [
      //     "All Category",
      //     ...{
      //       for (var e in allRawMaterials)
      //         if (e.category != null && e.category!.isNotEmpty) e.category!
      //     }
      //   ];
      // }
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
          /// HEADER
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.h),
            child: Align(
              alignment: Alignment.centerRight,
              child: searchAndFilters(responsive),
            ),
          ),
          // Padding(
          //   padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.h),
          //   child: responsive.isDesktop
          //       ? Row(
          //           children: [
          //             _segmentSelector(provider),
          //             SizedBox(width: 1.w),
          //             Expanded(
          //               child: searchAndFilters(responsive),
          //             ),
          //           ],
          //         )
          //       : Column(
          //           crossAxisAlignment: CrossAxisAlignment.start,
          //           children: [
          //             _segmentSelector(provider),
          //             SizedBox(height: 1.h),
          //             searchAndFilters(responsive),
          //           ],
          //         ),
          // ),
          Expanded(
            child: ProductsPage(filteredProducts: filteredProducts),),
        ],
      ),
    );
  }

  // ================= SEGMENT SELECTOR =================
  // Widget _segmentSelector(ProductsProvider provider) {
  //   return Container(
  //     decoration: BoxDecoration(
  //       color: gWhiteColor, // 👈 always white background
  //       borderRadius: BorderRadius.circular(6),
  //       border: Border.all(
  //         color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.2)),
  //       ),
  //     ),
  //     child: ToggleButtons(
  //       isSelected: [
  //         selectedIndex == 0,
  //         selectedIndex == 1,
  //       ],
  //       onPressed: (index) {
  //         setState(() {
  //           selectedIndex = index;
  //           selectedCategory = "All Category";
  //           selectedRawType = "All Type";
  //           searchCtrl.clear();
  //         });
  //         _applyFilters();
  //       },
  //
  //       // 🔹 SIZE CONTROL
  //       constraints: const BoxConstraints(
  //         minHeight: 30, // ⬇ reduce height
  //         minWidth: 90, // ⬇ reduce width
  //       ),
  //
  //       borderRadius: BorderRadius.circular(6),
  //       borderColor: Colors.transparent,
  //       selectedBorderColor: Colors.transparent,
  //
  //       // 🔹 COLORS
  //       fillColor: gSecondaryColor, // selected bg
  //       selectedColor: gWhiteColor,
  //       color: gGreyColor,
  //
  //       children: [
  //         Padding(
  //           padding: EdgeInsets.symmetric(horizontal: 1.w),
  //           child: Text(
  //             "Products (${provider.lowStockList.length})",
  //             style: TextStyle(
  //               fontFamily: selectedIndex == 0 ? fontMedium : fontBook,
  //               fontSize: fontSize12,
  //               color: selectedIndex == 0 ? gWhiteColor : gBlackColor,
  //             ),
  //           ),
  //         ),
  //         Padding(
  //           padding: EdgeInsets.symmetric(horizontal: 1.w),
  //           child: Text(
  //             "Raw Materials (${provider.lowRawMaterialList.length})",
  //             style: TextStyle(
  //               fontFamily: selectedIndex == 1 ? fontMedium : fontBook,
  //               fontSize: fontSize12,
  //               color: selectedIndex == 1 ? gWhiteColor : gBlackColor,
  //             ),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget searchAndFilters(ResponsiveHelper responsive) {
    return CommonTopActionBar(
      dropdown2: CommonDropdown(
        label: "All Category",
        fullWidth: responsive.isDesktop ? 15.w : 25.w,
        isFullBorder: true,
        showCheckIcon: false,
        value: selectedCategory,
        priority: categories,
        onChanged: (v) {
          selectedCategory = v!;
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
}
