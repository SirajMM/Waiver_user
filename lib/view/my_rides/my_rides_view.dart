import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:get/get.dart';

import 'package:waiver_user/controller/my_rides/my_rides_controller.dart';
import 'package:waiver_user/core/colors/app_colors.dart';

import 'package:waiver_user/core/widgets/app_bar.dart';

import 'package:waiver_user/core/widgets/loading_animation.dart';
import 'package:waiver_user/view/my_rides/widgets/history_view.dart';
import 'package:waiver_user/view/my_rides/widgets/scheduled_rides_view.dart';

import '../empty_page/empty_page.dart';
import '../error_page/error_page.dart';

class MyRidesScreen extends StatefulWidget {
  const MyRidesScreen({Key? key}) : super(key: key);

  @override
  State<MyRidesScreen> createState() => _MyRidesScreenState();
}

class _MyRidesScreenState extends State<MyRidesScreen> {
  int selectedIndex = 0;

  final List<Map<String, dynamic>> tabs = [
    {"title": "History", "icon": Icons.history},
    {"title": "Scheduled Rides", "icon": Icons.timelapse},
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: "My Rides"),
      body: Column(
        children: [
          Container(
            margin: EdgeInsets.symmetric(horizontal: 5.w),
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.yellow230.withValues(alpha: .3),
              borderRadius: BorderRadius.circular(16),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                double tabWidth = constraints.maxWidth / tabs.length;

                return Stack(
                  children: [
                    AnimatedPositioned(
                      duration: Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      left: selectedIndex * tabWidth,
                      top: 0,
                      bottom: 0,
                      width: tabWidth,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.yellow230,
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    Row(
                      children: List.generate(tabs.length, (index) {
                        final isSelected = selectedIndex == index;

                        return Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => selectedIndex = index),
                            child: Container(
                              height: double.infinity,
                              alignment: Alignment.center,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    tabs[index]["title"],
                                    style: TextStyle(
                                      color: isSelected
                                          ? Colors.black
                                          : AppColors.black10,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(width: 6),
                                  if (isSelected)
                                    Icon(
                                      tabs[index]["icon"],
                                      color: Colors.black,
                                      size: 16,
                                    )
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    )
                  ],
                );
              },
            ),
          ),
          Expanded(
            child: GetX<MyRidesController>(
              builder: (controller) {
                if (controller.isLoading.value) {
                  return const LoadingBarsAnimation();
                } else if (controller.isError.value) {
                  return const ErrorPage();
                } else if (controller.ridesData.isEmpty) {
                  return EmptyPage(
                    text: "Empty rides",
                  );
                } else {
                  return AnimatedSwitcher(
                    duration: Duration(milliseconds: 300),
                    transitionBuilder:
                        (Widget child, Animation<double> animation) {
                      final offsetAnimation = Tween<Offset>(
                        begin: Offset(selectedIndex == 1 ? 1.0 : -1.0,
                            0.0), // from right to left
                        end: Offset.zero,
                      ).animate(animation);

                      return SlideTransition(
                        position: offsetAnimation,
                        child: child,
                      );
                    },
                    child: IndexedStack(
                      key: ValueKey<int>(selectedIndex),
                      index: selectedIndex,
                      children: [
                        HistoryView(),
                        ScheduledRidesView(),
                      ],
                    ),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
