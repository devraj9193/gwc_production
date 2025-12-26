class WalletBalanceModel {
  int? status;
  int? errorCode;
  WalletBalanceModelData? data;

  WalletBalanceModel({
     this.status,
     this.errorCode,
     this.data,
  });

  factory WalletBalanceModel.fromJson(Map<String, dynamic> json) => WalletBalanceModel(
    status: json["status"],
    errorCode: json["errorCode"],
    data: WalletBalanceModelData.fromJson(json["data"]),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "errorCode": errorCode,
    "data": data?.toJson(),
  };
}

class WalletBalanceModelData {
  DataData? data;

  WalletBalanceModelData({
     this.data,
  });

  factory WalletBalanceModelData.fromJson(Map<String, dynamic> json) => WalletBalanceModelData(
    data: DataData.fromJson(json["data"]),
  );

  Map<String, dynamic> toJson() => {
    "data": data?.toJson(),
  };
}

class DataData {
  String? balanceAmount;

  DataData({
     this.balanceAmount,
  });

  factory DataData.fromJson(Map<String, dynamic> json) => DataData(
    balanceAmount: json["balance_amount"].toString(),
  );

  Map<String, dynamic> toJson() => {
    "balance_amount": balanceAmount,
  };
}
