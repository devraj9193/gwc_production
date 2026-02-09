import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:intl/intl.dart';

import '../../controller/providers/search_filter_provider.dart';
import '../../screens/profile_screens/purchase_list_screens/create_purchase_request/widgets/common_drop_down.dart';
import '../../utils/constants.dart';
import '../../widgets/common_search_bar.dart';
import '../button/common_circle_icon_button.dart';

class SearchFilterBar<T> extends StatelessWidget {
  final SearchFilterProvider<T> provider;
  final bool isPending;
  final VoidCallback? isOnSummary;
  final Widget? child;
  final Widget? itemNameFilter;
  final bool showStatusFilter;

  const SearchFilterBar({
    super.key,
    required this.provider,
    this.isPending = false,
    this.showStatusFilter = false,
    this.isOnSummary, this.child, this.itemNameFilter,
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
          CommonCircleIconButton(
            icon: provider.searchIcon,
            tooltip: "Search",
            onTap: provider.toggleSearchMode,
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
        isPending ? _dateText() : const SizedBox(),
        // isPending ? _dateText() : _courierText(),
        isPending
            ? _pendingActions(context)
            : Row(
                children: [
                  child ?? const SizedBox(),
                  _courierDropdown(context),
                  if (showStatusFilter) ...[
                    SizedBox(width: 1.w),
                    _statusDropdown(context),
                  ],
                ],
              ),
      ],
    );
  }

  Widget _courierText() => SelectableText(
        provider.selectedCourier,
        style: _textStyle(),
      );

  Widget _dateText() => SelectableText(
        provider.selectedDate == null
            ? ''
            : DateFormat('dd MMM yyyy').format(provider.selectedDate!),
        style: _textStyle(),
      );

  Widget _pendingActions(BuildContext context) {
    if (provider.selectedDate != null) {
      return CommonCircleIconButton(
        icon: Icons.close,
        tooltip: "Close",
        onTap: provider.clearSelectedDate,
      );
    }

    return Row(
      children: [
        if (itemNameFilter != null) ...[
          itemNameFilter!,
          SizedBox(width: 1.w),
        ],
        if (isOnSummary != null) ...[
          CommonCircleIconButton(
            icon: Icons.summarize_outlined,
            tooltip: "Summary",
            onTap: isOnSummary,
          ),
          SizedBox(width: 1.w),
        ],
        CommonCircleIconButton(
          icon: Icons.date_range_outlined,
          tooltip: "Date Filter",
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: DateTime.now(),
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
            );
            if (date != null) provider.setSelectedDate(date);
          },
        ),
      ],
    );
  }

  Widget _courierDropdown(BuildContext context) {
    return SizedBox(
      width: MediaQuery.of(context).size.shortestSide < 600 ? 30.w : 20.w,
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

  Widget _statusDropdown(BuildContext context) {
    return SizedBox(
      width: MediaQuery.of(context).size.shortestSide < 600 ? 30.w : 15.w,
      child: CommonDropdown(
        label: '',
        value: provider.selectedStatus,
        priority: provider.statusNames,
        showCheckIcon: false,
        isFullBorder: true,
        onChanged: (v) => v != null ? provider.setStatus(v) : null,
      ),
    );
  }

  TextStyle _textStyle() => TextStyle(
        fontSize: fontSize13,
        fontFamily: fontMedium,
        color: gBlackColor,
      );
}
