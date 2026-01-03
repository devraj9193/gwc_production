import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/screens/custom_orders_temp/widgets/packed_list_view.dart';
import 'package:gwc_shipping_web/screens/custom_orders_temp/widgets/pending_list_view.dart';
import 'package:provider/provider.dart';

import '../../controller/model/login_model/login_model.dart';
import '../../controller/providers/custom_order_temp_providers.dart';
import '../../controller/providers/search_filter_provider.dart';
import '../../controller/model/custom_orders_temp_models/get_custom_orders_temp_model.dart';
import '../../routes/app_router.dart';
import '../../utils/common_screen_widget.dart';
import '../../utils/constants.dart';
import '../../utils/navigation_helper.dart';
import '../../utils/opacity_to_alpha.dart';
import '../../widgets/customers_list_widgets.dart';
import '../../widgets/widgets.dart';

class CustomOrdersLists extends StatefulWidget {
  final int tapIndex;
  final UserDetails? userDetails;

  const CustomOrdersLists({Key? key, required this.tapIndex, this.userDetails})
      : super(key: key);

  @override
  State<CustomOrdersLists> createState() => _CustomOrdersListsState();
}

class _CustomOrdersListsState extends State<CustomOrdersLists>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  @override
  void initState() {
    super.initState();

    tabController =
        TabController(length: 5, initialIndex: widget.tapIndex, vsync: this);

    String tabNameFromIndex(int index) {
      return customTabs.entries
          .firstWhere(
            (e) => e.value == index,
            orElse: () => const MapEntry('orders', 0),
          )
          .key;
    }

    tabController.addListener(() {
      if (tabController.indexIsChanging) return;
      NavigationHelper.goReplace(
          context, '/custom/${tabNameFromIndex(tabController.index)}');
    });

    Future.microtask(
        () => context.read<CustomOrderTempProviders>().fetchOrdersList());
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
    tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CustomOrderTempProviders>(
      builder: (context, provider, _) {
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
                buildTapCount('Orders', provider.pending.length),
                buildTapCount('Partner Assigned', provider.packed.length),
                buildTapCount('Dispatched', provider.dispatched.length),
                buildTapCount('Delivered', provider.delivered.length),
                buildTapCount('Canceled', provider.canceled.length),
              ],
            ),
            Expanded(
              child: provider.isShippingLoading
                  ? Center(child: buildCircularIndicator())
                  : Container(
                      color: gTapColor,
                      child: TabBarView(
                        controller: tabController,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          _buildTabView(provider.pending, isPending: true),
                          _buildTabView(provider.packed),
                          _buildTabView(provider.dispatched),
                          _buildTabView(provider.delivered),
                          _buildTabView(provider.canceled),
                        ],
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }

  /// 🔁 Builds each tab with a search filter provider
  Widget _buildTabView(
    List<CustomOrdersTempList> items, {
    bool isPending = false,
  }) {
    return ChangeNotifierProvider<SearchFilterProvider<CustomOrdersTempList>>(
      create: (_) => SearchFilterProvider<CustomOrdersTempList>(),
      builder: (_, __) => isPending
          ? PendingListView(
              item: items,
              userDetails: widget.userDetails,
            )
          : PackedListView(
              item: items,
              userDetails: widget.userDetails,
              tapIndex: tabController.index.toString(),
            ),
    );
  }
}

// class _CustomOrdersListsState extends State<CustomOrdersLists>
//     with TickerProviderStateMixin {
//   late TabController tabController;
//
//   @override
//   void initState() {
//     super.initState();
//     tabController = TabController(length: 5, vsync: this);
//     Future.microtask(() =>
//         Provider.of<CustomOrderTempProviders>(context, listen: false)
//             .fetchOrdersList());
//   }
//
//   @override
//   void dispose() {
//     tabController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return SafeArea(
//       child: Scaffold(
//         backgroundColor: gWhiteColor,
//         body: Padding(
//           padding: EdgeInsets.only(
//             left: 2.w,
//             right: 2.w,
//             top: 1.h,
//           ),
//           child: Consumer<CustomOrderTempProviders>(
//               builder: (context, provider, _) {
//             return Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 TabBar(
//                   tabAlignment: TabAlignment.start,
//                   controller: tabController,
//                   labelColor: tapSelectedColor,
//                   unselectedLabelColor: gTextColor.withOpacity(0.5),
//                   isScrollable: true,
//                   labelPadding:
//                       EdgeInsets.only(right: 10.w, top: 1.h, bottom: 1.h),
//                   labelStyle: TabBarText().selectedText(),
//                   unselectedLabelStyle: TabBarText().unSelectedText(),
//                   indicatorColor: tapIndicatorColor,
//                   tabs: [
//                     buildTapCount('Pending', provider.pendingListCount),
//                     buildTapCount('Packed', provider.packedListCount),
//                     buildTapCount('Dispatched', provider.dispatchedListCount),
//                     buildTapCount('Delivered', provider.deliveredListCount),
//                     buildTapCount('Canceled', provider.canceledListCount),
//                   ],
//                 ),
//                 Container(
//                   height: 1,
//                   margin: EdgeInsets.only(left: 0.w, bottom: 1.h),
//                   color: gGreyColor.withOpacity(0.3),
//                   width: double.maxFinite,
//                 ),
//                 Expanded(
//                   child: (provider.isShippingLoading)
//                       ? Center(
//                           child: buildCircularIndicator(),
//                         )
//                       : TabBarView(
//                           controller: tabController,
//                           children: [
//                             ChangeNotifierProvider<
//                                 SearchFilterProvider<CustomOrdersTempList>>(
//                               create: (_) =>
//                                   SearchFilterProvider<CustomOrdersTempList>(),
//                               builder: (_, __) =>
//                                   PendingListView(item: provider.pending),
//                             ),
//                             ChangeNotifierProvider<
//                                 SearchFilterProvider<CustomOrdersTempList>>(
//                               create: (_) =>
//                                   SearchFilterProvider<CustomOrdersTempList>(),
//                               builder: (_, __) =>
//                                   PackedListView(item: provider.packed),
//                             ),
//                             ChangeNotifierProvider<
//                                 SearchFilterProvider<CustomOrdersTempList>>(
//                               create: (_) =>
//                                   SearchFilterProvider<CustomOrdersTempList>(),
//                               builder: (context, _) =>
//                                   PackedListView(item: provider.dispatched),
//                             ),
//                             ChangeNotifierProvider<
//                                 SearchFilterProvider<CustomOrdersTempList>>(
//                               create: (_) =>
//                                   SearchFilterProvider<CustomOrdersTempList>(),
//                               builder: (context, _) =>
//                                   PackedListView(item: provider.delivered),
//                             ),
//                             ChangeNotifierProvider<
//                                 SearchFilterProvider<CustomOrdersTempList>>(
//                               create: (_) =>
//                                   SearchFilterProvider<CustomOrdersTempList>(),
//                               builder: (context, _) =>
//                                   PackedListView(item: provider.canceled),
//                             ),
//                           ],
//                         ),
//                 ),
//               ],
//             );
//           }),
//         ),
//       ),
//     );
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:flutter_sizer/flutter_sizer.dart';
// import 'package:gwc_shipping_web/screens/custom_orders_temp/widgets/packed_list_view.dart';
// import 'package:gwc_shipping_web/screens/custom_orders_temp/widgets/pending_list_view.dart';
// import 'package:provider/provider.dart';
// import '../../controller/providers/custom_order_temp_providers.dart';
// import '../../controller/providers/search_filter_provider.dart';
// import '../../model/custom_orders_temp_models/get_custom_orders_temp_model.dart';
// import '../../utils/common_screen_widget.dart';
// import '../../utils/constants.dart';
// import '../../widgets/customers_list_widgets.dart';
// import '../../widgets/widgets.dart';
//
// class CustomOrdersLists extends StatefulWidget {
//   final int tapIndex;
//
//   const CustomOrdersLists({Key? key, required this.tapIndex}) : super(key: key);
//
//   @override
//   State<CustomOrdersLists> createState() => _CustomOrdersListsState();
// }
//
// class _CustomOrdersListsState extends State<CustomOrdersLists>
//     with SingleTickerProviderStateMixin {
//   TabController? tabController;
//
//   @override
//   void initState() {
//     super.initState();
//     tabController = TabController(
//       initialIndex: widget.tapIndex,
//       length: 2,
//       vsync: this,
//     );
//     Future.microtask(() {
//       Provider.of<CustomOrderTempProviders>(context, listen: false)
//           .fetchOrdersList();
//     });
//   }
//
//   @override
//   void dispose() {
//     tabController?.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return SafeArea(
//       child: Scaffold(
//         backgroundColor: gWhiteColor,
//         body: Padding(
//           padding: EdgeInsets.only(
//             left: 4.w,
//             right: 4.w,
//             top: 1.h,
//           ),
//           child: Consumer<CustomOrderTempProviders>(
//               builder: (context, provider, _) {
//                 return Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     TabBar(
//                       tabAlignment: TabAlignment.start,
//                       controller: tabController,
//                       labelColor: tapSelectedColor,
//                       unselectedLabelColor: gTextColor.withOpacity(0.5),
//                       isScrollable: true,
//                       labelPadding:
//                       EdgeInsets.only(right: 10.w, top: 1.h, bottom: 1.h),
//                       labelStyle: TabBarText().selectedText(),
//                       unselectedLabelStyle: TabBarText().unSelectedText(),
//                       indicatorColor: tapIndicatorColor,
//                       tabs: [
//                         buildTapCount('Pending', provider.pendingListCount),
//                         buildTapCount('Packed', provider.packedListCount),
//                       ],
//                     ),
//                     Container(
//                       height: 1,
//                       margin: EdgeInsets.only(left: 0.w, bottom: 1.h),
//                       color: gGreyColor.withOpacity(0.3),
//                       width: double.maxFinite,
//                     ),
//                     Expanded(
//                       child: (provider.isShippingLoading)
//                           ? Center(
//                         child: buildCircularIndicator(),
//                       )
//                           : TabBarView(
//                         controller: tabController,
//                         children: [
//                           PendingListView(item: provider.pending),
//                           PendingListView(item: provider.pending),
//                           // ChangeNotifierProvider<
//                           //     SearchFilterProvider<CustomOrdersTempList>>(
//                           //   create: (_) =>
//                           //       SearchFilterProvider<CustomOrdersTempList>(),
//                           //   builder: (_, __) =>
//                           //       PendingListView(item: provider.pending),
//                           // ),
//                           // ChangeNotifierProvider<
//                           //     SearchFilterProvider<CustomOrdersTempList>>(
//                           //   create: (_) =>
//                           //       SearchFilterProvider<CustomOrdersTempList>(),
//                           //   builder: (_, __) =>
//                           //       PackedListView(item: provider.packed),
//                           // ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 );
//               }),
//         ),
//       ),
//     );
//   }
// }
