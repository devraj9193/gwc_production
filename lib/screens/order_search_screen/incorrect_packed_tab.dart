import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../controller/model/additional_order_models/get_additional_order_model.dart';
import '../../controller/model/custom_orders_temp_models/get_custom_orders_temp_model.dart';
import '../../controller/model/login_model/login_model.dart';
import '../../controller/providers/additional_orders_provider.dart';
import '../../controller/providers/custom_order_temp_providers.dart';
import '../../controller/providers/search_filter_provider.dart';
import '../../utils/common_screen_widget.dart';
import '../../utils/constants.dart';
import '../../utils/opacity_to_alpha.dart';
import '../additional_order_screens/list_tabs/list_items_view.dart';
import '../custom_orders_temp/list_tabs/pending_list_view.dart';

class IncorrectPackedTab extends StatefulWidget {
  final UserDetails? userDetails;

  const IncorrectPackedTab({super.key, this.userDetails});

  @override
  State<IncorrectPackedTab> createState() => _IncorrectPackedTabState();
}

class _IncorrectPackedTabState extends State<IncorrectPackedTab>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  @override
  void initState() {
    super.initState();

    tabController = TabController(length: 2, initialIndex: 0, vsync: this);

    tabController.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  int safeCount(List<CustomOrdersTempList> list) {
    final seen = <String>{};

    for (var item in list) {
      final id = item.id?.toString() ?? "";

      if (id.isNotEmpty) {
        seen.add(id);
      }
    }

    return seen.length;
  }

  @override
  Widget build(BuildContext context) {
    final customProvider = context.watch<CustomOrderTempProviders>();
    final additionalProvider = context.watch<AdditionalOrdersProvider>();

    final customCount = safeCount(customProvider.incorrectPacked);

    final additionalCount = additionalProvider.incorrectPackedListCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: gWhiteColor,
            border: Border(
              bottom: BorderSide(color: borderColor, width: 2),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: TabBar(
            controller: tabController,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            labelPadding:
            EdgeInsets.symmetric(horizontal: 1.5.w, vertical: 0.7.h),
            labelColor: gWhiteColor,
            unselectedLabelColor:
            gTextColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
            labelStyle: TextStyle(
              fontFamily: fontBold,
              color: gWhiteColor,
              fontSize: fontSize11,
            ),
            unselectedLabelStyle: TextStyle(
              fontFamily: fontBook,
              color: gHintTextColor,
              fontSize: fontSize11,
            ),
            indicatorSize: TabBarIndicatorSize.tab,
            indicator: BoxDecoration(
              color: tapSelectedColor,
              borderRadius: BorderRadius.circular(8),
            ),
            dividerColor: Colors.transparent,
            tabs: [
              _buildInnerTab('Additional Orders', additionalCount, 0),
              _buildInnerTab('Custom Orders', customCount, 1),
            ],
          ),
        ),
        Expanded(
          child: Container(
            color: gTapColor,
            child: TabBarView(
              controller: tabController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                ChangeNotifierProvider<SearchFilterProvider<AdditionalOrders>>(
                  create: (_) => SearchFilterProvider<AdditionalOrders>(),
                  builder: (context, _) => ListItemsView(
                    item: additionalProvider.incorrectPacked,
                    tapIndex: "0",
                    isIncorrectUsers: true,
                    hideButtons: true,
                  ),
                ),
                ChangeNotifierProvider<
                    SearchFilterProvider<CustomOrdersTempList>>(
                  create: (_) =>
                      SearchFilterProvider<CustomOrdersTempList>(),
                  builder: (context, _) => PendingListView(
                    item: customProvider.incorrectPacked,
                    userDetails: widget.userDetails,
                    isIncorrectUsers: true,
                    tabIndex: "0",
                    hideButtons: true,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInnerTab(String title, int count, int index) {
    final isSelected = tabController.index == index;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title),
        SizedBox(width: 0.5.w),
        if (count > 0)
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: isSelected
                  ? gWhiteColor
                  : tapSelectedColor.withAlpha(AlphaHelper.fromOpacity(0.15)),
              shape: BoxShape.circle,
            ),
            child: Text(
              count.toString(),
              style: TextStyle(
                fontSize: fontSize09,
                fontFamily: fontBold,
                color: isSelected ? gSecondaryColor : tapSelectedColor,
              ),
            ),
          ),
      ],
    );
  }
}
