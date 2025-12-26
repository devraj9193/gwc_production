import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../model/additional_order_models/get_additional_order_model.dart';
import '../model/create_purchase_model/get_items_list_model.dart';
import '../model/create_purchase_model/get_po_list_model.dart';
import '../model/create_purchase_model/get_raw_material_model.dart';
import '../model/create_purchase_model/get_vendor_list_model.dart';
import '../model/create_purchase_model/get_vendor_raw_material_list_model.dart';
import '../model/custom_order_model/get_custom_order_model.dart';
import '../model/customer_order_details_model.dart';
import '../model/delivery_update_model/get_delivery_update_model.dart';
import '../model/delivery_update_model/send_delivery_update_model.dart';
import '../model/error_model.dart';
import '../model/login_model/login_model.dart';
import '../model/login_model/logout_model.dart';
import '../model/notification_list_model.dart';
import '../model/send_packed_model.dart';
import '../model/shipping_customer_list_model/pending_list_model.dart';
import '../model/send_shipping_model.dart';
import '../model/shipping_product_model/get_other_packed_model.dart';
import '../model/shipping_product_model/shipping_product_model.dart';
import '../model/shiprocket_auth_model/assign_courier_model.dart';
import '../model/shiprocket_auth_model/label_model.dart';
import '../model/shiprocket_auth_model/pickup_generate_model.dart';
import '../model/shiprocket_auth_model/service_ability_model.dart';
import '../model/shiprocket_auth_model/ship_rocket_error_model.dart';
import '../model/shiprocket_auth_model/ship_rocket_order_details_model.dart';
import '../model/shiprocket_auth_model/ship_rocket_order_list_model.dart';
import '../model/shiprocket_auth_model/ship_tracking_model.dart';
import '../model/shiprocket_auth_model/shiprocket_auth_model/shiprocket_auth_model.dart';
import '../model/shiprocket_auth_model/wallet_balance_model.dart';
import '../model/tracking_model/shipping_track_model.dart';
import '../model/upload_files_model/get_uploaded_files_model.dart';
import '../model/upload_files_model/submit_upload_files_model.dart';
import '../model/profile_screens_model/user_profile_model.dart';
import '../../utils/app_config.dart';
import '../../utils/gwc_apis.dart';
import '../../utils/shipping_member_storage.dart';
import '../../widgets/widgets.dart';

class ApiClient {
  ApiClient({
    required this.httpClient,
  });

  final http.Client httpClient;
  SharedPreferences? preferences;

  final _prefs = GwcApi.preferences;

  String getHeaderToken() {
    if (_prefs != null) {
      final token = _prefs!.getString("token");
      // AppConfig().tokenUser
      // .substring(2, AppConstant().tokenUser.length - 1);
      return "Bearer $token";
    } else {
      return "Bearer ${""}";
    }
  }

  String getShipRocketHeaderToken() {
    if (_prefs != null) {
      final token = _prefs!.getString(AppConfig().shipRocketBearer);
      // AppConfig().tokenUser
      // .substring(2, AppConstant().tokenUser.length - 1);
      return "Bearer $token";
    } else {
      return "Bearer ${""}";
    }
  }

  serverLoginWithOtpApi(String phone, String otp, String deviceToken) async {
    var path = GwcApi.loginApiUrl;

    dynamic result;

    Map bodyParam = {
      'email': phone,
      'password': otp,
      'device_token': deviceToken
    };
    print("Login Details : $bodyParam");

    try {
      final response = await httpClient
          .post(Uri.parse(path), body: bodyParam)
          .timeout(const Duration(seconds: 45));

      print('serverLoginWithOtpApi Response header: $path');
      print('serverLoginWithOtpApi Response status: ${response.statusCode}');
      print('serverLoginWithOtpApi Response body: ${response.body}');
      final res = jsonDecode(response.body);

      print('serverLoginWithOtpApi Response body: ${res['status']}');

      if (response.statusCode == 200) {
        if (res['status'] == 200) {
          result = LoginModel.fromJson(res);
        } else {
          result = ErrorModel.fromJson(res);
        }
      } else {
        result = ErrorModel.fromJson(res);
      }
    } catch (e) {
      result = ErrorModel(status: "0", message: e.toString());
    }
    return result;
  }

  serverLogoutApi() async {
    var path = GwcApi.logoutApiUrl;

    dynamic result;

    try {
      final response = await httpClient.post(
        Uri.parse(path),
        headers: {
          // "Authorization": "Bearer ${AppConfig().bearerToken}",
          "Authorization": getHeaderToken(),
        },
      ).timeout(Duration(seconds: 45));

      print('serverLogoutApi Response header: $path');
      print('serverLogoutApi Response status: ${response.statusCode}');
      print('serverLogoutApi Response body: ${response.body}');
      final res = jsonDecode(response.body);

      if (response.statusCode == 200) {
        if (res['status'] == 200) {
          result = LogoutModel.fromJson(res);
          // inMemoryStorage.cache.clear();
        } else {
          result = ErrorModel.fromJson(res);
        }
      } else if (response.statusCode == 500) {
        result = ErrorModel(status: "0", message: GwcApi.oopsMessage);
      } else {
        result = ErrorModel.fromJson(res);
      }
    } catch (e) {
      result = ErrorModel(status: "0", message: e.toString());
    }
    return result;
  }

  Future getProfileDetailsApi(String accessToken) async {
    final path = GwcApi.getUserProfileApiUrl;
    var result;

    print("token: $accessToken");
    try {
      final response = await httpClient.get(
        Uri.parse(path),
        headers: {
          "Authorization": "Bearer $accessToken",
        },
      ).timeout(const Duration(seconds: 45));

      print("getUserProfileApi response code:${response.statusCode}");
      print("getUserProfileApi response body:${response.body}");

      final res = jsonDecode(response.body);
      print('${res['status'].runtimeType} ${res['status']}');
      if (res['status'].toString() == '200') {
        print("names : ${res['data']['name']}");
        result = GetUserModel.fromJson(res);
      } else if (response.statusCode == 500) {
        result = ErrorModel(status: "0", message: GwcApi.oopsMessage);
      } else {
        result = ErrorModel.fromJson(res);
      }
    } catch (e) {
      print("getUserProfileApi catch error $e");
      result = ErrorModel(status: "0", message: e.toString());
    }
    return result;
  }

  getShipmentListApi() async {
    String url = GwcApi.pendingUserListApiUrl;
    print(url);

    dynamic result;
    try {
      final response = await httpClient.get(
        Uri.parse(url),
        headers: {
          'Authorization': getHeaderToken(),
        },
      ).timeout(const Duration(seconds: 45));

      print('getShipmentListApi Url: $url');
      print('getShipmentListApi Response status: ${response.statusCode}');
      // print('getShipmentListApi Response body: ${response.body}');

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        result = PendingUserList.fromJson(json);
      } else if (response.statusCode == 500) {
        result = ErrorModel(status: "0", message: GwcApi.oopsMessage);
      } else {
        result = ErrorModel(
            status: response.statusCode.toString(), message: response.body);
      }
    } catch (e) {
      print(e);
      result = ErrorModel(status: "", message: e.toString());
    }
    return result;
  }

  Future getNotificationListApi() async {
    String url = GwcApi.notificationListUrl;
    print(url);

    dynamic result;
    try {
      final response = await httpClient.get(
        Uri.parse(url),
        headers: {
          'Authorization': getHeaderToken(),
        },
      ).timeout(const Duration(seconds: 45));

      print('getShipmentListApi Url: $url');
      print('getShipmentListApi Response status: ${response.statusCode}');
      print('getShipmentListApi Response body: ${response.body}');

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        result = NotificationList.fromJson(json);
      } else if (response.statusCode == 500) {
        result = ErrorModel(status: "0", message: GwcApi.oopsMessage);
      } else {
        result = ErrorModel(
            status: response.statusCode.toString(), message: response.body);
      }
    } catch (e) {
      print(e);
      result = ErrorModel(status: "", message: e.toString());
    }
    return result;
  }

  getShoppingItemApi(String userId) async {
    String url = "${GwcApi.userOrderDetailsApiUrl}/$userId";

    SharedPreferences preferences = await SharedPreferences.getInstance();
    var token = preferences.getString("token")!;

    dynamic result;
    // try {
    final response = await httpClient.get(
      Uri.parse(url),
      headers: {
        'Authorization': "Bearer $token",
      },
    ).timeout(const Duration(seconds: 45));

    print('getShoppingItemApi Url: $url');
    print('getShoppingItemApi Response status: ${response.statusCode}');
    print('getShoppingItemApi Response body: ${response.body}');

    final res = jsonDecode(response.body);
    print('${res['status'].runtimeType} ${res['status']}');
    if (res['status'].toString() == '200') {
      result = ShippingProductModel.fromJson(res);
    } else if (response.statusCode == 500) {
      result = ErrorModel(status: "0", message: AppConfig.oopsMessage);
    } else {
      result = ErrorModel.fromJson(res);
    }

    // } catch (e) {
    //   print(e);
    //   result = ErrorModel(status: "", message: e.toString());
    // }
    return result;
  }

  sendShippingStatusApi(
    String status,
    String reason,
    String weight,
    String userId,
    String length,
    String breadth,
    String height,String courierId,
  ) async {
    final String path = "${GwcApi.shippingUpdateStatus}/$userId";

    Map<String, dynamic> bodyParam = {
      'status': status,
      'reason': reason,
      'weight': weight,
      'length': length,
      'breadth': breadth,
      'height': height,
      // 'courier_id':courierId
    };

    print("Send Data : $bodyParam");
    dynamic result;

    SharedPreferences preferences = await SharedPreferences.getInstance();
    var token = preferences.getString("token")!;

    try {
      final response = await httpClient.post(
        Uri.parse(path),
        headers: {
          "Authorization": "Bearer $token",
        },
        body: bodyParam,
      );

      print('sendShippingStatusApi Response header: $path');
      print('sendShippingStatusApi Response status: ${response.statusCode}');
      print('sendShippingStatusApi Response body: ${response.body}');

      final json = jsonDecode(response.body);

      if (response.statusCode == 200) {
        if (json["status"] == 200) {
          result = SendShippingStatusModel.fromJson(json);
        } else {
          result = ErrorModel.fromJson(json);
        }
      } else {
        result = ErrorModel.fromJson(json);
      }
    } catch (e) {
      print("catch error: $e");
      result = ErrorModel(status: "0", message: e.toString());
    }
    return result;
  }

  sendPackedDetailsApi(Map m) async {
    final String path = GwcApi.packedDetailsApiUrl;

    print("Send Data : $m");
    dynamic result;

    SharedPreferences preferences = await SharedPreferences.getInstance();
    var token = preferences.getString("token")!;

    try {
      final response = await httpClient.post(
        Uri.parse(path),
        headers: {
          "Authorization": "Bearer $token",
        },
        body: m,
      );

      print('sendPackedDetailsApi Response header: $path');
      print('sendPackedDetailsApi Response status: ${response.statusCode}');
      print('sendPackedDetailsApi Response body: ${response.body}');

      final json = jsonDecode(response.body);

      if (response.statusCode == 200) {
        if (json["status"] == 200) {
          result = SendPackedModel.fromJson(json);
        } else {
          result = ErrorModel.fromJson(json);
        }
      } else {
        result = ErrorModel.fromJson(json);
      }
    } catch (e) {
      print("catch error: $e");
      result = ErrorModel(status: "0", message: e.toString());
    }
    return result;
  }

  getOtherPackedDetailsApi(String userId) async {
    String url = "${GwcApi.packedGetOtherDetailsApiUrl}$userId";

    SharedPreferences preferences = await SharedPreferences.getInstance();
    var token = preferences.getString("token")!;

    dynamic result;
    try {
      final response = await httpClient.get(
        Uri.parse(url),
        headers: {
          'Authorization': "Bearer $token",
        },
      ).timeout(const Duration(seconds: 45));

      print('getOtherPackedDetailsApi Url: $url');
      print('getOtherPackedDetailsApi Response status: ${response.statusCode}');
      print('getOtherPackedDetailsApi Response body: ${response.body}');

      final res = jsonDecode(response.body);
      print('${res['status'].runtimeType} ${res['status']}');
      if (res['status'].toString() == '200') {
        result = GetOtherPackedModel.fromJson(res);
      } else if (response.statusCode == 500) {
        result = ErrorModel(status: "0", message: AppConfig.oopsMessage);
      } else {
        result = ErrorModel.fromJson(res);
      }
    } catch (e) {
      print(e);
      result = ErrorModel(status: "", message: e.toString());
    }
    return result;
  }

  sendOtherPackedDetailsApi(Map m) async {
    final String path = GwcApi.packedOtherDetailsApiUrl;

    print("Send Data : $m");
    dynamic result;

    SharedPreferences preferences = await SharedPreferences.getInstance();
    var token = preferences.getString("token")!;

    try {
      final response = await httpClient.post(
        Uri.parse(path),
        headers: {
          "Authorization": "Bearer $token",
        },
        body: m,
      );

      print('sendOtherPackedDetailsApi Response header: $path');
      print(
          'sendOtherPackedDetailsApi Response status: ${response.statusCode}');
      print('sendOtherPackedDetailsApi Response body: ${response.body}');

      final json = jsonDecode(response.body);

      if (response.statusCode == 200) {
        if (json["status"] == 200) {
          result = SendPackedModel.fromJson(json);
        } else {
          result = ErrorModel.fromJson(json);
        }
      } else {
        result = ErrorModel.fromJson(json);
      }
    } catch (e) {
      print("catch error: $e");
      result = ErrorModel(status: "0", message: e.toString());
    }
    return result;
  }

  sendDispatchApi(Map m) async {
    final String path = GwcApi.sendDispatchApiUrl;

    print("Send sendDispatchApi Data : $m");
    dynamic result;

    SharedPreferences preferences = await SharedPreferences.getInstance();
    var token = preferences.getString("token")!;

    try {
      final response = await httpClient.post(
        Uri.parse(path),
        headers: {
          "Authorization": "Bearer $token",
        },
        body: m,
      );

      print('sendDispatchApi Response header: $path');
      print('sendDispatchApi Response status: ${response.statusCode}');
      print('sendDispatchApi Response body: ${response.body}');

      final json = jsonDecode(response.body);

      if (response.statusCode == 200) {
        if (json["status"] == 200) {
          result = SendPackedModel.fromJson(json);
        } else {
          result = ErrorModel.fromJson(json);
        }
      } else {
        result = ErrorModel.fromJson(json);
      }
    } catch (e) {
      print("catch error: $e");
      result = ErrorModel(status: "0", message: e.toString());
    }
    return result;
  }

  Future submitDeliveryUpdateApi(Map form, dynamic sign) async {
    final path = GwcApi.submitDeliveryUpdateApiUrl;

    var result;
    print("form: $form");

    form.forEach((key, value) {
      print("$key---$value");
    });

    Map<String, String> m2 = Map.from(form);

    try {
      var request = http.MultipartRequest('POST', Uri.parse(path));
      var headers = {
        "Authorization": getHeaderToken(),
        'Accept': 'application/json',
      };

      if (sign != null) {
        request.files.add(http.MultipartFile.fromBytes(
            'pick_up_person_sign', sign as List<int>,
            filename: "pick_up_person_sign.png"));
      }

      request.headers.addAll(headers);
      request.fields.addAll(m2);

      print("upload files : ${request.files}");

      var response = await http.Response.fromStream(await request.send())
          .timeout(const Duration(seconds: 50));

      print("submitDeliveryUpdateApi response code:$path");
      print("submitDeliveryUpdateApi response code:${response.statusCode}");
      print("submitDeliveryUpdateApi response body:${response.body}");

      final res = jsonDecode(response.body);
      print('${res['status'].runtimeType} ${res['status']}');
      if (res['status'].toString() == '200') {
        result = SubmitDeliveryUpdateModel.fromJson(res);
      } else if (response.statusCode == 500) {
        result = ErrorModel(status: "0", message: AppConfig.oopsMessage);
      } else {
        result = ErrorModel.fromJson(res);
      }
    } catch (e) {
      print("catch error: $e");
      result = ErrorModel(status: "0", message: e.toString());
    }
    return result;
  }

  Future getDeliveryUpdateApi(String userId) async {
    final path = "${GwcApi.getDeliveryUpdateApiUrl}$userId";
    var result;

    // try {
    final response = await httpClient.get(
      Uri.parse(path),
      headers: {
        "Authorization": getHeaderToken(),
      },
    ).timeout(const Duration(seconds: 45));

    print("getDeliveryUpdateApi response code:${response.statusCode}");
    print("getDeliveryUpdateApi response body:${response.body}");

    final res = jsonDecode(response.body);
    print('${res['status'].runtimeType} ${res['status']}');
    if (res['status'].toString() == '200') {
      result = GetDeliveryUpdateModel.fromJson(res);
    } else if (response.statusCode == 500) {
      result = ErrorModel(status: "0", message: GwcApi.oopsMessage);
    } else {
      result = ErrorModel.fromJson(res);
    }
    // } catch (e) {
    //   print("getDeliveryUpdateApi catch error ${e}");
    //   result = ErrorModel(status: "0", message: e.toString());
    // }
    return result;
  }

  Future getUploadFilesApi(String userId) async {
    final path = "${GwcApi.getUploadFilesApiUrl}/$userId";
    var result;

    try {
      final response = await httpClient.get(
        Uri.parse(path),
        headers: {
          "Authorization": getHeaderToken(),
        },
      ).timeout(const Duration(seconds: 45));

      print("getUploadFilesApi response code:${response.statusCode}");
      print("getUploadFilesApi response body:${response.body}");

      final res = jsonDecode(response.body);
      print('${res['status'].runtimeType} ${res['status']}');
      if (res['status'].toString() == '200') {
        result = GetUploadedFilesModel.fromJson(res);
      } else if (response.statusCode == 500) {
        result = ErrorModel(status: "0", message: GwcApi.oopsMessage);
      } else {
        result = ErrorModel.fromJson(res);
      }
    } catch (e) {
      print("getUploadFilesApi catch error ${e}");
      result = ErrorModel(status: "0", message: e.toString());
    }
    return result;
  }

  Future submitUploadFilesApi(Map form, List<PlatformFile>? files) async {
    final path = GwcApi.submitUploadFilesApiUrl;

    var result;
    print("form: $form");

    form.forEach((key, value) {
      print("$key---$value");
    });

    print("Upload Files : $files");

    Map<String, String> m2 = Map.from(form);
    print(m2);
    try {
      var request = http.MultipartRequest('POST', Uri.parse(path));
      var headers = {
        "Authorization": getHeaderToken(),
        'Accept': 'application/json',
      };

      if (files != null) {
        files.forEach((element) async {
          request.files.add(http.MultipartFile.fromBytes(
              'files[]', element.bytes as List<int>,
              filename: element.name));
        });
      }

      request.headers.addAll(headers);
      request.fields.addAll(m2);

      print("upload files : ${request.files}");

      var response = await http.Response.fromStream(await request.send())
          .timeout(const Duration(seconds: 50));

      print("submitUploadFilesApi response code:$path");
      print("submitUploadFilesApi response code:${response.statusCode}");
      print("submitUploadFilesApi response body:${response.body}");

      final res = jsonDecode(response.body);
      print('${res['status'].runtimeType} ${res['status']}');
      if (res['status'].toString() == '200') {
        result = SubmitUploadFilesModel.fromJson(res);
      } else if (response.statusCode == 500) {
        result = ErrorModel(status: "0", message: AppConfig.oopsMessage);
      } else {
        result = ErrorModel.fromJson(res);
      }
    } catch (e) {
      print("catch error: ${e}");
      result = ErrorModel(status: "0", message: e.toString());
    }
    return result;
  }

  getAdditionalOrdersApi() async {
    String url = GwcApi.getAdditionalOrderApiUrl;
    print(url);

    dynamic result;
    try {
      final response = await httpClient.get(
        Uri.parse(url),
        headers: {
          'Authorization': getHeaderToken(),
        },
      ).timeout(const Duration(seconds: 45));

      print('getAdditionalOrdersApi Url: $url');
      print('getAdditionalOrdersApi Response status: ${response.statusCode}');
      print('getAdditionalOrdersApi Response body: ${response.body}');

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        result = GetAdditionalOrderModel.fromJson(json);
      } else if (response.statusCode == 500) {
        result = ErrorModel(status: "0", message: GwcApi.oopsMessage);
      } else {
        result = ErrorModel(
            status: response.statusCode.toString(), message: response.body);
      }
    } catch (e) {
      print(e);
      result = ErrorModel(status: "", message: e.toString());
    }
    return result;
  }

  sendPackedStatusApi(Map m) async {
    final String path = GwcApi.packedStatusApiUrl;

    print("Send Data : $m");
    dynamic result;

    SharedPreferences preferences = await SharedPreferences.getInstance();
    var token = preferences.getString("token")!;

    try {
      final response = await httpClient.post(
        Uri.parse(path),
        headers: {
          "Authorization": "Bearer $token",
        },
        body: m,
      );

      print('sendPackedStatusApi Response header: $path');
      print('sendPackedStatusApi Response status: ${response.statusCode}');
      print('sendPackedStatusApi Response body: ${response.body}');

      final json = jsonDecode(response.body);

      if (response.statusCode == 200) {
        if (json["status"] == 200) {
          result = SendShippingStatusModel.fromJson(json);
        } else {
          result = ErrorModel.fromJson(json);
        }
      } else {
        result = ErrorModel.fromJson(json);
      }
    } catch (e) {
      print("catch error: $e");
      result = ErrorModel(status: "0", message: e.toString());
    }
    return result;
  }

  getCustomAdditionalOrdersApi() async {
    String url = GwcApi.getCustomAdditionalOrderApiUrl;
    print(url);

    dynamic result;
    try {
      final response = await httpClient.get(
        Uri.parse(url),
        headers: {
          'Authorization': getHeaderToken(),
        },
      ).timeout(const Duration(seconds: 45));

      print('getCustomAdditionalOrdersApi Url: $url');
      print('getCustomAdditionalOrdersApi Response status: ${response.statusCode}');
      print('getCustomAdditionalOrdersApi Response body: ${response.body}');

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        result = GetCustomAdditionalOrderModel.fromJson(json);
      } else if (response.statusCode == 500) {
        result = ErrorModel(status: "0", message: GwcApi.oopsMessage);
      } else {
        result = ErrorModel(
            status: response.statusCode.toString(), message: response.body);
      }
    } catch (e) {
      print(e);
      result = ErrorModel(status: "", message: e.toString());
    }
    return result;
  }

  sendCustomPackedStatusApi(Map m) async {
    final String path = GwcApi.customPackedStatusApiUrl;

    print("Send Data : $m");
    dynamic result;

    SharedPreferences preferences = await SharedPreferences.getInstance();
    var token = preferences.getString("token")!;

    try {
      final response = await httpClient.post(
        Uri.parse(path),
        headers: {
          "Authorization": "Bearer $token",
        },
        body: m,
      );

      print('sendPackedStatusApi Response header: $path');
      print('sendPackedStatusApi Response status: ${response.statusCode}');
      print('sendPackedStatusApi Response body: ${response.body}');

      final json = jsonDecode(response.body);

      if (response.statusCode == 200) {
        if (json["status"] == 200) {
          result = SendShippingStatusModel.fromJson(json);
        } else {
          result = ErrorModel.fromJson(json);
        }
      } else {
        result = ErrorModel.fromJson(json);
      }
    } catch (e) {
      print("catch error: $e");
      result = ErrorModel(status: "0", message: e.toString());
    }
    return result;
  }

  getPOListApi() async {
    String url = GwcApi.getPOListApiUrl;
    print(url);

    dynamic result;
    try {
      final response = await httpClient.get(
        Uri.parse(url),
        headers: {
          'Authorization': getHeaderToken(),
        },
      ).timeout(const Duration(seconds: 45));

      print('getPOListApi Url: $url');
      print('getPOListApi Response status: ${response.statusCode}');
      print('getPOListApi Response body: ${response.body}');

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        result = GetPOListModel.fromJson(json);
      } else if (response.statusCode == 500) {
        result = ErrorModel(status: "0", message: GwcApi.oopsMessage);
      } else {
        result = ErrorModel(
            status: response.statusCode.toString(), message: response.body);
      }
    } catch (e) {
      print(e);
      result = ErrorModel(status: "", message: e.toString());
    }
    return result;
  }

  getVendorListApi() async {
    String url = GwcApi.getVendorListApiUrl;
    print(url);

    dynamic result;
    try {
      final response = await httpClient.get(
        Uri.parse(url),
        headers: {
          'Authorization': getHeaderToken(),
        },
      ).timeout(const Duration(seconds: 45));

      print('getVendorListApi Url: $url');
      print('getVendorListApi Response status: ${response.statusCode}');
      print('getVendorListApi Response body: ${response.body}');

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        result = GetVendorListModel.fromJson(json);
      } else if (response.statusCode == 500) {
        result = ErrorModel(status: "0", message: GwcApi.oopsMessage);
      } else {
        result = ErrorModel(
            status: response.statusCode.toString(), message: response.body);
      }
    } catch (e) {
      print(e);
      result = ErrorModel(status: "", message: e.toString());
    }
    return result;
  }

  getItemsListApi(int id) async {
    String url = "${GwcApi.getItemsListApiUrl}$id";
    print(url);

    dynamic result;
    try {
      final response = await httpClient.get(
        Uri.parse(url),
        headers: {
          'Authorization': getHeaderToken(),
        },
      ).timeout(const Duration(seconds: 45));

      print('getItemsListApi Url: $url');
      print('getItemsListApi Response status: ${response.statusCode}');
      print('getItemsListApi Response body: ${response.body}');

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        result = GetItemsListModel.fromJson(json);
      } else if (response.statusCode == 500) {
        result = ErrorModel(status: "0", message: GwcApi.oopsMessage);
      } else {
        result = ErrorModel(
            status: response.statusCode.toString(), message: response.body);
      }
    } catch (e) {
      print(e);
      result = ErrorModel(status: "", message: e.toString());
    }
    return result;
  }

  getVendorRawMaterialListApi(int id) async {
    String url = "${GwcApi.getVendorRawMaterialListApiUrl}$id";
    print(url);

    dynamic result;
    try {
      final response = await httpClient.get(
        Uri.parse(url),
        headers: {
          'Authorization': getHeaderToken(),
        },
      ).timeout(const Duration(seconds: 45));

      print('getVendorRawMaterialListApi Url: $url');
      print('getVendorRawMaterialListApi Response status: ${response.statusCode}');
      print('getVendorRawMaterialListApi Response body: ${response.body}');

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        result = GetVendorRawMaterialListModel.fromMap(json);
      } else if (response.statusCode == 500) {
        result = ErrorModel(status: "0", message: GwcApi.oopsMessage);
      } else {
        result = ErrorModel(
            status: response.statusCode.toString(), message: response.body);
      }
    } catch (e) {
      print(e);
      result = ErrorModel(status: "", message: e.toString());
    }
    return result;
  }

  submitPOApi(Map m) async {
    final String path = GwcApi.submitPOApiUrl;

    print("Send Data : $m");
    dynamic result;

    try {
      final response = await httpClient.post(
        Uri.parse(path),
        headers: {
          "Content-Type": "application/json",
          "Authorization": getHeaderToken(),
        },
        body: jsonEncode(m),
      );

      print('submitPOApi Response header: $path');
      print('submitPOApi Response status: ${response.statusCode}');
      print('submitPOApi Response body: ${response.body}');

      final json = jsonDecode(response.body);

      if (response.statusCode == 201) {
        if (json["success"] == true) {
          result = SendShippingStatusModel.fromJson(json);
        } else {
          result = ErrorModel.fromJson(json);
        }
      } else {
        result = ErrorModel.fromJson(json);
      }
    } catch (e) {
      print("catch error: $e");
      result = ErrorModel(status: "0", message: e.toString());
    }
    return result;
  }

  getRawMaterialApi() async {
    String url = GwcApi.getRawMaterialApiUrl;
    print(url);

    dynamic result;
    try {
      final response = await httpClient.get(
        Uri.parse(url),
        headers: {
          'Authorization': getHeaderToken(),
        },
      ).timeout(const Duration(seconds: 45));

      print('getRawMaterialApi Url: $url');
      print('getRawMaterialApi Response status: ${response.statusCode}');
      print('getRawMaterialApi Response body: ${response.body}');

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        result = GetRawMaterialModel.fromMap(json);
      } else if (response.statusCode == 500) {
        result = ErrorModel(status: "0", message: GwcApi.oopsMessage);
      } else {
        result = ErrorModel(
            status: response.statusCode.toString(), message: response.body);
      }
    } catch (e) {
      print(e);
      result = ErrorModel(status: "", message: e.toString());
    }
    return result;
  }

  // --- Ship Rocket --- //
  Future getShippingTokenApi() async {
    final path = GwcApi.shipRocketLoginApiUrl;

    Map bodyParam = {
      "email": AppConfig().shipRocketEmail,
      "password": AppConfig().shipRocketPassword
    };

    print("getShippingTokenApi Body : $bodyParam");

    dynamic result;

    try {
      final response = await httpClient
          .post(
            Uri.parse(path),
            body: jsonEncode(bodyParam),
          )
          .timeout(const Duration(seconds: 45));

      print("getShippingTokenApi url : $path");
      print("getShippingTokenApi url : ${response.statusCode}");
      print("getShippingTokenApi url : ${response.body}");

      if (response.statusCode != 200) {
        result = ErrorModel.fromJson(jsonDecode(response.body));
      } else if (response.statusCode == 500) {
        result = ErrorModel(status: "0", message: AppConfig.oopsMessage);
      } else {
        result = ShipRocketTokenModel.fromJson(jsonDecode(response.body));
        storeShipRocketToken(result);
      }
    } catch (e) {
      result = ErrorModel(status: "0", message: e.toString());
    }
    return result;
  }

  void storeShipRocketToken(ShipRocketTokenModel result) {
    _prefs!.setString(AppConfig().shipRocketBearer, result.token ?? '');
  }

  Future serverShippingTrackerApi(String awbNumber) async {
    print(awbNumber);
    final String path = '${GwcApi.shippingTrackingApiUrl}/$awbNumber';
    dynamic result;

    String shipToken = _prefs?.getString(AppConfig().shipRocketBearer) ?? '';

    print('shipRocketTrackingTrackerApi Response header: $path');

    try {
      final response = await httpClient.post(
        Uri.parse(path),
        headers: {
          "Authorization": getHeaderToken(),
        },
      ).timeout(const Duration(seconds: 45));

      print('shipRocketTrackingTrackerApi Response header: $path');
      print(
          'shipRocketTrackingTrackerApi Response status: ${response.statusCode}');
      print('shipRocketTrackingTrackerApi Response body: ${response.body}');

      if (response.statusCode != 200) {
        final res = jsonDecode(response.body);
        result = ErrorModel.fromJson(res);
      } else if (response.statusCode == 500) {
        result = ErrorModel(status: "0", message: AppConfig.oopsMessage);
      } else {
        final res = jsonDecode(response.body);
        result = ShippingTrackModel.fromJson(res);
      }
    } catch (e) {
      result = ErrorModel(status: "0", message: e.toString());
    }

    return result;
  }

  Future walletBalanceListApi() async {
    final String path = GwcApi.walletBalanceApiUrl;
    dynamic result;


    print('walletBalanceListApi path: $path');
    try {
      final response = await httpClient.post(
        Uri.parse(path),
        headers: {
          "Authorization": getHeaderToken(),
        },
      );

      print('walletBalanceListApi Response status: ${response.statusCode}');
      print('walletBalanceListApi Response body: ${response.body}');

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        result = WalletBalanceModel.fromJson(json);
      } else if (response.statusCode == 500) {
        result = ErrorModel(status: "0", message: GwcApi.oopsMessage);
      } else {
        result = ErrorModel(
            status: response.statusCode.toString(), message: response.body);
      }
    } catch (e) {
      result = ErrorModel(status: "0", message: e.toString());
    }
    return result;
  }

  Future shipRocketOrderListApi() async {
    final String path = GwcApi.shipRocketOrderListApiUrl;
    dynamic result;

    Map bodyParam = {"per_page": "150", "channel_id": "5370482"};

    print('shipRocketOrderListApi path: $path');
    print('shipRocketOrderListApi body: $bodyParam');
    try {
      final response = await httpClient.post(
        Uri.parse(path),
        headers: {
          "Authorization": getHeaderToken(),
        },
        body: bodyParam,
      );

      print('shipRocketOrderListApi Response status: ${response.statusCode}');
      print('shipRocketOrderListApi Response body: ${response.body}');

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        result = ShipRocketOrderListModel.fromJson(json);
      } else if (response.statusCode == 500) {
        result = ErrorModel(status: "0", message: GwcApi.oopsMessage);
      } else {
        result = ErrorModel(
            status: response.statusCode.toString(), message: response.body);
      }
    } catch (e) {
      result = ErrorModel(status: "0", message: e.toString());
    }
    return result;
  }

  Future<dynamic> getLabelApi(List<int> shipmentId) async {
    final String path = GwcApi.getLabelApiUrl;

    // int? shipmentInt = int.tryParse(shipmentId);
    // if (shipmentInt == null) {
    //   return ErrorModel(status: "0", message: "Invalid shipment ID");
    // }

    final body = {"shipment_id": shipmentId};

    print('getLabelApi Request URL: $path');
    print('getLabelApi Request Body: $body');

    try {
      final response = await httpClient
          .post(
            Uri.parse(path),
            headers: {
              "Authorization": getHeaderToken(),
              "Content-Type": "application/json", // important!
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 45));

      print('getLabelApi Response Status: ${response.statusCode}');
      print('getLabelApi Response Body: ${response.body}');

      if (response.statusCode == 500) {
        return ErrorModel(status: "0", message: AppConfig.oopsMessage);
      } else if (response.statusCode == 200) {
        final res = jsonDecode(response.body);
        return LabelModel.fromJson(res);
      } else {
        final res = jsonDecode(response.body);
        return ErrorModel.fromJson(res);
      }
    } catch (e) {
      return ErrorModel(status: "0", message: e.toString());
    }
  }

  Future<dynamic> updateOrderApi(OrderList details) async {
    final String path = GwcApi.updateOrderApiUrl;

    List<Map<String, dynamic>> orderItems =
        details.products!.map<Map<String, dynamic>>((product) {
      return {
        "name": product.name,
        "sku": product.channelSku,
        "units": int.parse(product.quantity.toString()),
        "selling_price": product.sellingPrice,
        "discount": product.discount,
        "tax": product.taxPercentage,
        "hsn": product.hsn,
      };
    }).toList();

// Mapping of subtotal to respective dimensions and weight
    Map<double, Map<String, dynamic>> subtotalMapping = {
      2499: {"length": 20, "breadth": 12, "height": 10, "weight": 0.6},
      1499: {"length": 18, "breadth": 12, "height": 10, "weight": 0.3},
      2998: {"length": 20, "breadth": 12, "height": 10, "weight": 0.6},
      2498: {"length": 25, "breadth": 15, "height": 12, "weight": 0.9},
      3497: {"length": 25, "breadth": 15, "height": 15, "weight": 1.2},
    };

// Convert total to double correctly
    double? totalAmount =
        double.tryParse(details.total?.split(".").first ?? "");

    double length = 23, breadth = 21, height = 19, weight = 3; // Default values

    if (totalAmount != null && subtotalMapping.containsKey(totalAmount)) {
      length = subtotalMapping[totalAmount]?["length"] ?? 23;
      breadth = subtotalMapping[totalAmount]?["breadth"] ?? 21;
      height = subtotalMapping[totalAmount]?["height"] ?? 19;
      weight = subtotalMapping[totalAmount]?["weight"] ?? 3;
    }

    final body = jsonEncode({
      "order_id": details.channelOrderId,
      "order_date": formatDate(details.channelCreatedAt.toString()),
      "pickup_location": details.pickupLocation,
      "channel_id": details.channelId,
      "comment": details.comment,
      "billing_customer_name": details.customerName,
      "billing_last_name": "",
      "billing_address": details.customerAddress,
      "billing_address_2": details.customerAddress2,
      "billing_city": details.customerCity,
      "billing_pincode": details.customerPincode,
      "billing_state": details.customerState,
      "billing_country": details.customerCountry,
      "billing_email": details.customerEmail,
      "billing_phone": details.customerPhone,
      "shipping_is_billing": true,
      "shipping_customer_name": "",
      "shipping_last_name": "",
      "shipping_address": "",
      "shipping_address_2": "",
      "shipping_city": "",
      "shipping_pincode": "",
      "shipping_country": "",
      "shipping_state": "",
      "shipping_email": "",
      "shipping_phone": "",
      "is_document": "0",
      "order_items": orderItems,
      "payment_method": details.paymentMethod,
      "shipping_charges": details.shipments?.first.shippingCharges,
      "giftwrap_charges": details.giftWrapCharges,
      "transaction_charges": details.otherCharges,
      "total_discount": details.discount,
      "sub_total": details.total,
      "length": length,
      "breadth": breadth,
      "height": height,
      "weight": weight,
    });

    print('updateOrderApi Request URL: $path');
    print('updateOrderApi Request Body: $body');

    try {
      final response = await httpClient.post(
        Uri.parse(path),
        body: body,
        headers: {
          "Authorization": getShipRocketHeaderToken(),
          "Content-Type": "application/json", // Added required header
        },
      ).timeout(const Duration(seconds: 45));

      print('updateOrderApi Response Status: ${response.statusCode}');
      print('updateOrderApi Response Body: ${response.body}');

      if (response.statusCode == 500) {
        return ErrorModel(status: "0", message: AppConfig.oopsMessage);
      } else if (response.statusCode == 200) {
        final res = jsonDecode(response.body);
        return LabelModel.fromJson(res);
      } else {
        final res = jsonDecode(response.body);
        return ErrorModel.fromJson(res);
      }
    } catch (e) {
      return ErrorModel(status: "0", message: e.toString());
    }
  }

  Future<dynamic> serviceAvailabilityApi(int pickup, double weight) async {
    final String path = GwcApi.serviceAvailabilityApiUrl;

    final body = {
      "pickup_postcode": "560092",
      "delivery_postcode": pickup.toString(),
      "weight": weight.toString(),
      "cod": "0"
      // "order_id": 634557837
    };

    print('serviceAvailabilityApi Request URL: $path');
    print('serviceAvailabilityApi Request Body: $body');

    try {
      final response = await httpClient
          .post(
            Uri.parse(path),
            headers: {
              "Authorization": getHeaderToken(),
            },
            body: body,
          )
          .timeout(const Duration(seconds: 45));

      print('serviceAvailabilityApi Response Status: ${response.statusCode}');
      print('serviceAvailabilityApi Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final res = jsonDecode(response.body);
        return GetServiceAbilityModel.fromJson(res);
      } else {
        final res = jsonDecode(response.body);
        return ShipRocketErrorModel.fromJson(res);
      }
    } catch (e) {
      return ErrorModel(status: "0", message: e.toString());
    }
  }

  Future<dynamic> assignCourierApi(String shipmentId, String courierId) async {
    final String path = GwcApi.assignCourierApiUrl;

    final body = {
      "shipment_id": shipmentId,
      'courier_id': courierId,
    };

    print('assignCourierApi Request URL: $path');
    print('assignCourierApi Request Body: $body');

    try {
      final response = await httpClient
          .post(
            Uri.parse(path),
            headers: {
              "Authorization": getHeaderToken(),
            },
            body: body,
          )
          .timeout(const Duration(seconds: 45));

      print('assignCourierApi Response Status: ${response.statusCode}');
      print('assignCourierApi Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final res = jsonDecode(response.body);
        return AssignCourierModel.fromJson(res);
      } else {
        final res = jsonDecode(response.body);
        return ShipRocketErrorModel.fromJson(res);
      }
    } catch (e) {
      return ErrorModel(status: "0", message: e.toString());
    }
  }

  Future<dynamic> pickupGenerateApi(String shipmentId) async {
    final String path = GwcApi.pickupGenerateApiUrl;

    final body = {
      "shipment_id": shipmentId,
    };

    print('pickupGenerateApi Request URL: $path');
    print('pickupGenerateApi Request Body: $body');

    try {
      final response = await httpClient
          .post(
            Uri.parse(path),
            headers: {
              "Authorization": getHeaderToken(),
            },
            body: body,
          )
          .timeout(const Duration(seconds: 45));

      print('pickupGenerateApi Response Status: ${response.statusCode}');
      print('pickupGenerateApi Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final res = jsonDecode(response.body);
        return PickupGenerateModel.fromJson(res);
      } else {
        final res = jsonDecode(response.body);
        return ShipRocketErrorModel.fromJson(res);
      }
    } catch (e) {
      return ErrorModel(status: "0", message: e.toString());
    }
  }

  // Future getLabelApi(String shipmentId) async {
  //   final String path = GwcApi.getLabelApiUrl;
  //   dynamic result;
  //
  //   final body = jsonEncode({
  //     "shipment_id": [int.parse(shipmentId)]
  //   });
  //
  //   print('getLabelApi Response header: $path');
  //   print('getLabelApi Response header: $body');
  //
  //   try {
  //     final response = await httpClient.post(
  //       Uri.parse(path),
  //       body: body,
  //       headers: {
  //         "Authorization": getShipRocketHeaderToken(),
  //       },
  //     ).timeout(const Duration(seconds: 45));
  //
  //     print('getLabelApi Response header: $path');
  //     print('getLabelApi Response status: ${response.statusCode}');
  //     print('getLabelApi Response body: ${response.body}');
  //
  //     if (response.statusCode != 200) {
  //       final res = jsonDecode(response.body);
  //       result = ErrorModel.fromJson(res);
  //     } else if (response.statusCode == 500) {
  //       result = ErrorModel(status: "0", message: AppConfig.oopsMessage);
  //     } else {
  //       final res = jsonDecode(response.body);
  //       result = LabelModel.fromJson(res);
  //     }
  //   } catch (e) {
  //     result = ErrorModel(status: "0", message: e.toString());
  //   }
  //
  //   return result;
  // }

  Future getShipRocketOrderDetailsApi(String orderId) async {
    print(orderId);
    final String path = '${GwcApi.shipRocketOrderDetailsApiUrl}$orderId';
    dynamic result;

    print('getShipRocketOrderDetailsApi Response path: $path');

    // try {
    final response = await httpClient.get(
      Uri.parse(path),
      headers: {
        "Authorization": getHeaderToken(),
      },
    ).timeout(const Duration(seconds: 45));

    print(
        'getShipRocketOrderDetailsApi Response status: ${response.statusCode}');
    print('getShipRocketOrderDetailsApi Response body: ${response.body}');

    if (response.statusCode == 200) {
      final res = jsonDecode(response.body);
      result = ShipRocketOrderDetailsModel.fromJson(res);
    } else if (response.statusCode == 500) {
      result = ErrorModel(status: "0", message: AppConfig.oopsMessage);
    } else {
      final res = jsonDecode(response.body);
      result = ErrorModel.fromJson(res);
    }
    // } catch (e) {
    //   result = ErrorModel(status: "0", message: e.toString());
    // }
    return result;
  }

// Future serverShippingsTrackerApi(String awbNumber) async {
//   print(awbNumber);
//   final String path = '${GwcApi.shippingTrackingsApiUrl}/$awbNumber';
//   dynamic result;
//
//   String shipToken = _prefs?.getString(AppConfig().shipRocketBearer) ?? '';
//
//   Map<String, String> shipRocketHeader = {
//     "Authorization": "Bearer $shipToken",
//     "Content-Type": "application/json"
//   };
//
//   print('serverShippingTrackerApi: $shipToken');
//   print('serverShippingTrackerApi Response path: $path');
//   // try {
//     final response = await httpClient
//         .get(
//           Uri.parse(path),
//           headers: shipRocketHeader,
//         )
//         .timeout(const Duration(seconds: 45));
//
//     print('serverShippingTrackerApi Response header: $path');
//     print('serverShippingTrackerApi Response status: ${response.statusCode}');
//     print('serverShippingTrackerApi Response body: ${response.body}');
//
//     if (response.statusCode != 200) {
//       final res = jsonDecode(response.body);
//       result = ErrorModel.fromJson(res);
//     } else if (response.statusCode == 500) {
//       result = ErrorModel(status: "0", message: AppConfig.oopsMessage);
//     } else {
//       final res = jsonDecode(response.body);
//       result = ShipTrackingModel.fromJson(res);
//     }
//   // } catch (e) {
//   //   result = ErrorModel(status: "0", message: e.toString());
//   // }
//
//   return result;
// }
}
