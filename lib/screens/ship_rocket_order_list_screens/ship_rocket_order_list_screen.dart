import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/screens/ship_rocket_order_list_screens/widget/order_list_items_view.dart';
import 'package:gwc_shipping_web/screens/ship_rocket_order_list_screens/widget/packed_order_list_items_view.dart';
import 'package:provider/provider.dart';
import '../../controller/providers/search_filter_provider.dart';
import '../../controller/providers/ship_rocket_orders_provider.dart';
import '../../controller/model/shiprocket_auth_model/ship_rocket_order_list_model.dart';
import '../../utils/common_screen_widget.dart';
import '../../utils/constants.dart';
import '../../widgets/customers_list_widgets.dart';
import '../../widgets/widgets.dart';

class ShipRocketOrderListScreen extends StatefulWidget {
  final int tapIndex;

  const ShipRocketOrderListScreen({Key? key, required this.tapIndex})
      : super(key: key);

  @override
  State<ShipRocketOrderListScreen> createState() =>
      _ShipRocketOrderListScreenState();
}

class _ShipRocketOrderListScreenState extends State<ShipRocketOrderListScreen>
    with SingleTickerProviderStateMixin {
  TabController? tabController;

  @override
  void initState() {
    super.initState();
    tabController = TabController(
      initialIndex: widget.tapIndex,
      length: 5,
      vsync: this,
    );
    Future.microtask(() {
      Provider.of<ShipRocketOrdersProvider>(context, listen: false)
          .fetchShipping();
    });
  }

  @override
  void dispose() {
    super.dispose();
    tabController?.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: gWhiteColor,
        body: Consumer<ShipRocketOrdersProvider>(
            builder: (context, provider, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TabBar(
                tabAlignment: TabAlignment.start,
                controller: tabController,
                labelColor: tapSelectedColor,
                unselectedLabelColor: newLightGreyColor,
                padding: EdgeInsets.symmetric(horizontal: 2.w),
                isScrollable: true,
                labelPadding: EdgeInsets.only(
                  right: 5.w,
                  top: 1.h,
                  bottom: 1.h,
                ),
                labelStyle: TabBarText().selectedText(),
                unselectedLabelStyle: TabBarText().unSelectedText(),
                indicatorColor: tapIndicatorColor,
                tabs: [
                  buildTapCount('Pending', provider.pendingListCount),
                  buildTapCount('Packed', provider.packedListCount),
                  buildTapCount('Dispatched', provider.dispatchedListCount),
                  buildTapCount('Delivered', provider.deliveredListCount),
                  buildTapCount('Canceled', provider.canceledListCount),
                ],
              ),
              Expanded(
                child: (provider.isShippingLoading)
                    ? Center(
                        child: buildCircularIndicator(),
                      )
                    : TabBarView(
                        controller: tabController,
                        children: [
                          ChangeNotifierProvider<
                              SearchFilterProvider<OrderList>>(
                            create: (_) => SearchFilterProvider<OrderList>(),
                            builder: (context, _) =>
                                OrdersListItemsView(item: provider.pending),
                          ),
                          ChangeNotifierProvider<
                              SearchFilterProvider<OrderList>>(
                            create: (_) => SearchFilterProvider<OrderList>(),
                            builder: (context, _) => PackedOrderListItemsView(
                              item: provider.packed,
                              isPacked: true,
                              isNotPending: true,tapIndex: "1",
                            ),
                          ),
                          ChangeNotifierProvider<
                              SearchFilterProvider<OrderList>>(
                            create: (_) => SearchFilterProvider<OrderList>(),
                            builder: (context, _) => PackedOrderListItemsView(
                              item: provider.dispatched,
                              isPacked: true,
                              isNotPending: true,tapIndex: "2",
                            ),
                          ),
                          ChangeNotifierProvider<
                              SearchFilterProvider<OrderList>>(
                            create: (_) => SearchFilterProvider<OrderList>(),
                            builder: (context, _) => PackedOrderListItemsView(
                              item: provider.delivered,
                              isPacked: true,
                              isNotPending: true,tapIndex: "3",
                            ),
                          ),
                          ChangeNotifierProvider<
                              SearchFilterProvider<OrderList>>(
                            create: (_) => SearchFilterProvider<OrderList>(),
                            builder: (context, _) => PackedOrderListItemsView(
                              item: provider.canceled,
                              isPacked: true,
                              isNotPending: true,tapIndex: "4",
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
