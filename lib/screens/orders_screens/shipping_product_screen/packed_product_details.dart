import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../../../common_widget/button/button_widget.dart';
import '../../../controller/providers/shipping_orders_provider.dart';
import '../../../controller/repository/customer_status_repo.dart/customer_status_repo.dart';
import '../../../controller/services/api_services.dart';
import '../../../controller/model/error_model.dart';
import '../../../controller/model/send_packed_model.dart';
import '../../../controller/model/shipping_product_model/shipping_product_model.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/constants.dart';
import '../../../utils/gwc_apis.dart';
import '../../../widgets/no_data.dart';
import '../../../widgets/widgets.dart';

class PackedProductDetails extends StatefulWidget {
  final String userId;
  final String? patientId;
  const PackedProductDetails({
    Key? key,
    required this.userId,
    this.patientId,
  }) : super(key: key);

  @override
  State<PackedProductDetails> createState() => _PackedProductDetailsState();
}

class _PackedProductDetailsState extends State<PackedProductDetails>
    with SingleTickerProviderStateMixin {
  /// Misc list (kept as Map for your API keys)
  final List<Map<String, dynamic>> miscellaneousItems = [
    {'key': 'label', 'name': 'Label', 'value': 0},
    {'key': 'w_letter', 'name': 'Welcome Letter', 'value': 0},
    {'key': 'glass_bottle', 'name': 'Glass Bottle', 'value': 0},
    {'key': 'before_image', 'name': 'Before Images', 'value': 0},
    {'key': 'outer_box', 'name': 'Outer Box', 'value': 0},
    {'key': 'bubble_wrap', 'name': 'Bubble Wrap', 'value': 0},
    {'key': 'accurate_label', 'name': 'Accurate Label', 'value': 0},
    {'key': 'after_image', 'name': 'After Images', 'value': 0},
  ];

  final CustomerStatusRepo repository = CustomerStatusRepo(
    apiClient: ApiClient(httpClient: http.Client()),
  );

  int selectedIndex = 0;

  String qaCheckedValue = "";          // server expects a single flag for the batch you submit
  final List<String> checkedItems = []; // item ids

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider =
      Provider.of<ShippingOrdersProvider>(context, listen: false);

      await provider.getShippingItems(widget.userId, this);
      await provider.fetchQA(widget.patientId.toString());

      updateMiscItemsFromProvider();
      if (mounted) setState(() {}); // refresh UI once data loaded
    });
  }

  /// Sync misc values from provider safely
  void updateMiscItemsFromProvider() {
    final provider = Provider.of<ShippingOrdersProvider>(context, listen: false);
    final raw = provider.getOtherPacked?.toJson();

    debugPrint("Value : $raw");

    // Ensure map type
    final Map<String, dynamic>? dataMap =
    (raw is Map<String, dynamic>) ? raw : null;

    if (dataMap == null || dataMap.isEmpty) return;

    for (final item in miscellaneousItems) {
      final key = item['key'];
      final value = dataMap[key];
      item['value'] =
      (value is int) ? value : int.tryParse(value?.toString() ?? '') ?? 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ShippingOrdersProvider>(context);

    // // still loading items or tab controller not ready
    // if (provider.isItemLoading || provider.tabController == null) {
    //   return buildCircularIndicator();
    // }

    if (provider.isItemLoading) {
      return buildCircularIndicator();
    }

    // ✅ If no shipping items -> show NoData (no Misc tab)
    if (provider.shippingProductList.isEmpty) {
      return const Center(child: NoData());
    }

    // We have shipping items -> include +1 tab for Misc
    final tabCount = provider.shoppingTapLength + 1; // categories + Misc

    return DefaultTabController(
      length: tabCount,
      initialIndex: selectedIndex.clamp(0, tabCount - 1),
      child: Column(
        children: [
          SizedBox(height: 2.h),
          Container(
            height: 30,
            margin: EdgeInsets.symmetric(horizontal: 3.w),
            child: TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              dividerColor: Colors.transparent,
              unselectedLabelStyle: TextStyle(
                fontFamily: fontBook,
                color: gHintTextColor,
                fontSize: 13.dp,
              ),
              labelStyle: TextStyle(
                fontFamily: fontMedium,
                color: gWhiteColor,
                fontSize: 15.dp,
              ),
              labelPadding: EdgeInsets.only(left: 3.w, right: 3.w),
              indicatorPadding: EdgeInsets.symmetric(horizontal: -2.w),
              indicator: const BoxDecoration(
                color: kNumberCircleGreen,
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(15),
                  bottomLeft: Radius.circular(15),
                ),
              ),
              onTap: (index) {
                setState(() {
                  selectedIndex = index;
                  // selectedItems.clear(); // Clear on tab change
                });
              },
              tabs: [
                ...provider.shippingProductList.map((e) {
                  return Tab(child: SelectableText(e.category ?? ''));
                }).toList(),
                const Tab(child: SelectableText('Miscellaneous')),
              ],
            ),
          ),
          SizedBox(
            height: 60.h,
            child: TabBarView(
              children: [
                ...provider.shippingProductList.map((e) {
                  return buildTable(e.items);
                }).toList(),
                buildOtherTable(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<int> selectedItemIds = []; // store only IDs (itemId or flavourId)

  Widget buildTable(List<Item>? items) {
    if (items == null || items.isEmpty) return const SizedBox.shrink();

    List<Flavours> combineFlavoursById(List<Flavours> flavours) {
      final Map<int?, Flavours> combinedMap = {};

      for (var flavour in flavours) {
        final id = flavour.flavourId;
        double weight = double.tryParse(flavour.weightAllDays ?? '0') ?? 0;

        if (combinedMap.containsKey(id)) {
          double existingWeight =
              double.tryParse(combinedMap[id]!.weightAllDays ?? '0') ?? 0;
          combinedMap[id]!.weightAllDays = (existingWeight + weight).toString();
        } else {
          combinedMap[id] = Flavours(
            flavourId: flavour.flavourId,
            flavourName: flavour.flavourName,
            finalProductName: flavour.finalProductName,
            weightAllDays: flavour.weightAllDays,
            flavourDetails: flavour.flavourDetails,
          );
        }
      }
      return combinedMap.values.toList();
    }

    return Center(
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 2.h),
        decoration: BoxDecoration(
          border: Border.all(color: gBlackColor.withAlpha(80)),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Scrollbar(
          thumbVisibility: true,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: DataTable(
                columnSpacing: 10.w,
                headingRowHeight: 7.h,
                horizontalMargin: 7.w,
                showCheckboxColumn: false,
                headingTextStyle: AllListText().headingText(),
                dividerThickness: 1,
                columns: const [
                  DataColumn(label: SelectableText('Meal Name')),
                  DataColumn(label: SelectableText('Weight')),
                ],
                rows: [
                  for (final item in items) ...[
                    if (item.flavours != null && item.flavours!.isNotEmpty)
                      ...combineFlavoursById(item.flavours!).map((f) {
                        final int flavourId = f.flavourId ?? -1;
                        final bool isSelected =
                        selectedItemIds.contains(flavourId);

                        return DataRow(
                          selected: isSelected,
                          onSelectChanged: (_) {
                            setState(() {
                              if (isSelected) {
                                selectedItemIds.remove(flavourId);
                              } else {
                                selectedItemIds.add(flavourId);
                              }
                            });
                          },
                          color: WidgetStateProperty.all(
                            isSelected ? kNumberCircleGreen : Colors.transparent,
                          ),
                          cells: [
                            DataCell(
                              SelectableText(
                                f.flavourDetails?.finalProductName ??
                                    f.flavourName ??
                                    '',
                                style: AllListText().subHeadingText(),
                              ),
                            ),
                            DataCell(
                              SelectableText(
                                "${f.weightAllDays ?? ''} g",
                                style: AllListText().subHeadingText(),
                              ),
                            ),
                          ],
                        );
                      })
                    else
                      DataRow(
                        selected:
                        selectedItemIds.contains(item.itemId ?? -1),
                        onSelectChanged: (_) {
                          setState(() {
                            final id = item.itemId ?? -1;
                            if (selectedItemIds.contains(id)) {
                              selectedItemIds.remove(id);
                            } else {
                              selectedItemIds.add(id);
                            }
                          });
                        },
                        color: WidgetStateProperty.all(
                          selectedItemIds.contains(item.itemId ?? -1)
                              ? kNumberCircleGreen
                              : Colors.transparent,
                        ),
                        cells: [
                          DataCell(SelectableText(item.name ?? '',
                              style: AllListText().subHeadingText())),
                          DataCell(SelectableText(
                              "${item.totalWeight ?? ''} ${item.unit ?? ''}",
                              style: AllListText().subHeadingText())),
                        ],
                      ),
                  ],
                ],
                // rows: [
                //   for (final item in items) ...[
                //     if (item.flavours != null && item.flavours!.isNotEmpty)
                //     // ✅ Show only flavours (not the item)
                //       ...combineFlavoursById(item.flavours!).map(
                //             (f) => DataRow(
                //           cells: [
                //             DataCell(
                //               Text(
                //                 f.flavourDetails?.finalProductName ??
                //                     f.flavourName ??
                //                     '',
                //                 style: AllListText().subHeadingText(),
                //               ),
                //             ),
                //             DataCell(
                //               Text(
                //                 "${f.weightAllDays ?? ''} g",
                //                 style: AllListText().subHeadingText(),
                //               ),
                //             ),
                //           ],
                //         ),
                //       )
                //     else
                //     // ✅ If no flavours, show the item itself
                //       DataRow(
                //         cells: [
                //           DataCell(Text(item.name ?? '',
                //               style: AllListText().subHeadingText())),
                //           DataCell(Text(
                //               "${item.totalWeight ?? ''} ${item.unit ?? ''}",
                //               style: AllListText().subHeadingText())),
                //         ],
                //       ),
                //   ],
                // ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Widget buildTable(List<Item>? shoppingList) {
  //   return Center(
  //     child: SingleChildScrollView(
  //       child: Column(
  //         children: [
  //           Container(
  //             margin: EdgeInsets.symmetric(vertical: 2.h, horizontal: 2.w),
  //             decoration: BoxDecoration(
  //               borderRadius: BorderRadius.circular(10),
  //               border: Border.all(color: gBlackColor.withOpacity(0.3), width: 1),
  //             ),
  //             child: DataTable(
  //               headingTextStyle: AllListText().headingText(),
  //               showCheckboxColumn: false,
  //               border: const TableBorder(
  //                 verticalInside: BorderSide(color: Colors.grey, width: 0.5),
  //                 horizontalInside: BorderSide(color: Colors.grey, width: 0.5),
  //               ),
  //               columns: const <DataColumn>[
  //                 DataColumn(
  //                   label: Expanded(
  //                     child: Center(child: Text('Meal Name', textAlign: TextAlign.center)),
  //                   ),
  //                 ),
  //                 DataColumn(
  //                   label: Expanded(
  //                     child: Center(child: Text('Weight ', textAlign: TextAlign.center)),
  //                   ),
  //                 ),
  //                 DataColumn(
  //                   label: Expanded(
  //                     child: Center(child: Text('QA Check', textAlign: TextAlign.center)),
  //                   ),
  //                 ),
  //               ],
  //               rows: List.generate(shoppingList?.length ?? 0, (index) {
  //                 final Item shop = shoppingList![index];
  //                 final idStr = shop.itemId?.toString() ?? '';
  //
  //                 return DataRow(
  //                   selected: selectedShoppingList.contains(shop),
  //                   onSelectChanged: (isSelected) {
  //                     setState(() {
  //                       final add = (isSelected ?? false);
  //                       add
  //                           ? selectedShoppingList.add(shop)
  //                           : selectedShoppingList.remove(shop);
  //                     });
  //                   },
  //                   color: WidgetStateColor.resolveWith(
  //                         (states) => selectedShoppingList.contains(shop)
  //                         ? kNumberCircleGreen
  //                         : Colors.transparent,
  //                   ),
  //                   cells: [
  //                     DataCell(
  //                       Container(
  //                         alignment: Alignment.center,
  //                         child: Text(
  //                           shop.name ?? '',
  //                           textAlign: TextAlign.center,
  //                           style: AllListText().otherText(),
  //                         ),
  //                       ),
  //                     ),
  //                     DataCell(
  //                       Container(
  //                         alignment: AlignmentDirectional.center,
  //                         child: Text(
  //                           "${shop.totalWeight ?? ''} ${shop.unit ?? ''}",
  //                           maxLines: 3,
  //                           overflow: TextOverflow.ellipsis,
  //                           style: AllListText().otherText(),
  //                         ),
  //                       ),
  //                       placeholder: true,
  //                     ),
  //                     DataCell(
  //                       Container(
  //                         alignment: AlignmentDirectional.center,
  //                         child: Row(
  //                           children: [
  //                             // Checkbox for "1"
  //                             (shop.isQaChecked == 0)
  //                                 ? Checkbox(
  //                               value: checkedItems.contains(idStr),
  //                               activeColor: gPrimaryColor,
  //                               onChanged: (v) {
  //                                 setState(() {
  //                                   itemSelected(v, idStr, "1");
  //                                 });
  //                               },
  //                             )
  //                                 : Checkbox(
  //                               value: true,
  //                               fillColor: WidgetStateProperty.all<Color>(gPrimaryColor),
  //                               checkColor: gWhiteColor,
  //                               onChanged: null,
  //                             ),
  //                             SizedBox(width: 2.w),
  //                             // Checkbox for "2"
  //                             (shop.isQaChecked == 0)
  //                                 ? const SizedBox()
  //                                 : (shop.isQaChecked == 2)
  //                                 ? Checkbox(
  //                               value: true,
  //                               fillColor: WidgetStateProperty.all<Color>(gPrimaryColor),
  //                               checkColor: gWhiteColor,
  //                               onChanged: null,
  //                             )
  //                                 : Checkbox(
  //                               value: checkedItems.contains(idStr),
  //                               activeColor: gPrimaryColor,
  //                               onChanged: (v) {
  //                                 setState(() {
  //                                   itemSelected(v, idStr, "2");
  //                                 });
  //                               },
  //                             ),
  //                           ],
  //                         ),
  //                       ),
  //                       placeholder: true,
  //                     ),
  //                   ],
  //                 );
  //               }),
  //             ),
  //           ),
  //           SizedBox(height: 2.h),
  //           Center(
  //             child: ButtonWidget(
  //               text: "Submit",
  //               onPressed: (isLoading)
  //                   ? (){}
  //                   : () {
  //                 sendStatus(widget.userId, checkedItems, qaCheckedValue);
  //               },
  //               isLoading: isLoading,
  //               buttonWidth:
  //               MediaQuery.of(context).size.shortestSide < 600 ? 16.w : 8.w,
  //               radius: 8,
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  Widget buildOtherTable() {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              margin: EdgeInsets.symmetric(vertical: 2.h, horizontal: 2.w),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: gBlackColor.withOpacity(0.3), width: 1),
              ),
              child: DataTable(
                headingTextStyle: AllListText().headingText(),
                showCheckboxColumn: false,
                border: const TableBorder(
                  verticalInside: BorderSide(color: Colors.grey, width: 0.5),
                  horizontalInside: BorderSide(color: Colors.grey, width: 0.5),
                ),
                columns: const <DataColumn>[
                  DataColumn(
                    label: Expanded(
                      child: Center(child: SelectableText('Miscellaneous', textAlign: TextAlign.center)),
                    ),
                  ),
                  DataColumn(
                    label: Expanded(
                      child: Center(child: SelectableText('QA Check', textAlign: TextAlign.center)),
                    ),
                  ),
                ],
                rows: miscellaneousItems.map((item) {
                  return DataRow(
                    cells: [
                      DataCell(SelectableText(item['name'] as String? ?? '')),
                      DataCell(
                        Row(
                          children: [
                            // First checkbox (1) — shows checked if 1 or 2
                            Checkbox(
                              value: item['value'] == 1 || item['value'] == 2,
                              activeColor: gPrimaryColor,
                              onChanged: (bool? value) {
                                updateSelection(item['key'] as String, true, value ?? false);
                              },
                            ),
                            // Second checkbox (2)
                            Checkbox(
                              value: item['value'] == 2,
                              activeColor: gPrimaryColor,
                              onChanged: (bool? value) {
                                updateSelection(item['key'] as String, false, value ?? false);
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
            SizedBox(height: 2.h),
            Center(
              child: ButtonWidget(
                text: "Submit",
                onPressed: (isLoading)
                    ? (){}
                    : () {
                  sendOtherStatus();
                },
                isLoading: isLoading,
                // buttonWidth:
                // MediaQuery.of(context).size.shortestSide < 600 ? 16.w : 8.w,
                radius: 8,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Mutates misc selection
  void updateSelection(String key, bool isFirstCheckbox, bool isChecked) {
    setState(() {
      final item = miscellaneousItems.firstWhere((e) => e['key'] == key);

      if (isFirstCheckbox) {
        // first checkbox controls value=1 (unless already 2)
        if (isChecked) {
          item['value'] = (item['value'] == 2) ? 2 : 1;
        } else {
          // uncheck first -> if second not set, go to 0
          item['value'] = (item['value'] == 2) ? 2 : 0;
        }
      } else {
        // second checkbox controls value=2
        if (isChecked) {
          item['value'] = 2;
        } else {
          // if second off and first on -> keep 1, else 0
          item['value'] = (item['value'] == 1) ? 1 : 0;
        }
      }
    });
  }

  /// Item row checkbox (per item)
  void itemSelected(bool? selected, String itemId, String checkedValue) {
    setState(() {
      if (selected == true) {
        if (!checkedItems.contains(itemId)) {
          checkedItems.add(itemId);
        }
        qaCheckedValue = checkedValue; // latest chosen flag ("1" / "2")
      } else {
        checkedItems.remove(itemId);
        if (checkedItems.isEmpty) {
          qaCheckedValue = "";
        }
      }
    });
  }

  Future<void> sendStatus(String userId, List<String> itemIds, String qaChecked) async {
    if (itemIds.isEmpty || qaChecked.isEmpty) {
      GwcApi().showSnackBar(context, "Please select items and a QA status.", isError: true);
      return;
    }

    setState(() => isLoading = true);
    debugPrint("---------Send Packed Details---------");

    final Map<String, String> m = {
      "user_id": widget.userId,
      "is_qa_checked": qaChecked,
    };

    for (int i = 0; i < itemIds.length; i++) {
      m['item_id[$i]'] = itemIds[i];
    }

    try {
      final result = await repository.sendPackedDetailsRepo(m);

      if (result is SendPackedModel) {
        GwcApi().showSnackBar(context, result.message, isError: false);
        checkedItems.clear();
        qaCheckedValue = "";
      } else if (result is ErrorModel) {
        GwcApi().showSnackBar(context, result.message ?? "Something went wrong", isError: true);
      } else {
        GwcApi().showSnackBar(context, "Unexpected response", isError: true);
      }
    } catch (e) {
      GwcApi().showSnackBar(context, "Network error: $e", isError: true);
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> sendOtherStatus() async {
    setState(() => isLoading = true);
    debugPrint("---------Send Other Packed Details---------");

    final Map<String, dynamic> m = {
      for (var item in miscellaneousItems) item['key'] as String: (item['value'] ?? 0).toString(),
      'patient_id': widget.patientId ?? '',
    };

    debugPrint("M : $m");

    try {
      final result = await repository.sendOtherPackedDetailsRepo(m);

      if (result is SendPackedModel) {
        GwcApi().showSnackBar(context, result.message, isError: false);
        checkedItems.clear();
        qaCheckedValue = "";
      } else if (result is ErrorModel) {
        GwcApi().showSnackBar(context, result.message ?? "Something went wrong", isError: true);
      } else {
        GwcApi().showSnackBar(context, "Unexpected response", isError: true);
      }
    } catch (e) {
      GwcApi().showSnackBar(context, "Network error: $e", isError: true);
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }
}


// class _PackedProductDetailsState extends State<PackedProductDetails>
//     with SingleTickerProviderStateMixin {
//   // bool isDataLoading = false;
//   //
//   // List<ShippingProductList>? shippingProductList;
//   //
//   // int shoppingTapLength = 0;
//   //
//   // getShipmentList(int ind) async {
//   //   setState(() {
//   //     isDataLoading = true;
//   //   });
//   //
//   //   print("--- Shopping Item ---");
//   //
//   //   final result = await repository.getShoppingItemRepo(widget.userId);
//   //   print("result: $result");
//   //
//   //   if (result.runtimeType == ShippingProductModel) {
//   //     print("Shipment List");
//   //
//   //     ShippingProductModel model = result as ShippingProductModel;
//   //
//   //     shippingProductList = model.data?.shippingProductList;
//   //
//   //     shoppingTapLength = shippingProductList!.length;
//   //
//   //     selectedIndex = ind;
//   //
//   //     print("shoppingTapLength : $shoppingTapLength");
//   //   } else {
//   //     ErrorModel model = result as ErrorModel;
//   //     print("error: ${model.message}");
//   //     setState(() {
//   //       isDataLoading = false;
//   //     });
//   //   }
//   //   setState(() {
//   //     isDataLoading = false;
//   //   });
//   //   print(result);
//   // }
//   // GetOtherPacked? getOtherPacked;
//   //
//   // getOtherPackedDetails() async {
//   //   // setState(() {
//   //   //   isDataLoading = true;
//   //   // });
//   //
//   //   print("--- getOtherPackedDetails ---");
//   //
//   //   final result =
//   //       await repository.getOtherPackedRepo(widget.patientId.toString());
//   //   print("result: $result");
//   //
//   //   if (result.runtimeType == GetOtherPackedModel) {
//   //     GetOtherPackedModel model = result as GetOtherPackedModel;
//   //
//   //     getOtherPacked = model.data;
//   //
//   //     final dataMap = model.data?.toJson();
//   //
//   //     setState(() {
//   //       for (var item in miscellaneousItems) {
//   //         item['value'] = int.tryParse(dataMap![item['key']].toString()) ?? 0;
//   //       }
//   //     });
//   //
//   //     print("miscellaneousItems : $miscellaneousItems");
//   //   } else {
//   //     ErrorModel model = result as ErrorModel;
//   //     print("error: ${model.message}");
//   //     // setState(() {
//   //     //   isDataLoading = false;
//   //     // });
//   //   }
//   //   // setState(() {
//   //   //   isDataLoading = false;
//   //   // });
//   //   print(result);
//   // }
//
//   List<Map<String, dynamic>> miscellaneousItems = [
//     {'key': 'label', 'name': 'Label', 'value': 0},
//     {'key': 'w_letter', 'name': 'Welcome Letter', 'value': 0},
//     {'key': 'glass_bottle', 'name': 'Glass Bottle', 'value': 0},
//     {'key': 'before_image', 'name': 'Before Images', 'value': 0},
//     {'key': 'outer_box', 'name': 'Outer Box', 'value': 0},
//     {'key': 'bubble_wrap', 'name': 'Bubble Wrap', 'value': 0},
//     {'key': 'accurate_label', 'name': 'Accurate Label', 'value': 0},
//     {'key': 'after_image', 'name': 'After Images', 'value': 0},
//   ];
//
//   List<Item> selectedShoppingList = [];
//   int selectedIndex = 0;
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) async {
//       var provider =
//           Provider.of<ShippingOrdersProvider>(context, listen: false);
//       await provider.getShippingItems(widget.userId, this);
//       await provider.fetchQA(widget.patientId.toString());
//       updateMiscItemsFromProvider();
//       setState(() {}); // refresh UI once data loaded
//     });
//   }
//
//   void updateMiscItemsFromProvider() {
//     final provider = Provider.of<ShippingOrdersProvider>(context, listen: false);
//     final dataMap = provider.getOtherPacked?.toJson();
//
//     debugPrint("Value : $dataMap");
//
//     if (dataMap != null && dataMap.isNotEmpty) {
//       for (var item in miscellaneousItems) {
//         final value = dataMap[item['key']];
//         if (value != null) {
//           // handle both int and string cases
//           item['value'] = value is int ? value : int.tryParse(value.toString()) ?? 0;
//         } else {
//           item['value'] = 0;
//         }
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final provider = Provider.of<ShippingOrdersProvider>(context);
//
//     if (provider.isItemLoading || provider.tabController == null) {
//       return buildCircularIndicator();
//     }
//
//     debugPrint("shippingProductList : ${provider.shippingProductList}");
//
//     if (provider.shippingProductList.isEmpty) {
//       return const Center(child: NoData());
//     }
//
//     return DefaultTabController(
//       length: provider.shoppingTapLength + 1,
//       initialIndex: selectedIndex.clamp(0, provider.shoppingTapLength),
//       child: Column(
//         children: [
//           SizedBox(height: 2.h),
//           Container(
//             height: 30,
//             margin: EdgeInsets.symmetric(horizontal: 3.w),
//             child: TabBar(
//               isScrollable: true,
//               tabAlignment: TabAlignment.start,
//               // unselectedLabelColor: Colors.red,
//               // labelColor: gWhiteColor,
//               dividerColor: Colors.transparent,
//               unselectedLabelStyle: TextStyle(
//                   fontFamily: fontBook, color: gHintTextColor, fontSize: 13.dp),
//               labelStyle: TextStyle(
//                   fontFamily: fontMedium, color: gWhiteColor, fontSize: 15.dp),
//               labelPadding: EdgeInsets.only(left: 3.w, right: 3.w),
//               indicatorPadding: EdgeInsets.symmetric(horizontal: -2.w),
//               indicator: const BoxDecoration(
//                 color: kNumberCircleGreen,
//                 borderRadius: BorderRadius.only(
//                   topRight: Radius.circular(15),
//                   bottomLeft: Radius.circular(15),
//                 ),
//               ),
//               onTap: (index) {
//                 setState(() {
//                   selectedIndex = index;
//                   selectedShoppingList
//                       .clear(); // Clear selection when tab changes
//                 });
//               },
//               tabs: [
//                 ...provider.shippingProductList.map((e) {
//                   return Tab(
//                     child: Text(e.category ?? ''),
//                   );
//                 }).toList(),
//                 const Tab(
//                   child: Text('Miscellaneous'),
//                 ),
//               ],
//             ),
//           ),
//           SizedBox(
//             height: 60.h,
//             child: TabBarView(
//               children: [
//                 ...provider.shippingProductList.map((e) {
//                   return buildTable(e.items);
//                 }).toList(),
//                 buildOtherTable(),
//                 // buildCheckboxList(),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   String qaCheckedValue = "";
//   List checkedItems = [];
//
//   buildTable(List<Item>? shoppingList) {
//     return Center(
//       child: SingleChildScrollView(
//         child: Column(
//           children: [
//             Container(
//               margin: EdgeInsets.symmetric(vertical: 2.h, horizontal: 2.w),
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(10),
//                 border:
//                     Border.all(color: gBlackColor.withOpacity(0.3), width: 1),
//               ),
//               child: DataTable(
//                 // columnSpacing: 10.w,
//                 headingTextStyle: AllListText().headingText(),
//                 // headingRowHeight: 7.h,
//                 // // horizontalMargin: 7.w,
//                 // dataRowMaxHeight: 10.h,
//                 // dataRowMinHeight: 6.h,
//                 showCheckboxColumn: false,
//                 border: const TableBorder(
//                   verticalInside: BorderSide(color: Colors.grey, width: 0.5),
//                   horizontalInside: BorderSide(color: Colors.grey, width: 0.5),
//                 ),
//                 columns: const <DataColumn>[
//                   DataColumn(
//                       label: Expanded(
//                     child: Center(
//                         child: Text('Meal Name', textAlign: TextAlign.center)),
//                   )),
//                   DataColumn(
//                       label: Expanded(
//                     child: Center(
//                         child: Text('Weight ', textAlign: TextAlign.center)),
//                   )),
//                   DataColumn(
//                       label: Expanded(
//                     child: Center(
//                         child: Text('QA Check', textAlign: TextAlign.center)),
//                   )),
//                 ],
//                 rows: List.generate(shoppingList?.length ?? 0, (index) {
//                   // print("Unit : ${shoppingList[index].unit}");
//                   Item shop = shoppingList![index];
//                   return DataRow(
//                     selected: selectedShoppingList.contains(shop),
//                     onSelectChanged: (isSelected) {
//                       setState(() {
//                         final isAdding = isSelected != null && isSelected;
//                         isAdding
//                             ? selectedShoppingList.add(shop)
//                             : selectedShoppingList.remove(shop);
//                       });
//                     },
//                     color: WidgetStateColor.resolveWith((states) {
//                       return selectedShoppingList.contains(shop)
//                           ? kNumberCircleGreen
//                           : Colors.transparent; //make tha magic!
//                     }),
//                     cells: [
//                       DataCell(
//                         Container(
//                           alignment: Alignment.center,
//                           child: Text(
//                             shop.name ?? '',
//                             textAlign: TextAlign.center,
//                             style: AllListText().otherText(),
//                           ),
//                         ),
//                       ),
//                       DataCell(
//                         Container(
//                           alignment: AlignmentDirectional.center,
//                           child: Text(
//                             "${shop.totalWeight} ${shop.unit}",
//                             maxLines: 3,
//                             textAlign: TextAlign.start,
//                             overflow: TextOverflow.ellipsis,
//                             style: AllListText().otherText(),
//                           ),
//                         ),
//                         placeholder: true,
//                       ),
//                       DataCell(
//                         Container(
//                           alignment: AlignmentDirectional.center,
//                           child: Row(
//                             children: [
//                               shop.isQaChecked == 0
//                                   ? Checkbox(
//                                       value: checkedItems
//                                           .contains(shop.itemId.toString()),
//                                       activeColor: gPrimaryColor,
//                                       onChanged: (v) {
//                                         setState(() {
//                                           itemSelected(
//                                               v, shop.itemId.toString(), "1");
//                                         });
//                                       })
//                                   : Checkbox(
//                                       value: true,
//                                       fillColor: WidgetStateProperty.all<Color>(
//                                           gPrimaryColor),
//                                       checkColor: gWhiteColor,
//                                       onChanged: null,
//                                     ),
//                               SizedBox(width: 2.w),
//                               shop.isQaChecked == 0
//                                   ? const SizedBox()
//                                   : shop.isQaChecked == 2
//                                       ? Checkbox(
//                                           value: true,
//                                           fillColor:
//                                               WidgetStateProperty.all<Color>(
//                                                   gPrimaryColor),
//                                           checkColor: gWhiteColor,
//                                           onChanged: null,
//                                         )
//                                       : Checkbox(
//                                           value: checkedItems
//                                               .contains(shop.itemId.toString()),
//                                           activeColor: gPrimaryColor,
//                                           onChanged: (v) {
//                                             setState(() {
//                                               itemSelected(v,
//                                                   shop.itemId.toString(), "2");
//                                             });
//                                           }),
//                             ],
//                           ),
//                         ),
//                         placeholder: true,
//                       ),
//                     ],
//                   );
//                 }),
//               ),
//             ),
//             SizedBox(height: 2.h),
//             Center(
//               child: ButtonWidget(
//                 text: "Submit",
//                 onPressed: (isLoading)
//                     ? () {}
//                     : () {
//                         print("IS LOADING : $isLoading");
//                         sendStatus(widget.userId, checkedItems, qaCheckedValue);
//                       },
//                 isLoading: isLoading,
//                 buttonWidth:
//                     MediaQuery.of(context).size.shortestSide < 600 ? 16.w : 8.w,
//                 radius: 8,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   buildOtherTable() {
//     return Center(
//       child: SingleChildScrollView(
//         child: Column(
//           children: [
//             Container(
//               // width: double.maxFinite,
//               margin: EdgeInsets.symmetric(vertical: 2.h, horizontal: 2.w),
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(10),
//                 border:
//                     Border.all(color: gBlackColor.withOpacity(0.3), width: 1),
//               ),
//               child: DataTable(
//                 // columnSpacing: 10.w,
//                 headingTextStyle: AllListText().headingText(),
//                 // headingRowHeight: 7.h,
//                 // // horizontalMargin: 7.w,
//                 // dataRowMaxHeight: 10.h,
//                 // dataRowMinHeight: 6.h,
//                 showCheckboxColumn: false,
//                 border: const TableBorder(
//                   verticalInside: BorderSide(color: Colors.grey, width: 0.5),
//                   horizontalInside: BorderSide(color: Colors.grey, width: 0.5),
//                 ),
//                 columns: const <DataColumn>[
//                   DataColumn(
//                       label: Expanded(
//                     child: Center(
//                         child:
//                             Text('Miscellaneous', textAlign: TextAlign.center)),
//                   )),
//                   DataColumn(
//                       label: Expanded(
//                     child: Center(
//                         child: Text('QA Check', textAlign: TextAlign.center)),
//                   )),
//                 ],
//                 rows: miscellaneousItems.map((item) {
//                   return DataRow(
//                     cells: [
//                       DataCell(Text(item['name'])),
//                       DataCell(Row(
//                         children: [
//                           // First Checkbox (Value: 1)
//                           Checkbox(
//                             value: item['value'] == 1 || item['value'] == 2,
//                             activeColor: gPrimaryColor,
//                             onChanged: (bool? value) {
//                               updateSelection(item['key'], true, value!);
//                             },
//                           ),
//                           // Second Checkbox (Value: 2)
//                           Checkbox(
//                             value: item['value'] == 2,
//                             activeColor: gPrimaryColor,
//                             onChanged: (bool? value) {
//                               updateSelection(item['key'], false, value!);
//                             },
//                           ),
//                         ],
//                       )),
//                     ],
//                   );
//                 }).toList(),
//               ),
//             ),
//             SizedBox(height: 2.h),
//             Center(
//               child: ButtonWidget(
//                 text: "Submit",
//                 onPressed: (isLoading)
//                     ? () {}
//                     : () {
//                         print("IS LOADING : $isLoading");
//                         sendOtherStatus();
//                       },
//                 isLoading: isLoading,
//                 buttonWidth:
//                     MediaQuery.of(context).size.shortestSide < 600 ? 16.w : 8.w,
//                 radius: 8,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   void updateSelection(String key, bool isFirstCheckbox, bool isChecked) {
//     setState(() {
//       var item = miscellaneousItems.firstWhere((item) => item['key'] == key);
//
//       if (isFirstCheckbox) {
//         // If first checkbox is selected, set value to 1
//         if (isChecked) {
//           item['value'] =
//               item['value'] == 2 ? 2 : 1; // Keep 2 if both are selected
//         } else {
//           item['value'] = 0; // If first checkbox is unchecked, reset to 0
//         }
//       } else {
//         // If second checkbox is selected, set value to 2
//         if (isChecked) {
//           item['value'] = 2;
//         } else {
//           // If second checkbox is unchecked and first is still checked, keep it as 1
//           if (item['value'] == 1) {
//             item['value'] = 1;
//           } else {
//             item['value'] = 0; // Reset to 0 if both are unchecked
//           }
//         }
//       }
//     });
//   }
//
//   void itemSelected(bool? selected, String? itemId, String checkedValue) {
//     if (selected == true) {
//       setState(() {
//         checkedItems.add(itemId!);
//         qaCheckedValue = checkedValue;
//         print("itemId -- $checkedItems");
//       });
//     } else {
//       setState(() {
//         checkedItems.remove(itemId);
//         print("itemId -- $checkedItems");
//         qaCheckedValue = "";
//       });
//     }
//   }
//
//   void otherItemSelected(bool? selected, String? itemId, String checkedValue) {
//     if (selected == true) {
//       setState(() {
//         if (!checkedItems.contains(itemId)) {
//           checkedItems.add(itemId!);
//         }
//         qaCheckedValue = checkedValue;
//         print("Checked Items: $checkedItems");
//         print("QA Checked Value: $qaCheckedValue");
//       });
//     } else {
//       setState(() {
//         checkedItems.remove(itemId);
//         qaCheckedValue = "";
//         print("Checked Items: $checkedItems");
//       });
//     }
//   }
//
//   bool isLoading = false;
//
//   sendStatus(String userId, List itemId, String qaChecked) async {
//     setState(() {
//       isLoading = true;
//     });
//     print("---------Send Packed Details---------");
//
//     Map<String, String> m = {
//       "user_id": widget.userId,
//       // "item_id": itemId.toString(),
//       "is_qa_checked": qaChecked,
//     };
//
//     for (int i = 0; i < itemId.length; i++) {
//       m.putIfAbsent(
//         'item_id[$i]',
//         () => itemId[i].toString(),
//       );
//     }
//
//     final result = await repository.sendPackedDetailsRepo(m);
//
//     if (result.runtimeType == SendPackedModel) {
//       SendPackedModel model = result as SendPackedModel;
//       setState(() {
//         isLoading = false;
//       });
//       GwcApi().showSnackBar(context, model.message, isError: false);
//       checkedItems.clear();
//       qaCheckedValue = "";
//       // getShipmentList(selectedIndex);
//     } else {
//       setState(() {
//         isLoading = false;
//       });
//       ErrorModel response = result as ErrorModel;
//       GwcApi().showSnackBar(context, response.message!, isError: true);
//     }
//   }
//
//   sendOtherStatus() async {
//     setState(() {
//       isLoading = true;
//     });
//     print("---------Send Other Packed Details---------");
//
//     final Map<String, dynamic> m = {
//       for (var item in miscellaneousItems)
//         item['key']: item['value'].toString(),
//       'patient_id': widget.patientId ?? '', // Add additional required fields
//     };
//
//     print("M : $m");
//
//     final result = await repository.sendOtherPackedDetailsRepo(m);
//
//     if (result.runtimeType == SendPackedModel) {
//       SendPackedModel model = result as SendPackedModel;
//       setState(() {
//         isLoading = false;
//       });
//       GwcApi().showSnackBar(context, model.message, isError: false);
//       checkedItems.clear();
//       qaCheckedValue = "";
//       // getShipmentList(selectedIndex);
//     } else {
//       setState(() {
//         isLoading = false;
//       });
//       ErrorModel response = result as ErrorModel;
//       GwcApi().showSnackBar(context, response.message!, isError: true);
//     }
//   }
//
//   final CustomerStatusRepo repository = CustomerStatusRepo(
//     apiClient: ApiClient(
//       httpClient: http.Client(),
//     ),
//   );
// }
