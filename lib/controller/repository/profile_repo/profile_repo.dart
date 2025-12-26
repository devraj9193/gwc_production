import '../../services/api_services.dart';

class ProfileRepo {
  ApiClient apiClient;

  ProfileRepo({required this.apiClient});

  Future getProfileDetailsRepo(String accessToken) async {
    return await apiClient.getProfileDetailsApi(accessToken);
  }

}
