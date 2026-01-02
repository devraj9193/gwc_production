import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/widgets/common_tooltip_widget.dart';
import 'package:intl/intl.dart';

import '../../controller/providers/search_filter_provider.dart';
import '../../screens/profile_screens/purchase_list_screens/create_purchase_request/widgets/common_drop_down.dart';
import '../../utils/constants.dart';
import '../../utils/opacity_to_alpha.dart';
import '../../widgets/common_search_bar.dart';

class SearchFilterBar<T> extends StatelessWidget {
  final SearchFilterProvider<T> provider;
  final bool isPending;
  final VoidCallback? isOnSummary;

  const SearchFilterBar({
    super.key,
    required this.provider,
    this.isPending = false,
    this.isOnSummary,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 2.5.w),
      child: Row(
        children: [
          /// LEFT AREA
          Expanded(
            child: provider.isSearchMode
                ? CommonSearchBar(
                    controller: provider.searchController,
                    autoFocus: true,
                    onClear: provider.searchController.clear,
                  )
                : _normalView(context),
          ),

          SizedBox(width: 1.w),

          /// SEARCH ICON
          GestureDetector(
            onTap: provider.toggleSearchMode,
            child: _circleIcon(provider.searchIcon, "Search"),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  Widget _normalView(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        isPending ? _dateText() : _courierText(),
        isPending ? _pendingActions(context) : _courierDropdown(context),
      ],
    );
  }

  Widget _courierText() => Text(
        provider.selectedCourier,
        style: _textStyle(),
      );

  Widget _dateText() => Text(
        provider.selectedDate == null
            ? ''
            : DateFormat('dd MMM yyyy').format(provider.selectedDate!),
        style: _textStyle(),
      );

  Widget _pendingActions(BuildContext context) {
    if (provider.selectedDate != null) {
      return GestureDetector(
        onTap: provider.clearSelectedDate,
        child: _circleIcon(Icons.close, "Close"),
      );
    }

    return Row(
      children: [
        if (isOnSummary != null) ...[
          GestureDetector(
            onTap: isOnSummary,
            child: _circleIcon(Icons.summarize_outlined, "Summary"),
          ),
          SizedBox(width: 1.w),
        ],
        GestureDetector(
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: DateTime.now(),
              firstDate: DateTime(2000),
              lastDate: DateTime.now(),
            );
            if (date != null) provider.setSelectedDate(date);
          },
          child: _circleIcon(Icons.date_range_outlined, "Date Filter"),
        ),
      ],
    );
  }

  Widget _courierDropdown(BuildContext context) {
    return SizedBox(
      width: MediaQuery.of(context).size.shortestSide < 600 ? 40.w : 20.w,
      child: CommonDropdown(
        label: '',
        value: provider.selectedCourier,
        priority: provider.courierNames,
        showCheckIcon: false,
        isFullBorder: true,
        onChanged: (v) => v != null ? provider.setSelectedCourier(v) : null,
      ),
    );
  }

  // ─────────────────────────────────────────────
  Widget _circleIcon(IconData icon, String message) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
            color: newLightGreyColor.withAlpha(AlphaHelper.fromOpacity(0.5))
        )
      ),
      child: CommonTooltipWidget(
        message: message,
        iconColor: gSecondaryColor,
        size: 2.5.h,
        isIcon: true,
        iconData: icon,
      ),
    );
  }

  TextStyle _textStyle() => TextStyle(
        fontSize: fontSize13,
        fontFamily: fontMedium,
        color: gBlackColor,
      );
}
