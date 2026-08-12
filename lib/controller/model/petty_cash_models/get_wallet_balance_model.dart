class GetWalletBalanceModel {
  bool? status;
  String? balance;
  String? formattedBalance;

  GetWalletBalanceModel({this.status, this.balance, this.formattedBalance});

  GetWalletBalanceModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    balance = json['balance'].toString();
    formattedBalance = json['formatted_balance'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data =  <String, dynamic>{};
    data['status'] = status;
    data['balance'] = balance;
    data['formatted_balance'] = formattedBalance;
    return data;
  }
}
