import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controller/my_rides/my_rides_controller.dart';
import '../../../core/widgets/loading_animation.dart';
import 'my_rides_widget.dart';

class HistoryView extends StatelessWidget {
  const HistoryView({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final MyRidesController controller = Get.find();
    return ListView(
      controller: controller.scrollController,
      shrinkWrap: true,
      children: [
        ...controller.ridesData
            .map((element) => MyRideWidget(
                  item: element,
                ))
            .toList(),
        GetX<MyRidesController>(builder: (controller) {
          return controller.total == controller.ridesData.length
              ? SizedBox.shrink()
              : LoadingBarsAnimation(
                  height: 200,
                );
        })
      ],
    );
  }
}
