import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:waiver_user/controller/my_rides/my_rides_controller.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/widgets/app_bar.dart';
import 'package:waiver_user/view/my_rides/widgets/history_view.dart';
import 'package:waiver_user/view/my_rides/widgets/scheduled_rides_view.dart';

class MyRidesScreen extends StatefulWidget {
  const MyRidesScreen({Key? key}) : super(key: key);

  @override
  State<MyRidesScreen> createState() => _MyRidesScreenState();
}

class _MyRidesScreenState extends State<MyRidesScreen> {
  late MyRidesController controller;
  final List<Map<String, dynamic>> tabs = [
    {"title": "History", "icon": Icons.history},
    {"title": "Scheduled Rides", "icon": Icons.timelapse},
  ];

  @override
  void didChangeDependencies() {
    controller = Get.find<MyRidesController>();
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: "My Rides"),
      body: RefreshIndicator(
        onRefresh: () async {
          if (controller.selectedTabIndex.value == 0) {
            await controller.getRides();
          } else {
            await controller.getScheduledRides();
          }
        },
        child: Column(
          children: [
            Container(
              margin: EdgeInsets.symmetric(horizontal: 5.w, vertical: 8),
              height: 50,
              decoration: BoxDecoration(
                color: AppColors.yellow230.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Obx(() {
                return TabBar(
                  controller: controller.tabController,
                  indicator: BoxDecoration(
                    color: AppColors.yellow230,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  indicatorPadding: EdgeInsets.zero,
                  labelPadding: EdgeInsets.zero,
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  labelColor: Colors.black,
                  unselectedLabelColor: AppColors.black10,
                  labelStyle: TextStyle(fontWeight: FontWeight.w600),
                  unselectedLabelStyle: TextStyle(fontWeight: FontWeight.w600),
                  tabs: List.generate(tabs.length, (index) {
                    return Tab(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(tabs[index]["title"]),
                          SizedBox(width: 6),
                          if (controller.selectedTabIndex.value == index)
                            Icon(tabs[index]["icon"],
                                size: 16, color: Colors.black),
                        ],
                      ),
                    );
                  }),
                );
              }),
            ),
            Expanded(
              child: TabBarView(
                controller: controller.tabController,
                children: const [
                  HistoryView(),
                  ScheduledRidesView(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
