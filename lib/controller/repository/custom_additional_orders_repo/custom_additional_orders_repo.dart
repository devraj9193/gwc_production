import '../../services/api_services.dart';

class CustomAdditionalOrdersRepo {
  ApiClient apiClient;

  CustomAdditionalOrdersRepo({required this.apiClient}) : assert(apiClient != null);

  Future getCustomAdditionalOrdersRepo() async {
    return await apiClient.getCustomAdditionalOrdersApi();
  }

  Future sendCustomPackedStatusRepo(Map m) async {
    return await apiClient.sendCustomPackedStatusApi(m);
  }
}
