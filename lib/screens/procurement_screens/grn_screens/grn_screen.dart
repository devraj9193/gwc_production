import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../controller/model/procurement_models/grn_model.dart';
import '../../../controller/providers/procurement_provider.dart';
import '../../../utils/common_utils.dart';
import '../../../utils/constants.dart';
import '../../../utils/navigation_helper.dart';
import '../../../utils/responsive_helper.dart';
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
              ? const Center(child: NoData())
              : ResponsiveHelper(context).isDesktop
                  ? purchaseExpandableTable(provider)
                  : _buildMobileGrnList(provider),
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
            CellWidget(
                text: CommonDateUtils.formatApiDate(
                    item.batchDetails?.expiryDate ?? '')),
            CellWidget(
                text: CommonDateUtils.formatApiDate(
                    item.batchDetails?.mfgDate ?? '')),
            CellWidget(text: item.visualRemarks ?? ''),
            CellWidget(
              showWidget: true,
              onCall: () async {
                await provider.callVendor(
                    context: context, toNUmber: item.vendor?.phone ?? '');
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

  Widget _buildMobileGrnList(ProcurementProvider provider) {
    return ListView.separated(
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
      itemCount: filteredList.length,
      separatorBuilder: (_, __) => SizedBox(height: 1.2.h),
      itemBuilder: (context, index) {
        final item = filteredList[index];

        return TweenAnimationBuilder<double>(
          key: ValueKey(item.purchaseOrder?.pONo ?? index),
          tween: Tween(begin: 0, end: 1),
          duration: Duration(milliseconds: 250 + (index % 5) * 70),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) {
            return Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, 14 * (1 - value)),
                child: child,
              ),
            );
          },
          child: Container(
            padding: EdgeInsets.all(3.5.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: gGreyColor.withAlpha(35),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(10),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // PO NUMBER
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(2.5.w),
                      decoration: BoxDecoration(
                        color: gSecondaryColor.withAlpha(20),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.receipt_long_rounded,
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
                            'PO Number',
                            style: TextStyle(
                              fontSize: 10.sp,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          SizedBox(height: 0.3.h),
                          Text(
                            item.purchaseOrder?.pONo ?? '-',
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _buildGrnStatusBadge(),
                  ],
                ),

                SizedBox(height: 2.h),
                Divider(color: Colors.grey.shade200, height: 1),
                SizedBox(height: 1.5.h),

                // BATCH NUMBER
                _buildGrnInfoRow(
                  icon: Icons.inventory_2_outlined,
                  label: 'Batch Number',
                  value: item.batchDetails?.number ?? '-',
                ),

                SizedBox(height: 1.5.h),

                // EXPIRY DATE
                _buildGrnInfoRow(
                  icon: Icons.event_available_outlined,
                  label: 'Expiry Date',
                  value: _formatGrnDate(item.batchDetails?.expiryDate),
                ),

                SizedBox(height: 1.5.h),

                // MANUFACTURING DATE
                _buildGrnInfoRow(
                  icon: Icons.factory_outlined,
                  label: 'MFG Date',
                  value: _formatGrnDate(item.batchDetails?.mfgDate),
                ),

                if ((item.visualRemarks ?? '').trim().isNotEmpty) ...[
                  SizedBox(height: 1.5.h),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(3.w),
                    decoration: BoxDecoration(
                      color: Colors.orange.withAlpha(15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.notes_rounded,
                              size: 16,
                              color: Colors.orange.shade800,
                            ),
                            SizedBox(width: 1.5.w),
                            Text(
                              'Visual Remarks',
                              style: TextStyle(
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.orange.shade900,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 0.8.h),
                        Text(
                          item.visualRemarks!,
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                SizedBox(height: 2.h),

                // ACTIONS
                Row(
                  children: [
                    Expanded(
                      child: _buildGrnActionButton(
                        icon: Icons.inventory_2_outlined,
                        label: 'Items',
                        onTap: () {
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (dialogContext) => CommonDialog(
                              title: item.purchaseOrder?.pONo ?? 'GRN Items',
                              width: ResponsiveHelper(context).isDesktop
                                  ? 60
                                  : 95,
                              isButtons: false,
                              content: ItemsPopup(
                                order: item.items ?? [],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    SizedBox(width: 2.w),
                    Expanded(
                      child: _buildGrnActionButton(
                        icon: Icons.call_outlined,
                        label: 'Call Vendor',
                        onTap: () async {
                          await provider.callVendor(
                            context: context,
                            toNUmber: item.vendor?.phone ?? '',
                          );
                        },
                      ),
                    ),
                    SizedBox(width: 2.w),
                    Expanded(
                      child: _buildGrnActionButton(
                        icon: Icons.edit_note_rounded,
                        label: 'Status',
                        onTap: () {
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (dialogContext) =>
                                GrnChangeStatusPopup(
                                  notes: item,
                                  fromDate: fromDate!,
                                  toDate: toDate!,
                                ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildGrnInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 17,
          color: gSecondaryColor,
        ),
        SizedBox(width: 2.5.w),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 10.5.sp,
              color: Colors.grey.shade600,
            ),
          ),
        ),
        SizedBox(width: 2.w),
        Flexible(
          child: Text(
            value.isEmpty ? '-' : value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGrnStatusBadge() {
    final status = selectedIndex == 0
        ? 'Received'
        : selectedIndex == 1
        ? 'Partially Received'
        : 'Rejected';

    final color = selectedIndex == 0
        ? Colors.green
        : selectedIndex == 1
        ? Colors.orange
        : Colors.red;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 2.5.w,
        vertical: 0.8.h,
      ),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 9.5.sp,
          fontWeight: FontWeight.w600,
          color: color.shade700,
        ),
      ),
    );
  }

  Widget _buildGrnActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: gSecondaryColor.withAlpha(15),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: 1.2.h,
            horizontal: 1.w,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 19,
                color: gSecondaryColor,
              ),
              SizedBox(height: 0.5.h),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 9.sp,
                  fontWeight: FontWeight.w600,
                  color: gSecondaryColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatGrnDate(String? value) {
    if (value == null || value.trim().isEmpty) {
      return '-';
    }

    return CommonDateUtils.formatApiDate(value);
  }
}
