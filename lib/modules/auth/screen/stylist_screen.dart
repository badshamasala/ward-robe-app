import 'package:defalcor/constant/custom_appbar.dart';
import 'package:defalcor/constant/constant.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import '../../../constant/base_card.dart';
import '../../../constant/custom_button.dart';
import '../../../../utils/images_path.dart';
import '../../../../utils/text_style.dart';
import '../../../utils/custom_colors.dart';
import '../controller/auth_controller.dart';

class StyListScreen extends StatefulWidget {
  const StyListScreen({super.key});

  @override
  State<StyListScreen> createState() => StyListScreenState();
}

class StyListScreenState extends State<StyListScreen> {
  final controller = Get.find<AuthController>();
  bool inSelected = true;

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Stylist',
        leadingIcon: '',
        isProfilePic: false,
        isBackBtnOnPressed: () {
          Navigator.of(context).pop();
        },
        trailingOnPressed: () {},
        onPressed: () {},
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
          ),
          SizedBox(
            height: 40.h,
          ),
          Text(
            'Are you a Stylist?',
            style: CustomTextStyle.robotoMediumTextStyle(
                    fontSize: 20, textColor: CustomColors.blackColor)
                .copyWith(fontWeight: FontWeight.w600),
          ).paddingSymmetric(horizontal: 20),
          SizedBox(
            height: 20.h,
          ),
          Obx(() => Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Stack(
                    children: [
                      GestureDetector(
                        onTap: () {
                          controller.stylist.value = true;
                        },
                        child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 30, vertical: 15),
                            decoration: BoxDecoration(
                                border: Border.all(
                                    color: CustomColors.borderColor)),
                            child: Text(
                              'Yes',
                              style: CustomTextStyle.robotoMediumTextStyle(
                                      fontSize: 20,
                                      textColor: CustomColors.blackColor)
                                  .copyWith(fontWeight: FontWeight.w600),
                            )),
                      ),
                      Positioned(
                          right: 0,
                          top: 0,
                          child: Visibility(
                              visible: controller.stylist.value,
                              child: SvgPicture.asset(ImagesPath.styIC)))
                    ],
                  ),
                  const SizedBox(width: 20),
                  Stack(
                    children: [
                      GestureDetector(
                        onTap: () {
                          controller.stylist.value = false;
                        },
                        child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 30, vertical: 15),
                            decoration: BoxDecoration(
                                border: Border.all(
                                    color: CustomColors.borderColor)),
                            child: Text(
                              'No',
                              style: CustomTextStyle.robotoMediumTextStyle(
                                      fontSize: 20,
                                      textColor: CustomColors.blackColor)
                                  .copyWith(fontWeight: FontWeight.w600),
                            )),
                      ),
                      Positioned(
                          right: 0,
                          top: 0,
                          child: Visibility(
                              visible: !controller.stylist.value,
                              child: SvgPicture.asset(ImagesPath.styIC)))
                    ],
                  ),
                ],
              )),
          const SizedBox(height: 20),
          GetBuilder<AuthController>(builder: (authController) {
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
                    onPressed: () {
                      if (authController.isRegistrationLoading) {
                        return;
                      }

                      var map = <String, dynamic>{};
                      map['name'] = controller.fullNameController.text.trim();
                      map['email'] = controller.emailController.text.trim();
                      map['password'] =
                          controller.passwordController.text.trim();
                      map['username'] =
                          controller.useNameController.text.trim();
                      map['is_stylist'] = controller.stylist.value;
                      // map['gender'] = controller.radioVal.value;
                      // signInUserMethod(context);
                      controller.signUpNewUserMethod(map);

                      // }
                    },
                    child: Center(
                        child: authController.isRegistrationLoading
                            ? loader()
                            : Text("Save",
                                style: CustomTextStyle.robotoRegularTextStyle(
                                        fontSize: 18)
                                    .copyWith(
                                        fontSize: 16,
                                        color: CustomColors.whiteColor)))),
              ),
            );
          }),
          SizedBox(
            height: 10.h,
          ),
        ],
      ),
    );
  }
}
