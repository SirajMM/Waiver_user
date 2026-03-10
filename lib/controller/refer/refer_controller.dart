import 'package:get/get.dart';
import 'package:waiver_user/backend/parser/refer/refer_parser.dart';

import '../../backend/api/api_services/api_services.dart';
import '../../backend/model/refer/refer_model.dart';
import '../../core/constrains/app_constants.dart';

class ReferController extends GetxController implements GetxService {
  final ReferParser parser;
  ReferController({required this.parser});
  late Future<InviteFriendsResponse?> referralCodeFuture;
  @override
  void onInit() async {
    referralCodeFuture = _fetchReferralCode();
    super.onInit();
  }

  Future<InviteFriendsResponse?> _fetchReferralCode() async {
    try {
      return await ApiServices.getReferralCode();
    } catch (e) {
      AppConstants.handleError(e);
      return null;
    }
  }
}
