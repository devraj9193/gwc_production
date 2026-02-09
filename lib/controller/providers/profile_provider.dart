import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:gwc_shipping_web/utils/app_config.dart';
import '../model/cash_free_models/order_status_model.dart';
import '../model/profile_screens_model/pincode_model/pincode_details_model.dart';
import '../model/shiprocket_auth_model/service_ability_model.dart';
import '../model/shiprocket_auth_model/wallet_balance_model.dart';
import '../model/profile_screens_model/user_profile_model.dart';
import '../../utils/gwc_apis.dart';
import '../../utils/network_service.dart';

enum LoadingType { getWallet, getProfile, getPinCode, getOrderStatus, getAvailableCouriers }

class ProfileProvider extends ChangeNotifier {
  String walletBalance = "";
  WalletBalanceModel? walletBalanceModel;
  bool isWalletLoading = false;

  Timer? _walletTimer;

  Future<void> startWalletAutoRefresh() async {
    // First call → show loading
    await fetchWalletBalance(showLoader: true);

    // Cancel existing timer if any
    _walletTimer?.cancel();

    // Start refreshing every 30 seconds → NO loading
    _walletTimer = Timer.periodic(const Duration(minutes: 15), (timer) {
      fetchWalletBalance(showLoader: false); // silent refresh
    });
  }

  @override
  void dispose() {
    _walletTimer?.cancel();
    super.dispose();
  }

  Future<void> fetchWalletBalance({bool showLoader = true}) async {
    if (showLoader) {
      _setLoading(true, LoadingType.getWallet);
    }

    try {
      final result = await NetworkService.post(
        GwcApi.walletBalanceApiUrl,
        {},
      );
      walletBalanceModel = WalletBalanceModel.fromJson(result);
      walletBalance = walletBalanceModel?.data?.data?.balanceAmount ?? "0";

      notifyListeners(); // update UI silently
    } catch (e) {
      debugPrint("Error fetching wallet balance: $e");
    } finally {
      if (showLoader) {
        _setLoading(false, LoadingType.getWallet);
      }
    }
  }

  bool get canShowPackButtonCached {
    final amount = double.tryParse(walletBalance) ?? 0.0;
    return amount >= 200;
  }

  Future<bool> canShowPackButtonFresh() async {
    await fetchWalletBalance(showLoader: false);
    final amount = double.tryParse(walletBalance) ?? 0.0;
    return amount >= 200;
  }

  bool isLoading = false;
  GetUserModel? getUserModel;

  Future<void> fetchProfiles() async {
    _setLoading(true, LoadingType.getProfile);

    try {
      final result = await NetworkService.get(GwcApi.getUserProfileApiUrl);
      getUserModel = GetUserModel.fromJson(result);
    } catch (e) {
      debugPrint("Error fetching profile: $e");
      getUserModel = null;
    } finally {
      _setLoading(false, LoadingType.getProfile);
    }
  }

  // ─── Check PinCode ───
  TextEditingController pinCodeController = TextEditingController();
  bool isPinCodeLoading = false;
  OrderStatus? order;

  Future<bool> fetchPinCodeDetails(BuildContext context) async {
    _setLoading(true, LoadingType.getPinCode);

    try {
      final url =
          '${GwcApi.pinCodeApiUrl}${pinCodeController.text}'; // Should point to your BACKEND proxy
      final res = await NetworkService.get(url);
      final model = PinCodeDetailsModel.fromJson(res);

      if (model.status == 200) {
        response = model.response;
        debugPrint("Order Status: ${model.response?.postOffice}");
        return true;
      } else {
        AppConfig().showSnackbar(
          context,
          model.response?.message ?? "Failed to fetch order",
          isError: true,
        );
        return false;
      }
    } catch (e) {
      debugPrint('Order‑err: $e');
      order = null;
      if (context.mounted) {
        AppConfig().showSnackbar(
          context,
          "Failed to fetch order",
          isError: true,
        );
      }
      return false;
    } finally {
      if (context.mounted) {
        _setLoading(false, LoadingType.getPinCode);
      }
    }
  }

  // ─── Check Available Couriers ───
  TextEditingController courierPinCodeController = TextEditingController();
  TextEditingController courierWeightController = TextEditingController();
  bool isCourierLoading = false;

  List<AvailableCourierCompany> couriers = [];

  Future<bool> fetchAvailableCouriers(BuildContext context) async {
    _setLoading(true, LoadingType.getAvailableCouriers);

    try {
      final body = {
        "pickup_postcode": "560092",
        "delivery_postcode": courierPinCodeController.text.trim(),
        "weight": courierWeightController.text.trim(),
        "cod": "0",
      };

      final res = await NetworkService.post(GwcApi.serviceAvailabilityApiUrl, body);

      final model = GetServiceAbilityModel.fromJson(res);

      // Check for successful status
      if (model.status != 200) {
        AppConfig().showSnackbar(
          context,
          model.message ?? "Failed to fetch couriers",
          isError: true,
        );
        return false;
      }

      // Update couriers list from response data
      couriers = model.data?.data?.availableCourierCompanies ?? [];
      return true;
    } catch (e) {
      debugPrint('Courier-fetch error: $e');
      couriers = [];
      if (context.mounted) {
        AppConfig().showSnackbar(
          context,
          "Failed to fetch couriers",
          isError: true,
        );
      }
      return false;
    } finally {
      if (context.mounted) {
        _setLoading(false, LoadingType.getAvailableCouriers);
      }
    }
  }

  // ─── Cash free Order status ───
  TextEditingController orderIdController = TextEditingController();
  bool isOrderStatusLoading = false;
  Response? response;

  Future<bool> fetchOrderDetails(BuildContext context) async {
    _setLoading(true, LoadingType.getOrderStatus);

    try {
      final url =
          '${GwcApi.cashFreeOrderStatusApiUrl}${orderIdController.text}'; // Should point to your BACKEND proxy
      final res = await NetworkService.get(url);
      final model = CashFreeOrderStatusModel.fromJson(res);

      if (model.success ?? false) {
        order = model.data?.order;
        debugPrint("Order Status: ${order?.orderStatus}");
        return true;
      } else {
        AppConfig().showSnackbar(
          context,
          model.message ?? "Failed to fetch order",
          isError: true,
        );
        return false;
      }
    } catch (e) {
      debugPrint('Order‑err: $e');
      order = null;
      if (context.mounted) {
        AppConfig().showSnackbar(
          context,
          "Failed to fetch order",
          isError: true,
        );
      }
      return false;
    } finally {
      if (context.mounted) {
        _setLoading(false, LoadingType.getOrderStatus);
      }
    }
  }

  void _setLoading(bool value, LoadingType type) {
    if (type == LoadingType.getWallet) isWalletLoading = value;
    if (type == LoadingType.getProfile) isLoading = value;
    if (type == LoadingType.getPinCode) isPinCodeLoading = value;
    if (type == LoadingType.getOrderStatus) isOrderStatusLoading = value;
    if (type == LoadingType.getAvailableCouriers) isCourierLoading = value;
    notifyListeners();
  }
}
