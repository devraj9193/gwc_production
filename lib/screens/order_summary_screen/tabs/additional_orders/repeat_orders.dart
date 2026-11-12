import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../controller/providers/additional_orders_provider.dart';
import '../../../../utils/common_screen_widget.dart';
import '../../../../utils/constants.dart';

class RepeatOrders extends StatelessWidget {
  const RepeatOrders({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AdditionalOrdersProvider>(
      builder: (context, provider, _) {
        final repeatUsers =
        provider.getRepeatOrderSummary();

        if (repeatUsers.isEmpty) {
          return _buildEmptyState();
        }

        return Container(
          color: gTapColor,
          child: Column(
            children: [
              _buildHeader(repeatUsers),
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
                  itemCount: repeatUsers.length,
                  itemBuilder: (context, index) {
                    return _RepeatUserCard(
                      user: repeatUsers[index],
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

  // ---------------------------------------------------------------------------
  // HEADER
  // ---------------------------------------------------------------------------

  Widget _buildHeader(
      List<RepeatOrderSummary> users,
      ) {
    final totalRepeatUsers = users.length;

    final totalRepeatOrders = users.fold<int>(
      0,
          (sum, user) => sum + user.orderCount,
    );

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
          color:
          tapSelectedColor.withValues(alpha: 0.08),
        ),
        boxShadow: [
          BoxShadow(
            color:
            Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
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
              Icons.repeat_rounded,
              color: gWhiteColor,
              size: 2.7.h,
            ),
          ),

          SizedBox(width: 1.2.w),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  'Repeat Customers',
                  style: TextStyle(
                    fontSize: fontSize12,
                    fontFamily: fontBold,
                    color: gBlackColor,
                  ),
                ),
                SizedBox(height: 0.3.h),
                Text(
                  'Customers who ordered more than once',
                  style: TextStyle(
                    fontSize: fontSize09,
                    fontFamily: fontBook,
                    color: gHintTextColor,
                  ),
                ),
              ],
            ),
          ),

          _HeaderStat(
            value: '$totalRepeatUsers',
            label: 'Customers',
          ),

          SizedBox(width: 1.5.w),

          _HeaderStat(
            value: '$totalRepeatOrders',
            label: 'Orders',
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // EMPTY
  // ---------------------------------------------------------------------------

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
                Icons.repeat_rounded,
                size: 5.h,
                color:
                tapSelectedColor.withValues(
                  alpha: 0.65,
                ),
              ),
            ),

            SizedBox(height: 2.h),

            Text(
              'No Repeat Orders Yet',
              style: TextStyle(
                fontSize: fontSize14,
                fontFamily: fontBold,
                color: gBlackColor,
              ),
            ),

            SizedBox(height: 0.7.h),

            Text(
              'Customers with multiple orders will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: fontSize10,
                fontFamily: fontBook,
                color: gHintTextColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// HEADER STAT
// =============================================================================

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
      crossAxisAlignment:
      CrossAxisAlignment.end,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: fontSize13,
            fontFamily: fontBold,
            color: tapSelectedColor,
          ),
        ),
        Text(
          label,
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

// =============================================================================
// REPEAT USER CARD
// =============================================================================

class _RepeatUserCard extends StatefulWidget {
  final RepeatOrderSummary user;
  final int index;

  const _RepeatUserCard({
    required this.user,
    required this.index,
  });

  @override
  State<_RepeatUserCard> createState() =>
      _RepeatUserCardState();
}

class _RepeatUserCardState
    extends State<_RepeatUserCard>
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
    final user = widget.user;

    return TweenAnimationBuilder<double>(
      tween:
      Tween(begin: 0.0, end: 1.0),
      duration: Duration(
        milliseconds:
        350 + (widget.index * 70),
      ),
      curve: Curves.easeOutCubic,
      builder:
          (context, value, child) {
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
        margin:
        EdgeInsets.only(bottom: 1.h),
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
              offset:
              const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius:
          BorderRadius.circular(16),
          child: Column(
            children: [
              _buildUserHeader(user),

              SizeTransition(
                sizeFactor:
                _expandAnimation,
                axisAlignment: -1,
                child: FadeTransition(
                  opacity:
                  _expandAnimation,
                  child:
                  _buildDateSections(user),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // USER HEADER
  // ===========================================================================

  Widget _buildUserHeader(
      RepeatOrderSummary user,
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
        padding: EdgeInsets.symmetric(
          horizontal: 1.4.w,
          vertical: 1.3.h,
        ),
        child: Row(
          children: [
            _buildAvatar(user),

            SizedBox(width: 1.1.w),

            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    maxLines: 1,
                    overflow:
                    TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: fontSize11,
                      fontFamily: fontBold,
                      color: gBlackColor,
                    ),
                  ),

                  SizedBox(height: 0.35.h),

                  Row(
                    children: [
                      Icon(
                        Icons.phone_outlined,
                        size: 1.45.h,
                        color:
                        gHintTextColor,
                      ),
                      SizedBox(
                          width: 0.35.w),
                      Flexible(
                        child: Text(
                          user.phone,
                          overflow:
                          TextOverflow.ellipsis,
                          style:
                          TextStyle(
                            fontSize:
                            fontSize09,
                            fontFamily:
                            fontBook,
                            color:
                            gHintTextColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            _buildMetric(
              Icons.shopping_bag_outlined,
              '${user.orderCount}',
              'Orders',
            ),

            SizedBox(width: 1.5.w),

            _buildMetric(
              Icons.inventory_2_outlined,
              '${user.totalQuantity}',
              'Items',
            ),

            SizedBox(width: 1.2.w),

            AnimatedRotation(
              turns:
              isExpanded ? 0.5 : 0,
              duration:
              const Duration(
                milliseconds: 300,
              ),
              curve:
              Curves.easeOutCubic,
              child: Container(
                height: 3.8.h,
                width: 3.8.h,
                decoration:
                BoxDecoration(
                  color:
                  tapSelectedColor
                      .withValues(
                    alpha: 0.08,
                  ),
                  shape:
                  BoxShape.circle,
                ),
                child: Icon(
                  Icons
                      .keyboard_arrow_down_rounded,
                  color:
                  tapSelectedColor,
                  size: 2.4.h,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // AVATAR
  // ===========================================================================

  Widget _buildAvatar(
      RepeatOrderSummary user,
      ) {
    final name = user.name.trim();

    final initial = name.isNotEmpty
        ? name.substring(0, 1)
        .toUpperCase()
        : '?';

    return Container(
      height: 5.2.h,
      width: 5.2.h,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin:
          Alignment.topLeft,
          end:
          Alignment.bottomRight,
          colors: [
            tapSelectedColor
                .withValues(alpha: 0.95),
            tapSelectedColor
                .withValues(alpha: 0.55),
          ],
        ),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          color: gWhiteColor,
          fontSize: fontSize13,
          fontFamily: fontBold,
        ),
      ),
    );
  }

  // ===========================================================================
  // METRIC
  // ===========================================================================

  Widget _buildMetric(
      IconData icon,
      String value,
      String label,
      ) {
    return Container(
      padding:
      EdgeInsets.symmetric(
        horizontal: 0.8.w,
        vertical: 0.7.h,
      ),
      decoration: BoxDecoration(
        color: gTapColor,
        borderRadius:
        BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 1.8.h,
            color: tapSelectedColor,
          ),

          SizedBox(height: 0.15.h),

          Text(
            value,
            style: TextStyle(
              fontSize: fontSize10,
              fontFamily: fontBold,
              color: gBlackColor,
            ),
          ),

          Text(
            label,
            style: TextStyle(
              fontSize: fontSize07,
              fontFamily: fontBook,
              color: gHintTextColor,
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // DATE SECTIONS
  // ===========================================================================

  Widget _buildDateSections(
      RepeatOrderSummary user,
      ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        1.5.w,
        0,
        1.5.w,
        1.5.h,
      ),
      child: Container(
        padding:
        EdgeInsets.all(1.2.w),
        decoration: BoxDecoration(
          color:
          gTapColor.withValues(
            alpha: 0.65,
          ),
          borderRadius:
          BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            _buildItemsHeader(user),

            SizedBox(height: 0.8.h),

            ...user.dates
                .asMap()
                .entries
                .map(
                  (entry) {
                return _buildDateSection(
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
  // ITEMS HEADER
  // ===========================================================================

  Widget _buildItemsHeader(
      RepeatOrderSummary user,
      ) {
    return Padding(
      padding:
      EdgeInsets.symmetric(
        horizontal: 0.3.w,
        vertical: 0.5.h,
      ),
      child: Row(
        children: [
          Container(
            height: 3.2.h,
            width: 3.2.h,
            decoration:
            BoxDecoration(
              color:
              tapSelectedColor
                  .withValues(
                alpha: 0.1,
              ),
              borderRadius:
              BorderRadius.circular(
                9,
              ),
            ),
            child: Icon(
              Icons.history_rounded,
              size: 1.8.h,
              color:
              tapSelectedColor,
            ),
          ),

          SizedBox(width: 0.7.w),

          Text(
            'Order History',
            style: TextStyle(
              fontSize: fontSize10,
              fontFamily: fontBold,
              color: gBlackColor,
            ),
          ),

          const Spacer(),

          Text(
            '${user.dates.length} dates',
            style: TextStyle(
              fontSize: fontSize08,
              fontFamily: fontBook,
              color: gHintTextColor,
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // DATE SECTION
  // ===========================================================================

  Widget _buildDateSection(
      RepeatDateSummary date,
      int index,
      ) {
    return TweenAnimationBuilder<double>(
      tween:
      Tween(begin: 0.0, end: 1.0),
      duration: Duration(
        milliseconds:
        250 + (index * 80),
      ),
      curve: Curves.easeOutCubic,
      builder:
          (context, value, child) {
        return Opacity(
          opacity:
          value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(
              0,
              8 * (1 - value),
            ),
            child: child,
          ),
        );
      },
      child: Container(
        margin:
        EdgeInsets.only(bottom: 0.8.h),
        padding:
        EdgeInsets.all(0.9.w),
        decoration: BoxDecoration(
          color: gWhiteColor,
          borderRadius:
          BorderRadius.circular(12),
          border: Border.all(
            color:
            Colors.black.withValues(
              alpha: 0.045,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            _buildDateHeader(date),

            SizedBox(height: 0.7.h),

            ...date.products
                .asMap()
                .entries
                .map(
                  (entry) {
                return _buildProductRow(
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
  // DATE HEADER
  // ===========================================================================

  Widget _buildDateHeader(
      RepeatDateSummary date,
      ) {
    return Container(
      padding:
      EdgeInsets.symmetric(
        horizontal: 0.8.w,
        vertical: 0.7.h,
      ),
      decoration: BoxDecoration(
        color:
        tapSelectedColor.withValues(
          alpha: 0.07,
        ),
        borderRadius:
        BorderRadius.circular(9),
      ),
      child: Row(
        children: [
          Container(
            height: 3.3.h,
            width: 3.3.h,
            decoration:
            BoxDecoration(
              color:
              tapSelectedColor
                  .withValues(
                alpha: 0.12,
              ),
              borderRadius:
              BorderRadius.circular(
                9,
              ),
            ),
            child: Icon(
              Icons
                  .calendar_month_rounded,
              color:
              tapSelectedColor,
              size: 1.7.h,
            ),
          ),

          SizedBox(width: 0.7.w),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat("dd MMM yyyy").format(date.date),
                  style: TextStyle(
                    fontSize:
                    fontSize10,
                    fontFamily:
                    fontBold,
                    color:
                    gBlackColor,
                  ),
                ),

                SizedBox(
                    height: 0.15.h),

                Text(
                  '${date.orderCount} order${date.orderCount == 1 ? '' : 's'} • '
                      '${date.totalQuantity} item${date.totalQuantity == 1 ? '' : 's'}',
                  style: TextStyle(
                    fontSize:
                    fontSize08,
                    fontFamily:
                    fontBook,
                    color:
                    gHintTextColor,
                  ),
                ),
              ],
            ),
          ),

          Container(
            padding:
            EdgeInsets.symmetric(
              horizontal: 0.7.w,
              vertical: 0.45.h,
            ),
            decoration:
            BoxDecoration(
              color:
              tapSelectedColor
                  .withValues(
                alpha: 0.1,
              ),
              borderRadius:
              BorderRadius.circular(
                7,
              ),
            ),
            child: Text(
              '${date.products.length} products',
              style: TextStyle(
                fontSize: fontSize07,
                fontFamily: fontBold,
                color:
                tapSelectedColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // PRODUCT ROW
  // ===========================================================================

  Widget _buildProductRow(
      RepeatProductSummary product,
      int index,
      ) {
    final hasFlavor =
        product.flavorName != null &&
            product.flavorName!
                .trim()
                .isNotEmpty;

    return Container(
      margin:
      EdgeInsets.only(bottom: 0.6.h),
      padding:
      EdgeInsets.symmetric(
        horizontal: 0.8.w,
        vertical: 0.8.h,
      ),
      decoration: BoxDecoration(
        color: gTapColor,
        borderRadius:
        BorderRadius.circular(9),
      ),
      child: Row(
        children: [
          Container(
            height: 3.4.h,
            width: 3.4.h,
            decoration:
            BoxDecoration(
              color:
              tapSelectedColor
                  .withValues(
                alpha: 0.08,
              ),
              borderRadius:
              BorderRadius.circular(
                8,
              ),
            ),
            child: Center(
              child: Text(
                '${index + 1}',
                style: TextStyle(
                  fontSize:
                  fontSize09,
                  fontFamily:
                  fontBold,
                  color:
                  tapSelectedColor,
                ),
              ),
            ),
          ),

          SizedBox(width: 0.8.w),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  product.productName,
                  maxLines: 2,
                  overflow:
                  TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize:
                    fontSize10,
                    fontFamily:
                    fontBold,
                    color:
                    gBlackColor,
                  ),
                ),

                if (hasFlavor) ...[
                  SizedBox(
                      height: 0.25.h),

                  Row(
                    children: [
                      Icon(
                        Icons
                            .local_florist_outlined,
                        size: 1.2.h,
                        color:
                        tapSelectedColor,
                      ),

                      SizedBox(
                          width: 0.3.w),

                      Expanded(
                        child: Text(
                          product
                              .flavorName!,
                          maxLines: 1,
                          overflow:
                          TextOverflow
                              .ellipsis,
                          style:
                          TextStyle(
                            fontSize:
                            fontSize08,
                            fontFamily:
                            fontBook,
                            color:
                            tapSelectedColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          SizedBox(width: 1.w),

          Container(
            padding:
            EdgeInsets.symmetric(
              horizontal: 0.8.w,
              vertical: 0.55.h,
            ),
            decoration:
            BoxDecoration(
              color:
              tapSelectedColor
                  .withValues(
                alpha: 0.08,
              ),
              borderRadius:
              BorderRadius.circular(
                8,
              ),
            ),
            child: Text(
              '× ${product.quantity}',
              style: TextStyle(
                fontSize: fontSize09,
                fontFamily: fontBold,
                color:
                tapSelectedColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}