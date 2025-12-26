import '../../services/api_services.dart';

class CreatePurchaseRepo {
  ApiClient apiClient;

  CreatePurchaseRepo({required this.apiClient}) : assert(apiClient != null);

  Future getPOListRepo() async {
    return await apiClient.getPOListApi();
  }

  Future getVendorListRepo() async {
    return await apiClient.getVendorListApi();
  }

  Future getItemsListRepo(int id) async {
    return await apiClient.getItemsListApi(id);
  }

  Future getVendorRawMaterialListRepo(int id) async {
    return await apiClient.getVendorRawMaterialListApi(id);
  }

  Future submitPORepo(Map data) async {
    return await apiClient.submitPOApi(data);
  }

  Future getRawMaterialRepo() async {
    return await apiClient.getRawMaterialApi();
  }
}