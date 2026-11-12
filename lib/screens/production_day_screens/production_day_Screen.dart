import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../controller/providers/production_day_provider.dart';
import '../../utils/common_screen_widget.dart';
import '../../utils/constants.dart';
import '../../utils/navigation_helper.dart';
import '../../utils/opacity_to_alpha.dart';
import '../../utils/shipping_member_storage.dart';
import '../../widgets/customers_list_widgets.dart';
import '../../widgets/loading_indicator.dart';
import 'low_stock_screens/low_stock_screen.dart';
import 'production_requirement_screens/production_requirements_screen.dart';
import 'raw_material_stock/raw_material_stock_tab.dart';
import 'stock_approval_tab/stock_approval_tab.dart';

class ProductionDayScreen extends StatefulWidget {
  final int? tabIndex;

  const ProductionDayScreen({
    super.key,
    this.tabIndex,
  });

  @override
  State<ProductionDayScreen> createState() => _ProductionDayScreenState();
}

class _ProductionDayScreenState extends State<ProductionDayScreen>
    with SingleTickerProviderStateMixin {
  TabController? tabController;

  bool _initialLoading = true;

  bool get canSeeStockApproval => ShippingMemberStorage.canSeeStockApproval;

  List<_MainTabItem> get _tabs {
    // Ajay user: show only Stock Approval
    if (ShippingMemberStorage.isAjayUser) {
      return [
        const _MainTabItem('stock_approval', 'Stock Approval'),
      ];
    }

    return [
      const _MainTabItem('low_Stock', 'Low Stock'),
      const _MainTabItem(
        'production_requirements',
        'Production Requirements',
      ),
      const _MainTabItem('raw_material_stock', 'Raw Material Stock'),
      if (canSeeStockApproval)
        const _MainTabItem('stock_approval', 'Stock Approval'),
    ];
  }

  @override
  void initState() {
    super.initState();

    final tabs = _tabs;

    final initialIndex = (widget.tabIndex ?? 0).clamp(0, tabs.length - 1);

    tabController = TabController(
        length: tabs.length, initialIndex: initialIndex, vsync: this);

    tabController!.addListener(_onTabChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _onTabChanged() {
    if (tabController!.indexIsChanging) return;

    final index = tabController!.index;

    if (index >= _tabs.length) return;

    NavigationHelper.goReplace(
      context,
      '/production-day/${_tabs[index].name}',
    );
  }

  Future<void> _loadData() async {
    final provider = Provider.of<ProductionDayProvider>(context, listen: false);

    if (mounted) {
      setState(() {
        _initialLoading = true;
      });
    }

    // Other users
    await provider.fetchLowStock(context);
    await provider.fetchRawMaterialLowStock(context);
    await provider.fetchWeightType(context);
    await provider.fetchProd(context);
    await provider.getAllRawMaterialStock(context);

    if (canSeeStockApproval) {
      await provider.fetchReqItemsByStatus(context);
    }

    if (mounted) {
      setState(() {
        _initialLoading = false;
      });
    }
  }

  @override
  void dispose() {
    tabController?.removeListener(_onTabChanged);
    tabController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductionDayProvider>();
    final tabs = _tabs;

    return Column(
      children: [
        Container(
            color: gWhiteColor,
            child: TabBar(
              controller: tabController,
              tabAlignment: TabAlignment.start,
              isScrollable: true,
              labelColor: tapSelectedColor,
              unselectedLabelColor:
                  gTextColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
              labelPadding: EdgeInsets.only(
                  left: 1.5.w, right: 3.w, top: 1.h, bottom: 1.h),
              labelStyle: TabBarText(context).selectedText(),
              unselectedLabelStyle: TabBarText(context).unSelectedText(),
              indicatorColor: tapIndicatorColor,

              // 👇 Add <Widget>
              tabs: tabs.map<Widget>((tab) {
                switch (tab.name) {
                  case 'low_Stock':
                    return buildTapCount(
                        'Low Stock', provider.lowStockList.length);
                  //
                  // case 'low_stock_raw_materials':
                  //   return buildTapCount('Low Stock Raw Materials',
                  //       provider.lowRawMaterialList.length);

                  case 'production_requirements':
                    return buildTapCount(
                        'Production Requirements', provider.totalProdCount);

                  case 'raw_material_stock':
                    return buildTapCount(
                        'Raw Material Stock', provider.getAllRawMaterials.length);

                  case 'stock_approval':
                    return buildTapCount('Stock Approval', 0);

                  default:
                    return const SizedBox();
                }
              }).toList(),
            )),
        Expanded(
          child: Container(
            color: gTapColor,
            child: _initialLoading
                ? const Center(child: LoadingIndicator())
                : TabBarView(
                    controller: tabController,
                    children: tabs.map((tab) {
                      switch (tab.name) {
                        case 'low_Stock':
                          return const LowStockScreen();
                        //
                        // case 'low_stock_raw_materials':
                        //   return const LowStockRawMaterial();

                        case 'production_requirements':
                          return const ProductionRequirementsScreen();

                        case 'raw_material_stock':
                          return const RawMaterialStockTab();

                        case 'stock_approval':
                          return const StockApprovalTab();

                        default:
                          return const SizedBox();
                      }
                    }).toList(),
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

  const _MainTabItem(this.name, this.title);
}
