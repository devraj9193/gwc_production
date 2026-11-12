import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../controller/providers/additional_orders_provider.dart';
import '../../../../utils/common_screen_widget.dart';
import '../../../../utils/constants.dart';

class RepeatProducts extends StatelessWidget {
  const RepeatProducts({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AdditionalOrdersProvider>(
      builder: (context, provider, _) {
        final repeatProducts =
        provider.getRepeatProductSummary();

        if (repeatProducts.isEmpty) {
          return _buildEmptyState();
        }

        return Container(
          color: gTapColor,
          child: Column(
            children: [
              _buildHeader(repeatProducts),

              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.fromLTRB(
                    1.5.w,
                    0.8.h,
                    1.5.w,
                    2.h,
                  ),
                  physics:
                  const BouncingScrollPhysics(),
                  itemCount: repeatProducts.length,
                  itemBuilder: (
                      context,
                      index,
                      ) {
                    return _RepeatProductCard(
                      product: repeatProducts[index],
                      index: index,
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ===========================================================================
  // HEADER
  // ===========================================================================

  Widget _buildHeader(
      List<RepeatProductWiseSummary> products,
      ) {
    final totalProducts = products.length;

    final totalOrders = products.fold<int>(
      0,
          (sum, product) =>
      sum + product.orderCount,
    );

    final Set<String> totalCustomers = {};

    for (final product in products) {
      for (final customer in product.customers) {
        if (customer.phone.trim().isNotEmpty) {
          totalCustomers.add(
            customer.phone.trim(),
          );
        }
      }
    }

    return Container(
      margin: EdgeInsets.fromLTRB(
        1.5.w,
        1.5.h,
        1.5.w,
        1.h,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: 1.5.w,
        vertical: 1.3.h,
      ),
      decoration: BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: tapSelectedColor.withValues(
            alpha: 0.08,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: 0.04,
            ),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Icon
          Container(
            height: 5.2.h,
            width: 5.2.h,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  tapSelectedColor,
                  tapSelectedColor.withValues(
                    alpha: 0.65,
                  ),
                ],
              ),
              borderRadius:
              BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.repeat_one_rounded,
              color: gWhiteColor,
              size: 2.7.h,
            ),
          ),

          SizedBox(width: 1.2.w),

          // Title
          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  'Repeat Products',
                  maxLines: 1,
                  overflow:
                  TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: fontSize12,
                    fontFamily: fontBold,
                    color: gBlackColor,
                  ),
                ),

                SizedBox(height: 0.3.h),

                Text(
                  'Products purchased in multiple orders',
                  maxLines: 1,
                  overflow:
                  TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: fontSize09,
                    fontFamily: fontBook,
                    color: gHintTextColor,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(width: 1.5.w),

          // Products
          _HeaderStat(
            value: '$totalProducts',
            label: 'Products',
          ),

          SizedBox(width: 1.5.w),

          // Customers
          _HeaderStat(
            value: '${totalCustomers.length}',
            label: 'Customers',
          ),

          SizedBox(width: 1.5.w),

          // Orders
          _HeaderStat(
            value: '$totalOrders',
            label: 'Orders',
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // EMPTY STATE
  // ===========================================================================

  Widget _buildEmptyState() {
    return Container(
      color: gTapColor,
      child: Center(
        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,
          children: [
            Container(
              height: 10.h,
              width: 10.h,
              decoration: BoxDecoration(
                color:
                tapSelectedColor.withValues(
                  alpha: 0.08,
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.repeat_one_rounded,
                size: 5.h,
                color:
                tapSelectedColor.withValues(
                  alpha: 0.65,
                ),
              ),
            ),

            SizedBox(height: 2.h),

            Text(
              'No Repeat Products Yet',
              style: TextStyle(
                fontSize: fontSize14,
                fontFamily: fontBold,
                color: gBlackColor,
              ),
            ),

            SizedBox(height: 0.7.h),

            Padding(
              padding:
              EdgeInsets.symmetric(
                horizontal: 5.w,
              ),
              child: Text(
                'Products purchased in multiple orders '
                    'will appear here.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: fontSize10,
                  fontFamily: fontBook,
                  color: gHintTextColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// HEADER STAT
// ============================================================================

class _HeaderStat extends StatelessWidget {
  final String value;
  final String label;

  const _HeaderStat({
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment:
      CrossAxisAlignment.end,
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: fontSize13,
            fontFamily: fontBold,
            color: tapSelectedColor,
          ),
        ),

        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: fontSize08,
            fontFamily: fontBook,
            color: gHintTextColor,
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// PRODUCT CARD
// ============================================================================

class _RepeatProductCard extends StatefulWidget {
  final RepeatProductWiseSummary product;
  final int index;

  const _RepeatProductCard({
    required this.product,
    required this.index,
  });

  @override
  State<_RepeatProductCard> createState() =>
      _RepeatProductCardState();
}

class _RepeatProductCardState
    extends State<_RepeatProductCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _expandAnimation;

  bool isExpanded = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration:
      const Duration(milliseconds: 350),
    );

    _expandAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      isExpanded = !isExpanded;
    });

    if (isExpanded) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return TweenAnimationBuilder<double>(
      tween: Tween(
        begin: 0.0,
        end: 1.0,
      ),
      duration: Duration(
        milliseconds:
        350 + (widget.index * 70),
      ),
      curve: Curves.easeOutCubic,
      builder: (
          context,
          value,
          child,
          ) {
        return Opacity(
          opacity:
          value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(
              0,
              18 * (1 - value),
            ),
            child: child,
          ),
        );
      },
      child: Container(
        margin: EdgeInsets.only(
          bottom: 1.h,
        ),
        decoration: BoxDecoration(
          color: gWhiteColor,
          borderRadius:
          BorderRadius.circular(16),
          border: Border.all(
            color: isExpanded
                ? tapSelectedColor
                .withValues(alpha: 0.28)
                : Colors.black
                .withValues(alpha: 0.05),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha:
                isExpanded ? 0.07 : 0.035,
              ),
              blurRadius:
              isExpanded ? 16 : 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius:
          BorderRadius.circular(16),
          child: Column(
            children: [
              _buildProductHeader(product),

              SizeTransition(
                sizeFactor:
                _expandAnimation,
                axisAlignment: -1,
                child: FadeTransition(
                  opacity:
                  _expandAnimation,
                  child:
                  _buildCustomerSection(
                    product,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // PRODUCT HEADER
  // ===========================================================================

  Widget _buildProductHeader(
      RepeatProductWiseSummary product,
      ) {
    return InkWell(
      onTap: _toggle,
      splashColor:
      tapSelectedColor.withValues(
        alpha: 0.05,
      ),
      highlightColor:
      Colors.transparent,
      child: Padding(
        padding: EdgeInsets.all(1.2.w),
        child: Row(
          children: [
            Container(
              height: 5.h,
              width: 5.h,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    tapSelectedColor
                        .withValues(alpha: 0.14),
                    tapSelectedColor
                        .withValues(alpha: 0.06),
                  ],
                ),
                borderRadius:
                BorderRadius.circular(13),
              ),
              child: Icon(
                Icons.inventory_2_rounded,
                color: tapSelectedColor,
                size: 2.5.h,
              ),
            ),

            SizedBox(width: 1.w),

            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    product.productName,
                    maxLines: 1,
                    overflow:
                    TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: fontSize11,
                      fontFamily: fontBold,
                      color: gBlackColor,
                    ),
                  ),

                  if (product.flavorName !=
                      null &&
                      product.flavorName!
                          .trim()
                          .isNotEmpty) ...[
                    SizedBox(height: 0.25.h),

                    Text(
                      'Flavor: ${product.flavorName}',
                      maxLines: 1,
                      overflow:
                      TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: fontSize08,
                        fontFamily: fontBook,
                        color:
                        gHintTextColor,
                      ),
                    ),
                  ],

                  SizedBox(height: 0.35.h),

                  Row(
                    mainAxisSize:
                    MainAxisSize.min,
                    children: [
                      _SmallInfo(
                        icon:
                        Icons.repeat_rounded,
                        text:
                        '${product.orderCount} Orders',
                      ),

                      SizedBox(width: 1.w),

                      _SmallInfo(
                        icon:
                        Icons.shopping_bag_outlined,
                        text:
                        '${product.totalQuantity} Items',
                      ),
                    ],
                  ),
                ],
              ),
            ),

            SizedBox(width: 0.7.w),

            // Customer count
            Container(
              constraints:
              BoxConstraints(
                minWidth: 3.2.h,
              ),
              padding:
              EdgeInsets.symmetric(
                horizontal: 0.8.w,
                vertical: 0.7.h,
              ),
              decoration: BoxDecoration(
                color: tapSelectedColor
                    .withValues(alpha: 0.08),
                borderRadius:
                BorderRadius.circular(10),
              ),
              child: Text(
                '${product.customers.length}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: fontSize10,
                  fontFamily: fontBold,
                  color: tapSelectedColor,
                ),
              ),
            ),

            SizedBox(width: 0.7.w),

            AnimatedRotation(
              turns:
              isExpanded ? 0.5 : 0,
              duration:
              const Duration(
                milliseconds: 300,
              ),
              child: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: gHintTextColor,
                size: 2.8.h,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // CUSTOMER SECTION
  // ===========================================================================

  Widget _buildCustomerSection(
      RepeatProductWiseSummary product,
      ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        1.2.w,
        0,
        1.2.w,
        1.3.h,
      ),
      child: Container(
        padding: EdgeInsets.all(1.w),
        decoration: BoxDecoration(
          color:
          gTapColor.withValues(alpha: 0.65),
          borderRadius:
          BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 0.3.w,
                vertical: 0.5.h,
              ),
              child: Row(
                children: [
                  Container(
                    height: 3.2.h,
                    width: 3.2.h,
                    decoration: BoxDecoration(
                      color: tapSelectedColor
                          .withValues(alpha: 0.1),
                      borderRadius:
                      BorderRadius.circular(9),
                    ),
                    child: Icon(
                      Icons.people_alt_rounded,
                      size: 1.8.h,
                      color: tapSelectedColor,
                    ),
                  ),

                  SizedBox(width: 0.7.w),

                  Text(
                    'Customers',
                    style: TextStyle(
                      fontSize: fontSize10,
                      fontFamily: fontBold,
                      color: gBlackColor,
                    ),
                  ),

                  const Spacer(),

                  Text(
                    '${product.customers.length} customers',
                    style: TextStyle(
                      fontSize: fontSize08,
                      fontFamily: fontBook,
                      color: gHintTextColor,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 0.7.h),

            ...product.customers
                .asMap()
                .entries
                .map(
                  (entry) {
                return _buildCustomer(
                  entry.value,
                  entry.key,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // CUSTOMER
  // ===========================================================================

  Widget _buildCustomer(
      RepeatProductCustomerSummary customer,
      int index,
      ) {
    return TweenAnimationBuilder<double>(
      tween: Tween(
        begin: 0.0,
        end: 1.0,
      ),
      duration: Duration(
        milliseconds:
        220 + (index * 60),
      ),
      curve: Curves.easeOutCubic,
      builder: (
          context,
          value,
          child,
          ) {
        return Opacity(
          opacity:
          value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(
              0,
              7 * (1 - value),
            ),
            child: child,
          ),
        );
      },
      child: Container(
        margin: EdgeInsets.only(
          bottom: 0.7.h,
        ),
        padding: EdgeInsets.all(0.9.w),
        decoration: BoxDecoration(
          color: gWhiteColor,
          borderRadius:
          BorderRadius.circular(12),
          border: Border.all(
            color: Colors.black.withValues(
              alpha: 0.045,
            ),
          ),
        ),
        child: Column(
          children: [
            Row(
              children: [
                // Avatar
                Container(
                  height: 4.1.h,
                  width: 4.1.h,
                  decoration: BoxDecoration(
                    color: tapSelectedColor
                        .withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      customer.name
                          .trim()
                          .isNotEmpty
                          ? customer.name
                          .trim()[0]
                          .toUpperCase()
                          : '?',
                      style: TextStyle(
                        fontSize: fontSize11,
                        fontFamily: fontBold,
                        color:
                        tapSelectedColor,
                      ),
                    ),
                  ),
                ),

                SizedBox(width: 0.8.w),

                // Customer details
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        customer.name,
                        maxLines: 1,
                        overflow:
                        TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: fontSize10,
                          fontFamily: fontBold,
                          color:
                          gBlackColor,
                        ),
                      ),

                      SizedBox(
                        height: 0.2.h,
                      ),

                      Text(
                        customer.phone,
                        maxLines: 1,
                        overflow:
                        TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: fontSize08,
                          fontFamily:
                          fontBook,
                          color:
                          gHintTextColor,
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(width: 1.w),

                // Stats
                Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${customer.orderCount} Orders',
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: fontSize09,
                        fontFamily:
                        fontBold,
                        color:
                        tapSelectedColor,
                      ),
                    ),

                    Text(
                      '${customer.totalQuantity} Items',
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: fontSize08,
                        fontFamily:
                        fontBook,
                        color:
                        gHintTextColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            SizedBox(height: 0.8.h),

            _buildDateList(customer),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // DATE LIST
  // ===========================================================================

  Widget _buildDateList(
      RepeatProductCustomerSummary customer,
      ) {
    return Column(
      children: customer.dates
          .asMap()
          .entries
          .map(
            (entry) {
          final date = entry.value;

          return Container(
            margin: EdgeInsets.only(
              bottom: 0.55.h,
            ),
            padding: EdgeInsets.symmetric(
              horizontal: 0.8.w,
              vertical: 0.8.h,
            ),
            decoration: BoxDecoration(
              color: gTapColor.withValues(
                alpha: 0.7,
              ),
              borderRadius:
              BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Container(
                  height: 3.4.h,
                  width: 3.4.h,
                  decoration: BoxDecoration(
                    color: tapSelectedColor
                        .withValues(alpha: 0.1),
                    borderRadius:
                    BorderRadius.circular(9),
                  ),
                  child: Icon(
                    Icons.calendar_month_rounded,
                    size: 1.7.h,
                    color: tapSelectedColor,
                  ),
                ),

                SizedBox(width: 0.8.w),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat(
                          'dd MMM yyyy',
                        ).format(date.date),
                        maxLines: 1,
                        overflow:
                        TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: fontSize09,
                          fontFamily:
                          fontBold,
                          color:
                          gBlackColor,
                        ),
                      ),

                      SizedBox(
                        height: 0.2.h,
                      ),

                      Text(
                        '${date.orderCount} '
                            '${date.orderCount == 1 ? 'Order' : 'Orders'} • '
                            '${date.totalQuantity} Items',
                        maxLines: 1,
                        overflow:
                        TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: fontSize08,
                          fontFamily:
                          fontBook,
                          color:
                          gHintTextColor,
                        ),
                      ),
                    ],
                  ),
                ),

                // SizedBox(width: 0.5.w),
                //
                // Icon(
                //   Icons.arrow_forward_ios_rounded,
                //   size: 1.4.h,
                //   color: gHintTextColor,
                // ),
              ],
            ),
          );
        },
      ).toList(),
    );
  }
}

// ============================================================================
// SMALL INFO
// ============================================================================

class _SmallInfo extends StatelessWidget {
  final IconData icon;
  final String text;

  const _SmallInfo({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 1.5.h,
          color: gHintTextColor,
        ),

        SizedBox(width: 0.3.w),

        Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: fontSize08,
            fontFamily: fontBook,
            color: gHintTextColor,
          ),
        ),
      ],
    );
  }
}