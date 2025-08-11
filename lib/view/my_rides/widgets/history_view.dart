import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controller/my_rides/my_rides_controller.dart';
import '../../../core/widgets/loading_animation.dart';
import '../../empty_page/empty_page.dart';
import '../../error_page/error_page.dart';
import 'my_rides_widget.dart';

class HistoryView extends StatelessWidget {
  const HistoryView({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final MyRidesController controller = Get.find();

    return Obx(() {
      if (controller.isLoading.value && controller.ridesData.isEmpty) {
        return const LoadingBarsAnimation();
      } else if (controller.isError.value) {
        return const ErrorPage();
      } else if (controller.ridesData.isEmpty) {
        return EmptyPage(
          text: "Empty rides",
        );
      }
      return ListView(
        controller: controller.scrollController,
        shrinkWrap: true,
        children: [
          ...controller.ridesData
              .map((element) => MyRideWidget(
                    item: element,
                  ))
              .toList(),
          AnimatedSwitcher(
            duration: Duration(milliseconds: 300),
            child: controller.total == controller.ridesData.length
                ? SizedBox.shrink()
                : LoadingBarsAnimation(height: 200),
          ),
        ],
      );
    });
  }
}
