import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/routes/app_router.dart';
import 'package:provider/provider.dart';

import '../../controller/providers/production_day_provider.dart';
import '../../utils/common_screen_widget.dart';
import '../../utils/constants.dart';
import '../../utils/navigation_helper.dart';
import '../../utils/opacity_to_alpha.dart';
import '../../utils/shipping_member_storage.dart';
import '../../widgets/customers_list_widgets.dart';
import '../../widgets/loading_indicator.dart';
import 'low_stock_raw_material/low_stock_raw_material.dart';
import 'low_stock_screens/low_stock_screen.dart';
import 'production_requirement_screens/production_requirements_screen.dart';
import 'stock_approval_tab/stock_approval_tab.dart';

class ProductionDayScreen extends StatefulWidget {
  final int? tabIndex;
  const ProductionDayScreen({super.key, this.tabIndex});

  @override
  State<ProductionDayScreen> createState() => _ProductionDayScreenState();
}

class _ProductionDayScreenState extends State<ProductionDayScreen>
    with SingleTickerProviderStateMixin {
  TabController? tabController;

  String _tabNameFromIndex(int index) {
    return productionDayTabs.entries
        .firstWhere((e) => e.value == index,
            orElse: () => const MapEntry('low_stock', 0))
        .key;
  }

  bool _initialLoading = true;

  bool get canSeeStockApproval => ShippingMemberStorage.canSeeStockApproval;

  List<_MainTabItem> get _tabs => [
        _MainTabItem('low-stock', 'Low Stock'),
        _MainTabItem('low-stock-raw', 'Low Stock Raw Materials'),
        _MainTabItem('production-req', 'Production Requirements'),
        if (canSeeStockApproval)
          _MainTabItem('stock-approval', 'Stock Approval'),
      ];

  @override
  void initState() {
    super.initState();

    final initialIndex = (widget.tabIndex ?? 0).clamp(0, _tabs.length - 1);

    tabController = TabController(
        initialIndex: initialIndex, length: _tabs.length, vsync: this);

    tabController?.addListener(() {
      if (tabController!.indexIsChanging) return;
      NavigationHelper.goReplace(
        context,
        '/production-day/${_tabNameFromIndex(tabController!.index)}',
      );
    });

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider =
          Provider.of<ProductionDayProvider>(context, listen: false);

      setState(() {
        _initialLoading = true;
      });

      await provider.fetchLowStock(context);
      await provider.fetchRawMaterialLowStock(context);
      await provider.fetchWeightType(context);
      await provider.fetchProd(context);

      if (canSeeStockApproval) {
        await provider.fetchReqItemsByStatus(context);
      }

      setState(() {
        _initialLoading = false;
      });
    });
  }

  @override
  void dispose() {
    tabController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductionDayProvider>();

    return Column(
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
              left: 1.5.w,
              right: 3.w,
              top: 1.h,
              bottom: 1.h,
            ),
            labelStyle: TabBarText().selectedText(),
            unselectedLabelStyle: TabBarText().unSelectedText(),
            indicatorColor: tapIndicatorColor,
            tabs: [
              buildTapCount('Low Stock', provider.lowStockList.length),
              buildTapCount(
                'Low Stock Raw Materials',
                provider.lowRawMaterialList.length,
              ),
              buildTapCount('Production Requirements', provider.totalProdCount),
              if (canSeeStockApproval) buildTapCount('Stock Approval', 0),
            ],
          ),
        ),
        Expanded(
          child: Container(
            color: gTapColor,
            child: _initialLoading
                ? const Center(child: LoadingIndicator())
                : TabBarView(
                    controller: tabController,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      LowStockScreen(),
                      LowStockRawMaterial(),
                      ProductionRequirementsScreen(),
                      if (canSeeStockApproval) StockApprovalTab(),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

class _MainTabItem {
  final String name;
  final String title;

  _MainTabItem(this.name, this.title);
}
