import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../utils/gwc_apis.dart';
import '../../utils/network_service.dart';
import '../../utils/shipping_member_storage.dart';
import '../model/error_model.dart';
import '../model/login_model/login_model.dart';
import '../model/profile_screens_model/user_profile_model.dart';

enum LoadingType { login, profile }

class AuthProvider extends ChangeNotifier {
  final _prefs = GwcApi.preferences;
  String? userEmail;
  bool isLoginLoading = false;
  bool isProfileLoading = false;
  String? deviceToken;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  GetUserModel? getUserModel;

  bool get isRestricted =>
      _prefs?.getString(ShippingMemberStorage.shippingIsAdmin) == '4';

  // bool get isRestricted => userEmail?.toLowerCase() == "hanita@gmail.com";

  AuthProvider() {
    userEmail = _prefs?.getString(ShippingMemberStorage.shippingMemberEmail);
  }

  void _setLoading(bool value, LoadingType type) {
    if (type == LoadingType.login) isLoginLoading = value;
    if (type == LoadingType.profile) isProfileLoading = value;
    notifyListeners();
  }

  Future<void> buildLogin(BuildContext context) async {
    _setLoading(true, LoadingType.login);
    final phone = emailController.text.trim();
    final pwd = passwordController.text.trim();

    try {
      final res = await NetworkService.post(
        GwcApi.loginApiUrl,
        {'email': phone, 'password': pwd, 'device_token': deviceToken},
        useToken: false,
      );

      final loginModel = LoginModel.fromJson(res);

      if (loginModel.status == 200) {
        await _handleLoginSuccess(loginModel);

        if (loginModel.user != null) {
          await _prefs?.setString(ShippingMemberStorage.userDetails,
              jsonEncode(loginModel.user?.toJson()));
        }

        emailController.clear();
        passwordController.clear();

        if (context.mounted) {
          context.go('/shipping/approved');
        }
      } else {
        if (context.mounted) {
          GwcApi().showSnackBar(
            context,
            (res as ErrorModel).message ?? 'Login failed',
            isError: true,
          );
        }
      }
    } catch (e) {
      debugPrint("Login error: $e");
      if (e is ErrorModel && context.mounted) {
        GwcApi()
            .showSnackBar(context, e.message ?? "Login failed", isError: true);
      } else if (context.mounted) {
        GwcApi().showSnackBar(context, "Login failed. Please try again.",
            isError: true);
      }
    } finally {
      _setLoading(false, LoadingType.login);
    }
  }

  /// Check Login Status on App Launch
  Future<void> checkLoginStatus(BuildContext context) async {
    await Future.delayed(const Duration(seconds: 2));

    bool isLoggedIn = _prefs?.getBool(GwcApi.isLogin) ?? false;

    if (isLoggedIn) {
      context.go('/shipping/approved');
    } else {
      context.go('/login');
    }
  }

  Future<void> _handleLoginSuccess(LoginModel model) async {
    final user = model.user;
    userEmail = user?.email ?? '';

    _prefs?.setString(
        ShippingMemberStorage.shippingMemberId, user?.id?.toString() ?? '');
    _prefs?.setString(
        ShippingMemberStorage.shippingMemberName, user?.name ?? '');
    _prefs?.setString(
        ShippingMemberStorage.shippingMemberEmail, userEmail ?? '');
    _prefs?.setString(
        ShippingMemberStorage.shippingMemberAddress, user?.uvUserId ?? '');
    _prefs?.setString(
        ShippingMemberStorage.shippingIsAdmin, user?.isDoctorAdmin ?? '');
    _prefs?.setString('token', model.accessToken ?? '');
    _prefs?.setBool(GwcApi.isLogin, true);

    await storeUserProfile();
  }

  Future<void> storeUserProfile() async {
    _setLoading(true, LoadingType.profile);
    try {
      final json = await NetworkService.get(GwcApi.getUserProfileApiUrl);
      getUserModel = GetUserModel.fromJson(json);

      _prefs?.setString(ShippingMemberStorage.shippingMemberName,
          getUserModel?.data?.name ?? '');
      _prefs?.setString(ShippingMemberStorage.shippingMemberProfile,
          getUserModel?.data?.profile ?? '');
      _prefs?.setString(ShippingMemberStorage.shippingMemberPhone,
          getUserModel?.data?.phone ?? '');
    } catch (e) {
      debugPrint("Profile fetch error: $e");
    } finally {
      _setLoading(false, LoadingType.profile);
    }
  }
}
