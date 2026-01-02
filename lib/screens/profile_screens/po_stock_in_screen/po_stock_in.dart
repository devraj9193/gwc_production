import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/screens/profile_screens/po_stock_in_screen/widgets/qc_check_dialog.dart';
import 'package:gwc_shipping_web/utils/constants.dart';
import 'package:gwc_shipping_web/common_widget/button/button_widget.dart';

import '../../../utils/common_screen_widget.dart';
import '../../../widgets/widgets.dart';
import '../../additional_order_screens/widgets/item_row_data.dart';

class PoStockIn extends StatefulWidget {
  const PoStockIn({Key? key}) : super(key: key);

  @override
  State createState() => _PoStockInState();
}

class _PoStockInState extends State<PoStockIn> {
  String? selectedQCStatus;
  DateTime? expiryDate;
  DateTime? receivedDate;
  final TextEditingController quantityController =
      TextEditingController(text: '1');
  final TextEditingController receivedByController = TextEditingController();
  final TextEditingController purchaseOrderController =
      TextEditingController(text: 'PO #FEM25PO0004 - Reliance Fresh Mart');

  String? selectedFile;

  Future<void> pickExpiryDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => expiryDate = picked);
  }

  Future<void> pickReceivedDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => receivedDate = picked);
  }

  String? selectedValue;
  DateTime? selectedDate;
  String? selectedReceiver;

  final List<String> receivers = [
    "John Doe",
    "Jane Smith",
    "Michael Johnson",
  ];

  final List<String> purchaseOrders = [
    "PO #FEM25PO0004 - Reliance Fresh Mart",
    "PO #FEM25PO0005 - Big Bazaar",
    "PO #FEM25PO0006 - D-Mart",
  ];

  List<ItemRowData> itemRows = [
    ItemRowData(
        itemName: "Tomato", quantityController: TextEditingController()),
    // ItemRowData(
    //     itemName: "Potato", quantityController: TextEditingController()),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: gBgColor,
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 1.5.w),
            child: buildAppBar(
              () {},
              customAction: true,
            ),
          ),
          SizedBox(height: 0.h),
          Expanded(
            child: SingleChildScrollView(
              child: Container(
                margin: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  color: gWhiteColor,
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(
                    color: gGreyColor.withOpacity(0.5),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(2, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: 2.5.h, left: 1.w),
                      child: Row(
                        children: [
                          // Icon(
                          //   Icons.arrow_back_ios_new_sharp,
                          //   color: gSecondaryColor,
                          //   size: 3.h,
                          // ),
                          // SizedBox(width: 1.w),
                          Text(
                            "PO Stock In",
                            style: TextStyle(
                              color: gBlackColor,
                              fontFamily: fontMedium,
                              fontSize: fontSize15,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 1.h),
                      child: const Divider(),
                    ),
                    Padding(
                      padding: EdgeInsets.only(
                          left: 1.5.w, right: 1.5.w, bottom: 2.5.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Select Purchase Order",
                                      style: TextStyle(
                                        color: gHintTextColor,
                                        fontFamily: fontMedium,
                                        fontSize: fontSize13,
                                      ),
                                    ),
                                    SizedBox(height: 1.h),
                                    selectOrderWidget(),
                                  ],
                                ),
                              ),
                              SizedBox(width: 1.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Vendor Name",
                                      style: TextStyle(
                                        color: gHintTextColor,
                                        fontFamily: fontMedium,
                                        fontSize: fontSize13,
                                      ),
                                    ),
                                    SizedBox(height: 1.h),
                                    TextField(
                                      readOnly: true,
                                      controller: TextEditingController(
                                          text: "Reliance Fresh Mart"),
                                      decoration: InputDecoration(
                                        filled: true,
                                        border: InputBorder.none,
                                        fillColor: gGreyColor.withOpacity(0.3),
                                        enabledBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: gGreyColor.withOpacity(0.4),
                                          ), // Default border
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            ],
                          ),
                          tableWidget(),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Received Date",
                                      style: TextStyle(
                                        color: gHintTextColor,
                                        fontFamily: fontMedium,
                                        fontSize: fontSize13,
                                      ),
                                    ),
                                    SizedBox(height: 1.h),
                                    TextFormField(
                                      readOnly: true,
                                      controller: TextEditingController(
                                        text: selectedDate != null
                                            ? "${selectedDate!.day.toString().padLeft(2, '0')}/"
                                                "${selectedDate!.month.toString().padLeft(2, '0')}/"
                                                "${selectedDate!.year}"
                                            : '',
                                      ),
                                      decoration: InputDecoration(
                                        hintText: 'dd/mm/yyyy',
                                        suffixIcon: Icon(
                                          Icons.calendar_today_outlined,
                                          size: 2.5.h,
                                          color: gHintTextColor,
                                        ),
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                                horizontal: 12, vertical: 14),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(4),
                                          borderSide: const BorderSide(
                                              color: Colors.grey),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(4),
                                          borderSide: const BorderSide(
                                              color: Colors.lightBlue),
                                        ),
                                      ),
                                      onTap: () async {
                                        DateTime? picked = await showDatePicker(
                                          context: context,
                                          initialDate: DateTime.now(),
                                          firstDate: DateTime(2000),
                                          lastDate: DateTime(2100),
                                        );
                                        if (picked != null) {
                                          setState(() {
                                            selectedDate = picked;
                                          });
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: 1.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Received By",
                                      style: TextStyle(
                                        color: gHintTextColor,
                                        fontFamily: fontMedium,
                                        fontSize: fontSize13,
                                      ),
                                    ),
                                    SizedBox(height: 1.h),
                                    DropdownButtonFormField<String>(
                                      value: selectedReceiver,
                                      isExpanded: true,
                                      hint: Text(
                                        "Search and select",
                                        style: LoginScreen().hintTextField(),
                                      ),
                                      onChanged: (value) {
                                        setState(() {
                                          selectedReceiver = value;
                                        });
                                      },
                                      items: receivers.map((receiver) {
                                        return DropdownMenuItem(
                                          value: receiver,
                                          child: Text(receiver),
                                        );
                                      }).toList(),
                                      decoration: InputDecoration(
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                                horizontal: 12, vertical: 14),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(4),
                                          borderSide: const BorderSide(
                                              color: Colors.grey),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(4),
                                          borderSide: const BorderSide(
                                              color: Colors.lightBlue),
                                        ),
                                        suffixIcon: selectedReceiver != null
                                            ? IconButton(
                                                icon: Icon(
                                                  Icons.clear,
                                                  size: 2.5.h,
                                                  color: gHintTextColor,
                                                ),
                                                onPressed: () {
                                                  setState(() {
                                                    selectedReceiver = null;
                                                  });
                                                },
                                              )
                                            : null,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 3.h),
                          Align(
                            alignment: Alignment.centerRight,
                            child: ButtonWidget(
                              onPressed: () {
                                List<Map<String, dynamic>> jsonData = itemRows
                                    .map((item) => item.toJson())
                                    .toList();
                                print(jsonData);
                              },
                              text: 'Submit',
                              isLoading: false,
                              radius: 8,
                              // buttonWidth:
                              //     MediaQuery.of(context).size.shortestSide < 600
                              //         ? 15.w
                              //         : 7.w,
                              color: gPrimaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  selectOrderWidget() {
    return DropdownButtonFormField<String>(
      isExpanded: true,
      value: selectedValue,
      hint: Text(
        "purchase order",
        style: LoginScreen().hintTextField(),
      ),
      onChanged: (value) {
        setState(() {
          selectedValue = value;
        });
      },
      items: purchaseOrders.map((order) {
        return DropdownMenuItem(
          value: order,
          child: Text(order),
        );
      }).toList(),
      decoration: InputDecoration(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: Colors.grey),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: Colors.lightBlue),
        ),
        suffixIcon: selectedValue != null
            ? IconButton(
                icon: Icon(
                  Icons.clear,
                  size: 2.5.h,
                  color: gHintTextColor,
                ),
                onPressed: () {
                  setState(() {
                    selectedValue = null;
                  });
                },
              )
            : null,
      ),
    );
  }

  tableWidget() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 3.h),
      child: Table(
        border: TableBorder.all(color: Colors.grey.withOpacity(0.4)),
        columnWidths: const {
          0: FlexColumnWidth(2),
          1: FlexColumnWidth(2),
          2: FlexColumnWidth(2),
          3: FlexColumnWidth(3),
          4: FlexColumnWidth(1.5),
          5: FlexColumnWidth(1),
        },
        children: [
          // Header Row
          TableRow(
            decoration: BoxDecoration(color: Colors.blue[50]),
            children: [
              tableCell("Item Name", isHeader: true),
              tableCell("QC Status", isHeader: true),
              tableCell("Expiry Date", isHeader: true),
              tableCell("File", isHeader: true),
              tableCell("Quantity", isHeader: true),
              tableCell("Unit", isHeader: true),
            ],
          ),
          // Data Rows
          for (int i = 0; i < itemRows.length; i++)
            TableRow(
              children: [
                tableCell(
                  itemRows[i].itemName,
                ),
                Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 1.3.w, vertical: 2.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: EdgeInsets.only(bottom: 1.h),
                        padding: EdgeInsets.symmetric(horizontal: 1.w),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: itemRows[i].qcStatus,
                            isExpanded: true,
                            hint: const Text("Select"),
                            items: ['Passed', 'Failed']
                                .map(
                                  (status) => DropdownMenuItem(
                                    value: status,
                                    child: Text(status),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) =>
                                setState(() => itemRows[i].qcStatus = val),
                          ),
                        ),
                      ),
                      ButtonWidget(
                        onPressed: () {
                          showQcTableDialog(context);
                        },
                        text: 'QC Check',
                        isLoading: false,
                        radius: 8,
                        // buttonWidth:
                        //     MediaQuery.of(context).size.shortestSide < 600
                        //         ? 15.w
                        //         : 8.w,
                        color: gPrimaryColor,
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding:
                      EdgeInsets.symmetric(vertical: 2.h, horizontal: 1.3.w),
                  child: TextFormField(
                    readOnly: true,
                    controller: TextEditingController(
                      text: itemRows[i].expiryDate != null
                          ? "${itemRows[i].expiryDate!.day.toString().padLeft(2, '0')}/"
                              "${itemRows[i].expiryDate!.month.toString().padLeft(2, '0')}/"
                              "${itemRows[i].expiryDate!.year}"
                          : '',
                    ),
                    decoration: InputDecoration(
                      hintText: 'dd/mm/yyyy',
                      suffixIcon: Icon(
                        Icons.calendar_today_outlined,
                        size: 2.5.h,
                        color: gHintTextColor,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: const BorderSide(color: Colors.grey),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: const BorderSide(color: Colors.lightBlue),
                      ),
                    ),
                    onTap: () async {
                      DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setState(() {
                          itemRows[i].expiryDate = picked;
                        });
                      }
                    },
                  ),
                ),
                // InkWell(
                //   onTap: () async {
                //     DateTime? picked = await showDatePicker(
                //       context: context,
                //       initialDate: DateTime.now(),
                //       firstDate: DateTime(2000),
                //       lastDate: DateTime(2100),
                //     );
                //     if (picked != null) {
                //       setState(() =>
                //       itemRows[i].expiryDate = picked);
                //     }
                //   },
                //   child: Padding(
                //     padding: EdgeInsets.all(12),
                //     child: Row(
                //       children: [
                //         Icon(Icons.calendar_today, size: 16),
                //         SizedBox(width: 8),
                //         Text(
                //           itemRows[i].expiryDate == null
                //               ? "dd/mm/yyyy"
                //               : DateFormat('dd/MM/yyyy')
                //               .format(itemRows[i]
                //               .expiryDate!),
                //         ),
                //       ],
                //     ),
                //   ),
                // ),
                Container(
                  padding: const EdgeInsets.all(5),
                  margin:
                      EdgeInsets.symmetric(vertical: 2.h, horizontal: 1.3.w),
                  decoration: BoxDecoration(
                    color: gWhiteColor,
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(
                      color: gGreyColor.withOpacity(0.5),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(2, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            itemRows[i].fileName = "file_sample.pdf"; // Example
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: gWhiteColor,
                            borderRadius: BorderRadius.circular(5),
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
                        child: Text(itemRows[i].fileName ?? "No file chosen"),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding:
                      EdgeInsets.symmetric(vertical: 2.h, horizontal: 1.3.w),
                  child: TextField(
                    controller: itemRows[i].quantityController,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(border: OutlineInputBorder()),
                  ),
                ),
                tableCell(itemRows[i].unit),
              ],
            ),
        ],
      ),
    );
  }

  Widget tableCell(String text, {bool isHeader = false}) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: isHeader ? fontMedium : fontBook,
          color: gBlackColor,
          fontSize: fontSize13,
        ),
      ),
    );
  }
}

// import 'package:file_picker/file_picker.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../../controller/providers/po_provider.dart';
// import '../../model/po_item_model/po_item_model.dart';
//
// class PoStockIn extends StatefulWidget {
//   const PoStockIn({Key? key}) : super(key: key);
//
//   @override
//   State<PoStockIn> createState() => _PoStockInState();
// }
//
// class _PoStockInState extends State<PoStockIn> {
//
//   DateTime? selectedDate;
//
//   @override
//   Widget build(BuildContext context) {
//     final poProvider = Provider.of<POProvider>(context);
//     return Scaffold(
//       appBar: AppBar(title: Text('PO Stock In')),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           children: [
//             TextField(decoration: InputDecoration(labelText: 'Received By')),
//             SizedBox(height: 16),
//             Row(
//               children: [
//                 Text("Received Date: "),
//                 TextButton(
//                   onPressed: () async {
//                     DateTime? date = await showDatePicker(
//                       context: context,
//                       initialDate: DateTime.now(),
//                       firstDate: DateTime(2022),
//                       lastDate: DateTime(2030),
//                     );
//                     if (date != null) {
//                       setState(() => selectedDate = date);
//                     }
//                   },
//                   child: Text(selectedDate?.toString().split(' ')[0] ?? "Pick Date"),
//                 ),
//               ],
//             ),
//             Expanded(
//               child: ListView.builder(
//                 itemCount: poProvider.items.length,
//                 itemBuilder: (context, index) {
//                   final item = poProvider.items[index];
//                   return Card(
//                     child: Padding(
//                       padding: const EdgeInsets.all(12.0),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text("Item: \${item.name}", style: TextStyle(fontWeight: FontWeight.bold)),
//                           DropdownButton<String>(
//                             hint: Text("Select QC Status"),
//                             value: item.qcStatus,
//                             items: ["Passed", "Failed"].map((status) {
//                               return DropdownMenuItem(
//                                 value: status,
//                                 child: Text(status),
//                               );
//                             }).toList(),
//                             onChanged: (value) {
//                               poProvider.updateItem(index, POItem(
//                                 name: item.name,
//                                 qcStatus: value,
//                                 expiryDate: item.expiryDate,
//                                 quantity: item.quantity,
//                                 fileName: item.fileName,
//                                 filePath: item.filePath,
//                               ));
//                             },
//                           ),
//                           Row(
//                             children: [
//                               Text("Expiry Date: "),
//                               TextButton(
//                                 onPressed: () async {
//                                   DateTime? date = await showDatePicker(
//                                     context: context,
//                                     initialDate: DateTime.now(),
//                                     firstDate: DateTime(2022),
//                                     lastDate: DateTime(2030),
//                                   );
//                                   if (date != null) {
//                                     poProvider.updateItem(index, POItem(
//                                       name: item.name,
//                                       qcStatus: item.qcStatus,
//                                       expiryDate: date,
//                                       quantity: item.quantity,
//                                       fileName: item.fileName,
//                                       filePath: item.filePath,
//                                     ));
//                                   }
//                                 },
//                                 child: Text(item.expiryDate?.toString().split(' ')[0] ?? "Pick Date"),
//                               ),
//                             ],
//                           ),
//                           Row(
//                             children: [
//                               ElevatedButton(
//                                 onPressed: () async {
//                                   final result = await FilePicker.platform.pickFiles();
//                                   if (result != null) {
//                                     final file = result.files.first;
//                                     poProvider.updateFile(index, file.name, file.path!);
//                                   }
//                                 },
//                                 child: Text("Upload File"),
//                               ),
//                               if (item.fileName != null) Text("  ${item.fileName}"),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),
//             ElevatedButton(
//               onPressed: () {
//                 poProvider.submitForm("John", selectedDate);
//               },
//               child: const Text("Submit"),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
