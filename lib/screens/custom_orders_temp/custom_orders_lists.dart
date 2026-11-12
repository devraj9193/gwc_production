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

  const CustomOrdersLists({Key? key, required this.tapIndex, this.userDetails})
      : super(key: key);

  @override
  State<CustomOrdersLists> createState() => _CustomOrdersListsState();
}

class _CustomOrdersListsState extends State<CustomOrdersLists>
    with SingleTickerProviderStateMixin {
  static const int _tabCount = 12;

  late final TabController tabController;
  int? _lastNavigatedIndex;

  @override
  void initState() {
    super.initState();

    final initialIndex = widget.tapIndex.clamp(0, _tabCount - 1);

    tabController = TabController(
        length: _tabCount, initialIndex: initialIndex, vsync: this);

    _lastNavigatedIndex = initialIndex;
    tabController.addListener(_onTabChange);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final provider = context.read<CustomOrderTempProviders>();
      provider.fetchOrdersList();
      provider.fetchUnApproved();
    });
  }

  void _onTabChange() {
    if (tabController.indexIsChanging) return;

    final index = tabController.index;

    if (_lastNavigatedIndex == index) return;
    _lastNavigatedIndex = index;

    final tabName = _tabNameFromIndex(index);

    NavigationHelper.goReplace(context, '/custom/$tabName');
  }

  String _tabNameFromIndex(int index) {
    return customTabs.entries
        .firstWhere((entry) => entry.value == index,
            orElse: () => const MapEntry('orders', 0))
        .key;
  }

  @override
  void didUpdateWidget(covariant CustomOrdersLists oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.tapIndex != widget.tapIndex) {
      final newIndex = widget.tapIndex.clamp(0, _tabCount - 1);

      _lastNavigatedIndex = newIndex;

      if (tabController.index != newIndex) {
        tabController.animateTo(newIndex);
      }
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

    for (final item in list) {
      final id = item.id?.toString().trim() ?? '';

      if (id.isNotEmpty && id != 'null') {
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
                  buildTapCount('Orders', safeCount(provider.pending)),
                  buildTapCount('Manually Assigned',
                      safeCount(provider.manuallyAssigned)),
                  buildTapCount('Partner Assigned', safeCount(provider.packed)),
                  buildTapCount('Dispatched', safeCount(provider.dispatched)),
                  buildTapCount('RTO', safeCount(provider.rto)),
                  buildTapCount('Delivered', safeCount(provider.delivered)),
                  buildTapCount('UnDelivered', safeCount(provider.unDelivered)),
                  buildTapCount('UnApproved', provider.unApproved.length),
                  buildTapCount(
                      'Incorrect users', safeCount(provider.incorrectUsers)),
                  buildTapCount(
                      'Incorrect Packed', safeCount(provider.incorrectPacked)),
                  buildTapCount(
                      "Resend Order", safeCount(provider.resendOrder)),
                  buildTapCount('Order Search', provider.customData.length),
                ],
              ),
            ),
            Expanded(
              child: provider.isLoading(LoadingType.getShippingOrder) ||
                      provider.isLoading(LoadingType.getUnApprovedOrder)
                  ? Center(child: buildCircularIndicator())
                  : Container(
                      color: gTapColor,
                      child: ChangeNotifierProvider<
                          SearchFilterProvider<CustomOrdersTempList>>(
                        create: (_) =>
                            SearchFilterProvider<CustomOrdersTempList>(),
                        child: TabBarView(
                          controller: tabController,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            _buildTabView(provider.pending,
                                isPending: true, tabIndex: 0),
                            _buildTabView(provider.manuallyAssigned,
                                isPartnerAssigned: true,
                                isManuallyAssigned: true,
                                tabIndex: 1),
                            _buildTabView(provider.packed,
                                isPartnerAssigned: true, tabIndex: 2),
                            _buildTabView(provider.dispatched, tabIndex: 3),
                            _buildTabView(provider.rto,
                                tabIndex: 4, isRto: true),
                            _buildTabView(provider.delivered, tabIndex: 5),
                            _buildTabView(provider.unDelivered, tabIndex: 6),
                            _buildTabView(provider.unApproved, tabIndex: 7),
                            _buildTabView(provider.incorrectUsers,
                                isPending: true,
                                isIncorrectUsers: true,
                                tabIndex: 8),
                            _buildTabView(provider.incorrectPacked,
                                isPending: true,
                                isIncorrectUsers: true,
                                tabIndex: 9),
                            _buildTabView(provider.resendOrder,
                                isPending: true,
                                isIncorrectUsers: true,
                                tabIndex: 10),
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

  Widget _buildTabView(List<CustomOrdersTempList> items,
      {bool isPending = false,
      bool isPartnerAssigned = false,
      bool isManuallyAssigned = false,
      bool isRto = false,
      bool isIncorrectUsers = false,
      required int tabIndex}) {
    if (isPending) {
      return PendingListView(
          item: items,
          userDetails: widget.userDetails,
          isIncorrectUsers: isIncorrectUsers,
          tabIndex: tabIndex.toString());
    }

    if (isPartnerAssigned) {
      return PartnerAssignedTab(
          item: items,
          userDetails: widget.userDetails,
          tapIndex: tabIndex.toString(),
          isPartnerAssigned: true,
          tabIndex: tabIndex.toString(),
          isManuallyAssigned: isManuallyAssigned);
    }

    return PackedListView(
        item: items,
        userDetails: widget.userDetails,
        tapIndex: tabIndex.toString(),
        isPartnerAssigned: false,
        isRto: isRto,
        tabIndex: tabIndex.toString());
  }
}
