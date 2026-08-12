import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../controller/model/custom_orders_temp_models/get_custom_orders_temp_model.dart';
import '../../controller/model/login_model/login_model.dart';
import '../../controller/providers/custom_order_temp_providers.dart';
import '../../controller/providers/search_filter_provider.dart';
import '../../routes/app_router.dart';
import '../../utils/common_screen_widget.dart';
import '../../utils/constants.dart';
import '../../utils/navigation_helper.dart';
import '../../utils/opacity_to_alpha.dart';
import '../../widgets/customers_list_widgets.dart';
import '../../widgets/loading_indicator.dart';
import '../custom_orders_temp/list_tabs/pending_list_view.dart';
import 'incorrect_users_tab.dart';
import 'order_search_tab.dart';

class OrderSearchScreen extends StatefulWidget {
  final int tapIndex;
  final UserDetails? userDetails;

  const OrderSearchScreen({super.key, this.tapIndex = 0, this.userDetails});

  @override
  State<OrderSearchScreen> createState() => _OrderSearchScreenState();
}

class _OrderSearchScreenState extends State<OrderSearchScreen>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  @override
  void initState() {
    super.initState();

    tabController =
        TabController(length: 2, initialIndex: widget.tapIndex, vsync: this);

    tabController.addListener(_onTabChange);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<CustomOrderTempProviders>();

      await provider.fetchOrdersList();

      if (mounted) {
        setState(() {});
      }
    });
  }

  // String _tabNameFromIndex(int index) {
  //   return orderSearchTabs.entries
  //       .firstWhere((e) => e.value == index,
  //           orElse: () => const MapEntry('Incorrect users', 0))
  //       .key;
  // }

  bool updatingFromRoute = false;

  @override
  void didUpdateWidget(covariant OrderSearchScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.tapIndex != widget.tapIndex &&
        tabController.index != widget.tapIndex) {
      updatingFromRoute = true;
      tabController.animateTo(widget.tapIndex);
    }
  }

  void _onTabChange() {
    if (tabController.indexIsChanging) return;

    if (updatingFromRoute) {
      updatingFromRoute = false;
      return;
    }

    // NavigationHelper.goReplace(
    //   context,
    //   '/order-search/${_tabNameFromIndex(tabController.index)}',
    // );
  }

  @override
  void dispose() {
    tabController.removeListener(_onTabChange);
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

    return Consumer<CustomOrderTempProviders>(
      builder: (context, provider, _) {

        if (provider.isLoading(LoadingType.getShippingOrder)) {
          return const Center(child: LoadingIndicator());
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 🔹 TAB BAR
            Container(
              color: gWhiteColor,
              child: TabBar(
                controller: tabController,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                labelPadding: EdgeInsets.only(
                  left: 2.w,
                  right: 2.w,
                  top: 1.5.h,
                  bottom: 1.5.h,
                ),
                labelColor: tapSelectedColor,
                unselectedLabelColor:
                    gTextColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
                labelStyle: TabBarText().selectedText(),
                unselectedLabelStyle: TabBarText().unSelectedText(),
                indicatorColor: tapIndicatorColor,
                tabs: [
                  buildTapCount(
                      'Incorrect users', safeCount(provider.incorrectUsers)),
                  buildTapCount('Order Search', 0),
                ],
              ),
            ),

            /// 🔹 TAB CONTENT
            Expanded(
              child: Container(
                color: gTapColor,
                child: ChangeNotifierProvider(
                  create: (_) => SearchFilterProvider<CustomOrdersTempList>(),
                  child: TabBarView(
                    controller: tabController,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      // PendingListView(
                      //   item: provider.incorrectUsers,
                      //   userDetails: widget.userDetails,
                      //   isIncorrectUsers: true,
                      // ),
                      IncorrectUsersTab(item: provider.incorrectUsers),
                      OrderSearchTab(item: provider.customData)
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
