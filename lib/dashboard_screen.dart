import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:go_router/go_router.dart';
import 'package:gwc_shipping_web/screens/petty_cash_screens/petty_cash_screen.dart';
import 'package:gwc_shipping_web/screens/po_item_tracking/po_item_tracking.dart';
import 'package:gwc_shipping_web/screens/procurement_screens/procurement_screen.dart';
import 'package:gwc_shipping_web/utils/navigation_helper.dart';
import 'package:gwc_shipping_web/widgets/common_divider.dart';
import 'package:provider/provider.dart';
import 'package:sidebarx/sidebarx.dart';

import 'controller/model/login_model/login_model.dart';
import 'screens/custom_orders_temp/custom_orders_lists.dart';
import 'screens/daily_check_screens/daily_check.dart';
import 'screens/order_search_screen/order_search_screen.dart';
import 'screens/orders_screens/order_screen.dart';
import 'screens/product_screens/product_screen.dart';
import 'screens/production_day_screens/production_day_Screen.dart';
import 'screens/profile_screens/leave_screen/widgets/leave_status_banner.dart';
import 'screens/supply_chain/supply_chain_Screen.dart';
import 'utils/constants.dart';
import 'utils/gwc_apis.dart';
import 'utils/opacity_to_alpha.dart';
import 'utils/responsive_helper.dart';
import 'utils/shipping_member_storage.dart';
import 'widgets/app_bar_widgets/dashboard_app_bar.dart';
import 'screens/additional_order_screens/additional_orders_list.dart';
import 'screens/profile_screens/profile_screen.dart';
import 'controller/providers/profile_provider.dart';
import 'notification_screen.dart';

class DashboardScreen extends StatefulWidget {
  final int index;
  final int tapIndex;
  final String? repeatProduct;
  const DashboardScreen({
    Key? key,
    required this.index,
    required this.tapIndex,
    this.repeatProduct,
  }) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  SidebarXController? _controller;
  final _key = GlobalKey<ScaffoldState>();
  UserDetails? userDetails;
  final pref = GwcApi.preferences;

  @override
  void initState() {
    super.initState();

    _controller =
        SidebarXController(selectedIndex: widget.index, extended: false);

    _controller!.addListener(() => setState(() {}));

    loadUser();

    Future.microtask(() {
      Provider.of<ProfileProvider>(context, listen: false)
          .startWalletAutoRefresh();
    });
  }

  void loadUser() async {
    final userString = pref?.getString(ShippingMemberStorage.userDetails);
    if (userString != null) {
      final userMap = jsonDecode(userString);
      userDetails = UserDetails.fromJson(userMap);
      setState(() {});
    }
  }

  bool get canShowExtraMenus => (ShippingMemberStorage.canShowExtraMenus);

  bool get isDivyaUser => ShippingMemberStorage.isDivyaUser;

  List<String> get dashboardTitles {

    if (isDivyaUser) {
      return [
        'Order Search',
        'Profile',
      ];
    }

    final commonMenus = [
      'Shipping Orders',
      'Additional Orders',
      'Custom Orders',
    ];

    if (canShowExtraMenus) {
      commonMenus.addAll([
        'Daily Checks',
        'Products',
        'Production Day',
        'Po Item Tracking',
        'Procurement',
        'Supply Chain',
        'Petty Cash',
      ]);
    }

    commonMenus.add('Profile');

    return commonMenus;
  }

  Widget _buildPage(int index) {

    if (isDivyaUser) {
      final divyaScreens = [
        OrderSearchScreen(tapIndex: widget.tapIndex, userDetails: userDetails),
        ProfileScreen(userDetails: userDetails),
      ];
      return divyaScreens[index];
    }

    final screens = [
      OrderScreen(tapIndex: widget.tapIndex, userDetails: userDetails),
      AdditionalOrdersList(tapIndex: widget.tapIndex, userDetails: userDetails),
      CustomOrdersLists(tapIndex: widget.tapIndex, userDetails: userDetails),
      if (canShowExtraMenus) const DailyCheck(),
      if (canShowExtraMenus) const ProductScreen(),
      if (canShowExtraMenus) ProductionDayScreen(tabIndex: widget.tapIndex),
      if (canShowExtraMenus) const PoItemTracking(),
      if (canShowExtraMenus) ProcurementScreen(tapIndex: widget.tapIndex),
      if (canShowExtraMenus)
        SupplyChainScreen(tapIndex: widget.tapIndex, userDetails: userDetails),
      if (canShowExtraMenus) const PettyCashScreen(),
      ProfileScreen(userDetails: userDetails),
    ];

    return screens[index];
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    final wallet = context.watch<ProfileProvider>().walletBalance;

    return PopScope(
      canPop: false,
      child: Scaffold(
        key: _key,
        backgroundColor: gBgColor,
        appBar: responsive.isMobile
            ? AppBar(
                backgroundColor: gWhiteColor,
                automaticallyImplyLeading: false,
                scrolledUnderElevation: 0,
                title: Row(
                  children: [
                    InkWell(
                      onTap: () => _key.currentState?.openDrawer(),
                      child: const Icon(Icons.menu),
                    ),
                    SizedBox(width: 2.w),
                    SelectableText(
                      dashboardTitles[_controller!.selectedIndex],
                      style: TextStyle(
                        fontSize: fontSize15,
                        fontFamily: fontBold,
                        color: gBlackColor,
                      ),
                    ),
                  ],
                ),
                actions: [
                  if (ShippingMemberStorage.isDivyaUser)
                    ...[]
                  else
                    _buildBalanceCard(wallet, responsive),
                  IconButton(
                    onPressed: () {
                      NavigationHelper.push(
                          context, const NotificationScreen());
                    },
                    icon: Icon(Icons.notifications_outlined,
                        color: newBlackColor, size: 3.5.h),
                  ),
                ],
              )
            : null,
        drawer: responsive.isMobile
            ? ExampleSidebarX(
                titles: dashboardTitles,
                controller: _controller!,
                onItemSelected: () => Navigator.of(context).pop(),
                userDetails: userDetails,
              )
            : null,
        body: responsive.isMobile
            ? Column(
                children: [
                  const CommonDivider(verticalMargin: 0, opacity: 0.3),
                  Expanded(child: _buildPage(_controller!.selectedIndex)),
                ],
              )
            : Row(
                children: [
                  ExampleSidebarX(
                    controller: _controller!,
                    titles: dashboardTitles,
                    userDetails: userDetails,
                  ),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: gBgColor,
                        border: Border(
                          left: BorderSide(
                            color: kLineColor
                                .withAlpha(AlphaHelper.fromOpacity(0.2)),
                            width: 2,
                          ),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DashboardAppBar(
                            title: dashboardTitles[_controller!.selectedIndex],
                            isDrawer: true,
                            onDrawerTap: () {
                              _controller?.setExtended(!_controller!.extended);
                            },
                            child: (ShippingMemberStorage.isDivyaUser)
                                ? Container()
                                : _buildBalanceCard(wallet, responsive),
                          ),
                          Expanded(
                              child: _buildPage(_controller!.selectedIndex)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildBalanceCard(String wallet, ResponsiveHelper responsive) {
    return Row(
      children: [
        const LeaveStatusBanner(),
        SizedBox(width: 1.w),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 1.h),
          margin: EdgeInsets.only(right: 0.5.w),
          decoration: BoxDecoration(
            color: Colors.blueAccent.withAlpha(AlphaHelper.fromOpacity(0.1)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              SelectableText(
                "Balance : ",
                style: TextStyle(
                  fontFamily: fontBook,
                  color: gBlackColor,
                  fontSize: fontSize11,
                ),
              ),
              SelectableText(
                wallet.isNotEmpty ? wallet : "Loading...",
                style: TextStyle(
                  fontFamily: fontMedium,
                  color: gBlackColor,
                  fontSize: fontSize12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class ExampleSidebarX extends StatelessWidget {
  final SidebarXController _controller;
  final VoidCallback? onItemSelected;
  final List<String> titles;
  final UserDetails? userDetails;
  const ExampleSidebarX({
    super.key,
    required SidebarXController controller,
    this.onItemSelected,
    required this.titles,
    this.userDetails,
  }) : _controller = controller;

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveHelper(context).isDesktop;
    final isDivyaUser = ShippingMemberStorage.isDivyaUser;

    // ✅ Icons for Divya user (Order Search + Profile)
    final divyaIcons = [
      Icons.manage_search_rounded,  // Order Search
      Icons.person_outline,         // Profile
    ];

    // ✅ Icons for other users
    final List<IconData> otherIcons = [
      Icons.local_shipping_outlined,
      Icons.inventory_2_outlined,
      Icons.shopping_bag_outlined,
      // Icons.manage_search_rounded,
      if (ShippingMemberStorage.canShowExtraMenus) ...[
        Icons.fact_check_outlined,
        Icons.category_outlined,
        Icons.factory_outlined,
        Icons.track_changes_outlined,
        Icons.shopping_cart_checkout_outlined,
        Icons.sync_alt_outlined,
        Icons.account_balance_wallet_outlined,
      ],
      Icons.person_outline,
    ];

    final icons = isDivyaUser ? divyaIcons : otherIcons;

    return SidebarX(
      controller: _controller,
      theme: SidebarXTheme(
        itemMargin: EdgeInsets.symmetric(vertical: 0.h, horizontal: 1.w),
        selectedItemMargin:
        EdgeInsets.symmetric(vertical: 0.h, horizontal: 1.w),
        decoration: BoxDecoration(
          color: gWhiteColor,
          borderRadius: BorderRadius.circular(isDesktop ? 0 : 8),
          boxShadow: isDesktop
              ? []
              : [
            BoxShadow(
              color: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.08)),
              blurRadius: 12,
              offset: const Offset(4, 4),
            ),
          ],
        ),
        hoverColor: gBgColor,
        textStyle: TextStyle(
          color: gBlackColor,
          fontSize: fontSize12,
          fontFamily: fontMedium,
          overflow: TextOverflow.ellipsis,
        ),
        selectedTextStyle: TextStyle(
          color: gWhiteColor,
          fontSize: fontSize14,
          fontFamily: fontMedium,
          overflow: TextOverflow.ellipsis,
        ),
        hoverTextStyle: TextStyle(
          color: gSecondaryColor,
          fontSize: fontSize14,
          fontFamily: fontMedium,
          overflow: TextOverflow.ellipsis,
        ),
        itemTextPadding: EdgeInsets.only(left: 1.w),
        selectedItemTextPadding: EdgeInsets.only(left: 1.w),
        itemDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: gWhiteColor),
        ),
        selectedItemDecoration: BoxDecoration(
          color: gSecondaryColor,
          borderRadius: BorderRadius.circular(8),
        ),
        iconTheme: const IconThemeData(color: gBlackColor),
        selectedIconTheme: const IconThemeData(color: gWhiteColor),
      ),
      extendedTheme: SidebarXTheme(width: isDesktop ? 20.w : 50.w),
      footerDivider: const CommonDivider(),
      headerBuilder: (context, extended) {
        return Padding(
          padding: EdgeInsets.only(top: 2.h, bottom: 1.h),
          child: Image.asset(
            extended
                ? 'assets/images/logo.png'
                : 'assets/images/progress_logo.png',
            height: extended
                ? isDesktop
                ? 8.h
                : 6.h
                : isDesktop
                ? 7.h
                : 5.h,
          ),
        );
      },
      items: List.generate(titles.length, (index) {
        return SidebarXItem(
          iconBuilder: (isSelected, isHovered) {
            final color = isSelected
                ? gWhiteColor
                : isHovered
                ? gSecondaryColor
                : gBlackColor;

            Widget iconWidget = Icon(
              icons[index],
              color: color,
              size: 2.5.h,
            );
            if (!_controller.extended) {
              iconWidget = Tooltip(
                message: titles[index],
                child: iconWidget,
              );
            }
            return iconWidget;
          },
          label: titles[index],
          onTap: () {
            _controller.selectIndex(index);

            // ✅ Routes for Divya user
            if (isDivyaUser) {
              final divyaRoutes = [
                '/order-search/Incorrect users',  // Order Search
                '/profile',                        // Profile
              ];
              context.go(divyaRoutes[index]);
              onItemSelected?.call();
              return;
            }

            // ✅ Routes for other users
            final routes = [
              '/shipping/approved',
              '/additional/pending',
              '/custom/orders',
              // '/order-search/Incorrect users',
              if (ShippingMemberStorage.canShowExtraMenus) ...[
                '/daily-checks',
                '/products',
                '/production-day/low-stock',
                '/po-item-tracking',
                '/procurement/dispatch_and_logistics',
                '/supply-chain/raw_materials',
                '/petty-cash',
              ],
              '/profile',
            ];

            context.go(routes[index]);
            onItemSelected?.call();
          },
        );
      }),
    );
  }
}