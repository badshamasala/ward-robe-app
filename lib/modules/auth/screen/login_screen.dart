import 'package:defalcor/constant/constant.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../constant/base_card.dart';
import '../../../constant/custom_button.dart';
import '../../../constant/textfieldwidget.dart';
import '../../../../utils/text_style.dart';
import '../../../routes/route_name.dart';
import '../../../utils/custom_colors.dart';
import '../controller/auth_controller.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => SignInScreenState();
}

class SignInScreenState extends State<LoginScreen> {
  bool _isPassword = false;
  final controller = Get.put(AuthController());
  final loginFormKey = GlobalKey<FormState>();
  final _emailController = TextEditingController(),
      _passwordController = TextEditingController();

  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();
  bool _isChecked = false;

  @override
  void dispose() {
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    loginFormKey.currentState?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Form(
          key: loginFormKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                height: 60.h,
              ),
              Text(
                'DEFALCOR',
                style: CustomTextStyle.nicoMojiTextStyle(
                        fontSize: 26, textColor: CustomColors.blackColor)
                    .copyWith(fontWeight: FontWeight.w800),
              ).paddingSymmetric(horizontal: 20),
              SizedBox(
                height: 30.h,
              ),
              Text(
                'Login',
                style: CustomTextStyle.robotoMediumTextStyle(
                        fontSize: 23, textColor: CustomColors.blackColor)
                    .copyWith(fontWeight: FontWeight.w800),
              ).paddingSymmetric(horizontal: 20),
              SizedBox(
                height: 20.h,
              ),
              TextFieldWidget(
                height: 45,
                borderRadius: BorderRadius.circular(32),
                margin: const EdgeInsets.symmetric(vertical: 10),
                borderWidth: 1,
                controller: _emailController,
                focusNode: _emailFocusNode,
                labelText: 'Email',
                readOnly: false,
                isEmail: false,
                inputAction: TextInputAction.next,
                onFieldSubmitted: (val) {
                  FocusScope.of(context).requestFocus(_passwordFocusNode);
                },
                validationMessage: 'Please Enter Valid Email',
                onTap: () {},
                hintText: '',
              ).paddingSymmetric(horizontal: 20),
              SizedBox(
                height: 10.h,
              ),
              TextFieldWidget(
                height: 45,
                margin: const EdgeInsets.symmetric(vertical: 10),
                borderWidth: 1,
                // borderRadius: BorderRadius.circular(32),
                readOnly: false,
                isEmail: false,
                isPassword: false,
                errorMaxLines: 2,
                labelText: 'Password',
                sufficIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        _isPassword = !_isPassword;
                      });
                    },
                    icon: Icon(
                        _isPassword ? Icons.visibility : Icons.visibility_off)),
                inputAction: TextInputAction.done,
                controller: _passwordController,
                secondController: _passwordController,
                focusNode: _passwordFocusNode,
                isVisible: _isPassword,
                onFieldSubmitted: (val) {
                  FocusScope.of(context).unfocus();
                },
                validationMessage:
                    'Password should contain upper,lower,digit and Special character',
              ).paddingSymmetric(horizontal: 20),
              Row(
                children: [
                  Checkbox(
                      activeColor: CustomColors.blackColor,
                      value: _isChecked,
                      focusColor: CustomColors.blackColor,
                      side: const BorderSide(
                          color: CustomColors.blackColor, width: 2),
                      onChanged: (val) {
                        setState(() {
                          _isChecked = !_isChecked;
                        });
                      }),
                  Text("Remember me ",
                      style:
                          CustomTextStyle.robotoRegularTextStyle(fontSize: 13)),
                  const Spacer(),
                  Container(
                    margin: const EdgeInsets.only(right: 10),
                    decoration: const BoxDecoration(
                        border: Border(
                            bottom: BorderSide(
                                color: Colors.transparent, width: 1.0))),
                    child: InkWell(
                      onTap: () {
                        Get.toNamed(RouteName.forgetPasswordScreen);
                      },
                      child: Text("Forgot Password?",
                          style: CustomTextStyle.robotoRegularTextStyle(
                                  fontSize: 16)
                              .copyWith(color: CustomColors.blackColor)),
                    ),
                  )
                ],
              ).paddingSymmetric(horizontal: 10),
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
                        onPressed: () async {
                          if (loginFormKey.currentState!.validate()) {
                            var map = <String, dynamic>{};
                            map['email'] = _emailController.text.trim();
                            map['password'] = _passwordController.text.trim();
                            controller.loginUserMethod(
                                context, map, _passwordController.text.trim());
                          }
                        },
                        child: Center(
                            child: authController.isLoginLoading
                                ? loader()
                                : Text("Log In",
                                    style:
                                        CustomTextStyle.robotoRegularTextStyle(
                                            fontSize: 15,
                                            textColor:
                                                CustomColors.whiteColor)))),
                  ),
                );
              }),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Don’t have account? ",
                      style: CustomTextStyle.robotoRegularTextStyle(
                          fontSize: 14,
                          textColor: CustomColors.whiteLightColor2)),
                  Container(
                    decoration: const BoxDecoration(
                        border: Border(
                            bottom: BorderSide(
                                color: CustomColors.transparentColor,
                                width: 1.0))),
                    child: InkWell(
                      onTap: () {
                        Get.toNamed(RouteName.registerScreen);
                      },
                      child: Text("Sign up for free",
                          style: CustomTextStyle.robotoMediumTextStyle(
                              fontSize: 14,
                              textColor: CustomColors.blackColor)),
                    ),
                  )
                ],
              ),
              SizedBox(
                height: 40.h,
              ),
            ],
          )),
    );
  }
}
