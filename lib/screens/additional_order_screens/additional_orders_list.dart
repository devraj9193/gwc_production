import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/screens/additional_order_screens/widgets/list_items_view.dart';
import 'package:gwc_shipping_web/screens/additional_order_screens/widgets/packed_list_itemsView.dart';
import 'package:provider/provider.dart';
import '../../controller/providers/additional_orders_provider.dart';
import '../../controller/providers/search_filter_provider.dart';
import '../../controller/model/additional_order_models/get_additional_order_model.dart';
import '../../utils/common_screen_widget.dart';
import '../../utils/constants.dart';
import '../../widgets/customers_list_widgets.dart';
import '../../widgets/widgets.dart';

class AdditionalOrdersList extends StatefulWidget {
  final int tapIndex;
  const AdditionalOrdersList({Key? key, required this.tapIndex})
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
        TabController(length: 5, initialIndex: widget.tapIndex, vsync: this);
    Future.microtask(() {
      Provider.of<AdditionalOrdersProvider>(context, listen: false)
          .getShipmentList();
    });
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
              // buildTapCount('Orders Complete', provider.ordersCompleteListCount),
              buildTapCount('Delivered', provider.deliveredListCount),
              buildTapCount('Canceled', provider.canceledListCount),
            ],
          ),
          Expanded(
            child: (provider.isLoading)
                ? Center(child: buildCircularIndicator())
                : TabBarView(
                    controller: tabController,
                    children: [
                      ChangeNotifierProvider<
                          SearchFilterProvider<AdditionalOrders>>(
                        create: (_) => SearchFilterProvider<AdditionalOrders>(),
                        builder: (context, _) =>
                            ListItemsView(item: provider.pending),
                      ),
                      ChangeNotifierProvider<
                          SearchFilterProvider<AdditionalOrders>>(
                        create: (_) => SearchFilterProvider<AdditionalOrders>(),
                        builder: (context, _) => PackedListItemsView(
                          item: provider.packed,
                          isPacked: true,
                          isNotPending: true,
                        ),
                      ),
                      ChangeNotifierProvider<
                          SearchFilterProvider<AdditionalOrders>>(
                        create: (_) => SearchFilterProvider<AdditionalOrders>(),
                        builder: (context, _) => PackedListItemsView(
                          item: provider.dispatched,
                          isPacked: true,
                          isNotPending: true,
                        ),
                      ),
                      ChangeNotifierProvider<
                          SearchFilterProvider<AdditionalOrders>>(
                        create: (_) => SearchFilterProvider<AdditionalOrders>(),
                        builder: (context, _) => PackedListItemsView(
                          item: provider.delivered,
                          isPacked: true,
                          isNotPending: true,
                        ),
                      ),
                      ChangeNotifierProvider<
                          SearchFilterProvider<AdditionalOrders>>(
                        create: (_) => SearchFilterProvider<AdditionalOrders>(),
                        builder: (context, _) => PackedListItemsView(
                          item: provider.canceled,
                          isPacked: true,
                          isNotPending: true,
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      );
    });
  }
}
