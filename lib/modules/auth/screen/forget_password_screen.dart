import 'package:defalcor/constant/custom_appbar.dart';
import 'package:defalcor/constant/constant.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../constant/textfieldwidget.dart';
import '../../../../utils/text_style.dart';
import '../../../utils/custom_colors.dart';
import '../controller/auth_controller.dart';

class ForgetPasswordScreen extends StatefulWidget {
  const ForgetPasswordScreen({super.key});

  @override
  State<ForgetPasswordScreen> createState() => ForgetScreenState();
}

class ForgetScreenState extends State<ForgetPasswordScreen> {
  late final AuthController controller;
  final forgetFormKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<AuthController>()) {
      controller = Get.find<AuthController>();
    } else {
      controller = Get.put(AuthController());
    }
    controller.forgetEmailController.clear();
  }

  @override
  void dispose() {
    forgetFormKey.currentState?.dispose();
    // otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        leadingIcon: "",
        title: "Forgot Password",
        isBackBtnOnPressed: () {
          Get.back();
        },
        trailingOnPressed: () {},
        onPressed: () {},
        isProfilePic: false,
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            'DEFALCOR',
            style: CustomTextStyle.nicoMojiTextStyle(
                    fontSize: 26, textColor: CustomColors.blackColor)
                .copyWith(fontWeight: FontWeight.w800),
          ).paddingSymmetric(horizontal: 20),
          SizedBox(
            height: 50.h,
          ),
          Form(
            key: forgetFormKey,
            child: TextFieldWidget(
              height: 45,
              borderRadius: BorderRadius.circular(32),
              margin: const EdgeInsets.symmetric(vertical: 10),
              borderWidth: 1,
              controller: controller.forgetEmailController,
              focusNode: controller.forgetEmailFocusNode,
              labelText: 'Email',
              readOnly: false,
              isEmail: true,
              borderColor: Colors.black,
              inputAction: TextInputAction.next,
              validationMessage: 'Please Enter Valid Email',
              onTap: () {},
              hintText: '',
            ).paddingSymmetric(horizontal: 25),
          ),
          SizedBox(
            height: 50.h,
          ),
          GetBuilder<AuthController>(builder: (controller) {
            return ElevatedButton(
                    onPressed: () async {
                      if (forgetFormKey.currentState!.validate()) {
                        controller.getOTPForResetPassword(context,
                            controller.forgetEmailController.text.trim());
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: Size(double.infinity, 35.h),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30.sp)),
                      backgroundColor: CustomColors.blackColor,
                      foregroundColor: Colors.white,
                    ),
                    child: controller.isOtpSendingLoading
                        ? loader()
                        : Text(
                            "GET OTP",
                            style: CustomTextStyle.robotoMediumTextStyle(
                                fontSize: 14, textColor: Colors.white),
                          ))
                .paddingSymmetric(horizontal: 20.w);
          })
        ],
      ),
    );
  }
}
