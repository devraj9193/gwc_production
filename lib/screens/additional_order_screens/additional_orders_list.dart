import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/screens/additional_order_screens/widgets/list_items_view.dart';
import 'package:gwc_shipping_web/screens/additional_order_screens/widgets/packed_list_itemsView.dart';
import 'package:provider/provider.dart';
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

    tabController = TabController(
      length: 5,
      initialIndex: widget.tapIndex, // ✅ IMPORTANT
      vsync: this,
    );

    String tabNameFromIndex(int index) {
      return additionalTabs.entries
          .firstWhere(
            (e) => e.value == index,
        orElse: () => const MapEntry('pending', 0),
      )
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
      tabController.index = widget.tapIndex; // ✅ FORCE SYNC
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
          TabBar(
            tabAlignment: TabAlignment.start,
            controller: tabController,
            labelColor: tapSelectedColor,
            unselectedLabelColor:
                gTextColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
            isScrollable: true,
            labelPadding: EdgeInsets.only(
                left: 2.w, right: 3.w, top: 1.5.h, bottom: 1.5.h),
            // indicatorPadding: EdgeInsets.only(right: 25.w),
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
                : Container(
                    color: gTapColor,
                    child: TabBarView(
                      controller: tabController,
                      children: [
                        ChangeNotifierProvider<
                            SearchFilterProvider<AdditionalOrders>>(
                          create: (_) =>
                              SearchFilterProvider<AdditionalOrders>(),
                          builder: (context, _) => ListItemsView(
                            item: provider.pending,
                            tapIndex: "0",
                          ),
                        ),
                        ChangeNotifierProvider<
                            SearchFilterProvider<AdditionalOrders>>(
                          create: (_) =>
                              SearchFilterProvider<AdditionalOrders>(),
                          builder: (context, _) => PackedListItemsView(
                            item: provider.packed,
                            isPacked: true,
                            isNotPending: true,
                            tapIndex: "1",
                          ),
                        ),
                        ChangeNotifierProvider<
                            SearchFilterProvider<AdditionalOrders>>(
                          create: (_) =>
                              SearchFilterProvider<AdditionalOrders>(),
                          builder: (context, _) => PackedListItemsView(
                            item: provider.dispatched,
                            isPacked: true,
                            isNotPending: true,
                            tapIndex: "2",
                          ),
                        ),
                        ChangeNotifierProvider<
                            SearchFilterProvider<AdditionalOrders>>(
                          create: (_) =>
                              SearchFilterProvider<AdditionalOrders>(),
                          builder: (context, _) => PackedListItemsView(
                            item: provider.delivered,
                            isPacked: true,
                            isNotPending: true,
                            tapIndex: "3",
                          ),
                        ),
                        ChangeNotifierProvider<
                            SearchFilterProvider<AdditionalOrders>>(
                          create: (_) =>
                              SearchFilterProvider<AdditionalOrders>(),
                          builder: (context, _) => PackedListItemsView(
                            item: provider.canceled,
                            isPacked: true,
                            isNotPending: true,
                            tapIndex: "4",
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      );
    });
  }
}
