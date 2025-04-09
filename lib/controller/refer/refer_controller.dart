import 'package:get/get.dart';
import 'package:waiver_user/backend/api/api_services/api_services.dart';
import 'package:waiver_user/backend/parser/refer/refer_parser.dart';

class ReferController extends GetxController implements GetxService {
  final ReferParser parser;
  ReferController({required this.parser});
  @override
  void onInit() async {
    super.onInit();
  }
}
