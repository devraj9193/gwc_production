
import '../../repository/ship_rocket_repository/ship_track_repo.dart';

class ShipRocketService{
  final ShipRocketRepository shipRocketRepository;

  ShipRocketService({required this.shipRocketRepository});

  Future getShipRocketTokenService() async{
    return await shipRocketRepository.getShipRocketLoginRepo();
  }

  Future getShipRocketTrackingService(String awbNumber) async{
    return await shipRocketRepository.getTrackingDetailsRepo(awbNumber);
  }

  Future getShipRocketOrderDetailsService(String orderId) async{
    return await shipRocketRepository.getShipRocketOrderDetailsRepo(orderId);
  }

}