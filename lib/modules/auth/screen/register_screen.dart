import 'package:defalcor/utils/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../constant/base_card.dart';
import '../../../constant/custom_button.dart';
import '../../../constant/textfieldwidget.dart';
import '../../../../utils/text_style.dart';
import '../../../routes/route_name.dart';
import '../../../utils/custom_colors.dart';
import '../controller/auth_controller.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => RegisterScreenState();
}

class RegisterScreenState extends State<RegisterScreen> {
  final bool _isPassword = true;
  final controller = Get.put(AuthController());
  final loginFormKey = GlobalKey<FormState>();

  // @override
  // void dispose() {
  //   controller.fullNameFocusNode.dispose();
  //   controller.userNameFocusNode.dispose();
  //   controller.emailFocusNode.dispose();
  //   controller.passwordFocusNode.dispose();
  //   controller.cnfPsdFocusNode.dispose();
  //   loginFormKey.currentState?.dispose();
  //   super.dispose();
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 0),
        child: Form(
            key: loginFormKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  height: 40.h,
                ),
                Row(
                  children: [
                    IconButton(
                        onPressed: () {
                          Get.back();
                        },
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Colors.black,
                        )),
                    const Spacer(),
                    Text(
                      'DEFALCOR',
                      textAlign: TextAlign.center,
                      style: CustomTextStyle.nicoMojiTextStyle(
                              fontSize: 26, textColor: CustomColors.blackColor)
                          .copyWith(fontWeight: FontWeight.w800),
                    ).paddingOnly(right: 40.w),
                    const Spacer(),
                  ],
                ),
                SizedBox(
                  height: 25.h,
                ),
                Text(
                  'Sign up',
                  style: CustomTextStyle.robotoMediumTextStyle(
                          fontSize: 23, textColor: CustomColors.blackColor)
                      .copyWith(fontWeight: FontWeight.w800),
                ).paddingSymmetric(horizontal: 20),
                SizedBox(
                  height: 10.h,
                ),
                TextFieldWidget(
                  height: 45,
                  borderRadius: BorderRadius.circular(32),
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  borderWidth: 1,
                  controller: controller.fullNameController,
                  focusNode: controller.fullNameFocusNode,
                  labelText: 'Name',
                  maxLength: 50,
                  readOnly: false,
                  isEmail: false,
                  inputAction: TextInputAction.next,
                  onFieldSubmitted: (val) {
                    FocusScope.of(context)
                        .requestFocus(controller.userNameFocusNode);
                  },
                  validationMessage: 'Please Enter Valid Name',
                  onTap: () {},
                  hintText: '',
                ).paddingSymmetric(horizontal: 25),
                SizedBox(
                  height: 10.h,
                ),
                TextFieldWidget(
                  height: 45,
                  borderRadius: BorderRadius.circular(32),
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  borderWidth: 1,
                  controller: controller.useNameController,
                  focusNode: controller.userNameFocusNode,
                  labelText: 'User Name',
                  maxLength: 50,
                  readOnly: false,
                  isEmail: false,
                  inputAction: TextInputAction.next,
                  onFieldSubmitted: (val) {
                    FocusScope.of(context)
                        .requestFocus(controller.emailFocusNode);
                  },
                  validationMessage: 'Please Enter Valid UserName',
                  onTap: () {},
                  hintText: '',
                ).paddingSymmetric(horizontal: 25),
                SizedBox(
                  height: 6.h,
                ),
                TextFieldWidget(
                  height: 45,
                  borderRadius: BorderRadius.circular(32),
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  borderWidth: 1,
                  controller: controller.emailController,
                  focusNode: controller.emailFocusNode,
                  labelText: 'Email',
                  readOnly: false,
                  isEmail: true,
                  inputAction: TextInputAction.next,
                  onFieldSubmitted: (val) {
                    FocusScope.of(context)
                        .requestFocus(controller.passwordFocusNode);
                  },
                  validationMessage: 'Please Enter Valid Email',
                  onTap: () {},
                  hintText: '',
                ).paddingSymmetric(horizontal: 25),
                SizedBox(
                  height: 6.h,
                ),
                // Obx(() => Row(
                //       children: [
                //         Text(
                //           'Gender:  ',
                //           style: CustomTextStyle.robotoMediumTextStyle(
                //                   fontSize: 16)
                //               .copyWith(
                //                   color: CustomColors.labelColor,
                //                   fontSize: 15,
                //                   fontWeight: FontWeight.w500),
                //         ),
                //         Radio(
                //           value: "male",
                //           groupValue: controller.radioVal.value,
                //           activeColor: CustomColors.blackColor,
                //           onChanged: (String? value) {
                //             if (value != null) {
                //               controller.radioVal.value = value;
                //             }
                //           },
                //         ),
                //         Text('Male ',
                //             style: CustomTextStyle.robotoMediumTextStyle(
                //                     fontSize: 16)
                //                 .copyWith(
                //                     color: CustomColors.labelColor,
                //                     fontSize: 16,
                //                     fontWeight: FontWeight.w600)),
                //         Radio(
                //           value: "female",
                //           groupValue: controller.radioVal.value,
                //           activeColor: CustomColors.blackColor,
                //           onChanged: (String? value) {
                //             if (value != null) {
                //               controller.radioVal.value = value;
                //             }
                //           },
                //         ),
                //         Text('Female ',
                //             style: CustomTextStyle.robotoMediumTextStyle(
                //                     fontSize: 16)
                //                 .copyWith(
                //                     color: CustomColors.labelColor,
                //                     fontSize: 16,
                //                     fontWeight: FontWeight.w600)),
                //       ],
                //     ).paddingSymmetric(horizontal: 25)),
                TextFieldWidget(
                  height: 45,
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  borderWidth: 1,
                  borderRadius: BorderRadius.circular(32),
                  readOnly: false,
                  isEmail: false,
                  isPassword: true,
                  errorMaxLines: 2,
                  maxLength: 20,
                  labelText: 'Password',
                  inputAction: TextInputAction.done,
                  controller: controller.passwordController,
                  secondController: controller.cnfPsdController,
                  //
                  focusNode: controller.passwordFocusNode,
                  isVisible: _isPassword,
                  onFieldSubmitted: (val) {
                    FocusScope.of(context)
                        .requestFocus(controller.cnfPsdFocusNode);
                  },
                  onTap: () {},
                  hintText: '',
                  validationMessage:
                      'Password should contain upper,lower,digit and Special character',
                ).paddingSymmetric(horizontal: 25),
                SizedBox(
                  height: 6.h,
                ),
                TextFieldWidget(
                  height: 45,
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  borderWidth: 1,
                  borderRadius: BorderRadius.circular(32),
                  readOnly: false,
                  isEmail: false,
                  isPassword: true,
                  errorMaxLines: 2,
                  maxLength: 20,
                  labelText: 'Confirm Password',
                  inputAction: TextInputAction.done,
                  controller: controller.cnfPsdController,
                  secondController: controller.passwordController,
                  //
                  focusNode: controller.cnfPsdFocusNode,
                  isVisible: _isPassword,
                  onFieldSubmitted: (val) {
                    FocusScope.of(context).unfocus();
                  },
                  onTap: () {},
                  hintText: '',
                  validationMessage:
                      'Password should contain upper,lower,digit and Special character',
                ).paddingSymmetric(horizontal: 25),
                Obx(() => Row(
                      children: [
                        Checkbox(
                            activeColor: CustomColors.blackColor,
                            value: controller.isAgreeTermCondition.value,
                            focusColor: CustomColors.disableColor,
                            side: const BorderSide(
                                color: CustomColors.disableColor, width: 2),
                            onChanged: (val) {
                              controller.isAgreeTermCondition.value =
                                  !controller.isAgreeTermCondition.value;
                            }),
                        Text("I’m agree to the ",
                            style: CustomTextStyle.robotoRegularTextStyle(
                                    fontSize: 14)
                                .copyWith(
                                    fontSize: 14,
                                    color: CustomColors.blackColor)),
                        Container(
                          decoration: const BoxDecoration(
                              border: Border(
                                  bottom: BorderSide(
                                      color: Colors.transparent, width: 1.0))),
                          child: InkWell(
                            onTap: () => launchUrl(Uri.parse(
                                "https://defalcor.com/terms-and-conditions.html")),
                            child: Text("terms & conditions",
                                style: CustomTextStyle.robotoMediumTextStyle(
                                        fontSize: 14)
                                    .copyWith(
                                        fontSize: 14,
                                        color: CustomColors.blackColor)),
                          ),
                        )
                      ],
                    ).paddingSymmetric(horizontal: 10)),
                Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 20, vertical: 20),
                  width: MediaQuery.of(context).size.width,
                  child: baseCard(
                    borderWidth: 1,
                    firstContainerLeftPadding: 0,
                    firstContainerRightPadding: 0,
                    firstContainerTopPadding: 0,
                    firstContainerBottomPadding: 0,
                    color: CustomColors.primaryColor,
                    leftPadding: 0.0,
                    topPadding: 0.0,
                    rightPadding: 0.0,
                    bottomPadding: 0.0,
                    borderRadius: 32,
                    gradient: const LinearGradient(colors: [
                      CustomColors.blackColor,
                      CustomColors.blackColor,
                      CustomColors.blackColor,
                    ]),
                    child: CustomButton(
                        radius: 32,
                        fontSize: 17.0,
                        btnShadow: Colors.transparent,
                        btnTxtColor: CustomColors.whiteColor,
                        borderWidth: 2,
                        borderColor: Colors.transparent,
                        btnColor: Colors.transparent,
                        gradient: const LinearGradient(colors: [
                          CustomColors.blackColor,
                          CustomColors.blackColor,
                          CustomColors.blackColor,
                        ]),
                        onPressed: () async {
                          if (loginFormKey.currentState!.validate()) {
                            if (!controller.isAgreeTermCondition.value) {
                              CustomSnackbars.showInfoSnackbar(
                                  'Please agree Terms & Conditions');
                              return;
                            }
                            Get.toNamed(RouteName.styListScreen);
                          }
                        },
                        child: Center(
                            child: Text("Sign up",
                                style: CustomTextStyle.robotoRegularTextStyle(
                                        fontSize: 18)
                                    .copyWith(
                                        fontSize: 16,
                                        color: CustomColors.whiteColor)))),
                  ),
                ),
                SizedBox(
                  height: 10.h,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Have account? ",
                        style:
                            CustomTextStyle.robotoRegularTextStyle(fontSize: 12)
                                .copyWith(
                                    fontSize: 14,
                                    color: CustomColors.grayDisableColor1)),
                    Container(
                      decoration: const BoxDecoration(
                          border: Border(
                              bottom: BorderSide(
                                  color: CustomColors.transparentColor,
                                  width: 1.0))),
                      child: InkWell(
                        onTap: () {
                          Get.toNamed(RouteName.loginScreen);
                        },
                        child: Text("Sign in",
                            style: CustomTextStyle.robotoMediumTextStyle(
                                    fontSize: 14)
                                .copyWith(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: CustomColors.blackColor)),
                      ),
                    )
                  ],
                ),
                const SizedBox(
                  height: 30,
                ),
              ],
            )),
      ),
    ));
  }
}
