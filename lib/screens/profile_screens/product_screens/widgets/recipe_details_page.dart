import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/utils/constants.dart';

class RecipeDetailsPage extends StatefulWidget {
  const RecipeDetailsPage({super.key});

  @override
  State<RecipeDetailsPage> createState() => _RecipeDetailsPageState();
}

class _RecipeDetailsPageState extends State<RecipeDetailsPage> {
  int selectedTab = 0;
  final tabTitles = ['How to Make It', 'Variations', 'How to Store', 'FAQ'];

  // You can set content for each tab if needed
  Widget getTabContent(int index) {
    switch (index) {
      case 0:
        return const Padding(
          padding: EdgeInsets.all(8),
          child: Text(
            '1. Sprinkle our Spice Mix generously over your prepared dishes. '
            '2. Gently mix to ensure even distribution of flavors. '
            '3. Your dish is now ready to enjoy.',
            style: TextStyle(fontSize: 16),
          ),
        );
      case 1:
        return const Padding(
          padding: EdgeInsets.all(8),
          child: Text('Variation content goes here.',
              style: TextStyle(fontSize: 16)),
        );
      case 2:
        return const Padding(
          padding: EdgeInsets.all(8),
          child: Text('How to store content goes here.',
              style: TextStyle(fontSize: 16)),
        );
      case 3:
        return const Padding(
          padding: EdgeInsets.all(8),
          child: Text('FAQ content goes here.', style: TextStyle(fontSize: 16)),
        );
      default:
        return const SizedBox();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ingredients',
            style: TextStyle(
              fontFamily: fontMedium,
              fontSize: fontSize18,
              color: gBlackColor,
            ),
          ),
          Container(
            margin: EdgeInsets.symmetric(vertical: 2.h),
            padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 1.h),
            decoration: BoxDecoration(
              color: gWhiteColor,
              borderRadius: BorderRadius.circular(8),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.orange[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.restaurant_menu, color: Colors.orange[800]),
                ),
                SizedBox(width: 1.w),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Indian Spice Mix',
                      style: TextStyle(
                        fontFamily: fontMedium,
                        fontSize: fontSize13,
                        color: gBlackColor,
                      ),
                    ),
                    Text(
                      '3 g',
                      style: TextStyle(
                        fontFamily: fontBook,
                        fontSize: fontSize12,
                        color: gHintTextColor,
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
          SizedBox(height: 2.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'Cooking Time: ',
                style: TextStyle(
                  fontFamily: fontBook,
                  fontSize: fontSize12,
                  color: gBlackColor,
                ),
              ),
              Text(
                '0 minutes',
                style: TextStyle(
                  fontFamily: fontMedium,
                  fontSize: fontSize13,
                  color: gHintTextColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Text(
            'Benefits',
            style: TextStyle(
              fontFamily: fontMedium,
              fontSize: fontSize15,
              color: gBlackColor,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            '• Possess digestive enzymes that aid in the breakdown of food.',
            style: TextStyle(
              fontFamily: fontBook,
              fontSize: fontSize13,
              height: 1.5,
              color: gBlackColor,
            ),
          ),
          Text(
            '• It can soothe gastrointestinal irritation.',
            style: TextStyle(
              fontFamily: fontBook,
              fontSize: fontSize13,height: 1.5,
              color: gBlackColor,
            ),
          ),
          Text(
            '• It helps improve nutrient absorption in the gut, ensuring optimal digestive function.',
            style: TextStyle(
              fontFamily: fontBook,
              fontSize: fontSize13,height: 1.5,
              color: gBlackColor,
            ),
          ),

          SizedBox(height: 3.h),
          // Tab bar
          Row(
            children: List.generate(tabTitles.length, (index) {
              final isSelected = selectedTab == index;
              final tabColor = isSelected ? gSecondaryColor : Colors.transparent;
              final textColor = isSelected ? gWhiteColor : gHintTextColor;
              return GestureDetector(
                onTap: () => setState(() => selectedTab = index),
                child: Container(
                  margin: const EdgeInsets.only(right: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: tabColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    tabTitles[index],
                    style: TextStyle(
                      color: textColor,
                      fontFamily:
                          isSelected ? fontMedium : fontBook,
                      fontSize: isSelected ? fontSize14 : fontSize13,
                    ),
                  ),
                ),
              );
            }),
          ),
          SizedBox(height: 2.h),
          getTabContent(selectedTab),
        ],
      ),
    );
  }
}
