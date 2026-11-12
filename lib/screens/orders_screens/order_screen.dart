import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../controller/model/login_model/login_model.dart';
import '../../controller/model/shipping_orders_model/order_lists_model.dart';
import '../../controller/providers/order_lists_provider.dart';
import '../../controller/providers/search_filter_provider.dart';
import '../../routes/app_router.dart';
import '../../utils/common_screen_widget.dart';
import '../../utils/constants.dart';
import '../../utils/navigation_helper.dart';
import '../../utils/opacity_to_alpha.dart';
import '../../widgets/customers_list_widgets.dart';
import '../../widgets/widgets.dart';
import 'lists/approved_list.dart';
import 'lists/delivered_list.dart';
import 'lists/packed_lists.dart';
import 'lists/rto_list.dart';

class OrderScreen extends StatefulWidget {
  final int tapIndex;
  final UserDetails? userDetails;

  const OrderScreen({
    Key? key,
    required this.tapIndex,
    this.userDetails,
  }) : super(key: key);

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  String _tabNameFromIndex(int index) {
    return shippingTabs.entries
        .firstWhere(
          (e) => e.value == index,
          orElse: () => const MapEntry('approved', 0),
        )
        .key;
  }

  @override
  void initState() {
    super.initState();

    _tabController =
        TabController(length: 6, initialIndex: widget.tapIndex, vsync: this);

    _tabController.addListener(() {
      if (_tabController.indexIsChanging) return;
      NavigationHelper.goReplace(
          context, '/shipping/${_tabNameFromIndex(_tabController.index)}');
    });

    Future.microtask(
        () => context.read<OrderListsProvider>().getShipmentList(1));
  }

  @override
  void didUpdateWidget(covariant OrderScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tapIndex != widget.tapIndex) {
      _tabController.animateTo(widget.tapIndex);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<OrderListsProvider>(
      builder: (context, provider, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 0.h),
            Container(
              color: gWhiteColor,
              child: TabBar(
                tabAlignment: TabAlignment.start,
                controller: _tabController,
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
                  buildTapCount('Approved', provider.pending.length),
                  buildTapCount('Paused', provider.paused.length),
                  buildTapCount('Ready to Dispatch', provider.dispatch.length),
                  buildTapCount('In Transit', provider.inTransit.length),
                  buildTapCount('RTO', provider.rto.length),
                  buildTapCount(
                      'Delivered', provider.ordersAndDeliveredListCount),
                ],
              ),
            ),
            Expanded(
              child: provider.isLoading(ProgramLoadingType.orders)
                  ? Center(child: buildCircularIndicator())
                  : Container(
                      color: gTapColor,
                      child: TabBarView(
                        controller: _tabController,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          // Approved Tab
                          ChangeNotifierProvider<
                              SearchFilterProvider<PendingList>>(
                            create: (_) => SearchFilterProvider<PendingList>(),
                            builder: (context, _) => ApprovedList(
                              pendingList: provider.pending,
                              tapIndex: '0',
                              userDetails: widget.userDetails,
                            ),
                          ),
                          // ChangeNotifierProvider<
                          //     SearchFilterProvider<PendingList>>(
                          //   create: (_) => SearchFilterProvider<PendingList>(),
                          //   builder: (context, _) => PendingTab(
                          //     pendingList: provider.pending,
                          //     tapIndex: '0',
                          //     userDetails: widget.userDetails,
                          //   ),
                          // ),
                          // Paused Tab
                          ChangeNotifierProvider<
                              SearchFilterProvider<PendingList>>(
                            create: (_) => SearchFilterProvider<PendingList>(),
                            builder: (context, _) => ApprovedList(
                              pendingList: provider.paused,
                              userDetails: widget.userDetails,
                              tapIndex: '1',
                            ),
                          ),
                          // ChangeNotifierProvider<
                          //     SearchFilterProvider<PendingList>>(
                          //   create: (_) => SearchFilterProvider<PendingList>(),
                          //   builder: (context, _) => PendingTab(
                          //     pendingList: provider.paused,
                          //     tapIndex: '1',
                          //     userDetails: widget.userDetails,
                          //   ),
                          // ),
                          // Ready to Dispatch Tab
                          ChangeNotifierProvider<
                              SearchFilterProvider<PendingList>>(
                            create: (_) => SearchFilterProvider<PendingList>(),
                            builder: (context, _) => PackedLists(
                              packedList: provider.dispatch,
                              isPacked: true,
                              tapIndex: '2',
                              userDetails: widget.userDetails,
                              isReadyToDispatch: true,
                            ),
                          ),
                          // In Transit Tab
                          ChangeNotifierProvider<
                              SearchFilterProvider<PendingList>>(
                            create: (_) => SearchFilterProvider<PendingList>(),
                            builder: (context, _) => PackedLists(
                              packedList: provider.inTransit,
                              isPacked: true,
                              tapIndex: '3',
                              userDetails: widget.userDetails,
                            ),
                          ),
                          // RTO Tab
                          ChangeNotifierProvider<SearchFilterProvider<dynamic>>(
                            create: (_) => SearchFilterProvider<dynamic>(),
                            builder: (context, _) => RtoList(
                              packedList: provider.rto,
                              isPacked: true,
                              tapIndex: '4',
                              userDetails: widget.userDetails,
                            ),
                          ),
                          // Delivered Tab
                          ChangeNotifierProvider<
                              SearchFilterProvider<Map<String, dynamic>>>(
                            create: (_) =>
                                SearchFilterProvider<Map<String, dynamic>>(),
                            builder: (context, _) => DeliveredListPage(
                              deliveredList:
                                  provider.combinedDeliveredAndOrders,
                              isPacked: true,
                              tapIndex: '5',
                              userDetails: widget.userDetails,
                            ),
                          ),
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
