
import 'dart:io';

import 'package:flutter/material.dart';
import '../model/po_item_model/po_item_model.dart';

class POProvider extends ChangeNotifier {
  final List<POItem> _items = [
    POItem(name: 'Tomato'),
  ];

  List<POItem> get items => _items;

  void updateItem(int index, POItem updatedItem) {
    _items[index] = updatedItem;
    notifyListeners();
  }

  void updateFile(int index, String fileName, String filePath) {
    _items[index].fileName = fileName;
    _items[index].filePath = filePath;
    notifyListeners();
  }

  Future<void> submitForm(String receivedBy, DateTime? receivedDate) async {
    final payload = {
      'received_by': receivedBy,
      'received_date': receivedDate?.toIso8601String(),
      'items': _items.map((e) => e.toJson()).toList(),
    };

    print('Submitting form: $payload');
  }

  String rottenValue = "10";
  String ripeness = "Unripe";
  String bruises = "None";
  String pestPresence = "Absent";
  String smell = "Fresh";
  String qcPerson = "";
  DateTime? qcDate;

  File? fileBruises;
  File? filePest;
  File? fileSmell;

  void setRotten(String value) {
    rottenValue = value;
    notifyListeners();
  }

  void setRipeness(String value) {
    ripeness = value;
    notifyListeners();
  }

  void setBruises(String value) {
    bruises = value;
    notifyListeners();
  }

  void setPestPresence(String value) {
    pestPresence = value;
    notifyListeners();
  }

  void setSmell(String value) {
    smell = value;
    notifyListeners();
  }

  void setQcPerson(String value) {
    qcPerson = value;
    notifyListeners();
  }

  void setQcDate(DateTime value) {
    qcDate = value;
    notifyListeners();
  }

  void setFileBruises(File file) {
    fileBruises = file;
    notifyListeners();
  }

  void setFilePest(File file) {
    filePest = file;
    notifyListeners();
  }

  void setFileSmell(File file) {
    fileSmell = file;
    notifyListeners();
  }

  Map<String, dynamic> toJson() {
    return {
      "rotten_value": rottenValue,
      "ripeness": ripeness,
      "bruises": bruises,
      "pest_presence": pestPresence,
      "smell": smell,
      "qc_person": qcPerson,
      "qc_date": qcDate?.toIso8601String(),
      "file_bruises": fileBruises?.path,
      "file_pest": filePest?.path,
      "file_smell": fileSmell?.path,
    };
  }
}
