import 'package:get/get.dart';
import 'package:waiver_user/controller/conectivity/conectivity_controller.dart';
import 'package:waiver_user/controller/location/location_permission_controller.dart';

class LocationBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<LocationPermissionController>(LocationPermissionController());
    // Normally created (permanently) by the splash route already.
    if (!Get.isRegistered<NetworkController>()) {
      Get.put<NetworkController>(NetworkController(), permanent: true);
    }
  }
}
