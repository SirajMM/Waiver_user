import 'package:get/get.dart';
import 'package:waiver_user/controller/favourite/favourites_controller.dart';

class FavouritesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => FavouritesController(parser: Get.find()));
  }
}
