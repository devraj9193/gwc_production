import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';
import '../../controller/model/shipping_orders_model/packed_list_model.dart';
import '../../controller/model/shipping_orders_model/pending_list_model.dart';
import '../../controller/providers/search_filter_provider.dart';
import '../../controller/providers/shipping_orders_provider.dart';
import '../../utils/common_screen_widget.dart';
import '../../utils/constants.dart';
import '../../widgets/customers_list_widgets.dart';
import '../../widgets/widgets.dart';
import 'lists/approved_list.dart';
import 'lists/delivered_list.dart';
import 'lists/packed_lists.dart';
import 'lists/rto_list.dart';

class ShippingStatus extends StatefulWidget {
  final int tapIndex;

  const ShippingStatus({Key? key, required this.tapIndex}) : super(key: key);

  @override
  State<ShippingStatus> createState() => _ShippingStatusState();
}

class _ShippingStatusState extends State<ShippingStatus>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController =
        TabController(length: 6, initialIndex: widget.tapIndex, vsync: this);
    Future.microtask(() {
      Provider.of<ShippingOrdersProvider>(context, listen: false)
          .getShipmentList();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return  Consumer<ShippingOrdersProvider>(
      builder: (context, provider, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 1.h),
            TabBar(
              tabAlignment: TabAlignment.start,
              controller: _tabController,
              labelColor: tapSelectedColor,
              unselectedLabelColor: newLightGreyColor,
              padding: EdgeInsets.symmetric(horizontal: 4.w),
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
                buildTapCount('Approved', provider.pendingListCount),
                buildTapCount('Paused', provider.pausedListCount),
                buildTapCount(
                    'Ready to Dispatch', provider.packedListCount),
                buildTapCount(
                    'In Transit', provider.dispatchedListCount),
                buildTapCount('RTO', provider.rtoListCount),
                buildTapCount(
                    'Delivered', provider.ordersAndDeliveredListCount),
              ],
            ),
            Expanded(
              child: provider.isListLoading
                  ? Center(child: buildCircularIndicator())
                  : TabBarView(
                controller: _tabController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  // Approved Tab
                  ChangeNotifierProvider<SearchFilterProvider<Pending>>(
                    create: (_) => SearchFilterProvider<Pending>(),
                    builder: (context, _) => ApprovedList(
                      pendingList: provider.pending,
                      tapIndex: '0',
                    ),
                  ),
                  // Paused Tab
                  ChangeNotifierProvider<SearchFilterProvider<Pending>>(
                    create: (_) => SearchFilterProvider<Pending>(),
                    builder: (context, _) => ApprovedList(
                      pendingList: provider.paused,
                      tapIndex: '1',
                    ),
                  ),
                  // Ready to Dispatch Tab
                  ChangeNotifierProvider<SearchFilterProvider<Packed>>(
                    create: (_) => SearchFilterProvider<Packed>(),
                    builder: (context, _) => PackedLists(
                      packedList: provider.dispatch,
                      isPacked: true,
                      tapIndex: '2',
                    ),
                  ),
                  // In Transit Tab
                  ChangeNotifierProvider<SearchFilterProvider<Packed>>(
                    create: (_) => SearchFilterProvider<Packed>(),
                    builder: (context, _) => PackedLists(
                      packedList: provider.inTransit,
                      isPacked: true,
                      tapIndex: '3',
                    ),
                  ),
                  // RTO Tab
                  ChangeNotifierProvider<SearchFilterProvider<dynamic>>(
                    create: (_) => SearchFilterProvider<dynamic>(),
                    builder: (context, _) => RtoList(
                      packedList: provider.rto,
                      isPacked: true,
                      tapIndex: "4",
                    ),
                  ),
                  // Delivered Tab
                  ChangeNotifierProvider<SearchFilterProvider<Map<String, dynamic>>>(
                    create: (_) => SearchFilterProvider<Map<String, dynamic>>(),
                    builder: (context, _) => DeliveredListPage(
                      deliveredList:
                      provider.combinedDeliveredAndOrders,
                      isPacked: true, tapIndex: "5",
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
