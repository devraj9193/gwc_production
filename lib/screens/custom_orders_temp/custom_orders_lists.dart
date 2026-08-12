import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../controller/model/login_model/login_model.dart';
import '../../controller/model/custom_orders_temp_models/get_custom_orders_temp_model.dart';
import '../../controller/providers/custom_order_temp_providers.dart';
import '../../controller/providers/search_filter_provider.dart';
import '../../routes/app_router.dart';
import '../../utils/common_screen_widget.dart';
import '../../utils/constants.dart';
import '../../utils/navigation_helper.dart';
import '../../utils/opacity_to_alpha.dart';
import '../../widgets/customers_list_widgets.dart';
import '../../widgets/widgets.dart';

import 'list_tabs/order_search_tab.dart';
import 'list_tabs/packed_list_view.dart';
import 'list_tabs/partner_assigned_tab.dart';
import 'list_tabs/pending_list_view.dart';

class CustomOrdersLists extends StatefulWidget {
  final int tapIndex;
  final UserDetails? userDetails;

  const CustomOrdersLists({
    Key? key,
    required this.tapIndex,
    this.userDetails,
  }) : super(key: key);

  @override
  State<CustomOrdersLists> createState() => _CustomOrdersListsState();
}

class _CustomOrdersListsState extends State<CustomOrdersLists>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  @override
  void initState() {
    super.initState();
    print("INIT STATE CALLED");

    tabController = TabController(
      length: 8,
      initialIndex: widget.tapIndex,
      vsync: this,
    );

    tabController.addListener(_onTabChange);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CustomOrderTempProviders>().fetchOrdersList();
    });
  }

  void _onTabChange() {
    if (tabController.indexIsChanging) return;

    NavigationHelper.goReplace(
      context,
      '/custom/${_tabNameFromIndex(tabController.index)}',
    );
  }

  String _tabNameFromIndex(int index) {
    return customTabs.entries
        .firstWhere(
          (e) => e.value == index,
          orElse: () => const MapEntry('orders', 0),
        )
        .key;
  }

  @override
  void didUpdateWidget(covariant CustomOrdersLists oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tapIndex != widget.tapIndex) {
      tabController.animateTo(widget.tapIndex);
    }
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
                  buildTapCount('Orders', safeCount(provider.pending)),
                  buildTapCount('Partner Assigned', safeCount(provider.packed)),
                  buildTapCount('Dispatched', safeCount(provider.dispatched)),
                  buildTapCount('RTO', safeCount(provider.rto)),
                  buildTapCount('Delivered', safeCount(provider.delivered)),
                  buildTapCount('UnDelivered', safeCount(provider.unDelivered)),
                  // buildTapCount('Canceled', safeCount(provider.canceled)),
                  buildTapCount(
                      'Incorrect users', safeCount(provider.incorrectUsers)),
                  buildTapCount('Order Search', provider.customData.length),
                ],
              ),
            ),

            /// 🔹 TAB CONTENT
            Expanded(
              child: provider.isLoading(LoadingType.getShippingOrder)
                  ? Center(child: buildCircularIndicator())
                  : Container(
                      color: gTapColor,
                      child: ChangeNotifierProvider(
                        create: (_) =>
                            SearchFilterProvider<CustomOrdersTempList>(),
                        child: TabBarView(
                          controller: tabController,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            _buildTabView(provider.pending, isPending: true),
                            _buildTabView(provider.packed,
                                isPartnerAssigned: true),
                            _buildTabView(provider.dispatched),
                            _buildTabView(provider.rto),
                            _buildTabView(provider.delivered),
                            _buildTabView(provider.unDelivered),
                            // _buildTabView(provider.canceled),
                            _buildTabView(provider.incorrectUsers,
                                isPending: true, isIncorrectUsers: true),
                            OrderSearchTab(item: provider.customData),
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

  /// 🔁 EACH TAB HAS ITS OWN FILTER PROVIDER
  Widget _buildTabView(
    List<CustomOrdersTempList> items, {
    bool isPending = false,
    bool isPartnerAssigned = false,
    bool isIncorrectUsers = false,
  }) {
    return isPending
        ? PendingListView(
            item: items,
            userDetails: widget.userDetails,
            isIncorrectUsers: isIncorrectUsers,
            tabIndex: widget.tapIndex.toString(),
          )
        : isPartnerAssigned
            ? PartnerAssignedTab(
                item: items,
                userDetails: widget.userDetails,
                tapIndex: tabController.index.toString(),
                isPartnerAssigned: isPartnerAssigned,
                tabIndex: widget.tapIndex.toString(),
              )
            : PackedListView(
                item: items,
                userDetails: widget.userDetails,
                tapIndex: tabController.index.toString(),
                isPartnerAssigned: isPartnerAssigned,
                tabIndex: widget.tapIndex.toString(),
              );
  }
}
