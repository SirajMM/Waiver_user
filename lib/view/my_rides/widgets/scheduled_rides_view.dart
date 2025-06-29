import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:waiver_user/core/widgets/loading_animation.dart';
import 'package:waiver_user/view/my_rides/widgets/sheduled_ride_widget.dart';
import '../../../controller/my_rides/my_rides_controller.dart';

class ScheduledRidesView extends StatelessWidget {
  const ScheduledRidesView({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    MyRidesController ctx = Get.find<MyRidesController>();
    return Obx(
      () {
        if (ctx.isScheduledLoading.value) return LoadingBarsAnimation();
        return ctx.scheduledRides.isNotEmpty
            ? ListView(
                shrinkWrap: true,
                children: [
                  ...ctx.scheduledRides
                      .map((element) => ScheduledRideWidget(
                            item: element,
                          ))
                      .toList(),
                  // GetX<MyRidesController>(builder: (controller) {
                  //   return controller.total == controller.ridesData.length
                  //       ? SizedBox.shrink()
                  //       : LoadingBarsAnimation(
                  //     height: 200,
                  //   );
                  // })
                ],
              )
            : Center(
                child: Text(
                'No Rides Available',
                style: context.theme.textTheme.bodyLarge,
              ));
      },
    );
  }
}
