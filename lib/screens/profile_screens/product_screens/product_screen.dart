import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/utils/navigation_helper.dart';
import 'package:gwc_shipping_web/utils/opacity_to_alpha.dart';

import '../../../dashboard_screen.dart';
import '../../../utils/constants.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/widgets.dart';
import '../pre_processing_screens/widgets/common_search_bar.dart';
import '../pre_processing_screens/widgets/common_text.dart';
import 'product_details_screen.dart';

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController searchController = TextEditingController();
  final Map<String, List<bool>> expandedByCategory = {};

  String? selectedCategory;

  final List<Product> savouryDetoxDrinks = [
    Product(
      name: "Kodo Millet",
      weight: "10 g",
      thumbnail: "assets/images/meal_placeholder.png",
      flavours: [
        "Thai - Kodo Millet Thai Fusion Mix - Kodo Millet Fusion Drink",
        "South Indian - Kodo Millet Herb Spice Mix - Kodo Millet Herb Spice Drink",
        "North Indian - Kodo Millet Smoky Spice Mix - Kodo Millet Smoky Spice Drink",
        "Coastal - Kodo Millet Coastal Tang Mix - Kodo Millet Coastal Tang Drink",
      ],
    ),
    Product(
      name: "Foxtail Millet",
      thumbnail: "assets/images/meal_placeholder.png",
      weight: "10 g",
      flavours: [
        "Thai - Foxtail Thai Fusion Mix - Foxtail Thai Fusion Drink",
        "South Indian - Foxtail Millet Herb Spice Mix - Foxtail Millet Herb Spice Drink",
        "North Indian - Foxtail Millet Smoky Spice Mix - Foxtail Millet Smoky Spice Drink",
        "Coastal - Foxtail Millet Coastal Tang Mix - Foxtail Millet Coastal Tang Drink",
      ],
    ),
    Product(
      name: "Little Millet",
      thumbnail: "assets/images/meal_placeholder.png",
      weight: "10 g",
      flavours: [
        "Thai - Little Millet Thai Fusion Mix - Little Millet Thai Fusion Drink",
        "South Indian - Little Millet Herb Spice Mix - Little Millet Herb Spice Drink",
        "North Indian - Little Millet Smoky Spice Mix - Little Millet Smoky Spice Drink",
        "Coastal - Little Millet Coastal Tang Mix - Little Millet Coastal Tang Drink",
      ],
    ),
    Product(
      name: "Amaranth",
      thumbnail: "assets/images/meal_placeholder.png",
      weight: "10 g",
    ),
    Product(
      name: "Barnyard",
      thumbnail: "assets/images/meal_placeholder.png",
      weight: "10 g",
      flavours: [
        "North Indian - Barnyard Smoky Spice Mix - Barnyard Smoky Spice Drink",
      ],
    ),
  ];

  final Map<String, List<Product>> productsByCategory = {};

  @override
  void initState() {
    super.initState();
    productsByCategory.addAll({
      "Old Products": savouryDetoxDrinks,
      "Others": [],
      "Sweet Healing Porridge": [],
      "Savoury Detox Drink": savouryDetoxDrinks,
      "Food Farmacy": [],
      "Dessert": [],
      "Soup": [],
      "Juice": [],
      "Infusion": [],
      "Savoury Healing Porridge": [],
      "Khichdi & Upma": [],
      "Sweet Detox Drink": [],
      "Detox Drink": [],
      "Porridge": [],
      "Shots": [],
      "Chutney": [],
      "Podi": [],
      "Hot Drink": [],
    });

    productsByCategory.forEach((key, products) {
      expandedByCategory[key] = List.generate(products.length, (_) => false);
    });

    selectedCategory = productsByCategory.keys.first;
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Scaffold(
      backgroundColor: gBgColor,
      body: Padding(
        padding: EdgeInsets.only(left: 4.w, right: 4.w, top: 1.h),
        child: responsive.isMobile ? buildMobileLayout() : buildWebLayout(),
      ),
    );
  }

  Widget buildWebLayout() {
    final filteredCategories = productsByCategory.keys
        .where((c) =>
            c.toLowerCase().contains(searchController.text.toLowerCase()))
        .toList();

    return Column(
      children: [
        buildAppBar(() {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const DashboardScreen(
                index: 5,
                tapIndex: 0,
              ),
            ),
          );
        }),
        SizedBox(height: 2.h),
        Expanded(
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: Container(
                  margin: EdgeInsets.only(bottom: 2.h),
                  padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: gWhiteColor,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(
                          color: Colors.black12,
                          blurRadius: 10,
                          spreadRadius: 2),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CommonSearchBar(
                        width: double.maxFinite,
                        controller: searchController,
                        onChanged: (value) => setState(() {}),
                        onClear: () {
                          setState(() {
                            searchController.clear();
                          });
                        },
                      ),
                      Expanded(
                        child: ListView.builder(
                          itemCount: filteredCategories.length,
                          padding: EdgeInsets.only(top: 2.h, left: 0.w),
                          itemBuilder: (context, index) {
                            final category = filteredCategories[index];
                            final isSelected = selectedCategory == category;

                            return InkWell(
                              onTap: () {
                                setState(() {
                                  selectedCategory = category;
                                  // ensure expanded list exists for this category
                                  productsByCategory[category] ??= [];
                                  expandedByCategory[category] ??=
                                      List.generate(
                                          productsByCategory[category]!.length,
                                          (_) => false);
                                });
                              },
                              child: Container(
                                // margin: EdgeInsets.only(bottom: 2.h),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? gSecondaryColor
                                      : gWhiteColor,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  category, // use filtered category name
                                  style: TextStyle(
                                    fontSize:
                                        isSelected ? fontSize15 : fontSize13,
                                    fontFamily:
                                        isSelected ? fontMedium : fontBook,
                                    color:
                                        isSelected ? gWhiteColor : gBlackColor,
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

              // RIGHT SIDE CONTENT
              Expanded(
                flex: 5,
                child: Container(
                  height: double.maxFinite,
                  margin: EdgeInsets.only(top: 0.h, bottom: 2.h, left: 2.w),
                  padding: EdgeInsets.symmetric(horizontal: 0.w, vertical: 0.h),
                  decoration: BoxDecoration(
                    color: gWhiteColor,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding:
                            EdgeInsets.only(left: 3.w, top: 2.h, bottom: 0.h),
                        child: Text(
                          selectedCategory ?? '', // use filtered category name
                          style: TextStyle(
                            fontSize: fontSize16,
                            fontFamily: fontMedium,
                            color: gBlackColor,
                          ),
                        ),
                      ),
                      Expanded(
                          child: productView(
                              productsByCategory[selectedCategory!] ?? [],
                              categoryKey: selectedCategory!)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildMobileLayout() {
    final filteredCategories = productsByCategory.keys
        .where((c) =>
            c.toLowerCase().contains(searchController.text.toLowerCase()))
        .toList();

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            buildAppBar(() {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const DashboardScreen(
                    index: 5,
                    tapIndex: 0,
                  ),
                ),
              );
            }),
            CommonSearchBar(
              width: 30,
              controller: searchController,
              onChanged: (value) => setState(() {}),
              onClear: () {
                setState(() {
                  searchController.clear();
                });
              },
            ),
          ],
        ),
        SizedBox(height: 2.h),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: filteredCategories.map((category) {
              final isSelected = selectedCategory == category;

              return Center(
                child: Container(
                  // margin: EdgeInsets.only(bottom: 2.h),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isSelected ? gSecondaryColor : gBgColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedCategory = category;
                        expandedByCategory[category] ??= List.generate(
                            productsByCategory[category]!.length, (_) => false);
                      });
                    },
                    child: Text(
                      category,
                      style: TextStyle(
                        fontSize: isSelected ? fontSize15 : fontSize13,
                        fontFamily: isSelected ? fontMedium : fontBook,
                        color: isSelected ? gWhiteColor : gBlackColor,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        SizedBox(height: 1.h),
        Expanded(
          child: productView(
            productsByCategory[selectedCategory] ?? [],
            categoryKey: selectedCategory!,
          ),
        )
      ],
    );
  }

  Widget productView(List<Product> products, {String categoryKey = 'default'}) {
    expandedByCategory[categoryKey] ??=
        List.generate(products.length, (_) => false);

    return products.isEmpty
        ? const Center(child: Text('No products available.'))
        : ListView.builder(
            itemCount: products.length,
            padding: EdgeInsets.only(top: 2.h, left: 4.w, right: 4.w),
            itemBuilder: (context, idx) {
              final product = products[idx];
              final expandedList = expandedByCategory[categoryKey]!;
              if (expandedList.length < products.length) {
                expandedByCategory[categoryKey] = List.generate(products.length,
                    (i) => i < expandedList.length ? expandedList[i] : false);
              }
              final isExpanded = expandedByCategory[categoryKey]![idx];
              return Card(
                color: gWhiteColor,
                elevation: 4,
                shadowColor:
                    gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.8)),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                margin: EdgeInsets.only(bottom: 2.h),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image(
                              image: AssetImage(product.thumbnail),
                              height: 8.h,
                            ),
                          ),
                          SizedBox(width: 1.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CommonLabelValueText(
                                    label: 'Name', value: product.name),
                                CommonLabelValueText(
                                    label: 'Weight', value: product.weight),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              NavigationHelper.push(
                                  context,
                                  ProductDetailsScreen(
                                    products: product,
                                    category: selectedCategory!,
                                  ));
                            },
                            icon: Icon(
                              Icons.remove_red_eye,
                              color: gSecondaryColor,
                              size: 3.h,
                            ),
                          ),
                        ],
                      ),
                      if (product.flavours.isNotEmpty) SizedBox(height: 1.h),
                      if (product.flavours.isNotEmpty)
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              expandedByCategory[categoryKey]![idx] =
                                  !expandedByCategory[categoryKey]![idx];
                            });
                          },
                          child: Row(
                            children: [
                              Text(
                                "Flavours",
                                style: TextStyle(
                                  fontSize: fontSize14,
                                  fontFamily: fontMedium,
                                  color: gHintTextColor,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Icon(
                                isExpanded
                                    ? Icons.expand_less
                                    : Icons.expand_more,
                                color: Colors.grey,
                              ),
                            ],
                          ),
                        ),
                      if (isExpanded && product.flavours.isNotEmpty)
                        Padding(
                          padding: EdgeInsets.only(left: 2.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: product.flavours
                                .map(
                                  (f) => Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 2.0),
                                    child: Text(
                                      "• $f",
                                      style: TextStyle(
                                        fontSize: fontSize14,
                                        fontFamily: fontBook,
                                        color: gHintTextColor,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
  }
}

class Product {
  final String name;
  final String weight;
  final String thumbnail;
  final List<String> flavours;

  Product({
    required this.name,
    required this.weight,
    required this.thumbnail,
    this.flavours = const [],
  });
}
