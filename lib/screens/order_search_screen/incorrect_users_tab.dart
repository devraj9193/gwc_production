import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../controller/model/additional_order_models/get_additional_order_model.dart';
import '../../controller/model/custom_orders_temp_models/get_custom_orders_temp_model.dart';
import '../../controller/model/login_model/login_model.dart';
import '../../controller/model/shipping_orders_model/order_lists_model.dart';
import '../../controller/providers/additional_orders_provider.dart';
import '../../controller/providers/custom_order_temp_providers.dart';
import '../../controller/providers/order_lists_provider.dart';
import '../../controller/providers/search_filter_provider.dart';
import '../../utils/common_screen_widget.dart';
import '../../utils/constants.dart';
import '../../utils/opacity_to_alpha.dart';
import '../additional_order_screens/list_tabs/list_items_view.dart';
import '../custom_orders_temp/list_tabs/pending_list_view.dart';
import '../orders_screens/lists/packed_lists.dart';

class IncorrectUsersTab extends StatefulWidget {
  final UserDetails? userDetails;

  const IncorrectUsersTab({super.key, this.userDetails});

  @override
  State<IncorrectUsersTab> createState() => _IncorrectUsersTabState();
}

class _IncorrectUsersTabState extends State<IncorrectUsersTab>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  @override
  void initState() {
    super.initState();

    tabController = TabController(length: 3, initialIndex: 0, vsync: this);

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

  List<PendingList> getCourierNotAssignedOrders(List<PendingList> orders) {
    return orders.where((item) {
      if (item.orders == null || item.orders!.isEmpty) {
        return true;
      }

      final courierName = item.orders!.first.courierName;

      return courierName == null ||
          courierName.isEmpty ||
          courierName == "null";
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final programProvider = context.watch<OrderListsProvider>();
    final customProvider = context.watch<CustomOrderTempProviders>();
    final additionalProvider = context.watch<AdditionalOrdersProvider>();

    final courierNotAssignedOrders =
        getCourierNotAssignedOrders(programProvider.dispatch);

    final programCount = courierNotAssignedOrders.length;

    final customCount = safeCount(customProvider.incorrectUsers);

    final additionalCount = additionalProvider.incorrectUsersListCount;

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
              _buildInnerTab('Program Orders', programCount, 0),
              _buildInnerTab('Additional Orders', additionalCount, 1),
              _buildInnerTab('Custom Orders', customCount, 2),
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
                ChangeNotifierProvider<SearchFilterProvider<PendingList>>(
                  create: (_) => SearchFilterProvider<PendingList>(),
                  builder: (context, _) => PackedLists(
                    packedList: courierNotAssignedOrders,
                    isPacked: true,
                    tapIndex: '0',
                    userDetails: widget.userDetails,
                    isReadyToDispatch: true,
                    hideButtons: true,
                  ),
                ),
                ChangeNotifierProvider<SearchFilterProvider<AdditionalOrders>>(
                  create: (_) => SearchFilterProvider<AdditionalOrders>(),
                  builder: (context, _) => ListItemsView(
                    item: additionalProvider.incorrectUsers,
                    tapIndex: "0",
                    isIncorrectUsers: true,
                    hideButtons: true,
                  ),
                ),
                ChangeNotifierProvider<
                    SearchFilterProvider<CustomOrdersTempList>>(
                  create: (_) => SearchFilterProvider<CustomOrdersTempList>(),
                  builder: (context, _) => PendingListView(
                    item: customProvider.incorrectUsers,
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
