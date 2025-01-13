import 'package:get/get.dart';
import 'package:waiver_user/backend/api/api_services/api_services.dart';
import 'package:waiver_user/backend/model/coupons/coupons_model.dart';
import 'package:waiver_user/backend/parser/coupons/coupons_parser.dart';

class CouponsController extends GetxController {
  final CouponsParser parser;
  CouponsController({required this.parser});
  static CouponsController get to => Get.find();
  RxBool isLoading = false.obs;
  RxBool isError = false.obs;
  RxList<CouponData> couponData = <CouponData>[].obs;

  @override
  onInit() {
    super.onInit();
    getCoupons();
  }

  getCoupons() async {
    try {
      isLoading.value = true;
      CouponResponseModel response = await ApiServices.getCoupon();
      if (response.status == 200) {
        couponData.value = response.data ?? <CouponData>[].obs;
      } else {
        isError.value = true;
      }
    } finally {
      isLoading.value = false;
    }
  }
}
