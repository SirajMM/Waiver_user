import 'package:get/get.dart';
import 'package:waiver_user/backend/api/api_services/api_services.dart';
import 'package:waiver_user/backend/model/preference/preferences_model.dart';
import 'package:waiver_user/backend/parser/preference/preference_parser.dart';
import 'package:waiver_user/core/constrains/app_constants.dart';

class PreferencesController extends GetxController {
  final PreferencesParser parser;
  PreferencesController({required this.parser});
  @override
  void onInit() async {
    super.onInit();
    try {
      isLoading.value = true;
      await getPreference();
      isError.value = false;
    } catch (error) {
      isError.value = false;
    } finally {
      isLoading.value = false;
    }
  }

  RxBool isLoading = false.obs;
  RxBool isError = false.obs;

  Future<void> getPreference() async {
    UpdatePreferenceResponseModel response = await ApiServices.getPreference();
    allowEmailForPromotionAndOffers.value =
        response.data?.emailPromotion ?? false;
    allowEmailForInvoice.value = response.data?.emailInvoice ?? false;
    allowSMSForInvoice.value = response.data?.smsInvoice ?? false;
    allowSMSForPromotionAndOffers.value = response.data?.smsPromotion ?? false;
    allowUpdateToBeSentOnWhatsapp.value = response.data?.wtspUpdates ?? false;
    allowPushNotification.value = response.data?.pushNotification ?? false;
    allowPictureInPictureAccess.value = response.data?.picInPicAccess ?? false;
  }

  Future<void> savePreference() async {
    try {
      UpdatePreferenceResponseModel response =
          await ApiServices.savePreference(body: {
        "email_promotion": allowEmailForPromotionAndOffers.value.toString(),
        "email_invoice": allowEmailForInvoice.value.toString(),
        "sms_invoice": allowSMSForInvoice.value.toString(),
        "sms_promotion": allowSMSForPromotionAndOffers.value.toString(),
        "wtsp_updates": allowUpdateToBeSentOnWhatsapp.value.toString(),
        "push_notification": allowPushNotification.value.toString(),
        "pic_in_pic_access": allowPictureInPictureAccess.value.toString(),
      });
      if (response.status != 200) {
        allowEmailForPromotionAndOffers.value =
            response.data?.emailPromotion ?? false;
        allowEmailForInvoice.value = response.data?.emailInvoice ?? false;
        allowSMSForInvoice.value = response.data?.smsInvoice ?? false;
        allowSMSForPromotionAndOffers.value =
            response.data?.smsPromotion ?? false;
        allowUpdateToBeSentOnWhatsapp.value =
            response.data?.wtspUpdates ?? false;
        allowPushNotification.value = response.data?.pushNotification ?? false;
        allowPictureInPictureAccess.value =
            response.data?.picInPicAccess ?? false;
        AppConstants.showToast(message: response.message ?? "");
      }
    } catch (error) {
      AppConstants.showToast(message: "OOPS Something went wrong");
    }
  }

  RxBool allowEmailForPromotionAndOffers = false.obs;
  changeAllowEmailForPromotionAndOffers() {
    allowEmailForPromotionAndOffers.value =
        !allowEmailForPromotionAndOffers.value;
    savePreference();
  }

  RxBool allowEmailForInvoice = false.obs;
  changeAllowEmailForInvoice() {
    allowEmailForInvoice.value = !allowEmailForInvoice.value;
    savePreference();
  }

  RxBool allowSMSForPromotionAndOffers = false.obs;
  changeAllowSMSForPromotionAndOffers() {
    allowSMSForPromotionAndOffers.value = !allowSMSForPromotionAndOffers.value;
    savePreference();
  }

  RxBool allowSMSForInvoice = false.obs;
  changeAllowSMSForInvoice() {
    allowSMSForInvoice.value = !allowSMSForInvoice.value;
    savePreference();
  }

  RxBool allowUpdateToBeSentOnWhatsapp = false.obs;
  changeAllowUpdateToBeSentOnWhatsapp() {
    allowUpdateToBeSentOnWhatsapp.value = !allowUpdateToBeSentOnWhatsapp.value;
    savePreference();
  }

  RxBool allowPushNotification = false.obs;
  changeAllowPushNotification() {
    allowPushNotification.value = !allowPushNotification.value;
    savePreference();
  }

  RxBool allowPictureInPictureAccess = false.obs;
  changeAllowPictureInPictureAccess() {
    allowPictureInPictureAccess.value = !allowPictureInPictureAccess.value;
    savePreference();
  }
}
