import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/utils/shipping_member_storage.dart';

import '../../../common_widget/button/button_widget.dart';
import '../../../controller/model/custom_orders_temp_models/get_custom_orders_temp_model.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/common_utils.dart';
import '../../../utils/constants.dart';
import '../../../widgets/common_card.dart';
import '../../../widgets/common_divider.dart';
import '../../../widgets/common_search_bar.dart';
import '../widgets/order_time_line.dart';

class OrderSearchTab extends StatefulWidget {
  final List<CustomOrdersTempList> item;
  const OrderSearchTab({super.key, required this.item});

  @override
  State<OrderSearchTab> createState() => _OrderSearchTabState();
}

class _OrderSearchTabState extends State<OrderSearchTab> {
  final TextEditingController searchController = TextEditingController();

  List<CustomOrdersTempList> filteredOrders = [];

  bool searched = false;

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void _filterOrders() {
    final query = searchController.text.trim().toLowerCase();

    if (query.isEmpty) {
      setState(() {
        searched = false;
        filteredOrders.clear();
      });
      return;
    }

    final result = widget.item.where((order) {
      return (order.name ?? "").toLowerCase().contains(query) ||
          (order.phone ?? "").toLowerCase().contains(query) ||
          (order.email ?? "").toLowerCase().contains(query);
    }).toList();

    setState(() {
      searched = true;
      filteredOrders = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 2.h),
        _buildSearchHeader(),
        Expanded(
          child: !searched
              ? _buildEmptyWidget()
              : filteredOrders.isEmpty
                  ? _buildEmptyWidget()
                  : ListView.builder(
                      itemCount: filteredOrders.length,
                      padding:
                          EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
                      itemBuilder: (_, index) {
                        return _buildMainView(filteredOrders[index]);
                      },
                    ),
        )
      ],
    );
  }

  Widget _buildSearchHeader() {
    return CommonCard(
      borderRadius: 16,
      elevation: 2,
      margin: EdgeInsets.symmetric(horizontal: 2.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: gSecondaryColor.withAlpha(30),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.manage_search_rounded,
                  color: gSecondaryColor,
                  size: 22,
                ),
              ),
              SizedBox(width: 1.2.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Order Search",
                      style: TextStyle(
                        fontSize: fontSize15,
                        fontFamily: fontBold,
                        color: gBlackColor,
                      ),
                    ),
                    SizedBox(height: .3.h),
                    Text(
                      "Search using Customer Name, Mobile Number or Email",
                      style: TextStyle(
                        fontSize: fontSize10,
                        fontFamily: fontBook,
                        color: gHintTextColor,
                      ),
                    ),
                  ],
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: searched
                    ? Chip(
                        key: ValueKey(searchController.text),
                        backgroundColor: gSecondaryColor.withAlpha(30),
                        avatar: const Icon(
                          Icons.search,
                          size: 18,
                          color: gSecondaryColor,
                        ),
                        label: Text(
                          "${filteredOrders.length} Found",
                          style: TextStyle(
                              fontFamily: fontMedium,
                              color: gSecondaryColor,
                              fontSize: fontSize10),
                        ),
                      )
                    : const SizedBox(),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Row(
            children: [
              Expanded(
                child: CommonSearchBar(
                  controller: searchController,
                  width: double.maxFinite,
                  hintText: "Search by Name / Mobile / Email",
                  onFieldSubmitted: (_) {
                    _filterOrders();
                  },
                ),
              ),
              SizedBox(width: 1.w),
              ButtonWidget(
                icon: Icons.search,
                text: "Search",
                onPressed: _filterOrders,
                isLoading: false,
                radius: 8,
                buttonHeight: 5.h,
              ),
            ],
          ),
        ],
      ),
    )
        .animate()
        .fade(duration: 400.ms)
        .slideY(begin: -.15, end: 0, duration: 450.ms);
  }

  Widget _buildMainView(CustomOrdersTempList order) {
    final adminValue = ShippingMemberStorage.doctorAdminValue;
    final canSee = ShippingMemberStorage.canSeePhoneEmail;

    print('SHOW: canSeePhoneEmail=$canSee, doctorAdminValue=$adminValue');
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 250),
      tween: Tween(begin: .95, end: 1),
      builder: (_, value, child) => Transform.scale(
        scale: value,
        child: Opacity(opacity: value, child: child),
      ),
      child: CommonCard(
        margin: EdgeInsets.only(bottom: 2.h),
        borderRadius: 12,
        elevation: 2,
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SelectableText(
                        order.name ?? "",
                        style: AllListText().headingText(),
                      ),
                      SelectableText(
                        ItemNameFormatter.format(order.itemName),
                        style:
                            AllListText().subHeadingText(clr: gSecondaryColor),
                      ),
                      if (ShippingMemberStorage.canSeePhoneEmail)
                        SelectableText(
                          "${order.phone ?? " - "} | ${order.email ?? "-"}",
                          style: AllListText().subHeadingText(),
                        ),
                    ],
                  ),
                ),
                priceChip(order),
                statusChip(order.status),
              ],
            ),
            const CommonDivider(),
            OrderTimeline(
              createdAt: order.createdAt,
              approvedDate: order.approvedDate,
              packedDate: order.packedDate,
              dispatchedDate: order.dispatchedDate,
            ),
          ],
        ),
      ),
    );
  }

  Widget priceChip(CustomOrdersTempList order) {
    String amount = "";

    if (order.adjustedPrice != null &&
        order.adjustedPrice != "null" &&
        order.adjustedPrice!.isNotEmpty &&
        order.adjustedPrice != "0") {
      amount = order.adjustedPrice!;
    } else if (order.price != null &&
        order.price != "null" &&
        order.price!.isNotEmpty &&
        order.price != "0") {
      amount = order.price!;
    } else {
      amount = "-";
    }

    return CommonCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      backgroundColor: Colors.green.shade50,
      borderRadius: 6,
      elevation: 0,
      borderClr: Colors.green.shade200,
      margin: EdgeInsets.zero,
      child: Text(
        amount == "-" ? "-" : "₹ $amount",
        style: TextStyle(
          color: Colors.green.shade700,
          fontFamily: fontBold,
          fontSize: fontSize08,
        ),
      ),
    );
  }

  Widget statusChip(String? status) {
    String displayStatus;

    if (status == null ||
        status.toString().trim().isEmpty ||
        status.toString().toLowerCase() == "null") {
      displayStatus = "Not Yet Dispatched";
    } else if (status == "1") {
      displayStatus = "Partner Assigned";
    } else {
      displayStatus = status;
    }

    return CommonCard(
      elevation: 0,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      backgroundColor: Colors.green.shade50,
      borderRadius: 6,
      borderClr: Colors.green.shade200,
      margin: EdgeInsets.only(left: 1.w),
      child: Text(
        displayStatus,
        style: TextStyle(
          color: Colors.green.shade700,
          fontFamily: fontBold,
          fontSize: fontSize08,
        ),
      ),
    );
  }

  String getDropdownStatus(String? status) {
    if (status == "1") return "NEW";
    return status ?? "-";
  }

  Widget _buildEmptyWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 700),
            tween: Tween(begin: .7, end: 1),
            curve: Curves.easeOutBack,
            builder: (_, value, child) {
              return Transform.scale(
                scale: value,
                child: child,
              );
            },
            child: Container(
              height: 110,
              width: 110,
              decoration: BoxDecoration(
                color: gSecondaryColor.withAlpha(20),
                shape: BoxShape.circle,
              ),
              child: Icon(
                searched
                    ? Icons.search_off_rounded
                    : Icons.manage_search_rounded,
                size: 55,
                color: gSecondaryColor,
              ),
            ),
          ),
          SizedBox(height: 3.h),
          Text(
            searched ? "No Matching Orders" : "Search Customer Orders",
            style: TextStyle(
              fontFamily: fontBold,
              fontSize: fontSize15,
              color: gBlackColor,
            ),
          ),
          SizedBox(height: .8.h),
          SizedBox(
            width: 30.w,
            child: Text(
              searched
                  ? "Try searching using another customer name, mobile number or email."
                  : "Enter customer name, mobile number or email to find an order instantly.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: fontBook,
                fontSize: fontSize10,
                color: gHintTextColor,
                height: 1.6,
              ),
            ),
          ),
          SizedBox(height: 3.h),
          if (searched)
            ElevatedButton.icon(
              onPressed: () {
                searchController.clear();
                _filterOrders();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: gSecondaryColor,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(
                  horizontal: 2.w,
                  vertical: 1.3.h,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.refresh),
              label: const Text("Clear Search"),
            ),
        ],
      ),
    ).animate().fade(duration: 400.ms);
  }
}
