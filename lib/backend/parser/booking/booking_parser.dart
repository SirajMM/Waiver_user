import 'package:waiver_user/backend/api/api_services/api_services.dart';

class BookingParser {
  final ApiServices apiService;
  BookingParser({required this.apiService});
  // Future<Response> getMyRequests(body) async {
  //   String accessToken =
  //       sharedPreferencesManager.getString("accessToken") ?? "";
  //   log("token : $accessToken");
  //   var response = await apiService.postPrivate(
  //     ApiEndpoint.baseUrl + ApiEndpoint.getMyRequest, body, accessToken,);
  //   return response;
  // }
}
