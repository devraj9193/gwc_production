import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:intl/intl.dart';

import '../../controller/providers/search_filter_provider.dart';
import '../../utils/constants.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/common_search_bar.dart';
import '../../widgets/text_field_widgets/common_drop_down.dart';
import '../button/common_circle_icon_button.dart';

class SearchFilterBar<T> extends StatelessWidget {
  final SearchFilterProvider<T> provider;
  final bool isPending;
  final VoidCallback? isOnSummary;
  final VoidCallback? isMonthSummary;
  final Widget? child;
  final bool itemNameFilter;
  final bool showStatusFilter;
  final VoidCallback? onSearchClose;
  final bool showDoctorFilter;

  const SearchFilterBar({
    super.key,
    required this.provider,
    this.isPending = false,
    this.showStatusFilter = false,
    this.isOnSummary,
    this.isMonthSummary,
    this.child,
    this.itemNameFilter = false,
    this.onSearchClose, this.showDoctorFilter = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: 1.h,
        horizontal: 2.5.w,
      ),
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
        isPending
            ? _pendingActions(context)
            : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (child != null) ...[
                  child!,
                  SizedBox(width: 1.w),
                ],
                if (showDoctorFilter) ...[
                  _doctorDropdown(context),
                  SizedBox(width: 1.w),
                ],
                _courierDropdown(context),
                if (showStatusFilter) ...[
                  SizedBox(width: 1.w),
                  _statusDropdown(context),
                ],
              ],
            ),
        // Row(
        //         children: [
        //           if (child != null) ...[
        //             child!,
        //             SizedBox(width: 1.w),
        //           ],
        //           _courierDropdown(context),
        //           if (showStatusFilter) ...[
        //             SizedBox(width: 1.w),
        //             _statusDropdown(context),
        //           ],
        //         ],
        //       ),
      ],
    );
  }

  Widget _dateText() {
    return SelectableText(
      provider.selectedDate == null
          ? ''
          : DateFormat('dd MMM yyyy').format(
              provider.selectedDate!,
            ),
      style: _textStyle(),
    );
  }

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
        if (itemNameFilter) ...[
          _itemNameDropdown(context),
          SizedBox(width: 1.w),
        ],
        if (isMonthSummary != null) ...[
          CommonCircleIconButton(
            icon: Icons.summarize,
            tooltip: "Month Summary",
            onTap: isMonthSummary,
          ),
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

            if (date != null) {
              provider.setSelectedDate(date);
            }
          },
        ),
      ],
    );
  }

  Widget _courierDropdown(BuildContext context) {
    final isDesktop = ResponsiveHelper(context).isDesktop;

    return CommonDropdown(
      fullWidth: isDesktop ? 25.w : 40.w,
      label: '',
      value: provider.selectedCourier,
      contentPaddingHeight: isDesktop ? 1.5 : 0.6,
      priority: provider.courierNames,
      showCheckIcon: false,
      isFullBorder: true,
      onChanged: (v) => v != null ? provider.setSelectedCourier(v) : null,
    );
  }

  Widget _statusDropdown(BuildContext context) {
    final isDesktop = ResponsiveHelper(context).isDesktop;

    return CommonDropdown(
      fullWidth: isDesktop ? 25.w : 40.w,
      label: '',
      contentPaddingHeight: isDesktop ? 1.5 : 0.6,
      value: provider.selectedStatus,
      priority: provider.statusNames,
      showCheckIcon: false,
      isFullBorder: true,
      onChanged: (v) => v != null ? provider.setStatus(v) : null,
    );
  }

  Widget _doctorDropdown(BuildContext context) {
    final isDesktop = ResponsiveHelper(context).isDesktop;

    return CommonDropdown(
      fullWidth: isDesktop ? 25.w : 40.w,
      label: '',
      value: provider.selectedDoctor,
      contentPaddingHeight: isDesktop ? 1.5 : 0.6,
      priority: provider.doctorNames,
      showCheckIcon: false,
      isFullBorder: true,
      onChanged: (v) {
        if (v != null) provider.setSelectedDoctor(v);
      },
    );
  }

  Widget _itemNameDropdown(BuildContext context) {
    final isDesktop = ResponsiveHelper(context).isDesktop;

    return CommonDropdown(
      fullWidth: isDesktop ? 25.w : 40.w,
      label: '',
      contentPaddingHeight: isDesktop ? 1.5 : 0.6,
      value: provider.selectedItemName,
      priority: provider.itemNames,
      showCheckIcon: false,
      isFullBorder: true,
      onChanged: (v) => v != null ? provider.setSelectedItemName(v) : null,
    );
  }

  TextStyle _textStyle() {
    return TextStyle(
      fontSize: fontSize11,
      fontFamily: fontMedium,
      color: gBlackColor,
    );
  }
}
