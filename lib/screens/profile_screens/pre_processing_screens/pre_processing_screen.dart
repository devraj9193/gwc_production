import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/widgets/common_divider.dart';

import '../../../dashboard_screen.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/constants.dart';
import '../../../widgets/customers_list_widgets.dart';
import '../../../widgets/widgets.dart';
import 'lists/pre_processed_items.dart';
import 'lists/pre_processing_categories.dart';
import 'lists/pre_processing_methods.dart';

class PreProcessingScreen extends StatefulWidget {
  final int tapIndex;

  const PreProcessingScreen({super.key, required this.tapIndex});

  @override
  State createState() => _PreProcessingScreenState();
}

class _PreProcessingScreenState extends State<PreProcessingScreen>
    with SingleTickerProviderStateMixin {
  TabController? tabController;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    tabController = TabController(
      initialIndex: widget.tapIndex,
      length: 3,
      vsync: this,
    );
  }

  @override
  void dispose() async {
    super.dispose();
    tabController?.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: gWhiteColor,
        body: Padding(
          padding: EdgeInsets.only(
            left: 4.w,
            right: 4.w,
            top: 1.h,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildAppBar(() {
                // context.go('/dash?index=4&tapIndex=0');
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const DashboardScreen(
                      index: 5,
                      tapIndex: 0,
                    ),
                  ),
                );
                // Navigator.pop(context);
              }),
              SizedBox(height: 1.h),
              TabBar(
                tabAlignment: TabAlignment.start,
                controller: tabController,
                labelColor: tapSelectedColor,
                unselectedLabelColor: gTextColor.withOpacity(0.5),
                isScrollable: true,
                labelPadding:
                    EdgeInsets.only(right: 5.w, top: 1.h, bottom: 1.h),
                // indicatorPadding: EdgeInsets.only(right: 25.w),
                labelStyle: TabBarText().selectedText(),
                unselectedLabelStyle: TabBarText().unSelectedText(),
                indicatorColor: tapIndicatorColor,
                tabs: [
                  buildTapCount('Pre Processing Categories', 0),
                  buildTapCount('Pre Processing Methods', 0),
                  buildTapCount('Pre Processed Items', 0),
                ],
              ),
              const CommonDivider(verticalMargin: 0),
              Expanded(
                child: (isLoading)
                    ? Center(
                        child: buildCircularIndicator(),
                      )
                    : TabBarView(
                        controller: tabController,
                        physics: const NeverScrollableScrollPhysics(),
                        children: const [
                          PreProcessingCategories(),
                          PreProcessingMethods(),
                          PreProcessedItems(),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
