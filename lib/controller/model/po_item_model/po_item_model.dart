
class POItem {
  String name;
  String? qcStatus;
  DateTime? expiryDate;
  String? fileName;
  String? filePath;
  int quantity;

  POItem({
    required this.name,
    this.qcStatus,
    this.expiryDate,
    this.fileName,
    this.filePath,
    this.quantity = 1,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'qc_status': qcStatus,
      'expiry_date': expiryDate?.toIso8601String(),
      'file_name': fileName,
      'quantity': quantity,
    };
  }
}
