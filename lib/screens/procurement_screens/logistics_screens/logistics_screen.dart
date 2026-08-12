import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../controller/model/procurement_models/dl_model.dart';
import '../../../controller/providers/procurement_provider.dart';
import '../../../utils/common_utils.dart';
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
              : purchaseExpandableTable(provider),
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
}
