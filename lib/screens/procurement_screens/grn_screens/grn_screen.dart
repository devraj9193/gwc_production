import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../controller/model/procurement_models/grn_model.dart';
import '../../../controller/providers/procurement_provider.dart';
import '../../../utils/common_utils.dart';
import '../../../utils/navigation_helper.dart';
import '../../../widgets/common_dialog.dart';
import '../../../widgets/list_widgets/common_header_filter.dart';
import '../../../widgets/loading_indicator.dart';
import '../../../widgets/no_data.dart';
import '../../../widgets/table_widgets/cell_widget.dart';
import '../../../widgets/table_widgets/common_table.dart';
import 'create_grn.dart';
import 'grn_change_status_popup.dart';
import 'items_popup.dart';

class GrnScreen extends StatefulWidget {
  final int tapIndex;

  const GrnScreen({super.key, required this.tapIndex});

  @override
  State<GrnScreen> createState() => _GrnScreenState();
}

class _GrnScreenState extends State<GrnScreen> {
  final TextEditingController searchCtrl = TextEditingController();

  int selectedIndex = 0;
  final double rowHeight = 56;

  DateTime? fromDate;
  DateTime? toDate;
  bool isCustomDateSelected = false;

  List<GrnItems> filteredList = [];

  @override
  void initState() {
    super.initState();

    final today = DateTime.now();
    fromDate = DateTime(today.year - 1, today.month, today.day);
    toDate = DateTime(today.year, today.month, today.day);

    searchCtrl.addListener(_applySearch);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = Provider.of<ProcurementProvider>(context, listen: false);

      await provider.fetchGrnList(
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

  List<GrnItems> _getCurrentList(ProcurementProvider provider) {
    switch (selectedIndex) {
      case 0:
        return provider.received;
      case 1:
        return provider.partiallyReceived;
      // case 1:
      //   return provider.pendingQc;
      case 2:
        return provider.rejected;
      // case 3:
      //   return provider.needsClarification;
      default:
        return [];
    }
  }

  /// 🔥 SEARCH FILTER
  void _applySearch() {
    final provider = Provider.of<ProcurementProvider>(context, listen: false);

    final baseList = _getCurrentList(provider);
    final query = searchCtrl.text.toLowerCase();

    setState(() {
      if (query.isEmpty) {
        filteredList = baseList;
      } else {
        filteredList = baseList.where((e) {
          return (e.purchaseOrder?.pONo ?? '').toLowerCase().contains(query);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProcurementProvider>(context);

    if (provider.isLoading(LoadingType.grn)) {
      return LoadingIndicator();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CommonFilterHeader(
          segments: provider.grnStatus,
          segmentCounts: [
            provider.received.length,
            provider.partiallyReceived.length,
            // provider.pendingQc.length,
            provider.rejected.length,
            // provider.needsClarification.length,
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

            await provider.fetchGrnList(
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
            NavigationHelper.push(context, const CreateGrn());
          },
        ),
        Expanded(
          child: filteredList.isEmpty
              ? Center(child: NoData())
              : purchaseExpandableTable(provider),
        ),
      ],
    );
  }

  Future<void> _resetToInitialDate() async {
    final today = DateTime.now();

    setState(() {
      fromDate = DateTime(today.year, today.month - 1, today.day);
      toDate = DateTime(today.year, today.month + 1, today.day);
      isCustomDateSelected = false;
    });

    final provider = Provider.of<ProcurementProvider>(context, listen: false);

    await provider.fetchGrnList(
      context,
      fromDate: fromDate!,
      toDate: toDate!,
    );
  }

  Widget purchaseExpandableTable(ProcurementProvider provider) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 1.w),
      child: CommonTable(
        headers: const [
          "PO No",
          "Batch No",
          "Expiry Date",
          "MFG Date",
          "Visual Remarks",
          "Action",
        ],
        columnWidths: [
          180,
          200,
          240,
          240,
          260,
          160,
        ],
        rows: filteredList.map((item) {
          return [
            CellWidget(
              text: item.purchaseOrder?.pONo ?? '',
            ),
            CellWidget(text: item.batchDetails?.number ?? ''),
            CellWidget(text: CommonDateUtils.formatApiDate(item.batchDetails?.expiryDate ?? '')),
            CellWidget(text: CommonDateUtils.formatApiDate(item.batchDetails?.mfgDate ?? '')),
            CellWidget(text: item.visualRemarks ?? ''),
            CellWidget(
              showWidget: true,
              onCall: ()async {
                await provider.callVendor(context: context, toNUmber: item.vendor?.phone ?? '');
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
                  builder: (context) => GrnChangeStatusPopup(
                      notes: item, fromDate: fromDate!, toDate: toDate!),
                );
              },
            ),
          ];
        }).toList(),
      ),
    );
  }
}
