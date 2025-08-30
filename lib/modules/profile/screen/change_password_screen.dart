import 'package:defalcor/constant/constant.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../constant/base_card.dart';
import '../../../constant/custom_appbar.dart';
import '../../../constant/custom_button.dart';
import '../../../constant/textfieldwidget.dart';
import '../../../utils/custom_colors.dart';
import '../../../utils/text_style.dart';
import '../controller/profile_controller.dart';

class ChangePasswordScreen extends StatefulWidget {
  final bool isFromReset;
  final String email;
  const ChangePasswordScreen(
      {super.key, required this.isFromReset, required this.email});

  @override
  State<ChangePasswordScreen> createState() => ChangePasswordScreenState();
}

class ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final loginFormKey = GlobalKey<FormState>();
  final controller = Get.find<ProfileController>();
  final bool _isPassword = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.cnfPassController.clear();
      controller.currentPassController.clear();
      controller.newPassController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: CustomAppBar(
          isProfilePic: false,
          title: widget.isFromReset ? "Reset Password" : 'Change Password',
          leadingIcon: '',
          isBackBtnOnPressed: () {
            Navigator.of(context).pop();
          },
          trailingOnPressed: () {},
          onPressed: () {},
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 0),
          child: Form(
              key: loginFormKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    height: 20.h,
                  ),
                  widget.isFromReset == false
                      ? TextFieldWidget(
                          height: 45,
                          margin: const EdgeInsets.symmetric(vertical: 10),
                          borderWidth: 1,
                          borderRadius: BorderRadius.circular(32),
                          readOnly: false,
                          isEmail: false,
                          isPassword: true,
                          errorMaxLines: 2,
                          labelText: 'Current Password',
                          inputAction: TextInputAction.done,
                          controller: controller.currentPassController,
                          secondController: controller.currentPassController,
                          //
                          focusNode: controller.currentFocusNode,
                          isVisible: _isPassword,
                          onFieldSubmitted: (val) {
                            FocusScope.of(context)
                                .requestFocus(controller.newPassFocusNode);
                          },
                          onTap: () {},
                          hintText: '',
                          validationMessage:
                              'Password should contain upper,lower,digit and Special character',
                        ).paddingSymmetric(horizontal: 20)
                      : const Offstage(),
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
                    labelText: 'New Password',
                    inputAction: TextInputAction.done,
                    controller: controller.newPassController,
                    secondController: controller.cnfPassController,
                    //
                    focusNode: controller.newPassFocusNode,
                    isVisible: _isPassword,
                    onFieldSubmitted: (val) {
                      FocusScope.of(context)
                          .requestFocus(controller.cnfPassFocusNode);
                    },
                    onTap: () {},
                    hintText: '',
                    validationMessage:
                        'Password should contain upper,lower,digit and Special character',
                  ).paddingSymmetric(horizontal: 20),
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
                    labelText: 'Confirm Password',
                    inputAction: TextInputAction.done,
                    controller: controller.cnfPassController,
                    secondController: controller.newPassController,
                    //
                    focusNode: controller.cnfPassFocusNode,
                    isVisible: _isPassword,
                    onFieldSubmitted: (val) {
                      FocusScope.of(context).unfocus();
                    },
                    onTap: () {},
                    hintText: '',
                    validationMessage:
                        'Password should contain upper,lower,digit and Special character',
                  ).paddingSymmetric(horizontal: 20),
                  SizedBox(
                    height: 20.h,
                  ),
                  GetBuilder<ProfileController>(builder: (controller) {
                    return Container(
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
                                controller.updatePassword(
                                    widget.isFromReset, widget.email);
                              }
                            },
                            child: Center(
                                child: controller.isUpdatingPasswordLoading
                                    ? loader()
                                    : Text(
                                        widget.isFromReset
                                            ? "Reset Password"
                                            : "Change Password",
                                        style: CustomTextStyle
                                                .robotoRegularTextStyle(
                                                    fontSize: 18)
                                            .copyWith(
                                                fontSize: 16,
                                                color:
                                                    CustomColors.whiteColor)))),
                      ),
                    );
                  }),
                  SizedBox(height: 10.h)
                ],
              )),
        ));
  }
}
