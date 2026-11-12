import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/utils/responsive_helper.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../controller/model/po_item_tracking_model/purchase_order_model.dart';
import '../../controller/providers/po_item_tracking_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/common_card.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/text_field_widgets/common_drop_down.dart';
import '../../widgets/text_field_widgets/text_field_title.dart';
import 'tracking_progress.dart';

class PoItemTracking extends StatefulWidget {
  const PoItemTracking({super.key});

  @override
  State<PoItemTracking> createState() => _PoItemTrackingState();
}

class _PoItemTrackingState extends State<PoItemTracking> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider =
          Provider.of<PoItemTrackingProvider>(context, listen: false);

      await provider.fetchPurchaseOrder(
        context,
        status: 'payment_done',
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveHelper(context).isDesktop;
    return Consumer<PoItemTrackingProvider>(
      builder: (context, provider, child) {
        final ordered = provider.poTrackingModel?.orderedItems ?? [];
        final dispatched = provider.poTrackingModel?.dispatchedItems ?? [];
        final received = provider.poTrackingModel?.receivedItems ?? [];
        final qc = provider.poTrackingModel?.qcItems ?? [];

        final Map<String, List<DropdownGroupItem>> groupedPOs = {};

        for (final e in provider.purchaseOrder) {
          final po = e.pONo ?? "";
          final vendor = e.vendor?.vendorName ?? "Unknown Vendor";

          if (po.isEmpty) continue;

          final date = e.createdAt != null
              ? DateFormat('d MMM yyyy')
                  .format(DateTime.parse(e.createdAt!).toLocal())
                  .toUpperCase()
              : "";

          final displayPO = date.isNotEmpty ? "$po - $date" : po;

          groupedPOs.putIfAbsent(vendor, () => []);

          groupedPOs[vendor]!.add(
            DropdownGroupItem(
              value: po, // 👈 only PO number
              label: displayPO, // 👈 PO + date shown
            ),
          );
        }

        return Container(
          width: double.maxFinite,
          color: gTapColor,
          child: provider.isLoading(LoadingType.purchaseOrder)
              ? Padding(
                  padding: EdgeInsets.symmetric(vertical: 30.h),
                  child: const LoadingIndicator(),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// PURCHASE ORDER DROPDOWN
                    Padding(
                      padding:
                          EdgeInsets.symmetric(vertical: 2.h, horizontal: 2.w),
                      child: LabelWidget(
                        text: 'Select Purchase Order',
                        isRequired: true,
                        child: CommonDropdown(
                          label: "Select Purchase Order",
                          isFullBorder: true,
                          enableSearch: true,
                          contentPaddingHeight: isDesktop?2: 1.5,
                          fullWidth: isDesktop ? 30.w : 60.w,
                          showCheckIcon: false,
                          groupBy: true, // 👈 IMPORTANT
                          value: provider.selectedPONo,
                          groupedItems: groupedPOs,
                          onChanged: (val) async {
                            if (val == null) return;

                            await provider.selectPO(context, val);
                          },
                        ),
                      ),
                    ),

                    /// BODY
                    Expanded(
                      child: provider.isLoading(LoadingType.poItemTracking)
                          ? const Center(child: LoadingIndicator())
                          : (provider.poTrackingModel == null &&
                                  provider.selectedPoItem == null)
                              ? emptyState(isDesktop)
                              : SingleChildScrollView(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 2.w, vertical: 1.h),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      ItemTrackingProgress(
                                        ordered: ordered,
                                        dispatched: dispatched,
                                        received: received,
                                        qc: qc,
                                      ),
                                      purchaseOrderCard(
                                        provider.selectedPoItem!,
                                      ),
                                    ],
                                  ),
                                ),
                    ),
                  ],
                ),
        );
      },
    );
  }

  Widget emptyState(bool isDesktop) {
    return Center(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        width: isDesktop ? 35.w : 90.w,
        padding: EdgeInsets.all(3.h),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.blue.shade50,
              Colors.white,
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.blue.withAlpha(08),
              blurRadius: 20,
              offset: const Offset(5, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.receipt_long_rounded,
              size: 8.h,
              color: gPrimaryColor,
            ),
            SizedBox(height: 2.h),
            Text(
              "Purchase Order Tracking",
              style: TextStyle(
                fontFamily: fontBold,
                fontSize: fontSize16,
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              "Select a Purchase Order from the dropdown above to view complete details and tracking information.",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: gGreyColor,
                fontSize: fontSize11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget purchaseOrderCard(PurchaseOrders po) {
    return CommonCard(
      elevation: 0,
      borderRadius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// ================= HEADER =================
          CommonCard(
            borderClr: borderColor,
            backgroundColor: gWhiteColor,
            elevation: 10,
            shadowClr: gBlackColor,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: gPrimaryColor.withAlpha(20),
                  child: const Icon(
                    Icons.shopping_bag_outlined,
                    color: gPrimaryColor,
                    size: 28,
                  ),
                ),
                SizedBox(width: 1.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        po.pONo ?? "-",
                        style: TextStyle(
                          color: gBlackColor,
                          fontFamily: fontBold,
                          fontSize: fontSize16,
                        ),
                      ),
                      SizedBox(height: .5.h),
                      Text(
                        po.vendor?.vendorName ?? "-",
                        style: TextStyle(
                          color: newLightGreyColor,
                          fontSize: fontSize11,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: gPrimaryColor.withAlpha(20),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    (po.status ?? "").replaceAll("_", " ").toUpperCase(),
                    style: TextStyle(
                      color: gPrimaryColor,
                      fontFamily: fontBold,
                      fontSize: fontSize10,
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 2.h),

          /// ================= VENDOR DETAILS =================
          _sectionTitle("Vendor Details"),

          CommonCard(
            borderRadius: 14,
            backgroundColor: Colors.orange.shade50,
            elevation: 2,
            borderClr: Colors.orange.withAlpha(50),
            child: Column(
              children: [
                _detailRow(
                  Icons.person_outline,
                  "Contact Person",
                  po.vendor?.contactPersonName ?? "-",
                ),
                _detailRow(
                  Icons.phone_outlined,
                  "Phone",
                  po.vendor?.phoneNumber ?? "-",
                ),
                _detailRow(
                  Icons.email_outlined,
                  "Email",
                  po.vendor?.emailId ?? "-",
                ),
                _detailRow(
                  Icons.location_on_outlined,
                  "Supplier Code",
                  po.vendor?.supplierCode ?? "-",
                ),
              ],
            ),
          ),

          SizedBox(height: 2.h),

          /// ================= ORDER DETAILS =================
          _sectionTitle("Order Details"),

          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _infoChip(
                Icons.calendar_today,
                "Required Date",
                po.requiredByDate ?? "-",
                Colors.blue,
              ),
              _infoChip(
                Icons.event,
                "Expiry Date",
                po.poExpiryDate ?? "-",
                Colors.orange,
              ),
              _infoChip(
                Icons.flag,
                "Priority",
                po.periority ?? "-",
                Colors.red,
              ),
              _infoChip(
                Icons.location_on,
                "Location",
                po.location ?? "-",
                Colors.green,
              ),
            ],
          ),

          SizedBox(height: 2.h),

          /// ================= AMOUNT SUMMARY =================

          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionTitle("Purpose"),
                      Expanded(
                        child: CommonCard(
                          backgroundColor: Colors.purple.shade50,
                          borderClr: Colors.purple.shade100,
                          elevation: 0,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.description_outlined,
                                color: Colors.purple,
                                size: 3.5.h,
                              ),
                              SizedBox(width: 1.w),
                              Expanded(
                                child: Text(
                                  po.purpose ?? "-",
                                  style: TextStyle(
                                    fontSize: fontSize11,
                                    fontFamily: fontMedium,
                                    color: gBlackColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 1.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionTitle("Payment Details"),
                      Expanded(
                        child: CommonCard(
                          borderRadius: 14,
                          backgroundColor: Colors.orange.shade50,
                          borderClr: Colors.orange.withAlpha(60),
                          elevation: 0,
                          child: Column(
                            children: [
                              _detailRow(
                                Icons.payments_outlined,
                                "Payment Mode",
                                po.paymentMode ?? "-",
                              ),
                              _detailRow(
                                Icons.receipt_long,
                                "Transaction ID",
                                po.transactionId ?? "-",
                              ),
                              _detailRow(
                                Icons.date_range,
                                "Payment Date",
                                po.paymentDoneDate ?? "-",
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 2.h),

          _sectionTitle("Vendor Terms"),
          CommonCard(
            borderRadius: 14,
            backgroundColor: Colors.orange.shade50,
            borderClr: Colors.orange.withAlpha(60),
            elevation: 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Shipping Terms",
                  style: TextStyle(
                    fontFamily: fontBold,
                    fontSize: fontSize11,
                    color: gBlackColor,
                  ),
                ),
                SizedBox(height: .5.h),
                Text(
                  po.vendor?.shippingTerms ?? "-",
                  style: TextStyle(
                    fontFamily: fontBook,
                    fontSize: fontSize09,
                    color: gBlackColor,
                  ),
                ),
                SizedBox(height: 1.5.h),
                Text(
                  "Terms & Conditions",
                  style: TextStyle(
                    fontFamily: fontBold,
                    fontSize: fontSize11,
                    color: gBlackColor,
                  ),
                ),
                SizedBox(height: .5.h),
                Text(
                  po.vendor?.termsAndCondition ?? "-",
                  style: TextStyle(
                    fontFamily: fontBook,
                    fontSize: fontSize09,
                    color: gBlackColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontFamily: fontBold,
        fontSize: fontSize13,
        color: gBlackColor,
      ),
    );
  }

  Widget _detailRow(IconData icon, String title, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 1.h),
      child: Row(
        children: [
          Icon(icon, size: 2.5.h),
          SizedBox(width: .5.w),
          Text(
            "$title : ",
            style: TextStyle(
              fontSize: fontSize09,
              fontFamily: fontBook,
              color: gBlackColor,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: fontSize11,
                fontFamily: fontMedium,
                color: gBlackColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoChip(IconData icon, String title, String value, Color color) {
    return CommonCard(
      backgroundColor: color.withAlpha(20),
      borderClr: color.withAlpha(40),
      elevation: 0,
      borderRadius: 12,
      padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 1.5.h),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: color.withAlpha(15),
            child: Icon(
              icon,
              size: 16,
              color: color,
            ),
          ),
          SizedBox(width: .8.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: fontSize09,
                  color: gGreyColor,
                  fontFamily: fontBook,
                ),
              ),
              SizedBox(height: .2.h),
              Text(
                value,
                style: TextStyle(
                  fontSize: fontSize11,
                  fontFamily: fontMedium,
                  color: gBlackColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
