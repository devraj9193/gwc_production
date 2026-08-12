class GetPettyCashModel {
  bool? status;
  String? message;
  List<PettyCash>? data;
  Pagination? pagination;

  GetPettyCashModel({this.status, this.message, this.data, this.pagination});

  GetPettyCashModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'].toString();
    if (json['data'] != null) {
      data = <PettyCash>[];
      json['data'].forEach((v) {
        data!.add(PettyCash.fromJson(v));
      });
    }
    pagination = json['pagination'] != null
        ? Pagination.fromJson(json['pagination'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    if (pagination != null) {
      data['pagination'] = pagination!.toJson();
    }
    return data;
  }
}

class PettyCash {
  int? id;
  String? date;
  String? time;
  String? title;
  String? description;
  String? amount;
  String? invoiceUrl;
  String? fileName;
  bool? isPaid;
  String? addedBy;
  String? createdAt;
  String? updatedAt;

  PettyCash(
      {this.id,
        this.date,
        this.time,
        this.title,
        this.description,
        this.amount,
        this.invoiceUrl,
        this.fileName,
        this.isPaid,
        this.addedBy,
        this.createdAt,
        this.updatedAt});

  PettyCash.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    date = json['date'].toString();
    time = json['time'].toString();
    title = json['title'].toString();
    description = json['description'].toString();
    amount = json['amount'].toString();
    invoiceUrl = json['invoice_url'].toString();
    fileName = json['file_name'].toString();
    isPaid = json['is_paid'];
    addedBy = json['added_by'].toString();
    createdAt = json['created_at'].toString();
    updatedAt = json['updated_at'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['date'] = date;
    data['time'] = time;
    data['title'] = title;
    data['description'] = description;
    data['amount'] = amount;
    data['invoice_url'] = invoiceUrl;
    data['file_name'] = fileName;
    data['is_paid'] = isPaid;
    data['added_by'] = addedBy;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}

class Pagination {
  int? currentPage;
  int? perPage;
  int? total;
  int? lastPage;
  int? from;
  int? to;

  Pagination(
      {this.currentPage,
        this.perPage,
        this.total,
        this.lastPage,
        this.from,
        this.to});

  Pagination.fromJson(Map<String, dynamic> json) {
    currentPage = json['current_page'];
    perPage = json['per_page'];
    total = json['total'];
    lastPage = json['last_page'];
    from = json['from'];
    to = json['to'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['current_page'] = currentPage;
    data['per_page'] = perPage;
    data['total'] = total;
    data['last_page'] = lastPage;
    data['from'] = from;
    data['to'] = to;
    return data;
  }
}