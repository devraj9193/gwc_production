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
import 'screens/order_summary_screen/order_summary_screen.dart';
import 'screens/orders_screens/order_screen.dart';
import 'screens/product_screens/product_screen.dart';
import 'screens/production_day_screens/production_day_Screen.dart';
import 'screens/profile_screens/leave_screen/widgets/leave_status_banner.dart';
import 'screens/stock_out_log_screens/stock_out_log_screen.dart';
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

  @override
  void didUpdateWidget(covariant DashboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.index != widget.index) {
      _controller?.selectIndex(widget.index);
    }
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

  bool get isShowPriceUser => (ShippingMemberStorage.isShowPriceUser);

  List<String> get dashboardTitles {
    if (ShippingMemberStorage.isProductionProductsUser) {
      return [
        'Production Day',
        'Products',
        'Profile',
      ];
    }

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
      'Procurement',
    ];

    if (ShippingMemberStorage.canSeeOrderSummary) {
      commonMenus.add('Order Summary');
    }

    if (isShowPriceUser) {
      commonMenus.addAll([
        'Products',
        'Production Day',
        'Supply Chain',
        'Daily Checks',
        'Stock Out Log',
        'Po Item Tracking',
        'Petty Cash',
      ]);
    }

    if (canShowExtraMenus) {
      commonMenus.addAll([
        'Daily Checks',
        'Products',
        'Production Day',
        'Po Item Tracking',
        'Supply Chain',
        'Petty Cash',
      ]);
    }

    commonMenus.add('Profile');

    return commonMenus;
  }

  Widget _buildPage(int index) {
    if (ShippingMemberStorage.isProductionProductsUser) {
      final screens = [
        ProductionDayScreen(tabIndex: widget.tapIndex),
        const ProductScreen(),
        ProfileScreen(userDetails: userDetails),
      ];

      return screens[index.clamp(0, screens.length - 1)];
    }

    if (isDivyaUser) {
      final screens = [
        OrderSearchScreen(tapIndex: widget.tapIndex, userDetails: userDetails),
        ProfileScreen(userDetails: userDetails),
      ];

      return screens[index];
    }

    final screens = [
      OrderScreen(tapIndex: widget.tapIndex, userDetails: userDetails),
      AdditionalOrdersList(tapIndex: widget.tapIndex, userDetails: userDetails),
      CustomOrdersLists(tapIndex: widget.tapIndex, userDetails: userDetails),
      ProcurementScreen(tapIndex: widget.tapIndex),

      if (ShippingMemberStorage.canSeeOrderSummary)
        OrderSummaryScreen(tapIndex: widget.tapIndex, userDetails: userDetails),

      // Price User
      if (isShowPriceUser) ...[
        const ProductScreen(),
        ProductionDayScreen(tabIndex: widget.tapIndex),
        SupplyChainScreen(tapIndex: widget.tapIndex, userDetails: userDetails),
        const DailyCheck(),
        const StockOutLogScreen(),
        const PoItemTracking(),
        const PettyCashScreen(),
      ],

      // Extra Users
      if (canShowExtraMenus) ...[
        const DailyCheck(),
        const ProductScreen(),
        ProductionDayScreen(tabIndex: widget.tapIndex),
        const PoItemTracking(),
        SupplyChainScreen(tapIndex: widget.tapIndex, userDetails: userDetails),
        const PettyCashScreen(),
      ],

      ProfileScreen(userDetails: userDetails),
    ];

    return screens[index];
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveHelper(context).isDesktop;
    final wallet = context.watch<ProfileProvider>().walletBalance;

    return PopScope(
      canPop: false,
      child: Scaffold(
        key: _key,
        backgroundColor: gBgColor,
        appBar: isDesktop
            ? null
            : AppBar(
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
                    Expanded(
                      child: SelectableText(
                        dashboardTitles[_controller!.selectedIndex],
                        style: TextStyle(
                          fontSize: fontSize14,
                          fontFamily: fontBold,
                          color: gBlackColor,
                        ),
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
                actions: [
                  if (!ShippingMemberStorage.isDivyaUser)
                    _buildBalanceCard(wallet, isDesktop),
                  IconButton(
                    onPressed: () {
                      NavigationHelper.push(
                        context,
                        const NotificationScreen(),
                      );
                    },
                    icon: Icon(
                      Icons.notifications_outlined,
                      color: newBlackColor,
                      size: isDesktop ? 2.5.h : 2.h,
                    ),
                  ),
                ],
              ),
        drawer: isDesktop
            ? null
            : ExampleSidebarX(
                controller: _controller!,
                onItemSelected: () {
                  _key.currentState?.closeDrawer();
                },
                userDetails: userDetails,
              ),
        body: isDesktop
            ? Row(
                children: [
                  ExampleSidebarX(
                    controller: _controller!,
                    userDetails: userDetails,
                  ),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: gBgColor,
                        border: Border(
                          left: BorderSide(
                            color: kLineColor.withAlpha(
                              AlphaHelper.fromOpacity(0.2),
                            ),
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
                              _controller?.setExtended(
                                !_controller!.extended,
                              );
                            },
                            child: ShippingMemberStorage.isDivyaUser
                                ? Container()
                                : _buildBalanceCard(wallet, isDesktop),
                          ),
                          Expanded(
                            child: _buildPage(_controller!.selectedIndex),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              )
            : Column(
                children: [
                  if (!ShippingMemberStorage.isDivyaUser)
                    Container(
                      width: double.maxFinite,
                      padding:
                          EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.h),
                      color: gWhiteColor,
                      child: const LeaveStatusBanner(),
                    ),
                  const CommonDivider(verticalMargin: 0, opacity: 0.3),
                  Expanded(child: _buildPage(_controller!.selectedIndex)),
                ],
              ),
      ),
    );
  }

  Widget _buildBalanceCard(String wallet, bool isDesktop) {
    return Row(
      children: [
        if (isDesktop) ...[
          const LeaveStatusBanner(),
          SizedBox(width: 1.w),
        ],
        Container(
          padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 1.w : 3.w,
              vertical: isDesktop ? 1.h : 0.7.h),
          margin: EdgeInsets.only(right: 0.5.w),
          decoration: BoxDecoration(
            color: Colors.blueAccent.withAlpha(AlphaHelper.fromOpacity(0.1)),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            children: [
              SelectableText(
                "Balance : ",
                style: TextStyle(
                  fontFamily: fontBook,
                  color: gBlackColor,
                  fontSize: fontSize10,
                ),
              ),
              SelectableText(
                wallet.isNotEmpty ? wallet : "Loading...",
                style: TextStyle(
                  fontFamily: fontBold,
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

class ExampleSidebarX extends StatefulWidget {
  final SidebarXController controller;
  final VoidCallback? onItemSelected;
  final UserDetails? userDetails;

  const ExampleSidebarX({
    super.key,
    required this.controller,
    this.onItemSelected,
    this.userDetails,
  });

  @override
  State<ExampleSidebarX> createState() => _ExampleSidebarXState();
}

class _ExampleSidebarXState extends State<ExampleSidebarX> {
  late SidebarXController _sidebarController;
  final pref = GwcApi.preferences;

  bool get isProductionProductsUser =>
      ShippingMemberStorage.isProductionProductsUser;

  bool operationsExpanded = false;

  final List<String> operationsMenus = [
    'Order Summary',
    'Products',
    'Production Day',
    'Supply Chain',
    'Daily Checks',
    'Stock Out Log',
    'Po Item Tracking',
    'Petty Cash',
  ];

  final List<IconData> operationsIcons = [
    Icons.summarize_outlined,
    Icons.category_outlined,
    Icons.factory_outlined,
    Icons.sync_alt_outlined,
    Icons.fact_check_outlined,
    Icons.outbox_outlined,
    Icons.track_changes_outlined,
    Icons.account_balance_wallet_outlined,
  ];

  final List<String> operationsRoutes = [
    '/order-summary/additional_orders',
    '/products',
    '/production-day/production_requirements',
    '/supply-chain/vendors',
    '/daily-checks',
    '/stock-out-log',
    '/po-item-tracking',
    '/petty-cash',
  ];

  final List<int> operationsPageIndexes = [
    4, // Order Summary
    5, // Products
    6, // Production Day
    7, // Supply Chain
    8, // Daily Checks
    9, // Stock Out Log
    10, // PO Item Tracking
    11, // Petty Cash
  ];

  bool get isPriceUser => ShippingMemberStorage.isShowPriceUser;

  bool get isDivyaUser => ShippingMemberStorage.isDivyaUser;

  bool get canShowExtraMenus => ShippingMemberStorage.canShowExtraMenus;

  int _lastSidebarIndex = -1;

  @override
  void initState() {
    super.initState();

    _sidebarController = SidebarXController(
      selectedIndex: _getSidebarIndex(
        widget.controller.selectedIndex,
      ),
      extended: widget.controller.extended,
    );
    ShippingMemberStorage.logDebug(
      'shippingIsAdmin: ${pref?.getString(ShippingMemberStorage.shippingIsAdmin)}',
    );

    _lastSidebarIndex = _sidebarController.selectedIndex;

    _sidebarController.addListener(_onSidebarChanged);
    widget.controller.addListener(_onParentControllerChanged);

    if (isPriceUser &&
        widget.controller.selectedIndex >= 4 &&
        widget.controller.selectedIndex <= 11) {
      operationsExpanded = true;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        _sidebarController.selectIndex(
          widget.controller.selectedIndex + 1,
        );
      });
    }
  }

  // ----------------------------------------------------------
  // Parent Dashboard Controller -> Sidebar
  // ----------------------------------------------------------

  void _onParentControllerChanged() {
    if (!mounted) return;

    final sidebarIndex = _getSidebarIndex(
      widget.controller.selectedIndex,
    );

    if (_sidebarController.selectedIndex != sidebarIndex) {
      _sidebarController.selectIndex(sidebarIndex);
    }

    setState(() {});
  }

  // ----------------------------------------------------------
  // Sidebar -> Dashboard Controller
  // ----------------------------------------------------------

  bool _ignoreSidebarListener = false;

  void _onSidebarChanged() {
    if (!mounted) return;

    final sidebarIndex = _sidebarController.selectedIndex;

    // Ignore expansion/collapse notifications and internal index updates.
    if (_ignoreSidebarListener) {
      _lastSidebarIndex = sidebarIndex;
      return;
    }

    // The controller also notifies when only "extended" changes.
    if (sidebarIndex == _lastSidebarIndex) return;

    _lastSidebarIndex = sidebarIndex;

    // Operations is a group header, not a page.
    if (isPriceUser && sidebarIndex == 4) return;

    if (isProductionProductsUser) {
      widget.controller.selectIndex(sidebarIndex.clamp(0, 2));
    } else if (isPriceUser) {
      if (operationsExpanded && sidebarIndex >= 5 && sidebarIndex <= 12) {
        final childIndex = sidebarIndex - 5;

        if (childIndex < operationsPageIndexes.length) {
          widget.controller.selectIndex(
            operationsPageIndexes[childIndex],
          );
        }
        return;
      }

      if (operationsExpanded && sidebarIndex == 13) {
        widget.controller.selectIndex(12);
        return;
      }

      if (!operationsExpanded && sidebarIndex == 5) {
        widget.controller.selectIndex(12);
        return;
      }
    } else {
      widget.controller.selectIndex(sidebarIndex);
    }

    // Close the drawer only after a genuine menu selection.
    widget.onItemSelected?.call();
  }

  // ----------------------------------------------------------
  // Page Index -> Sidebar Index
  // ----------------------------------------------------------

  int _getSidebarIndex(int pageIndex) {
    if (isProductionProductsUser) {
      return pageIndex.clamp(0, 2);
    }

    if (isDivyaUser) {
      return pageIndex.clamp(0, 1);
    }

    if (isPriceUser) {
      if (pageIndex <= 3) return pageIndex;

      // Operations pages: Order Summary through Petty Cash
      if (pageIndex >= 4 && pageIndex <= 11) {
        return operationsExpanded ? pageIndex + 1 : 4;
      }

      // Profile
      if (pageIndex == 12) {
        return operationsExpanded ? 13 : 5;
      }
    }

    return pageIndex;
  }

  // ----------------------------------------------------------
  // Operations Expand / Collapse
  // ----------------------------------------------------------

  void _toggleOperations() {
    setState(() {
      operationsExpanded = !operationsExpanded;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final pageIndex = widget.controller.selectedIndex;
      int sidebarIndex;

      if (isPriceUser && pageIndex >= 4 && pageIndex <= 11) {
        sidebarIndex = operationsExpanded ? pageIndex + 1 : 4;
      } else if (isPriceUser && pageIndex == 12) {
        sidebarIndex = operationsExpanded ? 13 : 5;
      } else {
        sidebarIndex = _getSidebarIndex(pageIndex);
      }

      _ignoreSidebarListener = true;
      _sidebarController.selectIndex(sidebarIndex);
      _lastSidebarIndex = _sidebarController.selectedIndex;
      _ignoreSidebarListener = false;
    });
  }

  // ----------------------------------------------------------
  // Select Page
  // ----------------------------------------------------------

  void _selectPage({required int pageIndex, required String route}) {
    widget.controller.selectIndex(pageIndex);

    context.go(route);

    widget.onItemSelected?.call();

    if (mounted) {
      setState(() {});
    }
  }

  // ----------------------------------------------------------
  // Sidebar Items
  // ----------------------------------------------------------

  List<SidebarXItem> _buildItems() {
    final List<SidebarXItem> items = [];
    final isDesktop = ResponsiveHelper(context).isDesktop;
    Widget buildIcon({
      required IconData icon,
      required String title,
      required bool isSelected,
      required bool isHovered,
    }) {
      final color = isSelected
          ? gWhiteColor
          : isHovered
              ? gSecondaryColor
              : gBlackColor;

      Widget iconWidget =
          Icon(icon, color: color, size: isDesktop ? 2.5.h : 2.h);

      if (!_sidebarController.extended) {
        iconWidget = Tooltip(message: title, child: iconWidget);
      }

      return iconWidget;
    }

    // --------------------------------------------------------
    // User 7: Production Day, Products, Profile ONLY
    // --------------------------------------------------------

    if (isProductionProductsUser) {
      items.addAll([
        SidebarXItem(
          iconBuilder: (isSelected, isHovered) => buildIcon(
            icon: Icons.factory_outlined,
            title: 'Production Day',
            isSelected: isSelected,
            isHovered: isHovered,
          ),
          label: 'Production Day',
          onTap: () {
            _selectPage(
              pageIndex: 0,
              route: '/production-day/low_Stock',
            );
          },
        ),
        SidebarXItem(
          iconBuilder: (isSelected, isHovered) => buildIcon(
            icon: Icons.category_outlined,
            title: 'Products',
            isSelected: isSelected,
            isHovered: isHovered,
          ),
          label: 'Products',
          onTap: () {
            _selectPage(
              pageIndex: 1,
              route: '/products',
            );
          },
        ),
        SidebarXItem(
          iconBuilder: (isSelected, isHovered) => buildIcon(
            icon: Icons.person_outline,
            title: 'Profile',
            isSelected: isSelected,
            isHovered: isHovered,
          ),
          label: 'Profile',
          onTap: () {
            _selectPage(
              pageIndex: 2,
              route: '/profile',
            );
          },
        ),
      ]);

      return items;
    }

    // --------------------------------------------------------
    // Divya
    // --------------------------------------------------------

    if (isDivyaUser) {
      items.add(
        SidebarXItem(
          iconBuilder: (isSelected, isHovered) {
            return buildIcon(
              icon: Icons.manage_search_sharp,
              title: 'Order Search',
              isSelected: isSelected,
              isHovered: isHovered,
            );
          },
          label: 'Order Search',
          onTap: () {
            _selectPage(
              pageIndex: 0,
              route: '/order-search/incorrect-users',
            );
          },
        ),
      );

      items.add(
        SidebarXItem(
          iconBuilder: (isSelected, isHovered) {
            return buildIcon(
              icon: Icons.person_outline,
              title: 'Profile',
              isSelected: isSelected,
              isHovered: isHovered,
            );
          },
          label: 'Profile',
          onTap: () {
            _selectPage(
              pageIndex: 1,
              route: '/profile',
            );
          },
        ),
      );

      return items;
    }

    // --------------------------------------------------------
    // Common Menus
    // --------------------------------------------------------

    items.add(
      SidebarXItem(
        iconBuilder: (isSelected, isHovered) {
          return buildIcon(
            icon: Icons.local_shipping_outlined,
            title: 'Shipping Orders',
            isSelected: isSelected,
            isHovered: isHovered,
          );
        },
        label: 'Shipping Orders',
        onTap: () {
          _selectPage(
            pageIndex: 0,
            route: '/shipping/approved',
          );
        },
      ),
    );

    items.add(
      SidebarXItem(
        iconBuilder: (isSelected, isHovered) {
          return buildIcon(
            icon: Icons.add_box_outlined,
            title: 'Additional Orders',
            isSelected: isSelected,
            isHovered: isHovered,
          );
        },
        label: 'Additional Orders',
        onTap: () {
          _selectPage(
            pageIndex: 1,
            route: '/additional/pending',
          );
        },
      ),
    );

    items.add(
      SidebarXItem(
        iconBuilder: (isSelected, isHovered) {
          return buildIcon(
            icon: Icons.shopping_bag_outlined,
            title: 'Custom Orders',
            isSelected: isSelected,
            isHovered: isHovered,
          );
        },
        label: 'Custom Orders',
        onTap: () {
          _selectPage(
            pageIndex: 2,
            route: '/custom/orders',
          );
        },
      ),
    );

    items.add(
      SidebarXItem(
        iconBuilder: (isSelected, isHovered) {
          return buildIcon(
            icon: Icons.inventory_2_outlined,
            title: 'Procurement',
            isSelected: isSelected,
            isHovered: isHovered,
          );
        },
        label: 'Procurement',
        onTap: () {
          _selectPage(
            pageIndex: 3,
            route: '/procurement/low_stock_raw_materials',
          );
        },
      ),
    );

    // --------------------------------------------------------
    // Order Summary - Price User + Anita
    // --------------------------------------------------------

    if (ShippingMemberStorage.canSeeOrderSummary && !isPriceUser) {
      items.add(
        SidebarXItem(
          iconBuilder: (isSelected, isHovered) {
            return buildIcon(
              icon: Icons.summarize_outlined,
              title: 'Order Summary',
              isSelected: isSelected,
              isHovered: isHovered,
            );
          },
          label: 'Order Summary',
          onTap: () {
            _selectPage(
              pageIndex: 4,
              route: '/order-summary/additional_orders',
            );
          },
        ),
      );
    }

    // --------------------------------------------------------
    // Operations Group - Price User Only
    // --------------------------------------------------------

    if (isPriceUser) {
      items.add(
        SidebarXItem(
          iconBuilder: (isSelected, isHovered) {
            final color = isSelected
                ? gWhiteColor
                : isHovered
                    ? gSecondaryColor
                    : gBlackColor;

            Widget iconWidget = Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.tune_rounded,
                  color: color,
                  size: 2.5.h,
                ),
                if (_sidebarController.extended) ...[
                  SizedBox(width: 0.4.w),
                  Icon(
                    operationsExpanded
                        ? Icons.keyboard_arrow_down_rounded
                        : Icons.keyboard_arrow_right_rounded,
                    color: color,
                    size: 1.8.h,
                  ),
                ],
              ],
            );

            if (!_sidebarController.extended) {
              iconWidget = Tooltip(
                message: 'Operations',
                child: iconWidget,
              );
            }

            return iconWidget;
          },
          label: 'Operations',
          selectable: false,
          onTap: _toggleOperations,
        ),
      );

      if (operationsExpanded) {
        for (int i = 0; i < operationsMenus.length; i++) {
          final childIndex = i;

          items.add(
            SidebarXItem(
              iconBuilder: (isSelected, isHovered) {
                return Padding(
                  padding: _sidebarController.extended
                      ? EdgeInsets.only(left: 1.w)
                      : EdgeInsets.zero,
                  child: buildIcon(
                    icon: operationsIcons[childIndex],
                    title: operationsMenus[childIndex],
                    isSelected: isSelected,
                    isHovered: isHovered,
                  ),
                );
              },
              label: operationsMenus[childIndex],
              onTap: () {
                _selectPage(
                  pageIndex: operationsPageIndexes[childIndex],
                  route: operationsRoutes[childIndex],
                );
              },
            ),
          );
        }
      }
    }
    // --------------------------------------------------------
    // Extra Menus - Admin / Ajay
    // --------------------------------------------------------

    if (canShowExtraMenus) {
      final int firstExtraIndex =
          ShippingMemberStorage.canSeeOrderSummary ? 5 : 4;

      items.add(
        SidebarXItem(
          iconBuilder: (isSelected, isHovered) {
            return buildIcon(
              icon: Icons.fact_check_outlined,
              title: 'Daily Checks',
              isSelected: isSelected,
              isHovered: isHovered,
            );
          },
          label: 'Daily Checks',
          onTap: () {
            _selectPage(
              pageIndex: firstExtraIndex,
              route: '/daily-checks',
            );
          },
        ),
      );

      items.add(
        SidebarXItem(
          iconBuilder: (isSelected, isHovered) {
            return buildIcon(
              icon: Icons.category_outlined,
              title: 'Products',
              isSelected: isSelected,
              isHovered: isHovered,
            );
          },
          label: 'Products',
          onTap: () {
            _selectPage(
              pageIndex: firstExtraIndex + 1,
              route: '/products',
            );
          },
        ),
      );

      items.add(
        SidebarXItem(
          iconBuilder: (isSelected, isHovered) {
            return buildIcon(
              icon: Icons.factory_outlined,
              title: 'Production Day',
              isSelected: isSelected,
              isHovered: isHovered,
            );
          },
          label: 'Production Day',
          onTap: () {
            _selectPage(
              pageIndex: firstExtraIndex + 2,
              route: '/production-day/low_Stock',
            );
          },
        ),
      );

      items.add(
        SidebarXItem(
          iconBuilder: (isSelected, isHovered) {
            return buildIcon(
              icon: Icons.track_changes_outlined,
              title: 'Po Item Tracking',
              isSelected: isSelected,
              isHovered: isHovered,
            );
          },
          label: 'Po Item Tracking',
          onTap: () {
            _selectPage(
              pageIndex: firstExtraIndex + 3,
              route: '/po-item-tracking',
            );
          },
        ),
      );

      items.add(
        SidebarXItem(
          iconBuilder: (isSelected, isHovered) {
            return buildIcon(
              icon: Icons.sync_alt_outlined,
              title: 'Supply Chain',
              isSelected: isSelected,
              isHovered: isHovered,
            );
          },
          label: 'Supply Chain',
          onTap: () {
            _selectPage(
              pageIndex: firstExtraIndex + 4,
              route: '/supply-chain/vendors',
            );
          },
        ),
      );

      items.add(
        SidebarXItem(
          iconBuilder: (isSelected, isHovered) {
            return buildIcon(
              icon: Icons.account_balance_wallet_outlined,
              title: 'Petty Cash',
              isSelected: isSelected,
              isHovered: isHovered,
            );
          },
          label: 'Petty Cash',
          onTap: () {
            _selectPage(
              pageIndex: firstExtraIndex + 5,
              route: '/petty-cash',
            );
          },
        ),
      );
    }
    // --------------------------------------------------------
    // Profile
    // --------------------------------------------------------

    final int profileIndex = isPriceUser
        ? 12
        : canShowExtraMenus
            ? (ShippingMemberStorage.canSeeOrderSummary ? 11 : 10)
            : ShippingMemberStorage.canSeeOrderSummary
                ? 5
                : 4;

    items.add(
      SidebarXItem(
        iconBuilder: (isSelected, isHovered) {
          return buildIcon(
            icon: Icons.person_outline,
            title: 'Profile',
            isSelected: isSelected,
            isHovered: isHovered,
          );
        },
        label: 'Profile',
        onTap: () {
          _selectPage(
            pageIndex: profileIndex,
            route: '/profile',
          );
        },
      ),
    );

    return items;
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onParentControllerChanged);
    _sidebarController.removeListener(_onSidebarChanged);
    _sidebarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveHelper(context).isDesktop;

    return SidebarX(
      controller: _sidebarController,

      // Keep the existing theme and menu items.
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
          fontSize: fontSize11,
          fontFamily: fontBook,
          overflow: TextOverflow.ellipsis,
        ),
        selectedTextStyle: TextStyle(
          color: gWhiteColor,
          fontSize: fontSize12,
          fontFamily: fontBold,
          overflow: TextOverflow.ellipsis,
        ),
        hoverTextStyle: TextStyle(
          color: gSecondaryColor,
          fontSize: fontSize12,
          fontFamily: fontBold,
          overflow: TextOverflow.ellipsis,
        ),
        itemTextPadding: EdgeInsets.only(left: isDesktop ? 1.w : 3.w),
        selectedItemTextPadding: EdgeInsets.only(left: isDesktop ? 1.w : 3.w),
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

      extendedTheme: SidebarXTheme(
        width: isDesktop ? 20.w : MediaQuery.of(context).size.width * 0.6,
      ),

      // Use an explicit toggle so mobile expansion is reliable.

      toggleButtonBuilder: (context, extended) {
        return IconButton(
          onPressed: () {
            _sidebarController.setExtended(!extended);
            setState(() {});
          },
          icon: Icon(
            extended ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
            color: gBlackColor,
            size: 26,
          ),
        );
      },

      footerDivider: const CommonDivider(),
      headerBuilder: (context, extended) {
        return Padding(
          padding: EdgeInsets.only(top: 2.h, bottom: 1.h),
          child: Image.asset(
            extended
                ? 'assets/images/logo.png'
                : 'assets/images/progress_logo.png',
            height: extended ? 6.h : 5.h,
          ),
        );
      },
      items: _buildItems(),
    );

    // return SidebarX(
    //   controller: _sidebarController,
    //   theme: SidebarXTheme(
    //     itemMargin: EdgeInsets.symmetric(vertical: 0.2.h, horizontal: 1.w),
    //     selectedItemMargin:
    //         EdgeInsets.symmetric(vertical: 0.2.h, horizontal: 1.w),
    //     decoration: BoxDecoration(
    //       color: gWhiteColor,
    //       borderRadius: BorderRadius.circular(isDesktop ? 0 : 8),
    //       boxShadow: isDesktop
    //           ? []
    //           : [
    //               BoxShadow(
    //                 color: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.08)),
    //                 blurRadius: 12,
    //                 offset: const Offset(4, 4),
    //               ),
    //             ],
    //     ),
    //     hoverColor: gBgColor,
    //     textStyle: TextStyle(
    //       color: gHintTextColor,
    //       fontSize: fontSize11,
    //       fontFamily: fontMedium,
    //       overflow: TextOverflow.ellipsis,
    //     ),
    //     selectedTextStyle: TextStyle(
    //       color: gWhiteColor,
    //       fontSize: fontSize12,
    //       fontFamily: fontMedium,
    //       overflow: TextOverflow.ellipsis,
    //     ),
    //     hoverTextStyle: TextStyle(
    //       color: gSecondaryColor,
    //       fontSize: fontSize11,
    //       fontFamily: fontMedium,
    //       overflow: TextOverflow.ellipsis,
    //     ),
    //     itemTextPadding: EdgeInsets.only(left: 1.w),
    //     selectedItemTextPadding: EdgeInsets.only(left: 1.w),
    //     itemDecoration: BoxDecoration(
    //       borderRadius: BorderRadius.circular(8),
    //       border: Border.all(color: gWhiteColor),
    //     ),
    //     selectedItemDecoration: BoxDecoration(
    //       color: gSecondaryColor,
    //       borderRadius: BorderRadius.circular(8),
    //     ),
    //     iconTheme: const IconThemeData(color: gBlackColor),
    //     selectedIconTheme: const IconThemeData(color: gWhiteColor),
    //   ),
    //   extendedTheme: SidebarXTheme(width: isDesktop ? 20.w : 50.w),
    //   footerDivider: const CommonDivider(),
    //   headerBuilder: (context, extended) {
    //     return Padding(
    //       padding: EdgeInsets.only(top: 2.h, bottom: 2.h),
    //       child: Image.asset(
    //         extended
    //             ? 'assets/images/logo.png'
    //             : 'assets/images/progress_logo.png',
    //         height: extended
    //             ? isDesktop
    //                 ? 8.h
    //                 : 6.h
    //             : isDesktop
    //                 ? 7.h
    //                 : 5.h,
    //       ),
    //     );
    //   },
    //   items: _buildItems(),
    // );
  }
}
