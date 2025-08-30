//
import 'package:defalcor/modules/profile/screen/change_password_screen.dart';
import 'package:defalcor/services/push_notification.dart';
import 'package:defalcor/services/services.dart';
import 'package:defalcor/utils/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import '../../../routes/route_name.dart';
import '../../../utils/custom_colors.dart';
import '../../../utils/text_style.dart';

class AuthController extends GetxController {
  final signUpFormKey = GlobalKey<FormState>();
  bool isOtpSendingLoading = false;
  bool isOtpValidatingLoading = false;
  final fullNameController = TextEditingController(),
      useNameController = TextEditingController(),
      bioController = TextEditingController(),
      emailController = TextEditingController(),
      passwordController = TextEditingController(),
      cnfPsdController = TextEditingController(),
      chargesController = TextEditingController(),
      newFgtPassController = TextEditingController(),
      cnfFgtPsdController = TextEditingController(),
      forgetEmailController = TextEditingController();

  final FocusNode fullNameFocusNode = FocusNode(),
      userNameFocusNode = FocusNode(),
      emailFocusNode = FocusNode(),
      bioFocusNode = FocusNode(),
      passwordFocusNode = FocusNode(),
      cnfPsdFocusNode = FocusNode(),
      chargesFocusNode = FocusNode(),
      newFgtPassFocusNode = FocusNode(),
      cnfFgtPassFocusNode = FocusNode(),
      forgetEmailFocusNode = FocusNode();

  Rx<String> radioVal = "male".obs;
  RxString forgotOTPValue = ''.obs;
  RxBool stylist = true.obs, isAgreeTermCondition = false.obs;

  bool isLoginLoading = false;
  bool isRegistrationLoading = false;
//Sign Up New User
  signUpNewUserMethod(
    Map<String, dynamic> param,
  ) async {
    if (isRegistrationLoading) {
      return;
    }
    try {
      isRegistrationLoading = true;
      update();
      final response = await Services.registerUser(param);

      if (response.statusCode == 200 || response.statusCode == 201) {
        GetStorage box = GetStorage();
        // final response.data = jsonDecode(response.body);
        box.write('user', response.data);
        box.write("isLogin", true);
        box.write("currentPassword", param["password"]);
        isRegistrationLoading = false;
        update();
        Get.offAllNamed(RouteName.mainScreen);
        final token = await PushNotifications.getDeviceToken();
        if (token == response.data["user"]["device_token"]) {
          return;
        }
        if (token != null) {
          Map<String, dynamic> body1 = {"device_token": token};
          Services.updateDeviceToken(body1, response.data["user"]["id"]);
        }
      } else {
        isRegistrationLoading = false;
        update();
        CustomSnackbars.showErrorSnackbar(response.data['message']);
      }
    } catch (e) {
      isRegistrationLoading = false;
      update();
      CustomSnackbars.showErrorSnackbar("$e");
    }
  }

  // Login User
  Future<void> loginUserMethod(
    BuildContext context,
    Map<String, dynamic> param,
    String currentPassword,
  ) async {
    if (isLoginLoading) {
      return;
    }
    try {
      isLoginLoading = true;
      update();
      final response = await Services.loginUser(param);

      if (response.statusCode == 200 || response.statusCode == 201) {
        GetStorage box = GetStorage();
        box.write('user', response.data);
        box.write("isLogin", true);
        box.write("currentPassword", currentPassword);
        isLoginLoading = false;
        update();
        Get.offAllNamed(RouteName.mainScreen);
        final token = await PushNotifications.getDeviceToken();
        if (token == response.data["user"]["device_token"]) {
          return;
        }
        if (token != null) {
          Map<String, dynamic> body1 = {"device_token": token};
          Services.updateDeviceToken(body1, response.data["user"]["id"]);
        }
      } else {
        isLoginLoading = false;
        update();

        CustomSnackbars.showErrorSnackbar(response.data['message']);
      }
    } catch (e) {
      isLoginLoading = false;
      update();
      CustomSnackbars.showErrorSnackbar("$e");
    }
  }

  getOTPForResetPassword(BuildContext context, String email) async {
    if (isOtpSendingLoading) {
      return;
    }

    isOtpSendingLoading = true;
    update();
    Map<String, dynamic> body = {"email": email};
    final response = await Services.getOTPForResetPassword(body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      isOtpSendingLoading = false;
      update();
      showModalBottomSheet(
        isDismissible: false,
        backgroundColor: Colors.white,
        context: context,
        builder: (context) {
          TextEditingController otpController = TextEditingController();
          return Column(
            children: [
              Text(
                "ENTER OTP",
                style: CustomTextStyle.robotoMediumTextStyle(fontSize: 16),
              ),
              SizedBox(
                height: 10.h,
              ),
              PinCodeTextField(
                appContext: context,
                backgroundColor: Colors.white,

                pastedTextStyle: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
                length: 6,
                blinkWhenObscuring: true,
                animationType: AnimationType.fade,
                pinTheme: PinTheme(
                  shape: PinCodeFieldShape.box,
                  borderRadius: BorderRadius.circular(5),
                  fieldHeight: 50,
                  fieldWidth: 40,
                  selectedFillColor: Colors.white,
                  inactiveColor: Colors.black,
                  activeColor: Colors.black,
                  selectedColor: Colors.black,
                  inactiveFillColor: Colors.white,
                  activeFillColor: Colors.white,
                ),
                cursorColor: Colors.black,
                animationDuration: const Duration(milliseconds: 300),
                enableActiveFill: true,
                // errorAnimationController: errorController,
                controller: otpController,
                keyboardType: TextInputType.number,
                boxShadows: const [
                  BoxShadow(
                    offset: Offset(0, 1),
                    color: Colors.black12,
                    blurRadius: 10,
                  )
                ],

                beforeTextPaste: (text) {
                  debugPrint("Allowing to paste $text");
                  //if you return true then it will show the paste confirmation dialog. Otherwise if false, then nothing will happen.
                  //but you can show anything you want here, like your pop up saying wrong paste format or etc
                  return true;
                },
              ),
              ElevatedButton(
                  onPressed: () async {
                    if (isOtpValidatingLoading) {
                      return;
                    }
                    isOtpValidatingLoading = true;
                    update();
                    Map<String, dynamic> body = {
                      "email": email,
                      "otp": otpController.text
                    };
                    final response = await Services.validateOTP(body);
                    if (response.statusCode == 200 ||
                        response.statusCode == 201) {
                      isOtpValidatingLoading = false;
                      update();
                      Get.back();
                      Get.back();
                      Get.to(() => ChangePasswordScreen(
                            isFromReset: true,
                            email: email,
                          ));
                      CustomSnackbars.showSuccessSnackbar(
                          response.data["message"]);
                    } else {
                      isOtpValidatingLoading = false;
                      update();
                      CustomSnackbars.showErrorSnackbar(
                          response.data["message"]);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    minimumSize: Size(double.infinity, 40.h),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30.sp)),
                    backgroundColor: CustomColors.blackColor,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(
                    "Submit",
                    style: CustomTextStyle.robotoMediumTextStyle(
                        fontSize: 14, textColor: Colors.white),
                  ))
            ],
          ).paddingSymmetric(horizontal: 20.w, vertical: 10.h);
        },
      );
      CustomSnackbars.showSuccessSnackbar(response.data["message"]);
    } else {
      isOtpSendingLoading = false;
      update();
      CustomSnackbars.showErrorSnackbar(response.data["message"]);
    }
  }
}
