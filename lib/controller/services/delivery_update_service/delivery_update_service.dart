import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:gwc_shipping_web/controller/repository/delivery_update_repo/delivery_update_repo.dart';

class DeliveryUpdateService extends ChangeNotifier {
  late final DeliveryUpdateRepo deliveryUpdateRepo;

  DeliveryUpdateService({required this.deliveryUpdateRepo});

  Future sendShippingStatusService(Map data,dynamic sign) async {
    return await deliveryUpdateRepo.deliveryUpdateRepo(data,sign);
  }

  Future getDeliveryUpdateService(String userId) async {
    return await deliveryUpdateRepo.getDeliveryUpdateRepo(userId);
  }

  Future getUploadFilesService(String userId) async {
    return await deliveryUpdateRepo.getUploadFilesRepo(userId);
  }

  Future submitUploadFilesService(Map data,List<PlatformFile>? files) async {
    return await deliveryUpdateRepo.submitUploadFilesRepo(data,files);
  }
}
