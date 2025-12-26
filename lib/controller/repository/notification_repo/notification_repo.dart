import '../../services/api_services.dart';

class NotificationRepo {
  ApiClient apiClient;

  NotificationRepo({required this.apiClient});

  Future getNotificationListRepo() async {
    return await apiClient.getNotificationListApi();
  }
}