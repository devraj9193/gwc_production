import '../../services/api_services.dart';

class AdditionalOrdersRepo {
  ApiClient apiClient;

  AdditionalOrdersRepo({required this.apiClient}) : assert(apiClient != null);

  Future getAdditionalOrdersRepo() async {
    return await apiClient.getAdditionalOrdersApi();
  }

  Future sendPackedStatusRepo(Map m) async {
    return await apiClient.sendPackedStatusApi(m);
  }
}
