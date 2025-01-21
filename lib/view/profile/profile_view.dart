import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:waiver_user/assets/icons.dart';
import 'package:waiver_user/backend/model/profile/profile_model.dart';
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
                        NameItem(),
                        MobileItem(),
                        EmailItem(),
                        GenderItem(),
                        DobItem(),
                        MemberItem(),
                        VehicleItem(),
                        // EmergencyItem(),
                      ],
                    );
        },
      ),
    );
  }
}

class ProfileItem extends StatelessWidget {
  final ProfileModel item;

  ProfileItem({required this.item});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // onTap: () => Get.toNamed(AppRoute.faq, arguments: helpCategory.id),
      child: Container(
        margin: EdgeInsets.only(bottom: 20.sp),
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
                      item.icon ?? "",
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
                      item.title ?? "",
                      style: TextStyle(
                          fontSize: 14.sp, fontWeight: FontWeight.w600),
                    ),
                    SizedBox(
                      height: 2.sp,
                    ),
                    Text(
                      item.titleData ?? "",
                      style: TextStyle(
                          fontSize: 12.sp,
                          color:
                              item.title?.toLowerCase() == "emergency contact"
                                  ? AppColors.red
                                  : AppColors.grey93),
                    ),
                  ],
                )
              ],
            ),
            item.isEditable ?? false
                ? Container(
                    padding: EdgeInsets.only(right: 8.sp),
                    child: SvgPicture.asset(
                      AppIcons.arrowRight,
                      color: context.theme.indicatorColor,
                    ))
                : SizedBox(),
            if (item.title?.toLowerCase() == "emergency contact")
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

class VehicleItem extends StatelessWidget {
  VehicleItem({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final ProfileController profileController = Get.find();
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.getVehicles()),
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
                      AppIcons.vehicleIcon,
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
                      "Vehicles",
                      style: TextStyle(
                          fontSize: 14.sp, fontWeight: FontWeight.w600),
                    ),
                    SizedBox(
                      height: 2.sp,
                    ),
                    Text(
                      profileController.vehicleData
                          .map((vehicle) => vehicle.name)
                          .toList()
                          .join(", "),
                      style:
                          TextStyle(fontSize: 12.sp, color: AppColors.grey93),
                    ),
                  ],
                )
              ],
            ),
            Container(
                padding: EdgeInsets.only(right: 8.sp),
                child: SvgPicture.asset(
                  AppIcons.arrowRight,
                  color: context.theme.indicatorColor,
                ))
          ],
        ),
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
                child: Image.asset(AppIcons.deleteIcon)),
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
                child: Image.asset(AppIcons.deleteIcon)),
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
                if (profileController.controllerEmail.text.isNotEmpty) {
                  profileController.editProfileDob();
                }
              },
              child: const GreenButton(text: "Save Changes")),
        ],
      ),
    );
  }
}

class NameItem extends StatelessWidget {
  NameItem({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final ProfileController profileController = Get.find();
    return GestureDetector(
      onTap: () => Get.bottomSheet(EditSheet(
          title: "Name",
          titleData: profileController.profileData.value.fullname ?? "")),
      child: Obx(() {
        return Container(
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
                        AppIcons.profileIcon,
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
                        "Name",
                        style: TextStyle(
                            fontSize: 14.sp, fontWeight: FontWeight.w600),
                      ),
                      SizedBox(
                        height: 2.sp,
                      ),
                      Text(
                        profileController.profileData.value.fullname ?? "",
                        style:
                            TextStyle(fontSize: 12.sp, color: AppColors.grey93),
                      ),
                    ],
                  )
                ],
              ),
              Container(
                  padding: EdgeInsets.only(right: 8.sp),
                  child: SvgPicture.asset(
                    AppIcons.arrowRight,
                    color: context.theme.indicatorColor,
                  ))
            ],
          ),
        );
      }),
    );
  }
}

class MobileItem extends StatelessWidget {
  MobileItem({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final ProfileController profileController = Get.find();
    return GestureDetector(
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
                      AppIcons.phoneIcon,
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
                      "Phone Number",
                      style: TextStyle(
                          fontSize: 14.sp, fontWeight: FontWeight.w600),
                    ),
                    SizedBox(
                      height: 2.sp,
                    ),
                    Text(
                      profileController.profileData.value.phone ?? "",
                      style:
                          TextStyle(fontSize: 12.sp, color: AppColors.grey93),
                    ),
                  ],
                )
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class EmailItem extends StatelessWidget {
  EmailItem({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileController profileController = Get.find();
    return GestureDetector(
      onTap: () => Get.bottomSheet(EditSheetEmail(
          title: "Email",
          titleData: profileController.profileData.value.email ?? "")),
      child: Obx(() {
        return Container(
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
                        AppIcons.emailIcon,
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
                        "Email",
                        style: TextStyle(
                            fontSize: 14.sp, fontWeight: FontWeight.w600),
                      ),
                      SizedBox(
                        height: 2.sp,
                      ),
                      Text(
                        profileController.profileData.value.email ?? "",
                        style:
                            TextStyle(fontSize: 12.sp, color: AppColors.grey93),
                      ),
                    ],
                  )
                ],
              ),
              Container(
                  padding: EdgeInsets.only(right: 8.sp),
                  child: SvgPicture.asset(
                    AppIcons.arrowRight,
                    color: context.theme.indicatorColor,
                  ))
            ],
          ),
        );
      }),
    );
  }
}

class GenderItem extends StatelessWidget {
  GenderItem({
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
                      AppIcons.genderIcon,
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
                      "Gender",
                      style: TextStyle(
                          fontSize: 14.sp, fontWeight: FontWeight.w600),
                    ),
                    SizedBox(
                      height: 2.sp,
                    ),
                    Text(
                      profileController.profileData.value.gender == "M"
                          ? "Male"
                          : profileController.profileData.value.gender == "F"
                              ? "Female"
                              : "Other",
                      style:
                          TextStyle(fontSize: 12.sp, color: AppColors.grey93),
                    ),
                  ],
                )
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class MemberItem extends StatelessWidget {
  MemberItem({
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
                      AppIcons.favouritesIcon,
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
                      "Member Since",
                      style: TextStyle(
                          fontSize: 14.sp, fontWeight: FontWeight.w600),
                    ),
                    SizedBox(
                      height: 2.sp,
                    ),
                    Text(
                      profileController.profileData.value.createdAt
                          .changeDateFormat(format: "MMM yyyy"),
                      style:
                          TextStyle(fontSize: 12.sp, color: AppColors.grey93),
                    ),
                  ],
                )
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class DobItem extends StatelessWidget {
  DobItem({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final ProfileController profileController = Get.find();
    return GestureDetector(
      onTap: () => Get.bottomSheet(EditSheetEmailDob(
          title: "Date of Birth",
          titleData:
              (profileController.profileData.value.dob ?? "").toString())),
      child: Obx(() {
        return Container(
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
                        AppIcons.calender,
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
                        "Date of Birth",
                        style: TextStyle(
                            fontSize: 14.sp, fontWeight: FontWeight.w600),
                      ),
                      SizedBox(
                        height: 2.sp,
                      ),
                      Text(
                        profileController.profileData.value.dob
                            .changeDateFormat(format: "dd / MM / yyyy"),
                        style:
                            TextStyle(fontSize: 12.sp, color: AppColors.grey93),
                      ),
                    ],
                  )
                ],
              ),
              Container(
                  padding: EdgeInsets.only(right: 8.sp),
                  child: SvgPicture.asset(
                    AppIcons.arrowRight,
                    color: context.theme.indicatorColor,
                  ))
            ],
          ),
        );
      }),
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
