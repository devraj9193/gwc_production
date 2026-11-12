import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../controller/model/custom_orders_temp_models/get_custom_orders_temp_model.dart';
import '../../controller/model/login_model/login_model.dart';
import '../../controller/providers/additional_orders_provider.dart';
import '../../controller/providers/custom_order_temp_providers.dart';
import '../../controller/providers/order_lists_provider.dart';
import '../../controller/providers/search_filter_provider.dart';
import '../../routes/app_router.dart';
import '../../utils/common_screen_widget.dart';
import '../../utils/constants.dart';
import '../../utils/opacity_to_alpha.dart';
import '../../widgets/customers_list_widgets.dart';
import '../../widgets/loading_indicator.dart';
import '../custom_orders_temp/list_tabs/packed_list_view.dart';
import '../custom_orders_temp/list_tabs/pending_list_view.dart';
import 'incorrect_packed_tab.dart';
import 'incorrect_users_tab.dart';
import 'order_search_tab.dart';
import 'rto_tab.dart';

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

    final initialIndex = widget.tapIndex.clamp(0, 3);

    tabController =
        TabController(length: 5, initialIndex: initialIndex, vsync: this);

    tabController.addListener(_onTabChange);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      Provider.of<OrderListsProvider>(context, listen: false)
          .getShipmentList(1);

      final provider = context.read<CustomOrderTempProviders>();

      await provider.fetchOrdersList();
      await provider.fetchUnApproved();

      Provider.of<AdditionalOrdersProvider>(context, listen: false)
          .getShipmentList();

      if (mounted) {
        setState(() {});
      }
    });
  }

  String _tabNameFromIndex(int index) {
    return orderSearchTabs.entries
        .firstWhere((e) => e.value == index,
            orElse: () => const MapEntry('Incorrect users', 0))
        .key;
  }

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

    context.go(
      '/order-search/${_tabNameFromIndex(tabController.index)}',
    );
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
        if (provider.isLoading(LoadingType.getShippingOrder) ||
            provider.isLoading(LoadingType.getUnApprovedOrder)) {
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
                    left: 2.w, right: 2.w, top: 1.5.h, bottom: 1.5.h),
                labelColor: tapSelectedColor,
                unselectedLabelColor:
                    gTextColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
                labelStyle: TabBarText(context).selectedText(),
                unselectedLabelStyle: TabBarText(context).unSelectedText(),
                indicatorColor: tapIndicatorColor,
                tabs: [

                  buildTapCount('Incorrect users', 0),
                  buildTapCount('Incorrect Packed', 0),
                  buildTapCount('RTO', 0),
                  buildTapCount('UnApproved', provider.unApproved.length),
                  buildTapCount('Order Search', 0),
                ],
              ),
            ),

            /// 🔹 TAB CONTENT
            Expanded(
              child: Container(
                color: gTapColor,
                child: TabBarView(
                  controller: tabController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    IncorrectUsersTab(userDetails: widget.userDetails),
                    IncorrectPackedTab(userDetails: widget.userDetails),
                    RtoTab(userDetails: widget.userDetails),
                    // ChangeNotifierProvider<
                    //     SearchFilterProvider<CustomOrdersTempList>>(
                    //   create: (_) =>
                    //       SearchFilterProvider<CustomOrdersTempList>(),
                    //   builder: (context, _) => PendingListView(
                    //     item: provider.incorrectUsers,
                    //     userDetails: widget.userDetails,
                    //     isIncorrectUsers: true,
                    //     tabIndex: widget.tapIndex.toString(),
                    //     hideButtons: true,
                    //   ),
                    // ),
                    // IncorrectUsersTab(item: provider.incorrectUsers),
                    // ChangeNotifierProvider<
                    //     SearchFilterProvider<CustomOrdersTempList>>(
                    //   create: (_) =>
                    //       SearchFilterProvider<CustomOrdersTempList>(),
                    //   builder: (context, _) => PendingListView(
                    //     item: provider.incorrectPacked,
                    //     userDetails: widget.userDetails,
                    //     isIncorrectUsers: true,
                    //     tabIndex: widget.tapIndex.toString(),
                    //     hideButtons: true,
                    //   ),
                    // ),
                    ChangeNotifierProvider<
                        SearchFilterProvider<CustomOrdersTempList>>(
                      create: (_) =>
                          SearchFilterProvider<CustomOrdersTempList>(),
                      builder: (context, _) => PackedListView(
                        item: provider.unApproved,
                        userDetails: widget.userDetails,
                        tapIndex: tabController.index.toString(),
                        tabIndex: widget.tapIndex.toString(),
                        hideButtons: true,
                      ),
                    ),
                    OrderSearchTab(item: provider.customData)
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
