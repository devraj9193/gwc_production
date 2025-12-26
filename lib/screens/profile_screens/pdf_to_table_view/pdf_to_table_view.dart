import 'dart:html' as html;
import 'dart:js' as js;
import 'package:js/js_util.dart' as js_util;
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

class PdfWebTableView extends StatefulWidget {
  const PdfWebTableView({Key? key}) : super(key: key);

  @override
  State createState() => _PdfWebTableViewState();
}

class _PdfWebTableViewState extends State<PdfWebTableView> {
  List<List<String>> tableData = [];

  Future<void> pickPdf() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      withData: true,
    );

    if (result != null && result.files.single.bytes != null) {
      final bytes = result.files.single.bytes!;
      final blob = html.Blob([bytes]);
      final file = html.File([blob], result.files.single.name);

      // Call JS function from window
      final jsObject = js_util.callMethod(js_util.globalThis, 'extractTableFromPdf', [file]);
      final fullText = await js_util.promiseToFuture<String>(jsObject);

      // Parse table rows
      List<List<String>> extractedData = [];
      for (var line in fullText.split('\n')) {
        if (line.trim().isNotEmpty) {
          List<String> row = line.split(RegExp(r'\s{2,}|\t'));
          if (row.length > 1) extractedData.add(row);
        }
      }

      setState(() {
        tableData = extractedData;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("PDF Table Viewer Web")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ElevatedButton(onPressed: pickPdf, child: const Text("Upload PDF")),
            const SizedBox(height: 20),
            tableData.isEmpty
                ? const Text("No table data loaded")
                : Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: tableData.first
                      .map((col) => DataColumn(label: Text(col)))
                      .toList(),
                  rows: tableData
                      .skip(1)
                      .map((row) => DataRow(
                    cells:
                    row.map((cell) => DataCell(Text(cell))).toList(),
                  ))
                      .toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
