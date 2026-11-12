import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/screens/additional_order_screens/list_tabs/list_items_view.dart';
import 'package:gwc_shipping_web/screens/additional_order_screens/list_tabs/packed_list_itemsView.dart';
import 'package:provider/provider.dart';
import '../../controller/model/login_model/login_model.dart';
import '../../controller/providers/additional_orders_provider.dart';
import '../../controller/providers/search_filter_provider.dart';
import '../../controller/model/additional_order_models/get_additional_order_model.dart';
import '../../routes/app_router.dart';
import '../../utils/common_screen_widget.dart';
import '../../utils/constants.dart';
import '../../utils/navigation_helper.dart';
import '../../utils/opacity_to_alpha.dart';
import '../../widgets/customers_list_widgets.dart';
import '../../widgets/widgets.dart';
import 'list_tabs/order_search_tab.dart';

class AdditionalOrdersList extends StatefulWidget {
  final int tapIndex;
  final UserDetails? userDetails;

  const AdditionalOrdersList(
      {Key? key, required this.tapIndex, this.userDetails})
      : super(key: key);

  @override
  State<AdditionalOrdersList> createState() => _AdditionalOrdersListState();
}

class _AdditionalOrdersListState extends State<AdditionalOrdersList>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  @override
  void initState() {
    super.initState();

    tabController =
        TabController(length: 12, initialIndex: widget.tapIndex, vsync: this);

    String tabNameFromIndex(int index) {
      return additionalTabs.entries
          .firstWhere((e) => e.value == index,
              orElse: () => const MapEntry('pending', 0))
          .key;
    }

    tabController.addListener(() {
      if (tabController.indexIsChanging) return;

      final tabName = tabNameFromIndex(tabController.index);
      NavigationHelper.goReplace(context, '/additional/$tabName');
    });

    Future.microtask(() {
      Provider.of<AdditionalOrdersProvider>(context, listen: false)
          .getShipmentList();
    });
  }

  @override
  void didUpdateWidget(covariant AdditionalOrdersList oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.tapIndex != widget.tapIndex) {
      tabController.index = widget.tapIndex;
    }
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AdditionalOrdersProvider>(builder: (context, provider, _) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            color: gWhiteColor,
            child: TabBar(
              tabAlignment: TabAlignment.start,
              controller: tabController,
              labelColor: tapSelectedColor,
              unselectedLabelColor:
                  gTextColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
              isScrollable: true,
              labelPadding: EdgeInsets.only(
                  left: 2.w, right: 3.w, top: 1.5.h, bottom: 1.5.h),
              // indicatorPadding: EdgeInsets.only(right: 25.w),
              labelStyle: TabBarText(context).selectedText(),
              unselectedLabelStyle: TabBarText(context).unSelectedText(),
              indicatorColor: tapIndicatorColor,
              tabs: [
                buildTapCount('Pending', provider.pendingListCount),
                buildTapCount(
                    'Manually Assigned', provider.manuallyAssignedListCount),
                buildTapCount('Packed', provider.packedListCount),
                buildTapCount('Dispatched', provider.dispatchedListCount),
                buildTapCount('In Transit', provider.inTransitCount),
                buildTapCount('RTO', provider.rtoListCount),
                buildTapCount('Delivered', provider.deliveredListCount),
                buildTapCount('Canceled', provider.canceledListCount),
                buildTapCount(
                    'Incorrect users', provider.incorrectUsersListCount),
                buildTapCount(
                    'Incorrect Packed', provider.incorrectPackedListCount),
                buildTapCount(
                    'Recent Order', provider.resendOrdersCount),
                buildTapCount('Order Search', provider.orders.length),
              ],
            ),
          ),
          Expanded(
            child: (provider.isLoading)
                ? Center(child: buildCircularIndicator())
                : Container(
                    color: gTapColor,
                    child: ChangeNotifierProvider(
                      create: (_) => SearchFilterProvider<AdditionalOrders>(),
                      child: TabBarView(
                        controller: tabController,
                        physics: const BouncingScrollPhysics(),
                        children: [
                          ListItemsView(item: provider.pending, tapIndex: "0"),
                          PackedListItemsView(
                            item: provider.manuallyAssigned,
                            isPacked: true,
                            tapIndex: "1",
                            userDetails: widget.userDetails,
                          ),
                          PackedListItemsView(
                            item: provider.packed,
                            isPacked: true,
                            tapIndex: "2",
                            userDetails: widget.userDetails,
                          ),
                          PackedListItemsView(
                            item: provider.dispatched,
                            isDispatched: true,
                            tapIndex: "3",
                            userDetails: widget.userDetails,
                          ),
                          PackedListItemsView(
                            item: provider.inTransit,
                            isDispatched: true,
                            tapIndex: "4",
                            isRto: true,
                            userDetails: widget.userDetails,
                          ),
                          PackedListItemsView(
                            item: provider.rto,
                            isDispatched: true,
                            tapIndex: "5",
                            isRto: true,
                            userDetails: widget.userDetails,
                          ),
                          PackedListItemsView(
                            item: provider.delivered,
                            isDeliveredAndCancelled: true,
                            tapIndex: "6",
                            userDetails: widget.userDetails,
                          ),
                          PackedListItemsView(
                            item: provider.canceled,
                            isDeliveredAndCancelled: true,
                            tapIndex: "7",
                            userDetails: widget.userDetails,
                          ),
                          ListItemsView(
                              item: provider.incorrectUsers,
                              tapIndex: "8",
                              isIncorrectUsers: true),
                          ListItemsView(
                              item: provider.incorrectPacked,
                              tapIndex: "9",
                              isIncorrectUsers: true),
                          ListItemsView(
                              item: provider.resendOrders,
                              tapIndex: "10",
                              isIncorrectUsers: true),
                          OrderSearchTab(item: provider.orders),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      );
    });
  }
}
