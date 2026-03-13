import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:waiver_user/backend/parser/refer/refer_parser.dart';

import '../../backend/api/api_services/api_services.dart';
import '../../backend/model/refer/refer_model.dart';
import '../../core/constrains/app_constants.dart';

import 'package:waiver_user/view/home/widgets/initial_loading_bottomsheet.dart';

class ReferController extends GetxController {
  final ReferParser parser;
  ReferController({required this.parser});

  final Rxn<InviteFriendsData> _referralData = Rxn<InviteFriendsData>();
  InviteFriendsData? get referralData => _referralData.value;

  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchReferralCode();
  }

  Future<void> fetchReferralCode() async {
    try {
      isLoading.value = true;
      final response = await ApiServices.getReferralCode();
      _referralData.value = response.data;
    } catch (e) {
      AppConstants.handleError(e);
    } finally {
      isLoading.value = false;
      if (Get.isBottomSheetOpen ?? false) {
        Get.back();
      }
    }
  }

  void shareCode() {
    if (referralData?.code != null) {
      Share.share("${referralData?.subTopic ?? ''} Use my referral code: ${referralData?.code ?? ""} ",
          subject: 'Refer A Friend');
    }
  }
}
