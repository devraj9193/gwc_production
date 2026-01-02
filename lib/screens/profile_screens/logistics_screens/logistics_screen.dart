import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/common_widget/button/button_widget.dart';
import 'package:gwc_shipping_web/utils/opacity_to_alpha.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../controller/providers/purchase_request_provider.dart';
import '../../../dashboard_screen.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/constants.dart';
import '../../../widgets/customers_list_widgets.dart';
import '../../../widgets/widgets.dart';
import '../pre_processing_screens/widgets/common_search_bar.dart';
import '../purchase_list_screens/create_purchase_request/widgets/common_drop_down.dart';
import '../purchase_list_screens/create_purchase_request/widgets/custom_date_text_field.dart';

class LogisticsScreen extends StatefulWidget {
  final int tapIndex;
  const LogisticsScreen({super.key, required this.tapIndex});

  @override
  State<LogisticsScreen> createState() => _LogisticsScreenState();
}

class _LogisticsScreenState extends State<LogisticsScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController controller = TextEditingController();

  TabController? tabController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PurchaseRequestProvider>(context, listen: false);
    });
    tabController = TabController(
      initialIndex: widget.tapIndex,
      length: 6,
      vsync: this,
    );
  }

  bool isLoading = false;

  @override
  void dispose() {
    tabController?.dispose();
    controller.dispose();
    super.dispose();
  }

  final List<Map<String, String>> dispatches = [
    {
      'dispatchDate': '2025-07-29',
      'vehicle': 'Amazon',
      'tracking': 'https://track.amazon.in/tracking/362344713443',
      'po': 'FEM25PO0008',
      'etd': '2025-08-02',
      'partner': 'Amazon',
      'status': 'Delivered',
    },
    {
      'dispatchDate': '2025-07-30',
      'vehicle': 'DHL',
      'tracking': 'https://track.dhl.com/track/783442112334',
      'po': 'FEM25PO0009',
      'etd': '2025-08-03',
      'partner': 'DHL',
      'status': 'In Transit',
    },
    {
      'dispatchDate': '2025-07-31',
      'vehicle': 'FedEx',
      'tracking': 'https://track.fedex.com/track/478532908134',
      'po': 'FEM25PO0010',
      'etd': '2025-08-04',
      'partner': 'FedEx',
      'status': 'Ready for Dispatch',
    },
    {
      'dispatchDate': '2025-08-01',
      'vehicle': 'BlueDart',
      'tracking': 'https://track.bluedart.com/track/672115439008',
      'po': 'FEM25PO0011',
      'etd': '2025-08-05',
      'partner': 'BlueDart',
      'status': 'Partially Delivered',
    },
    {
      'dispatchDate': '2025-08-02',
      'vehicle': 'Delhivery',
      'tracking': 'https://track.delhivery.com/track/339857412356',
      'po': 'FEM25PO0012',
      'etd': '2025-08-06',
      'partner': 'Delhivery',
      'status': 'Delayed',
    },
    {
      'dispatchDate': '2025-08-03',
      'vehicle': 'EcomExpress',
      'tracking': 'https://track.ecomexpress.in/track/963243218788',
      'po': 'FEM25PO0013',
      'etd': '2025-08-07',
      'partner': 'EcomExpress',
      'status': 'Delivery Failed',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: gWhiteColor,
        body: Padding(
          padding: EdgeInsets.only(
            left: 4.w,
            right: 4.w,
            top: 1.h,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  buildAppBar(() {
                    // context.go('/dash?index=4&tapIndex=0');
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const DashboardScreen(
                          index: 5,
                          tapIndex: 0,
                        ),
                      ),
                    );
                    // Navigator.pop(context);
                  }),
                  Align(
                    alignment: Alignment.topRight,
                    child: ElevatedButton(
                      onPressed: () {
                        createDispatchDialog(context);
                        // Navigator.push(
                        //   context,
                        //   MaterialPageRoute(
                        //       builder: (context) =>
                        //       const CreatePurchaseRequest()),
                        // );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff17A2B8),
                        foregroundColor: gWhiteColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5),
                        ),
                        padding: EdgeInsets.symmetric(
                            horizontal: 2.w, vertical: 1.h),
                      ),
                      child: Text(
                        "Create Dispatch",
                        style: TextStyle(
                          color: gWhiteColor,
                          fontFamily: fontMedium,
                          fontSize: fontSize13,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 1.h),
              TabBar(
                tabAlignment: TabAlignment.start,
                controller: tabController,
                labelColor: tapSelectedColor,
                unselectedLabelColor:
                    gTextColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
                isScrollable: true,
                labelPadding:
                    EdgeInsets.only(right: 5.w, top: 1.h, bottom: 1.h),
                // indicatorPadding: EdgeInsets.only(right: 25.w),
                labelStyle: TabBarText().selectedText(),
                unselectedLabelStyle: TabBarText().unSelectedText(),
                indicatorColor: tapIndicatorColor,
                tabs: [
                  buildTapCount('Ready for Dispatch', 0),
                  buildTapCount('In Transit', 0),
                  buildTapCount('Delivered', 0),
                  buildTapCount('Partially Delivered', 0),
                  buildTapCount('Delayed', 0),
                  buildTapCount('Delivery Failed', 0),
                ],
              ),
              Container(
                height: 1,
                margin: EdgeInsets.only(left: 0.w, bottom: 2.h),
                color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.3)),
                width: double.maxFinite,
              ),
              Expanded(
                child: (isLoading)
                    ? Center(
                        child: buildCircularIndicator(),
                      )
                    : TabBarView(
                        controller: tabController,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          buildTabView(dispatches
                              .where((e) => e['status'] == 'Ready for Dispatch')
                              .toList()),
                          buildTabView(dispatches
                              .where((e) => e['status'] == 'In Transit')
                              .toList()),
                          buildTabView(dispatches
                              .where((e) => e['status'] == 'Delivered')
                              .toList()),
                          buildTabView(dispatches
                              .where(
                                  (e) => e['status'] == 'Partially Delivered')
                              .toList()),
                          buildTabView(dispatches
                              .where((e) => e['status'] == 'Delayed')
                              .toList()),
                          buildTabView(dispatches
                              .where((e) => e['status'] == 'Delivery Failed')
                              .toList()),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List headingList = [
    'Dispatch Date',
    'vehicle Number',
    'tracking ID',
    'PO No',
    'ETD',
    'Logistic Partner',
    'Action',
  ];

  List<String> logisticPartnerList = [
    'Amazon',
    'Delhivery',
    'VRL',
    'Blue Dart',
  ];

  List<String> poNumberList = [
    'FEM25P00010',
    'FEM25P00011',
    'FEM25P00012',
    'FEM25P00013',
  ];

  buildTabView(List<Map<String, String>> lst) {
    // Apply search filter
    final query = controller.text.toLowerCase();
    final filteredList = lst.where((item) {
      return item.values.any((val) => val.toLowerCase().contains(query));
    }).toList();

    return Column(
      children: [
        CommonSearchBar(
          controller: controller,
          onChanged: (value) => setState(() {}),
          onClear: () {
            setState(() {
              controller.clear();
            });
          },
        ),
        SizedBox(height: 1.h),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(gWhiteColor),
              headingTextStyle: TextStyle(
                color: gBlackColor,
                fontFamily: fontMedium,
                fontSize: fontSize14,
              ),
              dataTextStyle: TextStyle(
                color: gBlackColor,
                fontFamily: fontBook,
                fontSize: fontSize12,
              ),
              border: TableBorder.all(
                color: Colors.grey.shade300,
                width: 1,
                borderRadius: BorderRadius.circular(8),
              ),
              columns: headingList.map((heading) {
                return DataColumn(
                  label: Text(
                    heading,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                );
              }).toList(),
              rows: filteredList.map((item) {
                return DataRow(
                  cells: [
                    DataCell(Text(item['dispatchDate'] ?? '')),
                    DataCell(Text(item['vehicle'] ?? '')),
                    DataCell(
                      item['tracking'] != null
                          ? InkWell(
                              onTap: () {},
                              child: Text(
                                'Track Package',
                                style: TextStyle(
                                  color: gBlueColor,
                                  decoration: TextDecoration.underline,
                                  fontFamily: fontBook,
                                  fontSize: fontSize12,
                                ),
                              ),
                            )
                          : const Text(''),
                    ),
                    DataCell(Text(item['po'] ?? '')),
                    DataCell(Text(item['etd'] ?? '')),
                    DataCell(Text(item['partner'] ?? '')),
                    DataCell(
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: ButtonWidget(
                          text: 'Change Status',
                          onPressed: () {},
                          isLoading: false,
                          // buttonWidth: 10.w,
                          radius: 8,
                          color: gBlueColor,
                        ),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  void createDispatchDialog(BuildContext context) {
    final provider =
        Provider.of<PurchaseRequestProvider>(context, listen: false);

    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, updateDialogState) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8), // 🔹 Reduced radius
            ),
            backgroundColor: gWhiteColor,
            child: SizedBox(
              width: double.infinity,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Create Dispatch & Logistics',
                            style: TextStyle(
                              fontSize: fontSize15,
                              fontFamily: fontMedium,
                              color: gBlackColor,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                    ),
                    const Divider(),
                    Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
                      child: Form(
                        key: formKey,
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      buildLabel("Dispatch Date", isRequired: true),
                                      CustomTextField(
                                        controller: TextEditingController(
                                          text: provider.selectedDispatchDate != null
                                              ? DateFormat('dd/MM/yyyy').format(
                                              provider.selectedDispatchDate!)
                                              : '',
                                        ),
                                        hintText: 'dd/mm/yyyy',
                                        readOnly: true,
                                        validator: (val) {
                                          if (val == null || val.trim().isEmpty) {
                                            return 'Please select a dispatch date';
                                          }
                                          return null;
                                        },
                                        onTap: () async {
                                          final DateTime? picked =
                                          await showDatePicker(
                                            context: context,
                                            initialDate:
                                            provider.selectedDispatchDate ??
                                                DateTime.now(),
                                            firstDate: DateTime.now(),
                                            lastDate: DateTime(2100),
                                          );
                                          if (picked != null) {
                                            updateDialogState(() {
                                              provider.selectedDispatchDate = picked;
                                            });
                                          }
                                        },
                                        suffixIcon: Icons.calendar_today,
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 2.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      buildLabel("Logistic Partner",
                                          isRequired: true),
                                      SizedBox(height: 2.h),
                                      CommonDropdown(
                                        label: 'Select Priority',
                                        value: provider.selectedLogisticPartner,
                                        priority: logisticPartnerList,
                                        onChanged: (val) => setState(() =>
                                            provider.selectedLogisticPartner =
                                                val),
                                        validator: (val) {
                                          if (val == null ||
                                              val.trim().isEmpty) {
                                            return 'Please Select a logistic partner';
                                          }
                                          return null;
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 1.h),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      buildLabel("Vehicle Number"),
                                      CustomTextField(
                                        hintText: "vehicle number",
                                        controller: provider.vehicleNumberController,
                                        borderType:
                                        TextFieldBorderType.underline,
                                        validator: (val) {
                                          if (val == null ||
                                              val.trim().isEmpty) {
                                            return 'Please Enter a Vehicle Number';
                                          }
                                          return null;
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 2.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      buildLabel("Tracking ID / AWB Number"),
                                      CustomTextField(
                                        hintText: "tracking Id / awb number",
                                        controller:
                                        provider.trackingIdController,
                                        borderType:
                                        TextFieldBorderType.underline,
                                        validator: (val) {
                                          if (val == null ||
                                              val.trim().isEmpty) {
                                            return 'Please Enter a Tracking ID / AWB Number';
                                          }
                                          return null;
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 1.h),
                            Consumer<PurchaseRequestProvider>(
                                builder: (context, provider, _) {
                                return Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          buildLabel("Invoice Upload (PDF)", isRequired: true),
                                          Row(
                                            children: [
                                              GestureDetector(
                                                onTap: () {
                                                  provider.pickSingleFile(
                                                    pdfOnly: true,
                                                    onPicked: (file) => provider.invoiceFile = file,
                                                  );
                                                },
                                                child: Container(
                                                  padding: const EdgeInsets.all(3),
                                                  decoration: BoxDecoration(
                                                    color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.2)),
                                                    borderRadius: BorderRadius.circular(2),
                                                    border: Border.all(
                                                      color: gGreyColor,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    "Choose File",
                                                    style: TextStyle(
                                                      fontFamily: fontBook,
                                                      color: gBlackColor,
                                                      fontSize: fontSize12,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              SizedBox(width: 1.w),
                                              Expanded(
                                                child: Text(provider.invoiceFile?.name ?? "No file chosen"),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(width: 2.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          buildLabel("Delivery Challan (PDF)", isRequired: true),
                                          Row(
                                            children: [
                                              GestureDetector(
                                                onTap: () {
                                                  provider.pickSingleFile(
                                                    pdfOnly: true,
                                                    onPicked: (file) => provider.deliveryFile = file,
                                                  );
                                                },
                                                child: Container(
                                                  padding: const EdgeInsets.all(3),
                                                  decoration: BoxDecoration(
                                                    color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.2)),
                                                    borderRadius: BorderRadius.circular(2),
                                                    border: Border.all(
                                                      color: gGreyColor,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    "Choose File",
                                                    style: TextStyle(
                                                      fontFamily: fontBook,
                                                      color: gBlackColor,
                                                      fontSize: fontSize12,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              SizedBox(width: 1.w),
                                              Expanded(
                                                child: Text(provider.deliveryFile?.name ?? "No file chosen"),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(width: 2.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          buildLabel("Certificate of Analysis"),
                                          Row(
                                            children: [
                                              GestureDetector(
                                                onTap: () {
                                                  provider.pickSingleFile(
                                                    pdfOnly: false,
                                                    onPicked: (file) => provider.certificateFile = file,
                                                  );
                                                },
                                                child: Container(
                                                  padding: const EdgeInsets.all(3),
                                                  decoration: BoxDecoration(
                                                    color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.2)),
                                                    borderRadius: BorderRadius.circular(2),
                                                    border: Border.all(
                                                      color: gGreyColor,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    "Choose File",
                                                    style: TextStyle(
                                                      fontFamily: fontBook,
                                                      color: gBlackColor,
                                                      fontSize: fontSize12,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              SizedBox(width: 1.w),
                                              Expanded(
                                                child: Text(provider.certificateFile?.name ?? "No file chosen"),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 0.3.h),
                                          Text(
                                            "Mandatory for some categories",
                                            style: TextStyle(
                                              fontFamily: fontBook,
                                              color: gBlackColor,
                                              fontSize: fontSize10,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              }
                            ),

                            SizedBox(height: 1.h),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      buildLabel("PO Number",
                                          isRequired: true),
                                      SizedBox(height: 2.h),
                                      CommonDropdown(
                                        label: 'Select PO Number',
                                        value: provider.selectedPONumber,
                                        priority: poNumberList,
                                        onChanged: (val) => setState(() =>
                                        provider.selectedPONumber =
                                            val),
                                        validator: (val) {
                                          if (val == null ||
                                              val.trim().isEmpty) {
                                            return 'Please Select a logistic partner';
                                          }
                                          return null;
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 2.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      buildLabel("ETD Date", isRequired: true),
                                      CustomTextField(
                                        controller: TextEditingController(
                                          text: provider.selectedETDDate != null
                                              ? DateFormat('dd/MM/yyyy').format(
                                              provider.selectedETDDate!)
                                              : '',
                                        ),
                                        hintText: 'dd/mm/yyyy',
                                        readOnly: true,
                                        validator: (val) {
                                          if (val == null || val.trim().isEmpty) {
                                            return 'Please select a etd date';
                                          }
                                          return null;
                                        },
                                        onTap: () async {
                                          final DateTime? picked =
                                          await showDatePicker(
                                            context: context,
                                            initialDate:
                                            provider.selectedETDDate ??
                                                DateTime.now(),
                                            firstDate: DateTime.now(),
                                            lastDate: DateTime(2100),
                                          );
                                          if (picked != null) {
                                            updateDialogState(() {
                                              provider.selectedETDDate = picked;
                                            });
                                          }
                                        },
                                        suffixIcon: Icons.calendar_today,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: ButtonWidget(
                          text: 'Submit',
                          onPressed: () {
                            if (formKey.currentState!.validate()) {
                              Navigator.pop(context);
                            }
                          },
                          isLoading: false,
                          // buttonWidth: 6.w,
                          radius: 2,
                          color: gBlueColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget buildLabel(String text,
      {bool isRequired = false,
      Color clr = gBlackColor,
      double wid = 0,
      double height = 10}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: height, horizontal: wid),
      child: RichText(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: clr,
            fontFamily: fontMedium,
            fontSize: fontSize13,
          ),
          children: isRequired
              ? [
                  const TextSpan(
                    text: ' *',
                    style: TextStyle(color: gSecondaryColor),
                  )
                ]
              : [],
        ),
      ),
    );
  }

  void showAddOrEditPPItemDialog(BuildContext context,
      {Map<String, dynamic>? existingItem}) {

    String selectedRawMaterial =
        existingItem?['raw'] ?? 'Select Raw Material';

    final List<String> rawOptions = [
      'Ready To Dispatch',
      'In Transit',
      'Delivered',
      'Delayed',
      'Delivery Failed',
    ];

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, updateDialogState) => Dialog(
            insetPadding: const EdgeInsets.all(30),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Raw Material'),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          value: rawOptions.contains(selectedRawMaterial)
                              ? selectedRawMaterial
                              : 'Select Raw Material',
                          items: rawOptions
                              .map((raw) => DropdownMenuItem(
                            value: raw,
                            child: Text(raw),
                          ))
                              .toList(),
                          onChanged: (val) {
                            updateDialogState(
                                    () => selectedRawMaterial = val!);
                          },
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: gBlueColor),
                        onPressed: () {

                          Navigator.pop(context);
                        },
                        child: Text('Submit',style: TextStyle(color: gWhiteColor),),
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

}
