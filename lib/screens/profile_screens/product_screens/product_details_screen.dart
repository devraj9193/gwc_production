import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/screens/profile_screens/product_screens/widgets/product_details_page.dart';

import '../../../utils/constants.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/widgets.dart';
import 'product_screen.dart';
import 'widgets/recipe_details_page.dart';
import 'widgets/user_design.dart';

class ProductDetailsScreen extends StatefulWidget {
  final Product products;
  final String category;
  const ProductDetailsScreen(
      {super.key, required this.products, required this.category});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  String? selectedTabs;
  bool isJain = false;
  bool isHold = false;

  final List<String> tabs = [
    'Product Details',
    'Recipe Details',
    'User Exp Design',
  ];

  @override
  void initState() {
    super.initState();

    selectedTabs = tabs.isNotEmpty ? tabs.first : null; // first tab selected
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

  buildMobileLayout() {
    return Container();
  }

  buildWebLayout() {
    return Column(
      children: [
        buildAppBar(() {
          Navigator.pop(context);
        }),
        SizedBox(height: 2.h),
        Expanded(
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: Container(
                  margin: EdgeInsets.only(bottom: 2.h),
                  padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 3.h),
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
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: lightTextColor,
                            width: 4,
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 7.h,
                          backgroundImage:
                              AssetImage(widget.products.thumbnail),
                          backgroundColor: gWhiteColor,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        widget.products.name,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: fontSize16,
                          fontFamily: fontMedium,
                          height: 1.5,
                          color: gBlackColor,
                        ),
                      ),
                      Text(
                        widget.category,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: fontSize12,
                          height: 1.5,
                          fontFamily: fontBook,
                          color: gHintTextColor,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      ListView.builder(
                        itemCount: tabs.length,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.zero,
                        itemBuilder: (context, index) {
                          final category = tabs[index];
                          final isSelected = selectedTabs == category;

                          return InkWell(
                            onTap: () {
                              setState(() {
                                selectedTabs = category;
                              });
                            },
                            child: Container(
                              margin: EdgeInsets.only(bottom: 1.h),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color:
                                    isSelected ? gSecondaryColor : gWhiteColor,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                category,
                                style: TextStyle(
                                  fontSize: fontSize13,
                                  fontFamily: fontMedium,
                                  color:
                                      isSelected ? gWhiteColor : gHintTextColor,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      SizedBox(height: 2.h),
                      buildRadioOption(
                        label: "Is Jain?",
                        groupValue: isJain,
                        onChanged: (v) => setState(() => isJain = v!),
                      ),
                      SizedBox(height: 1.h),
                      buildRadioOption(
                        label: "Is Hold?",
                        groupValue: isHold,
                        onChanged: (v) => setState(() => isHold = v!),
                      ),
                    ],
                  ),
                ),
              ),

              // RIGHT PANEL
              Expanded(
                flex: 5,
                child: Container(
                  margin: EdgeInsets.only(bottom: 2.h, left: 2.w),
                  padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 3.h),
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
                  child: getRightSideWidget(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget getRightSideWidget() {
    if (selectedTabs == tabs[0]) {
      return const ProductDetailsPage();
    } else if (selectedTabs == tabs[1]) {
      return const RecipeDetailsPage();
    } else if (selectedTabs == tabs[2]) {
      return const UserDesign();
    }
    return const SizedBox();
  }

  Widget buildRadioOption({
    required String label,
    required bool groupValue,
    required ValueChanged<bool?> onChanged,
  }) {
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: fontSize14,
            fontFamily: fontMedium,
            color: gBlackColor,
          ),
        ),
        SizedBox(width: 1.w),
        Radio(
          value: true,
          groupValue: groupValue,
          onChanged: onChanged,
        ),
        Text("Yes"),
        Radio(
          value: false,
          groupValue: groupValue,
          onChanged: onChanged,
        ),
        Text("No"),
      ],
    );
  }
}
