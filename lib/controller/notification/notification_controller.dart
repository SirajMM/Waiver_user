import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:waiver_user/backend/api/api_services/api_services.dart';
import 'package:waiver_user/backend/model/notification/notification_model.dart';
import 'package:waiver_user/backend/parser/notification/notification_parser.dart';

class NotificationController extends GetxController {
  final NotificationParser parser;
  NotificationController({required this.parser});
  @override
  void onInit() async {
    super.onInit();
    try {
      isLoading.value = true;
      await getNotifications();
      isError.value = false;
    } catch (error) {
      isError.value = true;
    } finally {
      isLoading.value = false;
    }
    scrollController.addListener(() {
      if (isListCompeted.value &&
          scrollController.position.maxScrollExtent ==
              scrollController.position.pixels) {
        getNotifications();
      }
    });
  }

  RxBool isLoading = false.obs;
  RxBool isError = false.obs;
  RxBool isListCompeted = false.obs;
  RxList<NotificationModel> notification = <NotificationModel>[].obs;
  ScrollController scrollController = ScrollController();

  Future<void> getNotifications() async {
    GetNotificationsResponseModel response =
        await ApiServices.getNotifications();
    if (response.data?.results != null) {
      for (var data in response.data!.results!) {
        notification.add(data);
      }
    }

    isListCompeted.value = response.data?.next ?? false;
  }
}
