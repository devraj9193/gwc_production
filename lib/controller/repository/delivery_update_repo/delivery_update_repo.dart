import 'package:file_picker/file_picker.dart';

import '../../services/api_services.dart';

class DeliveryUpdateRepo {
  ApiClient apiClient;

  DeliveryUpdateRepo({required this.apiClient});

  Future deliveryUpdateRepo(Map data,dynamic sign) async {
    return await apiClient.submitDeliveryUpdateApi(data,sign);
  }

  Future getDeliveryUpdateRepo(String userId)async {
    return await apiClient.getDeliveryUpdateApi(userId);
  }


  Future getUploadFilesRepo(String userId)async {
    return await apiClient.getUploadFilesApi(userId);
  }

  Future submitUploadFilesRepo(Map data,List<PlatformFile>? files) async {
    return await apiClient.submitUploadFilesApi(data,files);
  }
}
