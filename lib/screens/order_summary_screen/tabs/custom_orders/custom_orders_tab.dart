import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../../controller/providers/custom_order_temp_providers.dart';
import '../../../../utils/common_screen_widget.dart';
import '../../../../utils/constants.dart';
import '../../../../widgets/widgets.dart';
import 'custom_order_day_wise.dart';
import 'custom_order_product_wise.dart';
import 'custom_order_repeat_users.dart';
import 'custom_order_user_wise.dart';

class CustomOrdersTab extends StatefulWidget {
  const CustomOrdersTab({super.key});

  @override
  State<CustomOrdersTab> createState() => _CustomOrdersTabState();
}

class _CustomOrdersTabState extends State<CustomOrdersTab>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  @override
  void initState() {
    super.initState();

    tabController = TabController(length: 4, initialIndex: 0, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CustomOrderTempProviders>().fetchOrdersList();
    });
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CustomOrderTempProviders>(
      builder: (context, provider, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTabHeader(),
            Expanded(
              child: provider.isLoading(LoadingType.getShippingOrder)
                  ? Center(child: buildCircularIndicator())
                  : Container(
                      color: gTapColor,
                      child: TabBarView(
                        controller: tabController,
                        physics: const BouncingScrollPhysics(),
                        children: const [
                          CustomOrderDayWise(),
                          CustomOrderProductWise(),
                          CustomOrderUserWise(),
                          CustomOrderRepeatUsers(),
                        ],
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTabHeader() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
          color: gWhiteColor,
          border: Border(bottom: BorderSide(color: borderColor))),
      padding: EdgeInsets.symmetric(horizontal: 1.5.w, vertical: 1.h),
      child: TabBar(
        controller: tabController,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        labelColor: gWhiteColor,
        unselectedLabelColor: gHintTextColor,
        labelStyle: TextStyle(fontSize: fontSize10, fontFamily: fontBold),
        unselectedLabelStyle:
            TextStyle(fontSize: fontSize09, fontFamily: fontBook),
        labelPadding: EdgeInsets.symmetric(horizontal: 1.1.w, vertical: 1.h),
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          color: tapSelectedColor,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: gHintTextColor.withValues(alpha: 0.2),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        dividerColor: Colors.transparent,
        overlayColor: WidgetStateProperty.all(Colors.transparent),
        splashFactory: NoSplash.splashFactory,
        tabs: [
          _buildTab(icon: Icons.calendar_view_day_rounded, title: 'Day Wise'),
          _buildTab(icon: Icons.inventory_2_outlined, title: 'Product Wise'),
          _buildTab(icon: Icons.people_alt_outlined, title: 'User Wise'),
          _buildTab(icon: Icons.repeat_rounded, title: 'Repeat Users'),
        ],
      ),
    );
  }

  Widget _buildTab({required IconData icon, required String title}) {
    return Row(
      children: [
        Icon(icon, size: 1.8.h),
        SizedBox(width: .45.w),
        Text(title),
      ],
    );
  }
}
