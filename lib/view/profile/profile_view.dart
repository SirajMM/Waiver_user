import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:waiver_user/assets/icons.dart';
import 'package:waiver_user/controller/profile/profile_controller.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/constrains/app_constants.dart';
import 'package:waiver_user/core/widgets/app_bar.dart';
import 'package:waiver_user/core/widgets/app_buttons.dart';
import 'package:waiver_user/core/widgets/circle_with_icon.dart';
import 'package:waiver_user/core/widgets/loading_animation.dart';
import 'package:waiver_user/core/widgets/text_fields/app_test_form_field_calender.dart';
import 'package:waiver_user/core/widgets/text_fields/app_text_form_fields.dart';
import 'package:waiver_user/helper/router.dart';
import 'package:waiver_user/view/profile/widgets/profile_item_widget.dart';

import '../error_page/error_page.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: "Profile"),
      body: GetX<ProfileController>(
        builder: (controller) {
          return controller.isLoading.value
              ? LoadingBarsAnimation()
              : controller.isError.value
                  ? ErrorPage()
                  : Column(
                      children: [
                        SizedBox(height: 40.sp),
                        ProfileItemWidget(
                          title: "Name",
                          data: controller.profileData.value.fullname ?? "",
                          onTap: () => Get.bottomSheet(EditSheet(
                              title: "Name",
                              titleData:
                                  controller.profileData.value.fullname ?? "")),
                          icon: AppIcons.user,
                        ),
                        ProfileItemWidget(
                          title: 'Phone Number',
                          data: controller.profileData.value.phone ?? "",
                          icon: AppIcons.phoneIcon,
                          isEditable: false,
                        ),
                        ProfileItemWidget(
                          title: 'Email',
                          onTap: () => Get.bottomSheet(
                            EditSheetEmail(
                                title: "Email",
                                titleData:
                                    controller.profileData.value.email ?? ""),
                          ),
                          data: controller.profileData.value.email ?? "",
                          icon: AppIcons.emailIcon,
                        ),
                        ProfileItemWidget(
                          title: 'Gender',
                          data: controller.profileData.value.gender == 'M'
                              ? 'Male'
                              : controller.profileData.value.gender == 'F'
                                  ? 'Female'
                                  : "",
                          icon: AppIcons.genderIcon,
                          isEditable: false,
                        ),
                        ProfileItemWidget(
                          title: 'Date of Birth',
                          onTap: () => Get.bottomSheet(EditSheetEmailDob(
                              title: "Date of Birth",
                              titleData: (controller.profileData.value.dob
                                      .changeDateFormat(
                                          format: 'dd / MMM / yyyy'))
                                  .toString())),
                          data: (controller.profileData.value.dob
                                  .changeDateFormat(format: 'dd / MMM / yyyy'))
                              .toString(),
                          icon: AppIcons.calender,
                        ),
                        ProfileItemWidget(
                          title: 'Member Since',
                          data: controller.profileData.value.createdAt
                              .changeDateFormat(format: "MMM yyyy"),
                          icon: AppIcons.favouritesIcon,
                          isEditable: false,
                        ),
                        ProfileItemWidget(
                          title: 'Vehicle',
                          onTap: () => Get.toNamed(AppRoutes.getVehicles()),
                          data: '',
                          icon: AppIcons.vehicleIcon,
                        ),
                        // EmergencyItem(),
                      ],
                    );
        },
      ),
    );
  }
}

class EditSheet extends StatelessWidget {
  final String title, titleData;

  EditSheet({super.key, required this.title, required this.titleData});

  @override
  Widget build(BuildContext context) {
    final ProfileController profileController = Get.find();
    profileController.controllerName.text = titleData;
    return Container(
      padding: EdgeInsets.all(24.sp),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: context.theme.primaryColor),
      child: ListView(
        shrinkWrap: true,
        children: [
          Center(
              child: Text(
            "Edit " + title,
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20.sp),
          )),
          SizedBox(
            height: 16.sp,
          ),
          AppTextFormField(
            controller: profileController.controllerName,
            header: "",
            suffixIcon: GestureDetector(
              onTap: () {
                profileController.controllerName.clear();
              },
              // child: SvgPicture.asset(AppIcons.deleteIcon)
              child: Icon(Icons.clear),
            ),
          ),
          SizedBox(
            height: 16.sp,
          ),
          GestureDetector(
              onTap: () {
                if (profileController.controllerName.text.isNotEmpty) {
                  profileController.editProfile();
                }
              },
              child: const GreenButton(text: "Save Changes")),
        ],
      ),
    );
  }
}

class EditSheetEmail extends StatelessWidget {
  final String title, titleData;

  EditSheetEmail({super.key, required this.title, required this.titleData});

  @override
  Widget build(BuildContext context) {
    final ProfileController profileController = Get.find();
    profileController.controllerEmail.text = titleData;
    return Container(
      padding: EdgeInsets.all(24.sp),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: context.theme.primaryColor,
      ),
      child: ListView(
        shrinkWrap: true,
        children: [
          Center(
              child: Text(
            "Edit " + title,
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20.sp),
          )),
          SizedBox(
            height: 16.sp,
          ),
          AppTextFormField(
            controller: profileController.controllerEmail,
            header: "",
            suffixIcon: GestureDetector(
                onTap: () {
                  profileController.controllerEmail.clear();
                },
                child: Icon(Icons.clear)),
          ),
          SizedBox(
            height: 16.sp,
          ),
          GestureDetector(
              onTap: () {
                if (profileController.controllerEmail.text.isNotEmpty) {
                  profileController.editProfileEmail();
                }
              },
              child: const GreenButton(text: "Save Changes")),
        ],
      ),
    );
  }
}

class EditSheetEmailDob extends StatelessWidget {
  final String title, titleData;

  EditSheetEmailDob({super.key, required this.title, required this.titleData});

  @override
  Widget build(BuildContext context) {
    final ProfileController profileController = Get.find();
    profileController.controllerDateOfBirth.text = titleData;
    return Container(
      padding: EdgeInsets.all(24.sp),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: context.theme.primaryColor,
      ),
      child: ListView(
        shrinkWrap: true,
        children: [
          Center(
              child: Text(
            "Edit " + title,
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20.sp),
          )),
          SizedBox(
            height: 16.sp,
          ),
          AppDatePickerFormField(
            placeHolder: "Select",
            initialDate:
                DateTime.now().subtract(const Duration(days: 365 * 23)),
            startDate: DateTime.now().subtract(const Duration(days: 365 * 85)),
            lastDate: DateTime.now().subtract(const Duration(days: 365 * 10)),
            controller: profileController.controllerDateOfBirth,
          ),
          SizedBox(
            height: 16.sp,
          ),
          GestureDetector(
              onTap: () {
                if (profileController.controllerDateOfBirth.text.isNotEmpty) {
                  profileController.editProfileDob();
                }
              },
              child: const GreenButton(text: "Save Changes")),
        ],
      ),
    );
  }
}

class EmergencyItem extends StatelessWidget {
  EmergencyItem({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final ProfileController profileController = Get.find();
    return GestureDetector(
      // onTap: () => Get.toNamed(AppRoute.faq, arguments: helpCategory.id),
      child: Container(
        margin: EdgeInsets.only(bottom: 20.sp, left: 15.sp, right: 15.sp),
        padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 6.sp),
        decoration: BoxDecoration(
            border: Border.all(color: AppColors.grey155, width: 1.5.sp),
            borderRadius: BorderRadius.circular(8.sp)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                CircleWithIcon(
                    height: 43.sp,
                    color: AppColors.grey249,
                    child: Image.asset(
                      AppIcons.emergencyIcon,
                      height: 25,
                      width: 25,
                    )),
                SizedBox(
                  width: 12.sp,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Emergency Contact",
                      style: TextStyle(
                          fontSize: 14.sp, fontWeight: FontWeight.w600),
                    ),
                    SizedBox(
                      height: 2.sp,
                    ),
                    Text(
                      profileController.profileData.value.toString(),
                      style:
                          TextStyle(fontSize: 12.sp, color: AppColors.grey93),
                    ),
                  ],
                ),
              ],
            ),
            Container(
              height: 25.sp,
              width: 50.sp,
              decoration: BoxDecoration(
                  color: AppColors.yellow230,
                  borderRadius: BorderRadius.circular(10)),
              child: Center(
                child: Text("Add"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
