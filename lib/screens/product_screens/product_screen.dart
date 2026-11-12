import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../utils/constants.dart';
import '../../../utils/responsive_helper.dart';
import '../../controller/model/product_models/products_model.dart';
import '../../controller/providers/products_provider.dart';
import '../../widgets/action_buttons/common_action_row.dart';
import '../../widgets/action_buttons/icon_button.dart';
import '../../widgets/common_dialog.dart';
import '../../widgets/common_search_bar.dart';
import '../../widgets/iamge_picker_widget/thumbnail_view.dart';
import '../../widgets/loading_indicator.dart';
import 'linked_raw_materials_popup.dart';

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  final searchController = TextEditingController(); // category search
  final productSearchController = TextEditingController(); // product search

  int hoveredIndex = -1;

  final Map<String, List<bool>> expandedByCategory = {};

  String? selectedCategory;

  int selectedProductSection = 0;

  String selectedStockSort = '';
  bool showLowStockOnly = false;

// Change this value based on your low-stock requirement.
  final double lowStockThreshold = 10;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductsProvider>().fetchProducts(context);
    });
  }

  List<ProductsList> sortProducts(List<ProductsList> products) {
    final filteredProducts = products.where((product) {
      final search = productSearchController.text.trim().toLowerCase();
      final name = (product.name ?? '').toLowerCase();

      return name.contains(search);
    }).toList();

    double getStock(ProductsList product) {
      final stockText = (product.currentStock ?? '').toString().trim();

      // Treat null, empty and invalid stock as zero.
      return double.tryParse(stockText) ?? 0;
    }

    // LOW STOCK: show every product tied for the minimum stock.
    if (showLowStockOnly && filteredProducts.isNotEmpty) {
      final lowestStock =
          filteredProducts.map(getStock).reduce((a, b) => a < b ? a : b);

      filteredProducts.removeWhere(
        (product) => getStock(product) != lowestStock,
      );
    }

    // Apply the selected sorting.
    switch (selectedStockSort) {
      case 'lowToHigh':
        filteredProducts.sort(
          (a, b) => getStock(a).compareTo(getStock(b)),
        );
        break;

      case 'highToLow':
        filteredProducts.sort(
          (a, b) => getStock(b).compareTo(getStock(a)),
        );
        break;

      case 'nameAToZ':
        filteredProducts.sort(
          (a, b) => (a.name ?? '').toLowerCase().compareTo(
                (b.name ?? '').toLowerCase(),
              ),
        );
        break;

      case 'nameZToA':
        filteredProducts.sort(
          (a, b) => (b.name ?? '').toLowerCase().compareTo(
                (a.name ?? '').toLowerCase(),
              ),
        );
        break;
    }

    return filteredProducts;
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    final provider = context.watch<ProductsProvider>();
    final productsByCategory = provider.productsByCategory;

    /// default category after API
    if (selectedCategory == null && productsByCategory.isNotEmpty) {
      selectedCategory = productsByCategory.keys.first;
    }

    if (provider.isLoading(ProductsType.products)) {
      return const LoadingIndicator();
    }

    return Container(
      color: responsive.isDesktop ? gBgColor : gWhiteColor,
      child: responsive.isMobile
          ? buildMobileLayout(productsByCategory, responsive)
          : buildWebLayout(productsByCategory, responsive),
    );
  }

  // ================= WEB =================

  Widget buildWebLayout(
      Map<String, List<ProductsList>> products, ResponsiveHelper responsive) {
    final filteredCategories = products.keys
        .where((c) =>
            c.toLowerCase().contains(searchController.text.toLowerCase()))
        .toList();

    return Row(
      children: [
        /// LEFT CATEGORY PANEL
        Expanded(
          flex: 3,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
            decoration: const BoxDecoration(
              color: gWhiteColor,
              border: Border(right: BorderSide(color: borderColor)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CommonSearchBar(
                  align: Alignment.topLeft,
                  controller: searchController,
                  hintText: "Search Category",
                  onChanged: (_) => setState(() {}),
                  onClear: () {
                    searchController.clear();
                    setState(() {});
                  },
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: filteredCategories.length,
                    padding: EdgeInsets.only(top: 2.h),
                    itemBuilder: (_, index) {
                      final category = filteredCategories[index];
                      final isSelected = selectedCategory == category;

                      return MouseRegion(
                        onEnter: (_) {
                          setState(() {
                            hoveredIndex = index;
                          });
                        },
                        onExit: (_) {
                          setState(() {
                            hoveredIndex = -1;
                          });
                        },
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            setState(() {
                              selectedCategory = category;
                              expandedByCategory[category] ??= List.generate(
                                  products[category]!.length, (_) => false);
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeOut,
                            margin: EdgeInsets.only(
                              bottom: 1.h,
                              left: hoveredIndex == index && !isSelected
                                  ? .3.w
                                  : 0,
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: 1.w,
                              vertical: 1.2.h,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? gSecondaryColor
                                  : hoveredIndex == index
                                      ? gSecondaryColor.withAlpha(08)
                                      : Colors.transparent,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    category,
                                    style: TextStyle(
                                      color: isSelected
                                          ? gWhiteColor
                                          : hoveredIndex == index
                                              ? gSecondaryColor
                                              : gHintTextColor,
                                      fontFamily:
                                          isSelected ? fontBold : fontMedium,
                                      fontSize:
                                          isSelected ? fontSize12 : fontSize10,
                                    ),
                                  ),
                                ),
                                if (isSelected)
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: gWhiteColor,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),

        Container(width: 2, color: gBgColor),

        /// RIGHT PRODUCT PANEL
        Expanded(
          flex: 8,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Web: show category-specific tabs above the product search.
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                    color: gWhiteColor,
                    border: Border(bottom: BorderSide(color: borderColor))),
                child: _buildWebSectionTabs(products[selectedCategory] ?? []),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
                child: Row(
                  children: [
                    Expanded(
                      child: CommonTopActionBar(
                        searchWidget: CommonSearchBar(
                          controller: productSearchController,
                          hintText: selectedProductSection == 0
                              ? "Search Normal Products"
                              : "Search Archived Products",
                          onChanged: (_) => setState(() {}),
                          onClear: () {
                            productSearchController.clear();
                            setState(() {});
                          },
                        ),
                        onSearchClose: () {
                          setState(() {
                            productSearchController.clear();
                          });
                        },
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(width: 12),
                        PopupMenuButton<String>(
                          tooltip: 'Sort products',
                          elevation: 12,
                          shadowColor: gSecondaryColor.withAlpha(45),
                          color: gWhiteColor,
                          surfaceTintColor: Colors.transparent,
                          constraints: const BoxConstraints(
                            minWidth: 250,
                            maxWidth: 300,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                            side: BorderSide(color: borderColor),
                          ),
                          onSelected: (value) {
                            setState(() {
                              selectedStockSort = value;
                            });
                          },
                          itemBuilder: (context) => [
                            _buildSortMenuItem(
                              value: 'lowToHigh',
                              title: 'Stock: Low to High',
                              icon: Icons.arrow_upward_rounded,
                            ),
                            _buildSortMenuItem(
                              value: 'highToLow',
                              title: 'Stock: High to Low',
                              icon: Icons.arrow_downward_rounded,
                            ),
                            const PopupMenuDivider(height: 8),
                            _buildSortMenuItem(
                              value: 'nameAToZ',
                              title: 'Name: A to Z',
                              icon: Icons.sort_by_alpha_rounded,
                            ),
                            _buildSortMenuItem(
                              value: 'nameZToA',
                              title: 'Name: Z to A',
                              icon: Icons.sort_by_alpha_rounded,
                            ),
                          ],
                          child: TweenAnimationBuilder<double>(
                            key: ValueKey(selectedStockSort),
                            tween: Tween(begin: 0.94, end: 1),
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeOutBack,
                            builder: (context, scale, child) {
                              return Transform.scale(
                                scale: scale,
                                child: child,
                              );
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOut,
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                gradient: selectedStockSort.isNotEmpty
                                    ? LinearGradient(
                                        colors: [
                                          gSecondaryColor,
                                          gSecondaryColor.withAlpha(210),
                                        ],
                                      )
                                    : null,
                                color: selectedStockSort.isEmpty
                                    ? gWhiteColor
                                    : null,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: selectedStockSort.isNotEmpty
                                      ? gSecondaryColor
                                      : borderColor,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: selectedStockSort.isNotEmpty
                                        ? gSecondaryColor.withAlpha(30)
                                        : Colors.black.withAlpha(10),
                                    blurRadius: 10,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    selectedStockSort == 'lowToHigh'
                                        ? Icons.arrow_upward_rounded
                                        : selectedStockSort == 'highToLow'
                                            ? Icons.arrow_downward_rounded
                                            : selectedStockSort
                                                    .startsWith('name')
                                                ? Icons.sort_by_alpha_rounded
                                                : Icons.tune_rounded,
                                    size: 2.5.h,
                                    color: selectedStockSort.isNotEmpty
                                        ? gWhiteColor
                                        : gSecondaryColor,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    selectedStockSort.isEmpty
                                        ? 'Sort'
                                        : selectedStockSort == 'lowToHigh'
                                            ? 'Stock ↑'
                                            : selectedStockSort == 'highToLow'
                                                ? 'Stock ↓'
                                                : selectedStockSort ==
                                                        'nameAToZ'
                                                    ? 'Name A–Z'
                                                    : 'Name Z–A',
                                    style: TextStyle(
                                      fontSize: fontSize09,
                                      fontFamily: fontMedium,
                                      color: selectedStockSort.isNotEmpty
                                          ? gWhiteColor
                                          : gBlackColor,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    size: 2.h,
                                    color: selectedStockSort.isNotEmpty
                                        ? gWhiteColor
                                        : gHintTextColor,
                                  ),
                                  if (selectedStockSort.isNotEmpty) ...[
                                    const SizedBox(width: 10),
                                    InkWell(
                                      borderRadius: BorderRadius.circular(20),
                                      onTap: () {
                                        setState(() {
                                          selectedStockSort = '';
                                        });
                                      },
                                      child: Icon(
                                        Icons.close_rounded,
                                        size: 2.h,
                                        color: gWhiteColor,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 12),

                        // LOW STOCK TOGGLE
                        Tooltip(
                          message: 'Show only low-stock products',
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(6),
                              onTap: () {
                                setState(() {
                                  showLowStockOnly = !showLowStockOnly;
                                });
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                curve: Curves.easeInOut,
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: showLowStockOnly
                                      ? gSecondaryColor.withAlpha(15)
                                      : gWhiteColor,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: showLowStockOnly
                                        ? gSecondaryColor.withAlpha(130)
                                        : borderColor,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: showLowStockOnly
                                          ? gSecondaryColor.withAlpha(20)
                                          : Colors.black.withAlpha(8),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 220),
                                      padding: EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: showLowStockOnly
                                            ? gSecondaryColor
                                            : gSecondaryColor.withAlpha(15),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Icon(
                                        Icons.inventory_2_outlined,
                                        size: 2.h,
                                        color: showLowStockOnly
                                            ? gWhiteColor
                                            : gSecondaryColor,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Low Stock',
                                      style: TextStyle(
                                        fontSize: fontSize09,
                                        fontFamily: fontMedium,
                                        color: showLowStockOnly
                                            ? gSecondaryColor
                                            : gBlackColor,
                                      ),
                                    ),
                                    const SizedBox(width: 9),
                                    AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 220),
                                      width: 34,
                                      height: 19,
                                      padding: const EdgeInsets.all(2),
                                      decoration: BoxDecoration(
                                        color: showLowStockOnly
                                            ? gSecondaryColor
                                            : Colors.grey.shade300,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: AnimatedAlign(
                                        duration:
                                            const Duration(milliseconds: 220),
                                        curve: Curves.easeOutBack,
                                        alignment: showLowStockOnly
                                            ? Alignment.centerRight
                                            : Alignment.centerLeft,
                                        child: Container(
                                          width: 15,
                                          height: 15,
                                          decoration: BoxDecoration(
                                            color: gWhiteColor,
                                            shape: BoxShape.circle,
                                            boxShadow: [
                                              BoxShadow(
                                                color:
                                                    Colors.black.withAlpha(25),
                                                blurRadius: 3,
                                                offset: const Offset(0, 1),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(vertical: 2.h),
                    child: productView(
                      _getSectionProducts(products[selectedCategory] ?? []),
                      responsive,
                      categoryKey: selectedCategory ?? '',
                      allCategoryProducts: products[selectedCategory] ?? [],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  PopupMenuItem<String> _buildSortMenuItem(
      {required String value, required String title, required IconData icon}) {
    final isSelected = selectedStockSort == value;

    return PopupMenuItem<String>(
      value: value,
      height: 44,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: isSelected ? gSecondaryColor.withAlpha(6) : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 2.h,
              color: isSelected ? gSecondaryColor : gHintTextColor,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: fontSize10,
                  fontFamily: isSelected ? fontMedium : fontBook,
                  color: isSelected ? gSecondaryColor : gBlackColor,
                ),
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle_rounded,
                size: 17,
                color: gSecondaryColor,
              ),
          ],
        ),
      ),
    );
  }

  // ================= MOBILE =================

  Widget buildMobileLayout(
      Map<String, List<ProductsList>> products, ResponsiveHelper responsive) {
    return Column(
      children: [
        SizedBox(height: 1.h),
        CommonSearchBar(
          width: 40,
          controller: searchController,
          onChanged: (_) => setState(() {}),
          onClear: () {
            searchController.clear();
            setState(() {});
          },
        ),
        SizedBox(height: 0.8.h),
        _buildMobileCategoryTabBar(products),
        Expanded(
          child: Container(
            color: gBgColor,
            child: Column(
              children: [
                // Container(
                //   padding: const EdgeInsets.symmetric(horizontal: 12),
                //   decoration: const BoxDecoration(
                //       color: gWhiteColor,
                //       border: Border(bottom: BorderSide(color: borderColor))),
                //   child: _buildWebSectionTabs(products[selectedCategory] ?? []),
                // ),
                _buildSectionTabs(products[selectedCategory] ?? []),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    switchInCurve: Curves.easeOut,
                    switchOutCurve: Curves.easeIn,
                    layoutBuilder: (currentChild, previousChildren) {
                      return Stack(
                        alignment: Alignment.topCenter,
                        children: [
                          ...previousChildren,
                          if (currentChild != null) currentChild,
                        ],
                      );
                    },
                    child: KeyedSubtree(
                      key:
                          ValueKey('$selectedCategory-$selectedProductSection'),
                      child: productView(
                        _getSectionProducts(products[selectedCategory] ?? []),
                        responsive,
                        categoryKey: selectedCategory ?? '',
                        allCategoryProducts: products[selectedCategory] ?? [],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileCategoryTabBar(Map<String, List<ProductsList>> products) {
    final categories = products.keys
        .where(
          (category) => category.toLowerCase().contains(
                searchController.text.trim().toLowerCase(),
              ),
        )
        .toList();

    if (categories.isEmpty) {
      return const SizedBox.shrink();
    }

    final selectedIndex = categories.indexOf(selectedCategory ?? '');

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
          color: gWhiteColor, borderRadius: BorderRadius.circular(8)
          // border: Border(
          //   bottom: BorderSide(
          //     color: borderColor.withValues(alpha: 0.6),
          //   ),
          // ),
          ),
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: DefaultTabController(
        key: ValueKey(categories.join('|')),
        length: categories.length,
        initialIndex: selectedIndex < 0 ? 0 : selectedIndex,
        child: Builder(
          builder: (tabContext) {
            return TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              padding: EdgeInsets.symmetric(horizontal: 3.w),
              labelPadding: EdgeInsets.symmetric(horizontal: 1.w),
              indicatorSize: TabBarIndicatorSize.tab,
              indicatorPadding: const EdgeInsets.symmetric(
                horizontal: 3,
                vertical: 2,
              ),
              indicator: BoxDecoration(
                color: gSecondaryColor,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: gSecondaryColor.withValues(alpha: 0.20),
                    blurRadius: 7,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              dividerColor: Colors.transparent,
              splashBorderRadius: BorderRadius.circular(10),
              overlayColor: WidgetStateProperty.all(
                Colors.transparent,
              ),
              labelColor: gWhiteColor,
              unselectedLabelColor: gHintTextColor,
              labelStyle: TextStyle(
                fontFamily: fontBold,
                fontSize: fontSize10,
              ),
              unselectedLabelStyle: TextStyle(
                fontFamily: fontMedium,
                fontSize: fontSize10,
              ),
              indicatorAnimation: TabIndicatorAnimation.elastic,
              onTap: (index) {
                final category = categories[index];

                if (selectedCategory == category) return;

                setState(() {
                  selectedCategory = category;
                  productSearchController.clear();

                  expandedByCategory[category] ??= List.generate(
                    products[category]?.length ?? 0,
                    (_) => false,
                  );
                });
              },
              tabs: categories.map((category) {
                final count = products[category]?.length ?? 0;
                final isSelected = selectedCategory == category;

                return Tab(
                  height: 42,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 2.w),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          category,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(width: 1.5.w),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? gWhiteColor.withValues(alpha: 0.20)
                                : gSecondaryColor.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '$count',
                            style: TextStyle(
                              fontSize: fontSize09,
                              fontFamily: fontBold,
                              color: isSelected ? gWhiteColor : gSecondaryColor,
                            ),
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
    );
  }

  // ================= NORMAL / ARCHIVED FILTER =================

  List<ProductsList> _getSectionProducts(List<ProductsList> categoryProducts) {
    return categoryProducts.where((product) {
      final isArchived = (product.isArchived ?? '').trim() == '1';
      return selectedProductSection == 1 ? isArchived : !isArchived;
    }).toList();
  }

  // Compact segmented tabs used only on web.
  Widget _buildWebSectionTabs(List<ProductsList> categoryProducts) {
    final normalCount = categoryProducts
        .where((p) => (p.isArchived ?? '').trim() != '1')
        .length;
    final archivedCount = categoryProducts
        .where((p) => (p.isArchived ?? '').trim() == '1')
        .length;

    return Align(
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildWebSectionTab(
            title: 'Active',
            count: normalCount,
            index: 0,
          ),
          const SizedBox(width: 4),
          _buildWebSectionTab(
            title: 'Archived',
            count: archivedCount,
            index: 1,
          ),
        ],
      ),
    );
  }

  Widget _buildWebSectionTab(
      {required String title, required int count, required int index}) {
    final isSelected = selectedProductSection == index;

    return InkWell(
      borderRadius: BorderRadius.circular(9),
      onTap: () {
        setState(() {
          selectedProductSection = index;
          // Search belongs to the selected tab; start the new tab unfiltered.
          productSearchController.clear();
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(horizontal: 1.2.w, vertical: 1.h),
        decoration: BoxDecoration(
          color: isSelected ? gSecondaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withAlpha(15),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: TextStyle(
                color: isSelected ? Colors.white : gBlackColor,
                fontFamily: isSelected ? fontBold : fontMedium,
                fontSize: fontSize10,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white.withAlpha(40) : borderColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  color: isSelected ? Colors.white : gBlackColor,
                  fontSize: fontSize09,
                  fontFamily: fontMedium,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTabs(List<ProductsList> categoryProducts) {
    final normalCount = categoryProducts
        .where((p) => (p.isArchived ?? '').trim() != '1')
        .length;

    final archivedCount = categoryProducts
        .where((p) => (p.isArchived ?? '').trim() == '1')
        .length;

    return Container(
      color: gWhiteColor,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      margin: EdgeInsets.only(bottom: 2.h),
      child: Column(
        children: [
          Row(
            children: [
              _buildSectionTab(
                title: 'Active',
                count: normalCount,
                index: 0,
                icon: Icons.inventory_2_outlined,
              ),
              _buildSectionTab(
                title: 'Archived',
                count: archivedCount,
                index: 1,
                icon: Icons.archive_outlined,
              ),
            ],
          ),
          Container(
            height: 1,
            color: borderColor.withValues(alpha: 0.65),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTab({
    required String title,
    required int count,
    required int index,
    required IconData icon,
  }) {
    final isSelected = selectedProductSection == index;

    return Expanded(
      child: InkWell(
        onTap: () {
          if (selectedProductSection == index) return;

          setState(() {
            selectedProductSection = index;
            productSearchController.clear();
          });
        },
        splashColor: gSecondaryColor.withValues(alpha: 0.05),
        highlightColor: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeInOut,
              padding: const EdgeInsets.symmetric(vertical: 13),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedScale(
                    scale: isSelected ? 1.08 : 1,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      icon,
                      size: 17,
                      color: isSelected ? gSecondaryColor : gHintTextColor,
                    ),
                  ),
                  const SizedBox(width: 7),
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 200),
                    style: TextStyle(
                      fontSize: fontSize10,
                      fontFamily: isSelected ? fontBold : fontMedium,
                      color: isSelected ? gSecondaryColor : gHintTextColor,
                    ),
                    child: Text(title),
                  ),
                  const SizedBox(width: 7),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? gSecondaryColor.withValues(alpha: 0.10)
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$count',
                      style: TextStyle(
                        fontSize: fontSize09,
                        fontFamily: fontBold,
                        color: isSelected ? gSecondaryColor : gHintTextColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Animated active indicator
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              height: 3,
              width: isSelected ? 65 : 0,
              decoration: BoxDecoration(
                color: gSecondaryColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= PRODUCT GRID =================
  int hoveredProductIndex = -1;

  bool _hasValue(String? value) {
    return value != null &&
        value.trim().isNotEmpty &&
        value.trim().toLowerCase() != 'null';
  }

  Widget _buildProductionDetails(dynamic product, bool isMobile) {
    final details = <MapEntry<String, String>>[];

    if (_hasValue(product.inputKg)) {
      details.add(MapEntry('Input(in Kg)', product.inputKg!.trim()));
    }

    if (_hasValue(product.outputKg)) {
      details.add(MapEntry('Output(in Kg)', product.outputKg!.trim()));
    }

    if (_hasValue(product.ratio)) {
      details.add(MapEntry('Ratio', product.ratio!.trim()));
    }

    if (_hasValue(product.yieldPercent)) {
      details.add(MapEntry('Yield(in %)', product.yieldPercent!.trim()));
    }

    if (details.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Wrap(
        spacing: 5,
        runSpacing: 3,
        children: details.map((detail) {
          return Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 5,
              vertical: 2,
            ),
            decoration: BoxDecoration(
              color: gPrimaryColor.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              '${detail.key}: ${detail.value}${detail.key == 'Yield' ? '%' : ''}',
              style: TextStyle(
                fontSize: isMobile ? 8 : 9,
                fontFamily: fontMedium,
                color: gPrimaryColor,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget productView(
    List<ProductsList> products,
    ResponsiveHelper responsive, {
    required String categoryKey,
    List<ProductsList>? allCategoryProducts,
  }) {
    /// 🔥 PRODUCT FILTER
    final filteredProducts = sortProducts(
      products.where((p) {
        final search = productSearchController.text.trim().toLowerCase();

        final name = (p.name ?? '').toLowerCase();

        return name.contains(search);
      }).toList(),
    );

    final originalProducts = allCategoryProducts ?? products;
    expandedByCategory[categoryKey] ??=
        List.generate(originalProducts.length, (_) => false);

    if (filteredProducts.isEmpty) {
      return const Center(child: Text("No products available"));
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 2.w),
      child: Wrap(
        spacing: 1.w,
        runSpacing: 2.h,
        children: List.generate(filteredProducts.length, (idx) {
          final product = filteredProducts[idx];

          /// 🔥 FIXED INDEX ISSUE
          final originalIndex = originalProducts.indexOf(product);
          final isExpanded = expandedByCategory[categoryKey]![originalIndex];

          final stockText = (product.currentStock ?? '').trim();

          final stockDisplay = stockText.toString();
          // (double.tryParse(stockText) ?? 0).toInt().toString();
          bool hasStock = !['', 'null'].contains(stockText.toLowerCase());

          return MouseRegion(
            onEnter: (_) {
              setState(() {
                hoveredProductIndex = originalIndex;
              });
            },
            onExit: (_) {
              setState(() {
                hoveredProductIndex = -1;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              transform: Matrix4.translationValues(
                hoveredProductIndex == originalIndex ? 6 : 0,
                hoveredProductIndex == originalIndex ? -3 : 0,
                0,
              ),
              width: responsive.isMobile ? double.infinity : (100.w - 6.w) / 3,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: responsive.isDesktop ? 1.w : 3.w, vertical: 1.5.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: hoveredProductIndex == originalIndex
                        ? gSecondaryColor.withAlpha(2)
                        : Colors.grey.shade200,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: hoveredProductIndex == originalIndex
                          ? gSecondaryColor.withAlpha(08)
                          : Colors.black.withAlpha(03),
                      blurRadius:
                          hoveredProductIndex == originalIndex ? 18 : 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: ThumbnailView(
                            context: context,
                            imageUrl: product.itemPhoto ?? '',
                            fileName: product.name,
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                          ),
                        ),
                        SizedBox(width: 1.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.name ?? '',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: fontBold,
                                  fontSize: fontSize12,
                                  color: gBlackColor,
                                ),
                              ),

                              SizedBox(height: .5.h),
                              if (hasStock)
                                Row(
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: gPrimaryColor,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      "Current Stock :",
                                      style: TextStyle(
                                        fontSize: fontSize09,
                                        color: newLightGreyColor,
                                        fontFamily: fontBook,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      [
                                        stockDisplay,
                                        if ((product.currentStockUnit?.unit ??
                                                '')
                                            .isNotEmpty)
                                          product.currentStockUnit!.unit!,
                                      ].join(' '),
                                      style: TextStyle(
                                        fontSize: fontSize10,
                                        fontFamily: fontMedium,
                                        color: gPrimaryColor,
                                      ),
                                    ),
                                  ],
                                ),
                              _buildProductionDetails(product, responsive.isDesktop),
                            ],
                          ),
                        ),
                        IconButtonWidget(
                          msg: "Linked Raw Materials",
                          padding: const EdgeInsets.all(8),
                          radius: 10,
                          icon: Icons.link_outlined,
                          onTap: () {
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (context) => CommonDialog(
                                title: product.name ?? '',
                                width: responsive.isDesktop
                                    ? 50
                                    : double.maxFinite,
                                isButtons: false,
                                content:
                                    LinkedRawMaterialsPopup(items: product),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    if ((product.flavoursDetails ?? []).isNotEmpty)
                      Container(
                        margin: EdgeInsets.only(bottom: 1.h),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () {
                                setState(() {
                                  final wasExpanded = expandedByCategory[
                                      categoryKey]![originalIndex];

                                  expandedByCategory[categoryKey] =
                                      List.generate(
                                    expandedByCategory[categoryKey]!.length,
                                    (_) => false,
                                  );

                                  expandedByCategory[categoryKey]![
                                      originalIndex] = !wasExpanded;
                                });
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.restaurant_menu,
                                      size: 18,
                                      color: gSecondaryColor,
                                    ),
                                    SizedBox(width: .5.w),
                                    Expanded(
                                      child: Text(
                                        "Flavours (${product.flavoursDetails?.length ?? 0})",
                                        style: TextStyle(
                                          fontFamily: fontMedium,
                                          fontSize: fontSize10,
                                        ),
                                      ),
                                    ),
                                    AnimatedRotation(
                                      duration: const Duration(
                                        milliseconds: 250,
                                      ),
                                      turns: isExpanded ? .5 : 0,
                                      child: Icon(
                                        Icons.expand_more,
                                        color: gGreyColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            AnimatedCrossFade(
                              duration: const Duration(
                                milliseconds: 250,
                              ),
                              crossFadeState: isExpanded
                                  ? CrossFadeState.showSecond
                                  : CrossFadeState.showFirst,
                              firstChild: const SizedBox.shrink(),
                              secondChild: Container(
                                width: double.infinity,
                                padding:
                                    const EdgeInsets.fromLTRB(12, 0, 12, 12),
                                child: Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: product.flavoursDetails!
                                      .map(
                                        (f) => Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color:
                                                gSecondaryColor.withAlpha(08),
                                            borderRadius:
                                                BorderRadius.circular(20),
                                            border: Border.all(
                                              color:
                                                  gSecondaryColor.withAlpha(15),
                                            ),
                                          ),
                                          child: Text(
                                            f.finalMealName ?? "",
                                            style: TextStyle(
                                              fontSize: fontSize09,
                                              fontFamily: fontMedium,
                                              color: gSecondaryColor,
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
