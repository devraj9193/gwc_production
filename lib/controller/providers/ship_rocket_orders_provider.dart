import 'package:flutter/material.dart';
import 'package:gwc_shipping_web/utils/navigation_helper.dart';
import '../../common_widget/tracking/labels_screen.dart';
import '../model/shiprocket_auth_model/label_model.dart';
import '../model/shiprocket_auth_model/service_ability_model.dart';
import '../model/shiprocket_auth_model/ship_rocket_order_list_model.dart';
import '../../screens/ship_rocket_order_list_screens/widget/all_label_view_screen.dart';
import '../../utils/gwc_apis.dart';
import '../../utils/network_service.dart';

enum LoadingType { getShippingOrder, getCourier }

class ShipRocketOrdersProvider extends ChangeNotifier {
  bool isShippingLoading = false;
  bool isCourierPacking = false;
  Map<String, bool> isLabelLoadingMap = {};

  /// for get label ///

  List<OrderList> pending = [];
  List<OrderList> packed = [];
  List<OrderList> dispatched = [];
  List<OrderList> delivered = [];
  List<OrderList> canceled = [];

  int pendingListCount = 0;
  int packedListCount = 0;
  int dispatchedListCount = 0;
  int deliveredListCount = 0;
  int canceledListCount = 0;

  ShipRocketOrderListModel? shipRocketOrderListModel;

  List<AvailableCourierCompany> couriers = [];

  /// 🚚 Fetch ShipRocket Order List and categorize orders
  Future<void> fetchShipping() async {
    _setLoading(true, type: LoadingType.getShippingOrder);

    try {
      final Map<String, dynamic> bodyParam = {
        "per_page": "150",
        "channel_id": "5370482"
      };

      final data = await NetworkService.post(
        GwcApi.shipRocketOrderListApiUrl,
        bodyParam,
      );

      shipRocketOrderListModel = ShipRocketOrderListModel.fromJson(data);

      // Clear previous data
      pending.clear();
      packed.clear();
      dispatched.clear();
      delivered.clear();
      canceled.clear();

      shipRocketOrderListModel?.data?.data?.forEach((order) {
        if (order.channelName == "Razorpay" && order.shipments!.isNotEmpty) {
          final shipment = order.shipments!.first;

          if (shipment.courier!.isEmpty && order.status != "CANCELED") {
            pending.add(order);
          } else {
            switch (order.status) {
              case "NEW":
              case "OUT FOR PICKUP":
              case "PICKUP EXCEPTION":
              case "PICKUP RESCHEDULED":
              case "PICKUP SCHEDULED":
                packed.add(order);
                break;
              case "DELIVERED":
                delivered.add(order);
                break;
              case "CANCELED":
                canceled.add(order);
                break;
              default:
                dispatched.add(order);
            }
          }
        }
      });

      // Set counts
      pendingListCount = pending.length;
      packedListCount = packed.length;
      dispatchedListCount = dispatched.length;
      deliveredListCount = delivered.length;
      canceledListCount = canceled.length;
      debugPrint("Cancel List: $canceled");
      debugPrint("Order count: ${pendingListCount + packedListCount}");
    } catch (e) {
      debugPrint("Error fetching shipment list: $e");
    } finally {
      _setLoading(false, type: LoadingType.getShippingOrder);
    }
  }

  /// 📦 Check service availability & get courier list
  Future<void> fetchCourier({
    required BuildContext context,
    required String pinCode,
    required double weight,
  }) async {
    _setLoading(true, type: LoadingType.getCourier);

    try {
      final body = {
        "pickup_postcode": "560092",
        "delivery_postcode": pinCode,
        "weight": weight.toString(),
        "cod": "0"
      };

      final data = await NetworkService.post(
        GwcApi.serviceAvailabilityApiUrl,
        body,
      );

      final model = GetServiceAbilityModel.fromJson(data);
      couriers = model.data?.data?.availableCourierCompanies ?? [];
    } catch (e) {
      debugPrint("Error packing order: $e");
      couriers = [];
    } finally {
      _setLoading(false, type: LoadingType.getCourier);
    }
  }

  /// Fetch shipping label for given shipment
  Future<void> fetchLabels({
    required BuildContext context,
    required List<int> shipmentId,
    required String id,
    required String courier,
    required String from,
    required String tabIndex,
    bool isAllLabel = false,
  }) async {
    isLabelLoadingMap[id] = true;
    notifyListeners();

    try {
      final body = {"shipment_id": shipmentId};

      final data = await NetworkService.post(
        GwcApi.getLabelApiUrl,
        body,
      );

      final model = LabelModel.fromJson(data);

      if (model.status == 200) {
        final path = model.data?.labelUrl ?? '';

        if (path.isEmpty || path == "null") {
          GwcApi().showSnackBar(
            context,
            model.data?.response ?? "Failed to load label",
            isError: true,
          );
          return;
        }

        final uri = Uri(
          path: isAllLabel ? '/all_labels' : '/labels',
          queryParameters: {
            if (isAllLabel) 'pdfUrl': path else 'label': path,
            'title': 'Shipping Label',
            'courierName': courier,
            'from': from,
            'tabIndex': tabIndex,
          },
        ).toString();

        /// ✅ WEB SAFE NAVIGATION
        NavigationHelper.goReplace(context, uri.toString());
      }
    } catch (e) {
      debugPrint("Error fetching label: $e");
      GwcApi().showSnackBar(context, "Failed to load label", isError: true);
    } finally {
      isLabelLoadingMap[id] = false;
      notifyListeners();
    }
  }

  void _setLoading(bool value, {required LoadingType type}) {
    switch (type) {
      case LoadingType.getShippingOrder:
        isShippingLoading = value;
        break;
      case LoadingType.getCourier:
        isCourierPacking = value;
        break;
    }
    notifyListeners();
  }
}
