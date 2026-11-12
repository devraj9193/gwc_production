import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../controller/model/procurement_models/dl_model.dart';
import '../../../controller/providers/procurement_provider.dart';
import '../../../utils/common_utils.dart';
import '../../../utils/constants.dart';
import '../../../utils/navigation_helper.dart';
import '../../../widgets/common_dialog.dart';
import '../../../widgets/list_widgets/common_header_filter.dart';
import '../../../widgets/loading_indicator.dart';
import '../../../widgets/no_data.dart';
import '../../../widgets/table_widgets/cell_widget.dart';
import '../../../widgets/table_widgets/common_table.dart';
import '../grn_screens/items_popup.dart';
import 'change_status_popup.dart';
import 'create_logistics.dart';
import 'notes_popup_widget.dart';

class LogisticsScreen extends StatefulWidget {
  final int tapIndex;
  const LogisticsScreen({super.key, required this.tapIndex});

  @override
  State<LogisticsScreen> createState() => _LogisticsScreenState();
}

class _LogisticsScreenState extends State<LogisticsScreen> {
  final TextEditingController searchCtrl = TextEditingController();
  String? selectedDispatchType;
  List<String> dispatchTypes = ['All Type', "Partial", "Full"];

  final List<Map<String, String>> dummyNotes = [
    {"date": "2025-10-17 00:32:58", "user": "Priyanka", "message": "hey"},
    {"date": "2025-10-17 00:54:55", "user": "Priyanka", "message": "testing"},
    {
      "date": "2025-10-18 09:15:21",
      "user": "Nagaraj",
      "message": "Invoice verified successfully."
    },
    {
      "date": "2025-10-18 10:02:11",
      "user": "Admin",
      "message": "Payment confirmation pending."
    },
  ];

  int selectedIndex = 0;
  final double rowHeight = 56;

  DateTime? fromDate;
  DateTime? toDate;
  bool isCustomDateSelected = false;

  List<DlItems> filteredList = [];

  @override
  void initState() {
    super.initState();

    final today = DateTime.now();
    fromDate = DateTime(today.year - 1, today.month, today.day);
    toDate = DateTime(today.year, today.month, today.day);

    searchCtrl.addListener(_applySearch);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = Provider.of<ProcurementProvider>(context, listen: false);

      await provider.fetchDlList(
        context,
        fromDate: fromDate!,
        toDate: toDate!,
      );

      _applySearch();
    });
  }

  @override
  void dispose() {
    searchCtrl.dispose();
    super.dispose();
  }

  List<DlItems> _getCurrentList(ProcurementProvider provider) {
    switch (selectedIndex) {
      case 0:
        return provider.readyToDispatch;
      case 1:
        return provider.inTransit;
      case 2:
        return provider.delivered;
      case 3:
        return provider.partiallyDelivered;
      case 4:
        return provider.delayed;
      case 5:
        return provider.deliveryFailed;
      default:
        return [];
    }
  }

  void _applySearch() {
    final provider = Provider.of<ProcurementProvider>(context, listen: false);

    final baseList = _getCurrentList(provider);
    final query = searchCtrl.text.toLowerCase();

    setState(() {
      filteredList = baseList.where((e) {
        final matchesSearch =
            (e.purchaseOrder?.pONo ?? '').toLowerCase().contains(query) ||
                (e.vendor?.name ?? '').toLowerCase().contains(query) ||
                (e.dispatchDetails?.vehicleNumber ?? '')
                    .toLowerCase()
                    .contains(query);

        final matchesDispatchType = selectedDispatchType == null ||
            selectedDispatchType == "All Type" ||
            (e.dispatchType ?? "").toLowerCase() ==
                selectedDispatchType!.toLowerCase();

        return matchesSearch && matchesDispatchType;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProcurementProvider>(context);

    if (provider.isLoading(LoadingType.dispatch)) {
      return LoadingIndicator();
    }

    final currentList = _getCurrentList(provider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CommonFilterHeader(
          segments: provider.logisticsStatus,
          segmentCounts: [
            provider.readyToDispatch.length,
            provider.inTransit.length,
            provider.delivered.length,
            provider.partiallyDelivered.length,
            provider.delayed.length,
            provider.deliveryFailed.length,
          ],
          selectedIndex: selectedIndex,
          onSegmentChanged: (index) {
            setState(() {
              selectedIndex = index;
            });
            _applySearch();
          },
          fromDate: fromDate!,
          toDate: toDate!,
          isCustomDateSelected: isCustomDateSelected,
          onDateChanged: (from, to) async {
            setState(() {
              fromDate = from;
              toDate = to;
              isCustomDateSelected = true;
            });

            await provider.fetchDlList(
              context,
              fromDate: fromDate!,
              toDate: toDate!,
            );

            _applySearch();
          },
          onDateReset: _resetToInitialDate,
          searchController: searchCtrl,
          onSearchClear: () {
            setState(() => searchCtrl.clear());
          },
          onAdd: () {
            NavigationHelper.push(
                context, CreateLogistics(tapIndex: widget.tapIndex));
          },
          dispatchTypes: dispatchTypes,
          selectedDispatchType: selectedDispatchType,
          onDispatchTypeChanged: (value) {
            setState(() {
              selectedDispatchType = value;
            });
            _applySearch();
          },
        ),
        Expanded(
          child: currentList.isEmpty
              ? const Center(child: NoData())
              : MediaQuery.sizeOf(context).width >= 900
              ? purchaseExpandableTable(provider) // Existing desktop UI
              : _buildMobileList(provider), // New mobile UI
        ),
      ],
    );
  }

  Future<void> _resetToInitialDate() async {
    final today = DateTime.now();

    setState(() {
      fromDate = DateTime(today.year, today.month - 1, today.day);
      toDate = DateTime(today.year, today.month, today.day);
      isCustomDateSelected = false;
    });

    final provider = Provider.of<ProcurementProvider>(context, listen: false);

    await provider.fetchDlList(context, fromDate: fromDate!, toDate: toDate!);
  }

  Widget purchaseExpandableTable(ProcurementProvider provider) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 1.w),
      child: Center(
        child: IntrinsicWidth(
          child: CommonTable(
            headers: const [
              "PO No",
              "Dispatch Date",
              "Vehicle Number",
              "Dispatch Type",
              "ETD",
              "Logistic Partner",
              "Action",
            ],
            columnWidths: [
              180,
              160,
              160,
              160,
              160,
              200,
              260,
            ],
            rows: filteredList.map((item) {
              return [
                CellWidget(text: item.purchaseOrder?.pONo ?? ""),
                CellWidget(
                    text: CommonDateUtils.formatApiDate(
                        item.dispatchDetails?.date ?? '')),
                CellWidget(text: item.dispatchDetails?.vehicleNumber ?? ''),
                CellWidget(
                  text: (item.dispatchType != null &&
                          item.dispatchType!.isNotEmpty)
                      ? item.dispatchType![0].toUpperCase() +
                          item.dispatchType!.substring(1).toLowerCase()
                      : '',
                ),
                CellWidget(
                    text: CommonDateUtils.formatApiDate(item.dates?.etd ?? '')),
                CellWidget(
                    text: item.dispatchDetails?.logisticPartnerName ?? ''),
                CellWidget(
                  showWidget: true,
                  trackUrl: item.dispatchDetails?.trackingId ?? '',
                  onCall: () async {
                    await provider.callVendor(
                        context: context, toNUmber: item.vendor?.phone ?? '');
                  },
                  onNotes: () {
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (context) => CommonDialog(
                        title: item.purchaseOrder?.pONo ?? '',
                        width: 60,
                        isButtons: false,
                        content: NotesPopupWidget(notes: item),
                      ),
                    );
                  },
                  onView: () {
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (context) => CommonDialog(
                        title: item.purchaseOrder?.pONo ?? '',
                        width: 60,
                        isButtons: false,
                        content: ItemsPopup(order: item.items ?? []),
                      ),
                    );
                  },
                  onChangeStatus: () {
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (context) => ChangeStatusPopup(
                          notes: item, fromDate: fromDate!, toDate: toDate!),
                    );
                  },
                ),
              ];
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileList(ProcurementProvider provider) {
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(3.w, 1.h, 3.w, 2.h),
      itemCount: filteredList.length,
      itemBuilder: (context, index) {
        final item = filteredList[index];

        final poNumber = item.purchaseOrder?.pONo ?? '-';
        final vehicle = item.dispatchDetails?.vehicleNumber ?? '-';
        final partner =
            item.dispatchDetails?.logisticPartnerName ?? '-';
        final dispatchDate = CommonDateUtils.formatApiDate(
          item.dispatchDetails?.date ?? '',
        );
        final etd = CommonDateUtils.formatApiDate(
          item.dates?.etd ?? '',
        );

        final rawType = item.dispatchType ?? '';
        final dispatchType = rawType.isEmpty
            ? '-'
            : '${rawType[0].toUpperCase()}${rawType.substring(1).toLowerCase()}';

        final trackingUrl = item.dispatchDetails?.trackingId ?? '';

        return TweenAnimationBuilder<double>(
          key: ValueKey('logistics-$poNumber-$index'),
          tween: Tween(begin: 0, end: 1),
          duration: Duration(milliseconds: 220 + index * 40),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) {
            return Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, 8 * (1 - value)),
                child: child,
              ),
            );
          },
          child: Container(
            margin: EdgeInsets.only(bottom: 1.5.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: gGreyColor.withAlpha(35),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(8),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // PO header
                Padding(
                  padding: EdgeInsets.all(3.w),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: gSecondaryColor.withAlpha(18),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(
                          Icons.local_shipping_outlined,
                          color: gSecondaryColor,
                          size: 22,
                        ),
                      ),
                      SizedBox(width: 3.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              poNumber,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: fontMedium,
                                fontSize: fontSize12,
                                color: gBlackColor,
                              ),
                            ),
                            SizedBox(height: 0.4.h),
                            Text(
                              'Purchase order',
                              style: TextStyle(
                                fontFamily: fontBook,
                                fontSize: fontSize09,
                                color: gHintTextColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 2.5.w,
                          vertical: 0.7.h,
                        ),
                        decoration: BoxDecoration(
                          color: gSecondaryColor.withAlpha(15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          dispatchType,
                          style: TextStyle(
                            fontFamily: fontMedium,
                            fontSize: fontSize09,
                            color: gSecondaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Divider(
                  height: 1,
                  color: gGreyColor.withAlpha(30),
                ),

                // Dispatch information
                Padding(
                  padding: EdgeInsets.all(3.w),
                  child: Column(
                    children: [
                      _logisticsDetailRow(
                        Icons.calendar_month_outlined,
                        'Dispatch date',
                        dispatchDate.isEmpty ? '-' : dispatchDate,
                      ),
                      SizedBox(height: 1.3.h),
                      _logisticsDetailRow(
                        Icons.directions_car_outlined,
                        'Vehicle number',
                        vehicle,
                      ),
                      SizedBox(height: 1.3.h),
                      _logisticsDetailRow(
                        Icons.schedule_outlined,
                        'ETD',
                        etd.isEmpty ? '-' : etd,
                      ),
                      SizedBox(height: 1.3.h),
                      _logisticsDetailRow(
                        Icons.business_outlined,
                        'Logistic partner',
                        partner,
                      ),
                    ],
                  ),
                ),

                // Existing actions
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 2.w,
                    vertical: 0.5.h,
                  ),
                  decoration: BoxDecoration(
                    color: gBgColor.withAlpha(150),
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(14),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (trackingUrl.isNotEmpty)
                        IconButton(
                          tooltip: 'Track shipment',
                          onPressed: () async {
                            debugPrint("Track url : $trackingUrl");
                            await launchUrl(
                              Uri.parse(trackingUrl!),
                              webOnlyWindowName: '_blank',
                            );
                          },
                          icon: Icon(
                            Icons.location_searching_rounded,
                            color: gSecondaryColor,
                            size: 20,
                          ),
                        ),
                      IconButton(
                        tooltip: 'Call vendor',
                        onPressed: () {
                          provider.callVendor(
                            context: context,
                            toNUmber: item.vendor?.phone ?? '',
                          );
                        },
                        icon: Icon(
                          Icons.call_outlined,
                          color: gSecondaryColor,
                          size: 20,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Notes',
                        onPressed: () {
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (dialogContext) => CommonDialog(
                              title: poNumber,
                              width: 60,
                              isButtons: false,
                              content: NotesPopupWidget(notes: item),
                            ),
                          );
                        },
                        icon: Icon(
                          Icons.sticky_note_2_outlined,
                          color: gSecondaryColor,
                          size: 20,
                        ),
                      ),
                      IconButton(
                        tooltip: 'View items',
                        onPressed: () {
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (dialogContext) => CommonDialog(
                              title: poNumber,
                              width: 60,
                              isButtons: false,
                              content: ItemsPopup(
                                order: item.items ?? [],
                              ),
                            ),
                          );
                        },
                        icon: Icon(
                          Icons.visibility_outlined,
                          color: gSecondaryColor,
                          size: 20,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Change status',
                        onPressed: () {
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (_) => ChangeStatusPopup(
                              notes: item,
                              fromDate: fromDate!,
                              toDate: toDate!,
                            ),
                          );
                        },
                        icon: Icon(
                          Icons.edit_note_rounded,
                          color: gSecondaryColor,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _logisticsDetailRow(
      IconData icon,
      String label,
      String value,
      ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 17,
          color: gHintTextColor,
        ),
        SizedBox(width: 2.w),
        SizedBox(
          width: 30.w,
          child: Text(
            label,
            style: TextStyle(
              fontFamily: fontBook,
              fontSize: fontSize10,
              color: gHintTextColor,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontFamily: fontMedium,
              fontSize: fontSize10,
              color: gBlackColor,
            ),
          ),
        ),
      ],
    );
  }
}
