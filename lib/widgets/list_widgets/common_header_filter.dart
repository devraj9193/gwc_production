import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

import '../../utils/constants.dart';
import '../../utils/opacity_to_alpha.dart';
import '../../utils/responsive_helper.dart';
import '../common_search_bar.dart';
import '../action_buttons/common_action_row.dart';
import '../text_field_widgets/common_drop_down.dart';

class CommonFilterHeader extends StatefulWidget {
  final List<String> segments;
  final List<int> segmentCounts;
  final int selectedIndex;
  final Function(int) onSegmentChanged;

  final DateTime fromDate;
  final DateTime toDate;
  final bool isCustomDateSelected;
  final Function(DateTime from, DateTime to) onDateChanged;
  final VoidCallback onDateReset;
  final VoidCallback? onAdd;

  final TextEditingController searchController;
  final VoidCallback onSearchClear;

  final List<String>? dispatchTypes;
  final String? selectedDispatchType;
  final ValueChanged<String?>? onDispatchTypeChanged;

  const CommonFilterHeader({
    super.key,
    required this.segments,
    required this.segmentCounts,
    required this.selectedIndex,
    required this.onSegmentChanged,
    required this.fromDate,
    required this.toDate,
    this.onAdd,
    required this.isCustomDateSelected,
    required this.onDateChanged,
    required this.onDateReset,
    required this.searchController,
    required this.onSearchClear,
    this.dispatchTypes,
    this.selectedDispatchType,
    this.onDispatchTypeChanged,
  });

  @override
  State<CommonFilterHeader> createState() => _CommonFilterHeaderState();
}

class _CommonFilterHeaderState extends State<CommonFilterHeader> {
  void _openDateRangePicker() {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          backgroundColor: gWhiteColor,
          title: const Text("Select Date Range"),
          content: SizedBox(
            width: 450,
            height: 350,
            child: SfDateRangePicker(
              selectionMode: DateRangePickerSelectionMode.range,
              showActionButtons: true,
              selectionColor: gSecondaryColor,
              rangeSelectionColor:
                  gSecondaryColor.withAlpha(AlphaHelper.fromOpacity(0.2)),
              onSubmit: (value) {
                if (value is PickerDateRange) {
                  final from = value.startDate!;
                  final to = value.endDate ?? value.startDate!;
                  widget.onDateChanged(from, to);
                }
                Navigator.pop(context);
              },
              onCancel: () => Navigator.pop(context),
            ),
          ),
        );
      },
    );
  }

  /// ================= TAB STYLE SELECTOR =================
  Widget _segmentWidget() {
    return DefaultTabController(
      length: widget.segments.length,
      initialIndex: widget.selectedIndex,
      child: SizedBox(
        height: 44,
        child: Card(
          color: gWhiteColor,
          elevation: 1,
          shadowColor: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.8)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(
              color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
              width: 1,
            ),
          ),
          child: TabBar(
            isScrollable: true,
            dividerColor: Colors.transparent,
            onTap: widget.onSegmentChanged,
            tabAlignment: TabAlignment.start,
            indicator: BoxDecoration(
              color: gSecondaryColor,
              borderRadius: BorderRadius.circular(6),
            ),
            indicatorSize: TabBarIndicatorSize.tab,
            labelColor: gWhiteColor,
            unselectedLabelColor: gBlackColor,
            labelStyle: TextStyle(
              fontSize: fontSize12,
              fontFamily: fontMedium,
            ),
            unselectedLabelStyle: TextStyle(
              fontSize: fontSize10,
              fontFamily: fontBook,
            ),
            tabs: List.generate(widget.segments.length, (i) {
              return Tab(
                child: Text(
                  "${widget.segments[i]} (${widget.segmentCounts[i]})",
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  /// ================= DATE + SEARCH =================
  Widget _dateAndSearchWidget() {
    return CommonTopActionBar(
      dropdown1: GestureDetector(
        onTap: _openDateRangePicker,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: gWhiteColor,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.date_range, color: gSecondaryColor, size: 18),
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 180),
                child: Text(
                  "${widget.fromDate.year}-${widget.fromDate.month.toString().padLeft(2, '0')}-${widget.fromDate.day.toString().padLeft(2, '0')} "
                  "to "
                  "${widget.toDate.year}-${widget.toDate.month.toString().padLeft(2, '0')}-${widget.toDate.day.toString().padLeft(2, '0')}",
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: fontSize10),
                ),
              ),
              if (widget.isCustomDateSelected) ...[
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: widget.onDateReset,
                  child: Icon(Icons.close, size: 16, color: gGreyColor),
                )
              ],
            ],
          ),
        ),
      ),
      dropdown2: widget.onDispatchTypeChanged != null
          ? CommonDropdown(
              fullWidth: ResponsiveHelper(context).isDesktop ? 20.w : 30.w,
              contentPaddingHeight:
                  ResponsiveHelper(context).isDesktop ? 1.5 : 0.6,
              label: 'Select Dispatch Type',
              isFullBorder: true,
              value: widget.selectedDispatchType ?? widget.dispatchTypes?.first,
              showCheckIcon: false,
              priority: widget.dispatchTypes ?? [],
              onChanged: widget.onDispatchTypeChanged!,
            )
          : null,
      searchWidget: CommonSearchBar(
        topPadding: 0,
        controller: widget.searchController,
        onClear: widget.onSearchClear,
      ),
      onSearchClose: widget.onSearchClear,
      onAdd: widget.onAdd,
    );
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 0.5.h),
      child: responsive.isDesktop
          ? Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: _segmentWidget()),
                SizedBox(width: 1.w),
                _dateAndSearchWidget(),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _segmentWidget(),
                SizedBox(height: 1.h),
                _dateAndSearchWidget(),
              ],
            ),
    );
  }
}
