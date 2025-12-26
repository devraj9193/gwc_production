import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:http/http.dart' as http;

import '../../../controller/model/create_purchase_model/get_items_list_model.dart';
import '../../../controller/model/create_purchase_model/get_po_list_model.dart';
import '../../../controller/model/error_model.dart';
import '../../../controller/repository/create_purchase_repo/create_purchase_repo.dart';
import '../../../controller/services/api_services.dart';
import '../../../dashboard_screen.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/constants.dart';
import '../../../utils/gwc_apis.dart';
import '../../../widgets/customers_list_widgets.dart';
import '../../../widgets/widgets.dart';
import '../../shipping_orders/common_screen/fixed_column_widget.dart';
import '../../shipping_orders/common_screen/scrollable_column_widget.dart';
import 'create_purchase_request/create_purchase_request.dart';

class PurchaseListScreen extends StatefulWidget {
  final int tapIndex;
  const PurchaseListScreen({
    Key? key,
    required this.tapIndex,
  }) : super(key: key);

  @override
  State<PurchaseListScreen> createState() => _PurchaseListScreenState();
}

class _PurchaseListScreenState extends State<PurchaseListScreen>
    with SingleTickerProviderStateMixin {
  TabController? tabController;

  List<POList> submitted = [];
  List<POList> reviewed = [];
  List<POList> cancelled = [];
  List<POList> approved = [];

  int submittedListCount = 0;
  int reviewedListCount = 0;
  int cancelledListCount = 0;
  int approvedListCount = 0;

  @override
  void initState() {
    super.initState();
    getOrdersList();
    tabController = TabController(
      initialIndex: widget.tapIndex,
      length: 4,
      vsync: this,
    );
  }

  bool isLoading = false;

  getOrdersList() async {
    setState(() {
      isLoading = true;
    });
    final result = await repository.getPOListRepo();
    print("result: $result");

    if (result.runtimeType == GetPOListModel) {
      print("Ticket List");
      GetPOListModel model = result as GetPOListModel;

      model.data?.forEach((e) {
        if (e.status == "pending") {
          submitted.add(e);
        } else if (e.status == "rejected") {
          cancelled.add(e);
        } else if (e.status == "reviewed") {
          reviewed.add(e);
        } else if (e.status == "approved") {
          reviewed.add(e);
        } else {
          // submitted.add(e);
        }
      });

      int? submittedCount = submitted.length;

      int? reviewedCount = reviewed.length;

      int? cancelledCount = cancelled.length;

      int? approvedCount = approved.length;

      setState(() {
        submittedListCount = submittedCount;
        reviewedListCount = reviewedCount;
        cancelledListCount = cancelledCount;
        approvedListCount = approvedCount;
      });
    } else {
      ErrorModel model = result as ErrorModel;
      print("error: ${model.message}");
      setState(() {
        isLoading = false;
      });
    }
    setState(() {
      isLoading = false;
    });
    print(result);
  }

  @override
  void dispose() async {
    super.dispose();
    tabController?.dispose();
  }

  // final List<Map<String, String>> purchaseData = [
  //   {
  //     'prNo': 'PR-13052025-8879',
  //     'purpose': 'Testing',
  //     'date': '14-05-2025',
  //     'vendor': 'More',
  //     'priority': 'High',
  //     'doc': 'N/A',
  //     'location': 'Bangalore',
  //   },
  //   {
  //     'prNo': 'PR-14052025-8880',
  //     'purpose': 'Development',
  //     'date': '20-05-2025',
  //     'vendor': 'VendorX',
  //     'priority': 'Low',
  //     'doc': 'N/A',
  //     'location': 'Chennai',
  //   },
  // ];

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
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  const CreatePurchaseRequest()),
                        );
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
                        "Create Purchase Request",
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
                unselectedLabelColor: gTextColor.withOpacity(0.5),
                isScrollable: true,
                labelPadding:
                    EdgeInsets.only(right: 10.w, top: 1.h, bottom: 1.h),
                // indicatorPadding: EdgeInsets.only(right: 25.w),
                labelStyle: TabBarText().selectedText(),
                unselectedLabelStyle: TabBarText().unSelectedText(),
                indicatorColor: tapIndicatorColor,
                tabs: [
                  buildTapCount('Submitted', submittedListCount),
                  buildTapCount('Reviewed', reviewedListCount),
                  buildTapCount('Approved', approvedListCount),
                  buildTapCount('Rejected', cancelledListCount),
                ],
              ),
              Container(
                height: 1,
                margin: EdgeInsets.only(left: 0.w, bottom: 2.h),
                color: gGreyColor.withOpacity(0.3),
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
                          buildTabView(submitted),
                          buildTabView(reviewed),
                          buildTabView(approved),
                          buildTabView(cancelled),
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
    'Items',
    'Purpose',
    'Required by Date',
    'Suggested Vendor',
    'Periority',
    'Supporting Doc',
    'Location',
    'Action',
  ];

  buildTabView(List<POList> lst) {
    final ScrollController verticalScrollController = ScrollController();

    return SingleChildScrollView(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          FixedColumnWidget(
            rowList: lst.map((data) {
              return DataRow(
                // onSelectChanged: (isSelected) {
                //   Navigator.of(context).push(
                //     MaterialPageRoute(
                //       builder: (ct) => const CreatePurchaseRequest(),
                //     ),
                //   );
                // },
                cells: [
                  DataCell(
                    Text(
                      data.pONo ?? '',
                      style: AllListText().headingText(),
                    ),
                  ),
                ],
              );
            }).toList(),
            title: 'PR_No',
          ),
          ScrollableColumnWidget(
            rowList: lst.map((item) => buildRow(context, item)).toList(),
            columnList: headingList.map((e) {
              return DataColumn(
                label: Text(
                  e,
                  style: TextStyle(
                    fontFamily: fontMedium,
                    fontSize: fontSize13,
                    color: gBlackColor,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  DataRow buildRow(BuildContext context, POList item) {
    return DataRow(
      // onSelectChanged: (isSelected) {
      //   Navigator.of(context).push(
      //     MaterialPageRoute(
      //       builder: (ct) => const CreatePurchaseRequest(),
      //     ),
      //   );
      // },
      cells: [
        DataCell(
          GestureDetector(
            onTap: isLoadingMap[item.id.toString()] == true
                ? () {}
                : () {
                    getItemsList(item.id ?? 0);
                  },
            child: isLoadingMap[item.id.toString()] == true
                ? buildThreeBounceIndicator(color: gBlackColor)
                : Icon(
                    Icons.remove_red_eye_outlined,
                    color: gPrimaryColor,
                    size: 3.h,
                  ),
          ),
        ),
        DataCell(Text(item.purpose ?? '')),
        DataCell(Text(item.poExpiryDate ?? '')),
        DataCell(Text(item.vendorId.toString())),
        DataCell(Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: item.periority == 'High'
                ? Colors.red.shade100
                : Colors.green.shade100,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            item.periority ?? '',
            style: TextStyle(
              color: item.periority == 'High' ? Colors.red : Colors.green,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        )),
        DataCell(Text(item.poInvoiceNotes ?? '')),
        DataCell(Text(item.location ?? '')),
        DataCell(
          Container(
            decoration: const BoxDecoration(
              color: Colors.green,
              shape: BoxShape.circle,
            ),
            padding: const EdgeInsets.all(4),
            child: const Icon(Icons.check, color: Colors.white, size: 16),
          ),
        ),
      ],
    );
  }

  Map<String, bool> isLoadingMap = {};

  getItemsList(int id) async {
    setState(() {
      isLoadingMap[id.toString()] = true;
    });
    final result = await repository.getItemsListRepo(id);
    print("result: $result");

    if (result.runtimeType == GetItemsListModel) {
      print("Ticket List");
      GetItemsListModel model = result as GetItemsListModel;

      setState(() {
        isLoadingMap[id.toString()] = false;
        if (model.items!.isNotEmpty) {
          showItemsListDialog(context, model.items ?? []);
        } else {
          GwcApi().showSnackBar(context, "No Items", isError: true);
        }
      });
    } else {
      ErrorModel model = result as ErrorModel;
      print("error: ${model.message}");
      setState(() {
        isLoadingMap[id.toString()] = false;
      });
    }
    setState(() {
      isLoadingMap[id.toString()] = false;
    });
    print(result);
  }

  void showItemsListDialog(BuildContext context, List<ItemsList> items) {
    final groupedItems = <String, List<ItemsList>>{};

    for (var item in items) {
      final category = item.categoryName ?? 'Others';
      groupedItems.putIfAbsent(category, () => []).add(item);
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        content: SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Items List",
                    style: TextStyle(
                      color: gBlackColor,
                      fontFamily: fontMedium,
                      fontSize: fontSize15,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Icon(
                      Icons.close,
                      color: gBlackColor,
                      size: 3.h,
                    ),
                  ),
                ],
              ),
              ...groupedItems.entries.map((entry) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 1.h),
                      child: Text(
                        entry.key,
                        style: TextStyle(
                          color: gPrimaryColor,
                          fontFamily: fontMedium,
                          fontSize: fontSize13,
                        ),
                      ),
                    ),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 1.h),
                        child: DataTable(
                          columnSpacing: 3.w,
                          // horizontalMargin: 2.w,
                          headingRowColor:
                              MaterialStateProperty.all(Colors.grey.shade300),
                          headingTextStyle: TextStyle(
                            fontFamily: fontMedium,
                            color: gBlackColor,
                            fontSize: fontSize13,
                          ),
                          dataTextStyle: TextStyle(
                            fontFamily: fontBook,
                            color: gBlackColor,
                            fontSize: fontSize13,
                          ),
                          border: TableBorder.all(
                            color: gHintTextColor.withOpacity(0.5),
                            width: 1,
                          ),
                          columns: const [
                            DataColumn(label: Text("Item Name")),
                            DataColumn(label: Text("Quantity")),
                            DataColumn(label: Text("Unit")),
                            DataColumn(label: Text("Rate (₹)")),
                            DataColumn(label: Text("Current Stock")),
                            DataColumn(label: Text("Last Purchase Date")),
                          ],
                          rows: entry.value.map((item) {
                            return DataRow(
                              cells: [
                                DataCell(Text(item.name ?? '')),
                                DataCell(Text(item.qty ?? '')),
                                DataCell(Text(item.unit ?? '')),
                                DataCell(Text(item.pricePerUnit ?? '')),
                                DataCell(
                                  SizedBox.expand(
                                    child: Container(
                                      alignment: Alignment.center,
                                      color: gSecondaryColor,
                                      margin:
                                          EdgeInsets.symmetric(vertical: 0.5.h),
                                      padding: EdgeInsets.only(left: 1.w),
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          item.categoryId?.toString() ?? '',
                                          style: const TextStyle(
                                              color: Colors.white),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                DataCell(Text(item.expiryDate ?? '')),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ],
          ),
        ),
      ),
    );
  }

  final CreatePurchaseRepo repository = CreatePurchaseRepo(
    apiClient: ApiClient(
      httpClient: http.Client(),
    ),
  );
}
