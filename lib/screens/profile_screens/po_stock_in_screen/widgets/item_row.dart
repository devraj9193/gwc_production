import 'package:flutter/material.dart';
import 'date_picker_field.dart';

class ItemRow extends StatefulWidget {
  const ItemRow({Key? key}) : super(key: key);

  @override
  _ItemRowState createState() => _ItemRowState();
}

class _ItemRowState extends State<ItemRow> {
  String? qcStatus;
  DateTime? expiryDate;
  String? fileName;
  TextEditingController qtyController = TextEditingController(text: '1');

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration:
      BoxDecoration(border: Border.all(color: Colors.grey.shade300)),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      child: Row(
        children: [
          const Expanded(flex: 2, child: Text('Tomato')),

          Expanded(
            flex: 2,
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  hint: const Text('Select'),
                  value: qcStatus,
                  onChanged: (val) => setState(() => qcStatus = val),
                  items: ['Passed', 'Failed']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                ),
                const SizedBox(height: 5),
                ElevatedButton(
                  onPressed: () {},
                  style:
                  ElevatedButton.styleFrom(backgroundColor: Colors.cyan),
                  child: const Text('QC Check'),
                ),
              ],
            ),
          ),

          Expanded(
            flex: 2,
            child: DatePickerField(
              initialDate: expiryDate,
              onDateSelected: (date) {
                setState(() => expiryDate = date);
              },
            ),
          ),

          Expanded(
            flex: 3,
            child: TextField(
              readOnly: true,
              decoration: InputDecoration(
                hintText: fileName ?? 'No file chosen',
                suffixIcon: const Icon(Icons.upload_file),
                border: const OutlineInputBorder(),
              ),
              onTap: () {
                setState(() => fileName = 'sample_file.pdf');
              },
            ),
          ),

          Expanded(
            flex: 2,
            child: TextFormField(
              controller: qtyController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),
          ),

          const SizedBox(width: 40, child: Text('kg')),
        ],
      ),
    );
  }
}
