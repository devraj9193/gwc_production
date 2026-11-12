import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../utils/gwc_apis.dart';
import '../../utils/network_service.dart';
import '../model/stock_out_logs_model/stock_out_logs_model.dart';

enum LoadingType { stockOutLog }

class StockOutLogProvider extends ChangeNotifier {
  /// ================= LOADING STATE =================
  final Set<LoadingType> _loadingTypes = {};

  bool isLoading(LoadingType type) => _loadingTypes.contains(type);

  void setLoading(LoadingType type, bool value) {
    value ? _loadingTypes.add(type) : _loadingTypes.remove(type);
    notifyListeners();
  }

  /// ERROR
  void handleError(BuildContext context, Object error) {
    GwcApi().showSnackBar(context, "Error: $error", isError: true);
  }

  List<String> stockLogsStatus = ["Stock Out Log"];

  List<StockOutLogs> stockLogs = [];

  Future<void> fetchStockOutLog(
    BuildContext context, {
    required DateTime fromDate,
    required DateTime toDate,
  }) async {
    setLoading(LoadingType.stockOutLog, true);

    try {
      final formatter = DateFormat('yyyy-MM-dd');

      final data = await NetworkService.get(GwcApi.getStockLogsApiUrl(
          formatter.format(fromDate), formatter.format(toDate)));

      if (data["status"] == 200) {
        final model = StockOutLogsModel.fromJson(data);
        stockLogs = model.data ?? [];
      } else {
        handleError(context, data["message"]);
      }
    } catch (e) {
      handleError(context, "Error $e");
    } finally {
      setLoading(LoadingType.stockOutLog, false);
    }
  }
}
