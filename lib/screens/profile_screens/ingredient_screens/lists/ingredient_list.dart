import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/utils/constants.dart';
import 'package:provider/provider.dart';
import '../../../../controller/providers/ingredient_provider.dart';
import '../../pre_processing_screens/widgets/common_dialog.dart';
import '../../pre_processing_screens/widgets/common_search_bar.dart';

class IngredientList extends StatefulWidget {
  const IngredientList({super.key});

  @override
  State<IngredientList> createState() => _IngredientListState();
}

class _IngredientListState extends State<IngredientList> {
  final TextEditingController controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<IngredientProvider>();

    final filtered = provider.ingredients
        .where((ingredient) =>
            ingredient.rawMaterialName
                .toLowerCase()
                .contains(controller.text.toLowerCase()) ||
            ingredient.rawPPItem
                .toLowerCase()
                .contains(controller.text.toLowerCase()) ||
            ingredient.poId
                .toLowerCase()
                .contains(controller.text.toLowerCase()))
        .toList();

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
        Expanded(
          child: SingleChildScrollView(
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
                ),
                columns: const [
                  DataColumn(label: Text('Raw Material Name')),
                  DataColumn(label: Text('Raw PP Item')),
                  DataColumn(label: Text('PO ID')),
                  DataColumn(label: Text('Batch No.')),
                  DataColumn(label: Text('Input Weight')),
                  DataColumn(label: Text('Output Weight')),
                  DataColumn(label: Text('Status')),
                  DataColumn(label: Text('Updated At')),
                  DataColumn(label: Text('Action')),
                ],
                rows: filtered.map((ingredient) {
                  return DataRow(
                    cells: [
                      DataCell(Text(ingredient.rawMaterialName.toString())),
                      DataCell(Text(ingredient.rawPPItem.toString())),
                      DataCell(Text(ingredient.poId.toString())),
                      DataCell(Text(ingredient.batchNo.toString())),
                      DataCell(Text(ingredient.inputWeight.toString())),
                      DataCell(Text(ingredient.outputWeight.toString())),
                      DataCell(Text(ingredient.status.toString())),
                      DataCell(Text(ingredient.updatedAt.toString())),
                      DataCell(
                        IconButton(
                          icon: Icon(
                            Icons.remove_red_eye,
                            color: gBlueColor,
                            size: 3.h,
                          ),
                          onPressed: () {
                            showStepsDialog(context,ingredient.steps);
                          },
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  showStepsDialog(BuildContext context, List<Map<String, dynamic>> steps) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => CommonDialog(
        title: 'Steps',
        content: steps.isEmpty
            ? const Padding(
          padding: EdgeInsets.all(16),
          child: Text('No Steps available.'),
        )
            : SingleChildScrollView(
          child: Table(
            border: TableBorder.all(color: Colors.black26),
            columnWidths: const {
              0: FlexColumnWidth(2),
              1: FlexColumnWidth(3),
            },
            children: [
              // Single header row
              const TableRow(
                decoration: BoxDecoration(color: Color(0xFFE9ECEF)),
                children: [
                  Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Text(
                      'Field',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Text(
                      'Value',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                  ),
                ],
              ),

              // Now render steps + details under one table
              ...steps.expand((step) {
                List<TableRow> rows = [];

                // Step title row (blue background)
                rows.add(
                  TableRow(
                    decoration: BoxDecoration(color: Colors.blue[100]),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          step['title'] ?? '',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(), // Empty cell
                    ],
                  ),
                );

                // Add step details
                rows.addAll(
                  step.entries
                      .where((e) => e.key != 'title')
                      .map(
                        (e) => TableRow(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            e.key,
                            style: const TextStyle(
                                fontWeight: FontWeight.w500),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(e.value.toString()),
                        ),
                      ],
                    ),
                  )
                      .toList(),
                );
                return rows;
              }).toList(),
            ],
          ),
        ),
      ),
    );
  }
}
