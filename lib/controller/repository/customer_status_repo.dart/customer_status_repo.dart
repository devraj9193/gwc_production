import '../../services/api_services.dart';

class CustomerStatusRepo {
  ApiClient apiClient;

  CustomerStatusRepo({required this.apiClient}) : assert(apiClient != null);

  Future getShipmentListRepo() async {
    return await apiClient.getShipmentListApi();
  }

  Future getShoppingItemRepo(String userId) async {
    return await apiClient.getShoppingItemApi(userId);
  }

  Future sendShippingStatusRepo(
    String status,
    String reason,
    String weight,
    String userId,
    String length,
    String breadth,
    String height,
      String courierId,
  ) async {
    return await apiClient.sendShippingStatusApi(
      status,
      reason,
      weight,
      userId,
      length,
      breadth,
      height,
      courierId
    );
  }

  Future sendPackedDetailsRepo(Map m) async {
    return await apiClient.sendPackedDetailsApi(m);
  }

  Future getOtherPackedRepo(String userId) async {
    return await apiClient.getOtherPackedDetailsApi(userId);
  }

  Future sendOtherPackedDetailsRepo(Map m) async {
    return await apiClient.sendOtherPackedDetailsApi(m);
  }

  Future sendDispatchRepo(Map m) async {
    return await apiClient.sendDispatchApi(m);
  }
}
