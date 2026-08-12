import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../../controller/model/low_stock_models/get_req_items_model.dart';
import '../../../../controller/providers/production_day_provider.dart';
import '../../../../utils/common_utils.dart';
import '../../../../utils/constants.dart';
import '../../../../utils/responsive_helper.dart';
import '../../../../widgets/no_data.dart';
import '../../../../widgets/common_divider.dart';
import '../../../../widgets/common_search_bar.dart';
import '../../../utils/shipping_member_storage.dart';
import '../../../widgets/action_buttons/common_action_row.dart';
import '../../../widgets/common_card.dart';
import '../../../widgets/loading_indicator.dart';
import 'appoval_card.dart';

class StockApprovalTab extends StatefulWidget {
  const StockApprovalTab({super.key});

  @override
  State<StockApprovalTab> createState() => _StockApprovalTabState();
}

class _StockApprovalTabState extends State<StockApprovalTab>
    with SingleTickerProviderStateMixin {
  final TextEditingController searchCtrl = TextEditingController();

  bool get showOnlyFirstThreeTabs =>
      ShippingMemberStorage.showOnlyFirstThreeTabs;

  late TabController _tabController;
  DateTime? fromDate;
  DateTime? toDate;
  int selectedIndex = 0;

  int get _tabLength {
    if (showOnlyFirstThreeTabs) return 3;
    return 5;
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabLength, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() => selectedIndex = _tabController.index);
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider =
          Provider.of<ProductionDayProvider>(context, listen: false);
      await provider.fetchReqItemsByStatus(context);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveHelper(context).isDesktop;
    final provider = Provider.of<ProductionDayProvider>(context);

    if (provider.isLoading(LoadingType.reqItemsByStatus)) {
      return const LoadingIndicator();
    }

    final tabs = _buildTabs(provider);
    final views = _buildViews(isDesktop, provider);

    return Column(
      children: [
        Container(
          color: gWhiteColor,
          padding: EdgeInsets.symmetric(vertical: 0.6.h),
          child: TabBar(
            controller: _tabController,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            dividerColor: Colors.transparent,
            padding: EdgeInsets.only(right: 2.w),
            indicatorPadding: EdgeInsets.zero,
            labelPadding: const EdgeInsets.symmetric(horizontal: 6),
            indicatorSize: TabBarIndicatorSize.label,
            indicator: BoxDecoration(
              color: gSecondaryColor,
              borderRadius: BorderRadius.circular(7),
            ),
            labelColor: gWhiteColor,
            unselectedLabelColor: gGreyColor,
            labelStyle: TextStyle(
              fontSize: fontSize11,
              fontFamily: fontMedium,
            ),
            unselectedLabelStyle: TextStyle(
              fontSize: fontSize10,
              fontFamily: fontBook,
            ),
            tabs: tabs,
          ),
        ),
        CommonDivider(verticalMargin: 0),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: TabBarView(
              key: ValueKey(selectedIndex),
              controller: _tabController,
              children: views,
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildTabs(ProductionDayProvider provider) {
    final list = <Widget>[
      Tab(
        height: 30,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text("Pending (${provider.pending.length})"),
        ),
      ),
      Tab(
        height: 30,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child:
              Text("Reciever rejected (${provider.receiverRejected.length})"),
        ),
      ),
      Tab(
        height: 30,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child:
              Text("Reciever accepted (${provider.receiverAccepted.length})"),
        ),
      ),
    ];

    if (!showOnlyFirstThreeTabs) {
      list.addAll([
        Tab(
          height: 30,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child:
                Text("Manager recieved (${provider.managerReceived.length})"),
          ),
        ),
        Tab(
          height: 30,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child:
                Text("Manager rejected (${provider.managerRejected.length})"),
          ),
        ),
      ]);
    }

    return list;
  }

  List<Widget> _buildViews(bool isDesktop, ProductionDayProvider provider) {
    final list = <Widget>[
      _buildProductionTab(isDesktop, provider.pending, "pending"),
      _buildProductionTab(
        isDesktop,
        provider.receiverRejected,
        "receiver_rejected",
      ),
      _buildProductionTab(
        isDesktop,
        provider.receiverAccepted,
        "receiver_accepted",
      ),
    ];

    if (!showOnlyFirstThreeTabs) {
      list.addAll([
        _buildProductionTab(
          isDesktop,
          provider.managerReceived,
          "manager_received",
        ),
        _buildProductionTab(
          isDesktop,
          provider.managerRejected,
          "manager_rejected",
        ),
      ]);
    }

    return list;
  }

  Widget _buildProductionTab(
    bool isDesktop,
    Map<String, List<ReqItems>> groupedData,
    String tabStatus,
  ) {
    final filteredData = _applyFilters(groupedData);

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
          child: isDesktop
              ? Row(
                  children: [
                    Expanded(child: _searchAndDate(isDesktop)),
                  ],
                )
              : _searchAndDate(isDesktop),
        ),
        Expanded(
          child: Container(
            color: gTapColor,
            child: filteredData.isEmpty
                ? const NoData()
                : _buildProdCard(
                    groupedData: filteredData,
                    tabStatus: tabStatus,
                  ),
          ),
        ),
      ],
    );
  }

  Widget _searchAndDate(bool isDesktop) {
    return CommonTopActionBar(
      dropdown1: GestureDetector(
        onTap: _pickDate,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: gWhiteColor,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              Icon(Icons.date_range, color: gSecondaryColor, size: 2.5.h),
              if (fromDate != null) ...[
                SizedBox(width: 0.5.w),
                Text(
                  "${fromDate!.year}-${fromDate!.month.toString().padLeft(2, '0')}-${fromDate!.day.toString().padLeft(2, '0')}",
                  style: TextStyle(fontSize: fontSize10),
                ),
                SizedBox(width: 0.5.w),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      fromDate = null;
                      toDate = null;
                    });
                  },
                  child: Icon(Icons.close, size: 2.h, color: gGreyColor),
                ),
              ],
            ],
          ),
        ),
      ),
      searchWidget: CommonSearchBar(
        topPadding: 0,
        controller: searchCtrl,
        onChanged: (_) => setState(() {}),
        onClear: () {
          searchCtrl.clear();
          setState(() {});
        },
      ),
      onSearchClose: () {
        setState(() {
          searchCtrl.clear();
        });
      },
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: fromDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        fromDate = DateTime(picked.year, picked.month, picked.day);
        toDate = fromDate;
      });
    }
  }

  Map<String, List<ReqItems>> _applyFilters(
      Map<String, List<ReqItems>> source) {
    final Map<String, List<ReqItems>> result = {};
    final query = searchCtrl.text.toLowerCase();

    source.forEach((date, reqList) {
      final dateObj = DateTime.parse(date);

      if (fromDate != null && dateObj.isBefore(fromDate!)) return;
      if (toDate != null && dateObj.isAfter(toDate!)) return;

      final filtered = reqList.where((req) {
        if (query.isEmpty) return true;

        return req.items?.any(
              (item) =>
                  item.mealItemName?.toLowerCase().contains(query) ?? false,
            ) ??
            false;
      }).toList();

      if (filtered.isNotEmpty) {
        result[date] = filtered;
      }
    });

    final sortedEntries = result.entries.toList()
      ..sort((a, b) => DateTime.parse(b.key).compareTo(DateTime.parse(a.key)));

    return Map<String, List<ReqItems>>.fromEntries(sortedEntries);
  }

  Widget _buildProdCard({
    required Map<String, List<ReqItems>> groupedData,
    required String tabStatus,
  }) {
    final entries = groupedData.entries.toList();

    return ListView.separated(
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
      itemCount: entries.length,
      separatorBuilder: (_, __) => SizedBox(height: 1.5.h),
      itemBuilder: (context, index) {
        final dateKey = entries[index].key;
        final prods = entries[index].value;

        return CommonCard(
          margin: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                SafeString().formatProdDate(dateKey),
                style: TextStyle(
                  fontSize: fontSize12,
                  fontFamily: fontMedium,
                  color: Colors.blue,
                ),
              ),
              SizedBox(height: 1.h),
              ...prods.expand((prod) {
                final items = prod.items ?? [];
                return items.map((item) {
                  return Padding(
                    padding: EdgeInsets.only(bottom: 1.h),
                    child: ApprovalCard(
                      reqItems: item,
                      reqId: prod.requirementId.toString(),
                      tabStatus: tabStatus,
                    ),
                  );
                });
              }),
            ],
          ),
        );
      },
    );
  }
}
