import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../controller/model/low_stock_models/get_prod_model.dart';
import '../../../controller/providers/production_day_provider.dart';
import '../../../utils/constants.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/action_buttons/common_action_row.dart';
import '../../../widgets/common_divider.dart';
import '../../../widgets/common_search_bar.dart';
import '../../../widgets/no_data.dart';
import 'prod_table.dart';

class ProductionRequirementsScreen extends StatefulWidget {
  const ProductionRequirementsScreen({super.key});

  @override
  State<ProductionRequirementsScreen> createState() =>
      _ProductionRequirementsScreenState();
}

class _ProductionRequirementsScreenState
    extends State<ProductionRequirementsScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController searchCtrl = TextEditingController();

  late TabController _tabController;
  DateTime? fromDate;
  DateTime? toDate;

  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() => selectedIndex = _tabController.index);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveHelper(context).isDesktop;
    final provider = Provider.of<ProductionDayProvider>(context);

    final upcomingData = _applyFilters(provider.upcomingGrouped);
    final completedData = _applyFilters(provider.completedGrouped);
    final approvedData = _applyFilters(provider.approvedGrouped);

    return LayoutBuilder(
      builder: (context, constraints) {
        return Column(
          children: [
            Container(
              color: gWhiteColor,
              padding: EdgeInsets.symmetric(vertical: 0.6.h),
              child: TabBar(
                controller: _tabController,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                dividerColor: Colors.transparent,
                padding: EdgeInsets.only(right: 2.w),
                indicatorPadding: EdgeInsets.zero,
                labelPadding: const EdgeInsets.symmetric(horizontal: 6),
                indicatorSize: TabBarIndicatorSize.label,
                indicator: BoxDecoration(
                  color: gSecondaryColor,
                  borderRadius: BorderRadius.circular(7),
                ),
                labelColor: gWhiteColor,
                unselectedLabelColor: gGreyColor,
                labelStyle: TextStyle(
                  fontSize: fontSize11,
                  fontFamily: fontMedium,
                ),
                unselectedLabelStyle: TextStyle(
                  fontSize: fontSize10,
                  fontFamily: fontBook,
                ),
                tabs: [
                  Tab(
                    height: 30,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text('Approved (${provider.approvedCount})'),
                    ),
                  ),
                  Tab(
                    height: 30,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text('Upcoming (${provider.upcomingCount})'),
                    ),
                  ),
                  Tab(
                    height: 30,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text('Completed (${provider.completedCount})'),
                    ),
                  ),

                ],
              ),
            ),
            CommonDivider(verticalMargin: 0),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: TabBarView(
                  key: ValueKey(selectedIndex),
                  controller: _tabController,
                  children: [
                    _buildProductionTab(isDesktop, approvedData),
                    _buildProductionTab(isDesktop, upcomingData),
                    _buildProductionTab(isDesktop, completedData),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildProductionTab(
      bool isDesktop, Map<String, List<GetProd>> filteredData) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
          child: isDesktop
              ? Row(
                  children: [
                    Expanded(child: _searchAndDate(isDesktop)),
                  ],
                )
              : _searchAndDate(isDesktop),
        ),
        Expanded(
          child: Container(
            color: gTapColor,
            child: filteredData.isEmpty
                ? const NoData()
                : ProdRequirementsTable(groupedData: filteredData),
          ),
        ),
      ],
    );
  }

  Widget _searchAndDate(bool isDesktop) {
    return CommonTopActionBar(
      dropdown1: GestureDetector(
        onTap: _pickDate,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: gWhiteColor,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              Icon(Icons.date_range, color: gSecondaryColor, size: 2.5.h),
              if (fromDate != null) ...[
                SizedBox(width: 0.5.w),
                Text(
                  "${fromDate!.year}-${fromDate!.month.toString().padLeft(2, '0')}-${fromDate!.day.toString().padLeft(2, '0')}",
                  style: TextStyle(fontSize: fontSize10),
                ),
                SizedBox(width: 0.5.w),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      fromDate = null;
                      toDate = null;
                    });
                  },
                  child: Icon(Icons.close, size: 2.h, color: gGreyColor),
                )
              ]
            ],
          ),
        ),
      ),
      searchWidget: CommonSearchBar(
        topPadding: 0,
        controller: searchCtrl,
        onChanged: (_) => setState(() {}),
        onClear: () {
          searchCtrl.clear();
          setState(() {});
        },
      ),
      onSearchClose: () {
        setState(() {
          searchCtrl.clear();
        });
      },
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: fromDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        fromDate = DateTime(picked.year, picked.month, picked.day);
        toDate = fromDate;
      });
    }
  }

  Map<String, List<GetProd>> _applyFilters(
    Map<String, List<GetProd>> source,
  ) {
    final Map<String, List<GetProd>> result = {};
    final query = searchCtrl.text.toLowerCase();

    source.forEach((date, prodList) {
      final dateObj = DateTime.parse(date);

      if (fromDate != null && dateObj.isBefore(fromDate!)) return;
      if (toDate != null && dateObj.isAfter(toDate!)) return;

      final filtered = prodList.where((prod) {
        if (query.isEmpty) return true;

        return prod.items?.any((item) =>
                item.mealItemName?.toLowerCase().contains(query) ?? false) ??
            false;
      }).toList();

      if (filtered.isNotEmpty) {
        result[date] = filtered;
      }
    });

    final sortedEntries = result.entries.toList()
      ..sort(
        (a, b) => DateTime.parse(b.key).compareTo(DateTime.parse(a.key)),
      );

    return Map<String, List<GetProd>>.fromEntries(sortedEntries);
  }
}

// import 'package:flutter/material.dart';
// import 'package:flutter_sizer/flutter_sizer.dart';
// import 'package:gwc_production_web/utils/responsive_helper.dart';
// import 'package:provider/provider.dart';
//
// import '../../../controller/model/low_stock_models/get_prod_model.dart';
// import '../../../controller/providers/production_day_provider.dart';
// import '../../../utils/constants.dart';
// import '../../../utils/opacity_to_alpha.dart';
// import '../../../widgets/action_buttons/common_action_row.dart';
// import '../../../widgets/common_search_bar.dart';
// import '../../../widgets/no_data.dart';
// import 'prod_table.dart';
//
// class ProductionRequirementsScreen extends StatefulWidget {
//   const ProductionRequirementsScreen({super.key});
//
//   @override
//   State<ProductionRequirementsScreen> createState() =>
//       _ProductionRequirementsScreenState();
// }
//
// class _ProductionRequirementsScreenState
//     extends State<ProductionRequirementsScreen> {
//   final TextEditingController searchCtrl = TextEditingController();
//
//   int selectedIndex = 0;
//   DateTime? fromDate;
//   DateTime? toDate;
//
//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);
//
//     final provider = Provider.of<ProductionDayProvider>(context);
//
//     final rawData = selectedIndex == 0
//         ? provider.upcomingGrouped
//         : provider.completedGrouped;
//
//     final filteredData = _applyFilters(rawData);
//
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         return Column(
//           children: [
//             /// HEADER
//             Padding(
//               padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
//               child: responsive.isDesktop
//                   ? Row(
//                       children: [
//                         _segmentSelector(provider),
//                         SizedBox(width: 1.w),
//                         Expanded(child: _searchAndDate(responsive)),
//                       ],
//                     )
//                   : Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         _segmentSelector(provider),
//                         SizedBox(height: 1.h),
//                         _searchAndDate(responsive),
//                       ],
//                     ),
//             ),
//
//             /// CONTENT
//             Expanded(
//               child: Container(
//                 color: gTapColor,
//                 child: filteredData.isEmpty
//                     ? const NoData()
//                     : ProdRequirementsTable(groupedData: filteredData),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }
//
//   // ================= SEGMENT SELECTOR =================
//   Widget _segmentSelector(ProductionDayProvider provider) {
//     return Container(
//       decoration: BoxDecoration(
//         color: gWhiteColor, // 👈 always white background
//         borderRadius: BorderRadius.circular(6),
//         border: Border.all(
//           color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.2)),
//         ),
//       ),
//       child: ToggleButtons(
//         isSelected: [
//           selectedIndex == 0,
//           selectedIndex == 1,
//         ],
//         onPressed: (index) {
//           setState(() {
//             selectedIndex = index;
//           });
//         },
//
//         // 🔹 SIZE CONTROL
//         constraints: const BoxConstraints(
//           minHeight: 30, // ⬇ reduce height
//           minWidth: 90, // ⬇ reduce width
//         ),
//
//         borderRadius: BorderRadius.circular(6),
//         borderColor: Colors.transparent,
//         selectedBorderColor: Colors.transparent,
//
//         // 🔹 COLORS
//         fillColor: gSecondaryColor, // selected bg
//         selectedColor: gWhiteColor,
//         color: gGreyColor,
//
//         children: [
//           Padding(
//             padding: EdgeInsets.symmetric(horizontal: 1.w),
//             child: Text(
//               "Upcoming (${provider.upcomingCount})",
//               style: TextStyle(
//                 fontFamily: selectedIndex == 0 ? fontMedium : fontBook,
//                 fontSize: fontSize12,
//                 color: selectedIndex == 0 ? gWhiteColor : gBlackColor,
//               ),
//             ),
//           ),
//           Padding(
//             padding: EdgeInsets.symmetric(horizontal: 1.w),
//             child: Text(
//               "Completed (${provider.completedCount})",
//               style: TextStyle(
//                 fontFamily: selectedIndex == 1 ? fontMedium : fontBook,
//                 fontSize: fontSize12,
//                 color: selectedIndex == 1 ? gWhiteColor : gBlackColor,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // ================= SEARCH + DATE =================
//   Widget _searchAndDate(ResponsiveHelper responsive) {
//     return CommonTopActionBar(
//       dropdown1: GestureDetector(
//         onTap: _pickDate,
//         child: Container(
//           padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
//           decoration: BoxDecoration(
//             color: gWhiteColor,
//             borderRadius: BorderRadius.circular(6),
//             border: Border.all(color: borderColor),
//           ),
//           child: Row(
//             children: [
//               Icon(Icons.date_range, color: gSecondaryColor, size: 2.5.h),
//               if (fromDate != null) ...[
//                 SizedBox(width: 0.5.w),
//                 Text(
//                   "${fromDate!.year}-${fromDate!.month.toString().padLeft(2, '0')}-${fromDate!.day.toString().padLeft(2, '0')}",
//                   style: TextStyle(fontSize: fontSize10),
//                 ),
//                 SizedBox(width: 0.5.w),
//                 GestureDetector(
//                   onTap: () {
//                     setState(() {
//                       fromDate = null;
//                       toDate = null;
//                     });
//                   },
//                   child: Icon(Icons.close, size: 2.h, color: gGreyColor),
//                 )
//               ]
//             ],
//           ),
//         ),
//       ),
//       searchWidget: CommonSearchBar(
//         topPadding: 0,
//         controller: searchCtrl,
//         onChanged: (_) => setState(() {}),
//         onClear: () {
//           searchCtrl.clear();
//           setState(() {});
//         },
//       ),
//       onSearchClose: () {
//         setState(() {
//           searchCtrl.clear();
//         });
//       },
//     );
//   }
//
//   // Widget _searchAndDate() {
//   //   return Card(
//   //     color: gWhiteColor,
//   //     elevation: 1,
//   //     shadowColor: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.8)),
//   //     shape: RoundedRectangleBorder(
//   //       borderRadius: BorderRadius.circular(8),
//   //       side: BorderSide(
//   //         color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
//   //       ),
//   //     ),
//   //     child: Padding(
//   //       padding: EdgeInsets.only(left: 0.w, top: 1.h, bottom: 1.h, right: 1.w),
//   //       child: Row(
//   //         children: [
//   //           Expanded(
//   //             child: CommonSearchBar(
//   //               width: double.maxFinite,
//   //               controller: searchCtrl,
//   //               hintText: "Search item name...",
//   //               prefixIconWidth: 3,
//   //               onChanged: (_) => setState(() {}),
//   //               fillColor: gWhiteColor,
//   //               borderColor: gWhiteColor,
//   //               onClear: () {
//   //                 searchCtrl.clear();
//   //                 setState(() {});
//   //               },
//   //             ),
//   //           ),
//   //           SizedBox(width: 1.w),
//   //           GestureDetector(
//   //             onTap: _pickDate,
//   //             child: Container(
//   //               padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
//   //               decoration: BoxDecoration(
//   //                 borderRadius: BorderRadius.circular(6),
//   //                 border: Border.all(color: borderColor),
//   //               ),
//   //               child: Row(
//   //                 children: [
//   //                   Icon(Icons.date_range, color: gSecondaryColor, size: 2.5.h),
//   //                   if (fromDate != null) ...[
//   //                     SizedBox(width: 0.5.w),
//   //                     Text(
//   //                       "${fromDate!.year}-${fromDate!.month.toString().padLeft(2, '0')}-${fromDate!.day.toString().padLeft(2, '0')}",
//   //                       style: TextStyle(fontSize: fontSize10),
//   //                     ),
//   //                     SizedBox(width: 0.5.w),
//   //                     GestureDetector(
//   //                       onTap: () {
//   //                         setState(() {
//   //                           fromDate = null;
//   //                           toDate = null;
//   //                         });
//   //                       },
//   //                       child: Icon(Icons.close, size: 2.h, color: gGreyColor),
//   //                     )
//   //                   ]
//   //                 ],
//   //               ),
//   //             ),
//   //           ),
//   //         ],
//   //       ),
//   //     ),
//   //   );
//   // }
//
//   Future<void> _pickDate() async {
//     final picked = await showDatePicker(
//       context: context,
//       initialDate: fromDate ?? DateTime.now(),
//       firstDate: DateTime(2020),
//       lastDate: DateTime(2100),
//     );
//
//     if (picked != null) {
//       setState(() {
//         fromDate = DateTime(picked.year, picked.month, picked.day);
//         toDate = fromDate;
//       });
//     }
//   }
//
//   // ================= FILTER LOGIC =================
//   Map<String, List<GetProd>> _applyFilters(
//     Map<String, List<GetProd>> source,
//   ) {
//     final Map<String, List<GetProd>> result = {};
//     final query = searchCtrl.text.toLowerCase();
//
//     source.forEach((date, prodList) {
//       final dateObj = DateTime.parse(date);
//
//       if (fromDate != null && dateObj.isBefore(fromDate!)) return;
//       if (toDate != null && dateObj.isAfter(toDate!)) return;
//
//       final filtered = prodList.where((prod) {
//         if (query.isEmpty) return true;
//
//         return prod.items?.any((item) =>
//                 item.mealItemName?.toLowerCase().contains(query) ?? false) ??
//             false;
//       }).toList();
//
//       if (filtered.isNotEmpty) {
//         result[date] = filtered;
//       }
//     });
//
//     final sortedEntries = result.entries.toList()
//       ..sort(
//             (a, b) => DateTime.parse(b.key)
//             .compareTo(DateTime.parse(a.key)),
//       );
//
//     return Map<String, List<GetProd>>.fromEntries(sortedEntries);
//   }
// }
