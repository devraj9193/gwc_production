import '../../../controller/model/shiprocket_auth_model/ship_rocket_order_list_model.dart';
import '../../services/api_services.dart';

class ShipRocketRepository{
  ApiClient apiClient;

  ShipRocketRepository({required this.apiClient});

  Future getShipRocketLoginRepo() async{
    return await apiClient.getShippingTokenApi();
  }

  Future getTrackingDetailsRepo(String awbNumber) async{
    return await apiClient.serverShippingTrackerApi(awbNumber);
  }

  Future getShipRocketOrderDetailsRepo(String orderId) async{
    return await apiClient.getShipRocketOrderDetailsApi(orderId);
  }

  Future walletBalanceRepo() async{
    return await apiClient.walletBalanceListApi();
  }

  Future shipRocketOrderListRepo() async{
    return await apiClient.shipRocketOrderListApi();
  }

  Future getLabelRepo(List<int> shipmentId) async{
    return await apiClient.getLabelApi(shipmentId);
  }

  Future orderUpdateRepo(OrderList details) async{
    return await apiClient.updateOrderApi(details);
  }

  Future serviceAvailabilityRepo(int pickup,double weight ) async{
    return await apiClient.serviceAvailabilityApi(pickup,weight);
  }

  Future assignCourierRepo(String shipmentId,String courierId) async{
    return await apiClient.assignCourierApi(shipmentId,courierId);
  }

  Future pickupGenerateRepo(String shipmentId) async{
    return await apiClient.pickupGenerateApi(shipmentId);
  }
}