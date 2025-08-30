import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/models/user_profile_modal.dart';
import 'package:defalcor/modules/auth/controller/auth_controller.dart';
import 'package:defalcor/modules/profile/screen/bank_details.dart';
import 'package:defalcor/modules/profile/screen/blocked_user.dart';
import 'package:defalcor/modules/profile/screen/change_password_screen.dart';
import 'package:defalcor/utils/text_style.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../constant/custom_appbar.dart';
import '../../../routes/route_name.dart';
import '../../../utils/custom_colors.dart';
import '../controller/profile_controller.dart';
import '../widget/styler_botton_sheet_widget.dart';
import 'edit_profile_screen.dart';

class SettingScreen extends StatefulWidget {
  final UserProfileModalUser? user;
  const SettingScreen({super.key, required this.user});

  @override
  State<SettingScreen> createState() => SettingScreenState();
}

class SettingScreenState extends State<SettingScreen> {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  bool _switchValue = false;
  final controller = Get.put(AuthController());
  final profileController = Get.find<ProfileController>();

  String _version = '';
  String _buildNumber = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initPackageInfo();
    });
  }

  Future<void> _initPackageInfo() async {
    final info = await PackageInfo.fromPlatform();
    setState(() {
      _version = info.version;
      _buildNumber = info.buildNumber;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      resizeToAvoidBottomInset: true,
      appBar: CustomAppBar(
        isProfilePic: false,
        title: 'Settings',
        leadingIcon: '',
        isBackBtnOnPressed: () {
          Navigator.of(context).pop();
        },
        trailingOnPressed: () {},
        onPressed: () {},
      ),
      body: SingleChildScrollView(
          child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Account Settings',
                  style: CustomTextStyle.robotoRegularTextStyle(
                          fontSize: 18, textColor: CustomColors.darkWhiteColor)
                      .copyWith(fontWeight: FontWeight.w400),
                ),
                SizedBox(
                  height: 20.h,
                ),
                GestureDetector(
                  onTap: () {
                    final controller = Get.find<ProfileController>();
                    Get.to(() => EditProfileScreen(
                          controller: controller,
                        ));
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Edit profile',
                        style: CustomTextStyle.robotoRegularTextStyle(
                                fontSize: 16,
                                textColor: CustomColors.blackColor)
                            .copyWith(fontWeight: FontWeight.w400),
                      ),
                      const Icon(Icons.arrow_forward_ios_outlined)
                    ],
                  ),
                ),
                SizedBox(
                  height: 20.h,
                ),
                GestureDetector(
                    onTap: () => Get.to(() => const ChangePasswordScreen(
                          isFromReset: false,
                          email: "",
                        )),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Change password',
                          style: CustomTextStyle.robotoRegularTextStyle(
                                  fontSize: 16,
                                  textColor: CustomColors.blackColor)
                              .copyWith(fontWeight: FontWeight.w400),
                        ),
                        const Icon(Icons.arrow_forward_ios_outlined)
                      ],
                    )),
                SizedBox(
                  height: 20.h,
                ),
                GestureDetector(
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        backgroundColor: Colors.white,
                        title: Text(
                          "Do you want to logout ?",
                          style: CustomTextStyle.robotoRegularTextStyle(
                              fontSize: 16),
                        ),
                        actions: [
                          TextButton(
                              onPressed: () {
                                Get.back();
                              },
                              child: Text(
                                "No",
                                style: CustomTextStyle.robotoMediumTextStyle(
                                    fontSize: 16, textColor: Colors.red),
                              )),
                          TextButton(
                              onPressed: () {
                                logout();
                              },
                              child: Text(
                                "Yes",
                                style: CustomTextStyle.robotoMediumTextStyle(
                                    fontSize: 16, textColor: Colors.green),
                              ))
                        ],
                      ),
                    );
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Logout',
                        style: CustomTextStyle.robotoRegularTextStyle(
                                fontSize: 16,
                                textColor: CustomColors.blackColor)
                            .copyWith(fontWeight: FontWeight.w400),
                      ),
                      const Icon(Icons.arrow_forward_ios_outlined)
                    ],
                  ),
                ),
                SizedBox(
                  height: 20.h,
                ),
                GestureDetector(
                  onTap: () {
                    Get.to(() => const BlockedUser());
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Blocked User',
                        style: CustomTextStyle.robotoRegularTextStyle(
                                fontSize: 16,
                                textColor: CustomColors.blackColor)
                            .copyWith(fontWeight: FontWeight.w400),
                      ),
                      const Icon(Icons.arrow_forward_ios_outlined)
                    ],
                  ),
                ),
                SizedBox(
                  height: (widget.user!.isStylist! || widget.user!.isCompany!)
                      ? 20.h
                      : 0,
                ),
                GetBuilder<ProfileController>(builder: (controller) {
                  return (widget.user!.isStylist! || widget.user!.isCompany!)
                      ? GestureDetector(
                          onTap: () {
                            Get.to(() => const Bankdetails());
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Bank Details',
                                style: CustomTextStyle.robotoRegularTextStyle(
                                        fontSize: 16,
                                        textColor: CustomColors.blackColor)
                                    .copyWith(fontWeight: FontWeight.w400),
                              ),
                              const Icon(
                                Icons.arrow_forward_ios_outlined,
                              )
                            ],
                          ),
                        )
                      : const Offstage();
                }),
                SizedBox(
                  height: 20.h,
                ),
                GetBuilder<ProfileController>(builder: (controller) {
                  return widget.user!.isStylist!
                      ? const Offstage()
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Become a stylist',
                              style: CustomTextStyle.robotoRegularTextStyle(
                                      fontSize: 16,
                                      textColor: CustomColors.blackColor)
                                  .copyWith(fontWeight: FontWeight.w400),
                            ),
                            CupertinoSwitch(
                              value: _switchValue,
                              onChanged: (value) async {
                                setState(() {
                                  _switchValue = value;
                                });
                                if (_switchValue == true) {
                                  await _showBottomSheet(context)
                                      .then((onValue) {
                                    if (onValue.isNotEmpty) {
                                    } else {
                                      setState(() {
                                        _switchValue = false;
                                      });
                                    }
                                  });
                                } else {}
                              },
                            ),
                          ],
                        );
                })
              ],
            ),
          ),
          const Divider(
            thickness: 1.0,
            color: Colors.grey,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'More',
                  style: CustomTextStyle.robotoRegularTextStyle(
                          fontSize: 18, textColor: CustomColors.darkWhiteColor)
                      .copyWith(fontWeight: FontWeight.w400),
                ),
                const SizedBox(
                  height: 20,
                ),
                GestureDetector(
                    onTap: () => Get.toNamed(RouteName.aboutUsScreen),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'About us',
                          style: CustomTextStyle.robotoRegularTextStyle(
                                  fontSize: 16,
                                  textColor: CustomColors.blackColor)
                              .copyWith(fontWeight: FontWeight.w400),
                        ),
                        const Icon(Icons.arrow_forward_ios_outlined)
                      ],
                    )),
                const SizedBox(
                  height: 20,
                ),
                GestureDetector(
                    onTap: () => launchUrl(
                        Uri.parse("https://defalcor.com/privacy-policy.html")),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Privacy policy',
                          style: CustomTextStyle.robotoRegularTextStyle(
                                  fontSize: 16,
                                  textColor: CustomColors.blackColor)
                              .copyWith(fontWeight: FontWeight.w400),
                        ),
                        const Icon(Icons.arrow_forward_ios_outlined)
                      ],
                    )),
                const SizedBox(
                  height: 20,
                ),
                GestureDetector(
                    onTap: () => launchUrl(Uri.parse(
                        "https://defalcor.com/terms-and-conditions.html")),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Terms and conditions',
                          style: CustomTextStyle.robotoRegularTextStyle(
                                  fontSize: 16,
                                  textColor: CustomColors.blackColor)
                              .copyWith(fontWeight: FontWeight.w400),
                        ),
                        const Icon(Icons.arrow_forward_ios_outlined)
                      ],
                    )),
                SizedBox(
                  height: 60.h,
                ),
                GetBuilder<ProfileController>(builder: (controller) {
                  return Align(
                    alignment: Alignment.center,
                    child: TextButton(
                        style:
                            TextButton.styleFrom(foregroundColor: Colors.red),
                        onPressed: () {
                          controller.deleteController.clear();
                          showDialog(
                            context: context,
                            builder: (context) {
                              return AlertDialog(
                                backgroundColor: Colors.white,
                                title: Text(
                                  "Do you want to delete your account?",
                                  style: CustomTextStyle.robotoMediumTextStyle(
                                      fontSize: 15),
                                ),
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Text(
                                        "Please type this as confirmation to delete your account",
                                        style: CustomTextStyle
                                            .robotoLightTextStyle(
                                                fontSize: 12)),
                                    SizedBox(
                                      height: 5.h,
                                    ),
                                    TextFormField(
                                      controller: controller.deleteController,
                                      onChanged: (p0) {
                                        controller.update();
                                      },
                                      cursorColor: Colors.black,
                                      decoration: InputDecoration(
                                        isDense: true,
                                        hintText: "delete-me",
                                        hintStyle: CustomTextStyle
                                            .robotoLightTextStyle(
                                                fontSize: 13,
                                                textColor: Colors.grey),
                                        enabledBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(10.sp)),
                                        focusedBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(10.sp)),
                                        errorBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(10.sp)),
                                        border: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(10.sp)),
                                      ),
                                      onFieldSubmitted: (val) {
                                        FocusScope.of(context).unfocus();
                                      },
                                    ).paddingSymmetric(horizontal: 20),
                                  ],
                                ),
                                actions: [
                                  TextButton(
                                      style: TextButton.styleFrom(
                                          foregroundColor: Colors.green),
                                      onPressed: () {
                                        Get.back();
                                      },
                                      child: Text(
                                        "Cancel",
                                        style: CustomTextStyle
                                            .robotoRegularTextStyle(
                                                fontSize: 14),
                                      )),
                                  GetBuilder<ProfileController>(
                                      builder: (controller) {
                                    return TextButton(
                                        style: TextButton.styleFrom(
                                            foregroundColor: Colors.red),
                                        onPressed: (controller
                                                    .deleteController.text
                                                    .trim()
                                                    .isEmpty ||
                                                controller.deleteController.text
                                                        .trim() !=
                                                    "delete-me")
                                            ? null
                                            : () async {
                                                controller.deleteAccount();
                                              },
                                        child:
                                            controller.isDeletingAccountLoading
                                                ? loader(color: Colors.black)
                                                : Text(
                                                    "Confirm",
                                                    style: CustomTextStyle
                                                        .robotoRegularTextStyle(
                                                            fontSize: 14),
                                                  ));
                                  })
                                ],
                              );
                            },
                          );
                        },
                        child: const Text("Delete Account")),
                  );
                }),
                Align(
                    alignment: Alignment.center,
                    child: Text('App Version: $_version ($_buildNumber)')),
                GestureDetector(
                    onTap: () => launchUrl(Uri.parse("https://kmzee.tech/")),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Powered by ',
                          style: CustomTextStyle.robotoRegularTextStyle(
                                  fontSize: 15,
                                  textColor: CustomColors.blackColor)
                              .copyWith(fontWeight: FontWeight.w400),
                        ),
                        const Text(
                          'KMZee Technology',
                          style: TextStyle(
                              decoration: TextDecoration.underline,
                              color: CustomColors.blue,
                              fontSize: 16),
                        ),
                      ],
                    )),
              ],
            ),
          ),
        ],
      )),
    );
  }

  Future<String> _showBottomSheet(BuildContext context) async {
    final result = await showModalBottomSheet<String>(
      context: context,
      // isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (BuildContext context) {
        return const BottomSheetContent();
      },
    );
    // Use the result
    if (result != null) {
      return result;
    }
    return '';
  }
}
