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

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductsProvider>().fetchProducts(context);
    });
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
      color: gBgColor,
      child: responsive.isMobile
          ? buildMobileLayout(productsByCategory, responsive)
          : buildWebLayout(productsByCategory, responsive),
    );
  }

  // ================= WEB =================

  Widget buildWebLayout(
    Map<String, List<ProductsList>> products,
    ResponsiveHelper responsive,
  ) {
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
              Padding(
                padding: EdgeInsets.only(right: 2.w),
                child: CommonTopActionBar(
                  searchWidget: CommonSearchBar(
                    controller: productSearchController,
                    hintText: "Search Product",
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
              Expanded(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(vertical: 2.h),
                    child: productView(
                      products[selectedCategory] ?? [],
                      responsive,
                      categoryKey: selectedCategory ?? '',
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

  // ================= MOBILE =================

  Widget buildMobileLayout(
      Map<String, List<ProductsList>> products, ResponsiveHelper responsive) {
    final filteredCategories = products.keys.toList();

    return Column(
      children: [
        CommonSearchBar(
          width: 40,
          controller: searchController,
          onChanged: (_) => setState(() {}),
          onClear: () {
            searchController.clear();
            setState(() {});
          },
        ),
        SizedBox(height: 1.h),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: filteredCategories.map((category) {
              final isSelected = selectedCategory == category;
              return Padding(
                padding: const EdgeInsets.all(12),
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedCategory = category;
                      expandedByCategory[category] ??= List.generate(
                          products[category]!.length, (_) => false);
                    });
                  },
                  child: Text(
                    category,
                    style: TextStyle(
                      fontSize: isSelected ? fontSize15 : fontSize13,
                      fontFamily: isSelected ? fontMedium : fontBook,
                      color: isSelected ? gSecondaryColor : gBlackColor,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: productView(
            products[selectedCategory] ?? [],
            responsive,
            categoryKey: selectedCategory ?? '',
          ),
        ),
      ],
    );
  }

  // ================= PRODUCT GRID =================
  int hoveredProductIndex = -1;

  Widget productView(List<ProductsList> products, ResponsiveHelper responsive,
      {required String categoryKey}) {
    /// 🔥 PRODUCT FILTER
    final filteredProducts = products.where((p) {
      final search = productSearchController.text.toLowerCase();
      final name = (p.name ?? '').toLowerCase();
      return name.contains(search);
    }).toList();

    expandedByCategory[categoryKey] ??=
        List.generate(products.length, (_) => false);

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
          final originalIndex = products.indexOf(product);
          final isExpanded = expandedByCategory[categoryKey]![originalIndex];

          final stockText = (product.currentStock ?? '').trim();

          final stockDisplay =
              (double.tryParse(stockText) ?? 0).toInt().toString();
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
                padding:
                    EdgeInsets.symmetric(horizontal: 1.w, vertical: 1.5.h),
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
                                      decoration: BoxDecoration(
                                        color: gPrimaryColor,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      "Current Stock :",
                                      style: TextStyle(
                                        fontSize: fontSize09,
                                        color: newLightGreyColor,
                                        fontFamily: fontBook,
                                      ),
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      stockDisplay,
                                      style: TextStyle(
                                        fontSize: fontSize10,
                                        fontFamily: fontMedium,
                                        color: gPrimaryColor,
                                      ),
                                    ),
                                  ],
                                )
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
                                width: responsive.isDesktop ? 50 : double.maxFinite,
                                isButtons: false,
                                content: LinkedRawMaterialsPopup(items: product),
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
                                              color: gSecondaryColor
                                                  .withAlpha(15),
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
          // return SizedBox(
          //   width: responsive.isMobile ? double.infinity : (100.w - 6.w) / 3,
          //   child: InkWell(
          //     onTap: () {
          //       NavigationHelper.push(
          //           context, ProductDetailsScreen(products: product));
          //     },
          //     child: Card(
          //       color: gWhiteColor,
          //       elevation: 1,
          //       shadowColor:
          //           gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.8)),
          //       shape: RoundedRectangleBorder(
          //         borderRadius: BorderRadius.circular(12),
          //         side: BorderSide(
          //           color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
          //           width: 1,
          //         ),
          //       ),
          //       child: Padding(
          //         padding: const EdgeInsets.all(14),
          //         child: Column(
          //           crossAxisAlignment: CrossAxisAlignment.start,
          //           children: [
          //             Row(
          //               children: [
          //                 ThumbnailView(
          //                   context: context,
          //                   imageUrl: product.itemPhoto ?? '',
          //                   fileName: product.name,
          //                   width: 3.w,
          //                   height: 3.w,
          //                 ),
          //                 SizedBox(width: 1.w),
          //                 Expanded(
          //                   child: Column(
          //                     crossAxisAlignment: CrossAxisAlignment.start,
          //                     children: [
          //                       SelectableText(
          //                         product.name ?? '',
          //                         maxLines: 2,
          //                         // overflow: TextOverflow.ellipsis,
          //                         style: TextStyle(
          //                             fontFamily: fontMedium,
          //                             fontSize: fontSize11),
          //                       ),
          //                       if ((product.flavoursDetails ?? []).isNotEmpty)
          //                         GestureDetector(
          //                           onTap: () {
          //                             setState(() {
          //                               expandedByCategory[categoryKey]![
          //                                   originalIndex] = !isExpanded;
          //                             });
          //                           },
          //                           child: Row(
          //                             children: [
          //                               Text(
          //                                 "Flavours",
          //                                 style: TextStyle(
          //                                   fontSize: responsive.isMobile
          //                                       ? fontSize11
          //                                       : fontSize10,
          //                                   fontFamily: fontBook,
          //                                   color: gBlackColor,
          //                                 ),
          //                               ),
          //                               Icon(isExpanded
          //                                   ? Icons.expand_less
          //                                   : Icons.expand_more),
          //                             ],
          //                           ),
          //                         ),
          //                       if (isExpanded)
          //                         ...product.flavoursDetails!.map(
          //                           (f) => Padding(
          //                             padding: EdgeInsets.only(top: 0.5.h),
          //                             child: Text(
          //                               "• ${f.finalMealName}",
          //                               style: TextStyle(
          //                                   fontSize: fontSize10,
          //                                   fontFamily: fontBook),
          //                             ),
          //                           ),
          //                         ),
          //                     ],
          //                   ),
          //                 ),
          //                 IconButtonWidget(
          //                   msg: "Product Link",
          //                   padding: EdgeInsets.all(8),
          //                   radius: 8,
          //                   icon: Icons.link_outlined,
          //                   onTap: () {
          //                     NavigationHelper.push(
          //                         context, ProductLinkScreen(product: product));
          //                   },
          //                 ),
          //               ],
          //             ),
          //           ],
          //         ),
          //       ),
          //     ),
          //   ),
          // );
        }),
      ),
    );
  }
}
