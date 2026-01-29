import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/controller/providers/repeat_analysis_provider.dart';
import 'package:gwc_shipping_web/widgets/common_divider.dart';
import 'package:provider/provider.dart';

import '../../controller/model/custom_orders_temp_models/RepeatUserModel.dart';
import '../../controller/model/login_model/login_model.dart';
import '../../controller/model/repeat_analysis_model/repeat_analysis_model.dart';
import '../../controller/providers/search_filter_provider.dart';
import '../../utils/common_screen_widget.dart';
import '../../utils/constants.dart';
import '../../utils/navigation_helper.dart';
import '../../utils/opacity_to_alpha.dart';
import '../../widgets/customers_list_widgets.dart';
import '../../widgets/widgets.dart';
import 'widget/pie_chart_widget.dart';
import 'widget/product_list_view.dart';
import 'widget/repeat_user_list_view.dart';

class RepeatAnalysisScreen extends StatefulWidget {
  final UserDetails? userDetails;
  final String? selectedProduct;

  const RepeatAnalysisScreen({
    super.key,
    this.userDetails,
    this.selectedProduct,
  });

  @override
  State<RepeatAnalysisScreen> createState() => _RepeatAnalysisScreenState();
}

class _RepeatAnalysisScreenState extends State<RepeatAnalysisScreen>
    with SingleTickerProviderStateMixin {
  TabController? _tabController;
  int _lastLength = 0;

  @override
  void initState() {
    super.initState();

    /// 🔥 API CALL
    Future.microtask(() {
      final provider = context.read<RepeatAnalysisProvider>();
      provider.fetchProductsList();
      provider.fetchRepeatUSerList();
    });
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  String _slugify(String text) {
    return text
        .toLowerCase()
        .trim()
        .replaceAll(RegExp(r'\s+'), '-')
        .replaceAll(RegExp(r'[^a-z0-9\-]'), '');
  }

  void _initTabController(int length) {
    if (_tabController != null && _lastLength == length) return;

    _tabController?.dispose();

    _tabController = TabController(
      length: length,
      vsync: this,
    );

    _lastLength = length;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<RepeatAnalysisProvider>(
      builder: (context, provider, _) {
        if (provider.isRepeatUserLoading) {
          return Center(child: buildCircularIndicator());
        }

        if (provider.products.isEmpty) {
          return const Center(child: SelectableText("No Products Found"));
        }

        /// +1 for "All" tab
        _initTabController(provider.products.length + 1);

        return Column(
          children: [
            /// 🥧 PIE CHART
            Card(
              color: gWhiteColor,
              elevation: 1,
              shadowColor: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
              margin: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.5.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
                side: BorderSide(
                  color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
                  width: 1,
                ),
              ),
              child: Theme(
                data: Theme.of(context).copyWith(
                  dividerColor: Colors.transparent,
                ),
                child: ListTileTheme(
                  dense: true,
                  minVerticalPadding: 0, // 🔥 IMPORTANT
                  horizontalTitleGap: 8, // 🔥 Fix leading spacing
                  child: ExpansionTile(
                    initiallyExpanded: false,

                    tilePadding: EdgeInsets.symmetric(
                      horizontal: 1.w,
                      vertical: 0, // 🔥 must be ZERO
                    ),

                    childrenPadding: EdgeInsets.only(
                      left: 1.w,
                      right: 1.w,
                      bottom: 1.h,
                      top: 0.5.h,
                    ),

                    leading: Icon(
                      Icons.pie_chart_outline,
                      color: tapSelectedColor,
                      size: 18, // 🔥 fixed px works better than h
                    ),

                    title: SelectableText(
                      "Repeat Purchase Analysis",
                      style: TextStyle(
                        fontSize: fontSize13,
                        fontFamily: fontMedium,
                        color: gBlackColor,
                        height: 1.1, // 🔥 text compact
                      ),
                    ),

                    subtitle: SelectableText(
                      "View product-wise repeat buyer distribution",
                      style: TextStyle(
                        fontSize: fontSize10,
                        color: gHintTextColor,
                        fontFamily: fontBook,
                        height: 1.1,
                      ),
                    ),

                    children: [
                      SizedBox(
                        height: 34.h,
                        child: Center(
                          child: PieChartWidget(
                            products: provider.products,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            CommonDivider(
              verticalMargin: 0,
              color: kLineColor.withAlpha(
                AlphaHelper.fromOpacity(0.2),
              ),
            ),
            TabBar(
              controller: _tabController,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              labelPadding: EdgeInsets.only(left: 2.w, right: 3.w),
              labelColor: tapSelectedColor,
              unselectedLabelColor:
                  gTextColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
              labelStyle: TabBarText().selectedText(),
              unselectedLabelStyle: TabBarText().unSelectedText(),
              indicatorColor: tapIndicatorColor,
              onTap: (index) {
                if (index == 0) {
                  NavigationHelper.goReplace(context, '/repeat/all');
                } else {
                  final product = provider.products[index - 1];
                  final name = product.baseProductName ?? '';
                  NavigationHelper.goReplace(
                    context,
                    '/repeat/${_slugify(name)}',
                  );
                }
              },
              tabs: [
                /// 🔥 ALL TAB
                Tab(
                  child: buildTapCount(
                    "All",
                    provider.repeatUsers.length,
                  ),
                ),

                /// 🔥 PRODUCT TABS
                ...provider.products.map(
                  (e) => Tab(
                    child: buildTapCount(
                      e.baseProductName ?? '—',
                      e.repeatBuyersCount ?? 0,
                    ),
                  ),
                ),
              ],
            ),

            /// 📋 TAB CONTENT
            Expanded(
              child: Container(
                color: gTapColor,
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    /// 🔥 ALL TAB
                    ChangeNotifierProvider<
                        SearchFilterProvider<RepeatUser>>.value(
                      value: SearchFilterProvider<RepeatUser>(),
                      child: RepeatUserListView(
                        item: provider.repeatUsers,
                        userDetails: widget.userDetails,
                      ),
                    ),

                    /// 🔥 PRODUCT TABS
                    ...provider.products.map((p) {
                      return ChangeNotifierProvider<
                          SearchFilterProvider<RepeatBuyersDetails>>.value(
                        value: SearchFilterProvider<RepeatBuyersDetails>(),
                        child: ProductsListView(
                          products: p,
                          userDetails: widget.userDetails,
                        ),
                      );
                    }).toList(),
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
