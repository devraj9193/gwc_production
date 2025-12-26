import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/screens/custom_additional_orders/widgets/custom_list_items_view.dart';
import 'package:gwc_shipping_web/screens/custom_additional_orders/widgets/custom_packed_list_itemsView.dart';
import 'package:provider/provider.dart';
import '../../controller/providers/custom_additional_order_provider.dart';
import '../../controller/providers/search_filter_provider.dart';
import '../../controller/model/custom_order_model/get_custom_order_model.dart';
import '../../utils/common_screen_widget.dart';
import '../../utils/constants.dart';
import '../../widgets/customers_list_widgets.dart';
import '../../widgets/widgets.dart';

class CustomAdditionalOrdersList extends StatefulWidget {
  final int tapIndex;
  const CustomAdditionalOrdersList({Key? key, required this.tapIndex})
      : super(key: key);

  @override
  State<CustomAdditionalOrdersList> createState() =>
      _CustomAdditionalOrdersListState();
}

class _CustomAdditionalOrdersListState extends State<CustomAdditionalOrdersList>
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
      Provider.of<CustomAdditionalOrdersProvider>(context, listen: false)
          .getShipmentList();
    });
  }

  @override
  void dispose() async {
    super.dispose();
    tabController?.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: gWhiteColor,
        body: Consumer<CustomAdditionalOrdersProvider>(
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
                      // buildTapCount('Orders Complete', ordersCompleteListCount),
                      buildTapCount('Delivered', provider.deliveredListCount),
                      buildTapCount('Canceled', provider.canceledListCount),
                    ],
                  ),
                  Container(
                    height: 1,
                    margin: EdgeInsets.only(left: 0.w, bottom: 1.h),
                    color: gGreyColor.withOpacity(0.3),
                    width: double.maxFinite,
                  ),
                  Expanded(
                    child: (provider.isLoading)
                        ? Center(child: buildCircularIndicator())
                        : TabBarView(
                      controller: tabController,
                      children: [
                        ChangeNotifierProvider<
                            SearchFilterProvider<CustomOrder>>(
                          create: (_) =>
                              SearchFilterProvider<CustomOrder>(),
                          builder: (context, _) =>
                              CustomListItemsView(item: provider.pending),
                        ),
                        ChangeNotifierProvider<
                            SearchFilterProvider<CustomOrder>>(
                          create: (_) =>
                              SearchFilterProvider<CustomOrder>(),
                          builder: (context, _) =>
                              CustomPackedListItemsView(
                                item: provider.packed,
                                isPacked: true,
                                isNotPending: true,
                              ),
                        ),
                        ChangeNotifierProvider<
                            SearchFilterProvider<CustomOrder>>(
                          create: (_) =>
                              SearchFilterProvider<CustomOrder>(),
                          builder: (context, _) =>
                              CustomPackedListItemsView(
                                item: provider.dispatched,
                                isPacked: true,
                                isNotPending: true,
                              ),
                        ),ChangeNotifierProvider<
                            SearchFilterProvider<CustomOrder>>(
                          create: (_) =>
                              SearchFilterProvider<CustomOrder>(),
                          builder: (context, _) =>
                              CustomPackedListItemsView(
                                item: provider.delivered,
                                isPacked: true,
                                isNotPending: true,
                              ),
                        ),ChangeNotifierProvider<
                            SearchFilterProvider<CustomOrder>>(
                          create: (_) =>
                              SearchFilterProvider<CustomOrder>(),
                          builder: (context, _) =>
                              CustomPackedListItemsView(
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
            }),
      ),
    );
  }
}
