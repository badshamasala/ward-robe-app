// ignore_for_file: must_be_immutable, duplicate_ignore

import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'dart:io';

import '../utils/custom_colors.dart';
import '../utils/text_style.dart';

// ignore: must_be_immutable
class TextFieldWidget extends StatefulWidget {
  final String hintText;
  String? labelText;
  String? validationMessage;
  final TextEditingController? controller, secondController;
  final FocusNode? focusNode;
  final FocusNode? nextFocus;
  final TextInputType inputType;
  final TextInputAction inputAction;
  final bool isPassword, isEmail, isAge, isMobile;
  BorderRadius? borderRadius;
  double? height, minHeight, maxHeight;
  void Function(String)? onChanged;
  final Function? onSubmit;
  final VoidCallback? onTap;
  final TextStyle? hintStyle, prefixIconStyle, inputStyle, errorStyle;
  void Function(String)? onFieldSubmitted;

  // final String labelText;
  final bool isEnabled;
  Color? fillColor;
  Color? hintColor;
  Color? borderColor, focusedBorder;
  bool? readOnly, isVisible = false, onFieldSubmittedTap = false;
  final int maxLines, errorMaxLines;
  final int? maxLength;
  double? fontsize;
  double? borderWidth;
  Widget? sufficIcon;
  EdgeInsetsGeometry? margin;

  // final Color color;
  final TextCapitalization capitalization;
  final bool isIcon;
  Widget? prefixIcon;
  final bool isNumber;
  final bool isValidate;
  final bool divider;
  final TextAlign? textAlign;

  TextFieldWidget(
      {super.key,
      this.hintText = '',
      this.controller,
      this.secondController,
      this.hintColor,
      this.focusNode,
      this.borderWidth = 1,
      this.borderColor,
      this.borderRadius,
      this.nextFocus,
      this.fontsize,
      this.fillColor,
      this.height,
      this.minHeight,
      this.maxHeight,
      // this.color,
      // required this.labelText,
      this.isEnabled = true,
      this.isEmail = false,
      this.readOnly,
      this.isVisible,
      this.sufficIcon,
      this.inputType = TextInputType.text,
      this.inputAction = TextInputAction.next,
      this.maxLines = 1,
      this.errorMaxLines = 1,
      this.onSubmit,
      this.onTap,
      this.onChanged,
      this.isIcon = false,
      this.isNumber = false,
      this.prefixIcon,
      this.margin,
      this.capitalization = TextCapitalization.none,
      this.isPassword = false,
      this.isAge = false,
      this.isMobile = false,
      this.isValidate = true,
      this.divider = false,
      this.validationMessage = '',
      this.onFieldSubmittedTap = false,
      this.onFieldSubmitted,
      this.hintStyle,
      this.textAlign,
      this.prefixIconStyle,
      this.inputStyle,
      this.errorStyle,
      this.focusedBorder,
      this.labelText,
      this.maxLength});

  @override
  TextFieldWidgetState createState() => TextFieldWidgetState();
}

class TextFieldWidgetState extends State<TextFieldWidget> {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: widget.margin ?? EdgeInsets.zero,
      // decoration: BoxDecoration(
      //     color: widget.fillColor ?? ColorConstants.textFieldBG,
      //     border: Border.all(
      //         width: widget.borderWidth ?? 0,
      //         color: widget.borderColor ?? ColorConstants.textFieldBG),
      //     borderRadius: widget.borderRadius ?? BorderRadius.circular(10)),
      // // height: widget.height ?? 45,
      constraints: BoxConstraints(
          minHeight: widget.minHeight ?? 45,
          maxHeight: widget.maxHeight ?? 100),
      child: TextFormField(
          readOnly: widget.readOnly ?? false,
          onChanged: widget.onChanged,
          textAlign: widget.textAlign ?? TextAlign.start,
          autofocus: false,
          obscureText: widget.isVisible ?? false,
          cursorColor: CustomColors.greyLight,
          minLines: widget.maxLines,
          enabled: true,
          textInputAction: widget.inputAction,
          maxLines: widget.maxLines,
          maxLength: widget.maxLength,
          controller: widget.controller,
          focusNode: widget.focusNode,
          keyboardType:
              widget.isNumber ? TextInputType.number : TextInputType.text,
          onEditingComplete: () {
            // FocusScope.of(context).unfocus();
            // _fPassword.requestFocus();
          },
          onFieldSubmitted: widget.onFieldSubmitted ??
              (Platform.isIOS
                  ? (s) {
                      FocusManager.instance.primaryFocus?.unfocus();
                    }
                  : widget.onFieldSubmittedTap!
                      ? (s) {
                          FocusManager.instance.primaryFocus?.unfocus();
                        }
                      : null),
          onTap: widget.onTap,
          validator: widget.isValidate
              ? (value) {
                  if (value!.isEmpty) {
                    return '* Required';
                  }
                  if (value.isEmpty) {
                    return '';
                  } else {
                    const emailPattern =
                        r"(?:[a-z0-9!#$%&'*+/=?^_`{|}~-]+(?:\.[a-z0-9!#$%&'"
                        r'*+/=?^_`{|}~-]+)*|"(?:[\x01-\x08\x0b\x0c\x0e-\x1f\x21\x23-\x5b\x5d-'
                        r'\x7f]|\\[\x01-\x09\x0b\x0c\x0e-\x7f])*")@(?:(?:[a-z0-9](?:[a-z0-9-]*'
                        r'[a-z0-9])?\.)+[a-z0-9](?:[a-z0-9-]*[a-z0-9])?|\[(?:(?:(2(5[0-5]|[0-4]'
                        r'[0-9])|1[0-9][0-9]|[1-9]?[0-9]))\.){3}(?:(2(5[0-5]|[0-4][0-9])|1[0-9]'
                        r'[0-9]|[1-9]?[0-9])|[a-z0-9-]*[a-z0-9]:(?:[\x01-\x08\x0b\x0c\x0e-\x1f\'
                        r'x21-\x5a\x53-\x7f]|\\[\x01-\x09\x0b\x0c\x0e-\x7f])+)\])';

                    const passwordPattern =
                        r'^(?=.*?[A-Z])(?=.*?[a-z])(?=.*?[0-9])(?=.*?[!@#\$&*~]).{8,}$';

                    String mobilePattern = r'(^(?:[+0]9)?[0-9]{10,12}$)';
                    RegExp regexMobile = RegExp(mobilePattern);

                    final regexEmail = RegExp(emailPattern);
                    final regexPassword = RegExp(passwordPattern);
                    if (widget.isEmail && value.isNotEmpty) {
                      if (widget.isEmail &&
                          value.isNotEmpty &&
                          !regexEmail.hasMatch(value)) {
                        return widget.validationMessage;
                      } else {
                        return null;
                      }
                    } else if (widget.isPassword && value.isNotEmpty) {
                      if (widget.isPassword &&
                          value.isNotEmpty &&
                          value.length < 8) {
                        return 'Password Must be more than 8 characters';
                      } else if (widget.isPassword &&
                          value.isNotEmpty &&
                          !regexPassword.hasMatch(value)) {
                        return widget.validationMessage;
                      } else if (widget.isPassword &&
                          value.isNotEmpty &&
                          widget.controller?.text !=
                              widget.secondController?.text) {
                        return 'Passwords do not match';
                      } else {
                        return null;
                      }
                    } else if (widget.isAge && value.isNotEmpty) {
                      DateTime currentDate = DateTime.now();
                      List<String> dateComponents =
                          widget.controller!.text.split('/');
                      String formattedDateString =
                          "${dateComponents[2]}-${dateComponents[1]}-${dateComponents[0]}";
                      Duration age = currentDate
                          .difference(DateTime.parse(formattedDateString));
                      int years = age.inDays ~/ 365;
                      int months = (age.inDays % 365) ~/ 30;
                      int days = ((age.inDays % 365) % 30);
                      log('$years years, $months months, and $days days');
                      if (widget.isAge && value.isNotEmpty && years < 18) {
                        return widget.validationMessage;
                      } else {
                        return null;
                      }
                    } else if (widget.isMobile && value.isNotEmpty) {
                      if (widget.isMobile &&
                          value.isNotEmpty &&
                          !regexMobile.hasMatch(value)) {
                        return 'Please enter valid mobile number';
                      } else if (widget.isMobile &&
                          value.isNotEmpty &&
                          value.length < 10) {
                        return 'Password Must be more than 8 characters';
                      } else {
                        return null;
                      }
                    } else {
                      null;
                    }
                  }
                  return null;
                }
              : null,
          autovalidateMode: AutovalidateMode.disabled,
          decoration: InputDecoration(
            filled: true,
            counterText: '',
            fillColor: widget.fillColor ?? CustomColors.transparentColor,
            suffixIcon: widget.sufficIcon,
            prefixIcon: widget.prefixIcon,
            hintText: widget.hintText,
            labelText: widget.labelText,
            errorMaxLines: widget.errorMaxLines,
            hintStyle: widget.hintStyle ??
                CustomTextStyle.robotoMediumTextStyle(fontSize: 14).copyWith(
                    color: widget.hintColor ?? CustomColors.labelColor,
                    fontSize: widget.fontsize ?? 14,
                    fontWeight: FontWeight.w500),
            labelStyle: widget.hintStyle ??
                CustomTextStyle.robotoMediumTextStyle(
                    fontSize: widget.fontsize ?? 15,
                    textColor: widget.hintColor ?? CustomColors.labelColor),
            prefixStyle: widget.prefixIconStyle ??
                CustomTextStyle.robotoMediumTextStyle(fontSize: 16).copyWith(
                    color: widget.hintColor ?? CustomColors.blackColor,
                    fontSize: widget.fontsize ?? 15,
                    fontWeight: FontWeight.w500),
            errorStyle: widget.errorStyle ??
                CustomTextStyle.robotoMediumTextStyle(fontSize: 15)
                    .copyWith(color: CustomColors.errorRedColor),
            contentPadding: EdgeInsetsDirectional.only(
                start: widget.isIcon ? 10 : 0, end: 5, top: 00.0, bottom: 00),
            // border: OutlineInputBorder(
            //     borderSide: BorderSide(
            //         color:
            //             widget.borderColor ?? CustomColors.whiteLightColor),
            //     borderRadius: widget.borderRadius ?? const BorderRadius.all(Radius.circular(10))),
            // focusedBorder: OutlineInputBorder(borderSide: BorderSide(width: widget.borderWidth ?? 1, color: widget.focusedBorder ?? CustomColors.primaryColor), borderRadius: widget.borderRadius ?? const BorderRadius.all(Radius.circular(10))),
            // focusedErrorBorder: OutlineInputBorder(borderSide: BorderSide(width: widget.borderWidth ?? 1, color: widget.focusedBorder ?? CustomColors.primaryColor), borderRadius: widget.borderRadius ?? const BorderRadius.all(Radius.circular(10))),
            // enabledBorder: OutlineInputBorder(borderSide: BorderSide(width: widget.borderWidth ?? 1, color: widget.borderColor ?? CustomColors.whiteLightColor), borderRadius: widget.borderRadius ?? const BorderRadius.all(Radius.circular(10))),
            // errorBorder: OutlineInputBorder(borderSide: BorderSide(color: CustomColors.errorRedColor, width: widget.borderWidth ?? 1, style: BorderStyle.solid), borderRadius: widget.borderRadius ?? const BorderRadius.all(Radius.circular(10)))
          ),
          style: widget.inputStyle ??
              CustomTextStyle.robotoMediumTextStyle(fontSize: 16)
                  .copyWith(color: CustomColors.blackColor)),
    );
  }
}

class TextFieldSearchWidget extends StatefulWidget {
  final String hintText;
  String? labelText;
  String? validationMessage;
  final TextEditingController? controller, secondController;
  final FocusNode? focusNode;
  final FocusNode? nextFocus;
  final TextInputType inputType;
  final TextInputAction inputAction;
  final bool isPassword, isEmail, isAge, isMobile;
  BorderRadius? borderRadius;
  double? height, minHeight, maxHeight;
  void Function(String)? onChanged;
  final Function? onSubmit;
  final VoidCallback? onTap;
  final TextStyle? hintStyle, prefixIconStyle, inputStyle, errorStyle;
  void Function(String)? onFieldSubmitted;

  // final String labelText;
  final bool isEnabled;
  Color? fillColor;
  Color? hintColor;
  Color? borderColor, focusedBorder;
  bool? readOnly, isVisible = false, onFieldSubmittedTap = false;
  final int maxLines, errorMaxLines;
  final int? maxLength;
  double? fontsize;
  double? borderWidth;
  Widget? sufficIcon;
  EdgeInsetsGeometry? margin;

  // final Color color;
  final TextCapitalization capitalization;
  final bool isIcon;
  Widget? prefixIcon;
  final bool isNumber;
  final bool divider;
  final TextAlign? textAlign;

  TextFieldSearchWidget(
      {super.key,
      this.hintText = '',
      this.controller,
      this.secondController,
      this.hintColor,
      this.focusNode,
      this.borderWidth = 1,
      this.borderColor,
      this.borderRadius,
      this.nextFocus,
      this.fontsize,
      this.fillColor,
      this.height,
      this.minHeight,
      this.maxHeight,
      // this.color,
      // required this.labelText,
      this.isEnabled = true,
      this.isEmail = false,
      this.readOnly,
      this.isVisible,
      this.sufficIcon,
      this.inputType = TextInputType.text,
      this.inputAction = TextInputAction.next,
      this.maxLines = 1,
      this.errorMaxLines = 1,
      this.onSubmit,
      this.onTap,
      this.onChanged,
      this.isIcon = false,
      this.isNumber = false,
      this.prefixIcon,
      this.margin,
      this.capitalization = TextCapitalization.none,
      this.isPassword = false,
      this.isAge = false,
      this.isMobile = false,
      this.divider = false,
      this.validationMessage = '',
      this.onFieldSubmittedTap = false,
      this.onFieldSubmitted,
      this.hintStyle,
      this.textAlign,
      this.prefixIconStyle,
      this.inputStyle,
      this.errorStyle,
      this.focusedBorder,
      this.labelText,
      this.maxLength});

  @override
  CustomTextFieldSearchState createState() => CustomTextFieldSearchState();
}

class CustomTextFieldSearchState extends State<TextFieldSearchWidget> {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: widget.margin ?? EdgeInsets.zero,
      constraints: BoxConstraints(
          minHeight: widget.minHeight ?? 45, maxHeight: widget.maxHeight ?? 80),
      child: TextFormField(
          readOnly: widget.readOnly ?? false,
          onChanged: widget.onChanged,
          textAlign: widget.textAlign ?? TextAlign.start,
          autofocus: false,
          obscureText: widget.isVisible ?? false,
          cursorColor: CustomColors.greyLight,
          minLines: widget.maxLines,
          enabled: true,
          textInputAction: widget.inputAction,
          maxLines: widget.maxLines,
          maxLength: widget.maxLength,
          controller: widget.controller,
          focusNode: widget.focusNode,
          keyboardType:
              widget.isNumber ? TextInputType.number : TextInputType.text,
          onEditingComplete: () {
            // FocusScope.of(context).unfocus();
            // _fPassword.requestFocus();
          },
          onFieldSubmitted: widget.onFieldSubmitted ??
              (Platform.isIOS
                  ? (s) {
                      FocusManager.instance.primaryFocus?.unfocus();
                    }
                  : widget.onFieldSubmittedTap!
                      ? (s) {
                          FocusManager.instance.primaryFocus?.unfocus();
                        }
                      : null),
          onTap: widget.onTap,
          validator: (value) {
            if (value!.isEmpty) {
              return '* Required';
            }
            if (value.isEmpty) {
              return '';
            } else {
              const emailPattern =
                  r"(?:[a-z0-9!#$%&'*+/=?^_`{|}~-]+(?:\.[a-z0-9!#$%&'"
                  r'*+/=?^_`{|}~-]+)*|"(?:[\x01-\x08\x0b\x0c\x0e-\x1f\x21\x23-\x5b\x5d-'
                  r'\x7f]|\\[\x01-\x09\x0b\x0c\x0e-\x7f])*")@(?:(?:[a-z0-9](?:[a-z0-9-]*'
                  r'[a-z0-9])?\.)+[a-z0-9](?:[a-z0-9-]*[a-z0-9])?|\[(?:(?:(2(5[0-5]|[0-4]'
                  r'[0-9])|1[0-9][0-9]|[1-9]?[0-9]))\.){3}(?:(2(5[0-5]|[0-4][0-9])|1[0-9]'
                  r'[0-9]|[1-9]?[0-9])|[a-z0-9-]*[a-z0-9]:(?:[\x01-\x08\x0b\x0c\x0e-\x1f\'
                  r'x21-\x5a\x53-\x7f]|\\[\x01-\x09\x0b\x0c\x0e-\x7f])+)\])';

              const passwordPattern =
                  r'^(?=.*?[A-Z])(?=.*?[a-z])(?=.*?[0-9])(?=.*?[!@#\$&*~]).{8,}$';

              String mobilePattern = r'(^(?:[+0]9)?[0-9]{10,12}$)';
              RegExp regexMobile = RegExp(mobilePattern);

              final regexEmail = RegExp(emailPattern);
              final regexPassword = RegExp(passwordPattern);
              if (widget.isEmail && value.isNotEmpty) {
                if (widget.isEmail &&
                    value.isNotEmpty &&
                    !regexEmail.hasMatch(value)) {
                  return widget.validationMessage;
                } else {
                  return null;
                }
              } else if (widget.isPassword && value.isNotEmpty) {
                if (widget.isPassword && value.isNotEmpty && value.length < 8) {
                  return 'Password Must be more than 8 characters';
                } else if (widget.isPassword &&
                    value.isNotEmpty &&
                    !regexPassword.hasMatch(value)) {
                  return widget.validationMessage;
                } else if (widget.isPassword &&
                    value.isNotEmpty &&
                    widget.controller?.text != widget.secondController?.text) {
                  return 'Passwords do not match';
                } else {
                  return null;
                }
              } else if (widget.isAge && value.isNotEmpty) {
                DateTime currentDate = DateTime.now();
                List<String> dateComponents =
                    widget.controller!.text.split('/');
                String formattedDateString =
                    "${dateComponents[2]}-${dateComponents[1]}-${dateComponents[0]}";
                Duration age =
                    currentDate.difference(DateTime.parse(formattedDateString));
                int years = age.inDays ~/ 365;
                int months = (age.inDays % 365) ~/ 30;
                int days = ((age.inDays % 365) % 30);
                log('$years years, $months months, and $days days');
                if (widget.isAge && value.isNotEmpty && years < 18) {
                  return widget.validationMessage;
                } else {
                  return null;
                }
              } else if (widget.isMobile && value.isNotEmpty) {
                if (widget.isMobile &&
                    value.isNotEmpty &&
                    !regexMobile.hasMatch(value)) {
                  return 'Please enter valid mobile number';
                } else if (widget.isMobile &&
                    value.isNotEmpty &&
                    value.length < 10) {
                  return 'Password Must be more than 8 characters';
                } else {
                  return null;
                }
              } else {
                null;
              }
            }
            return null;
          },
          autovalidateMode: AutovalidateMode.disabled,
          decoration: InputDecoration(
              filled: true,
              counterText: '',
              fillColor: widget.fillColor ?? CustomColors.transparentColor,
              suffixIcon: widget.sufficIcon,
              prefixIcon: widget.prefixIcon,
              hintText: widget.hintText,
              labelText: widget.labelText,
              errorMaxLines: widget.errorMaxLines,
              hintStyle: widget.hintStyle ??
                  CustomTextStyle.robotoMediumTextStyle(fontSize: 14).copyWith(
                      color: widget.hintColor ?? CustomColors.labelColor,
                      fontSize: widget.fontsize ?? 16,
                      fontWeight: FontWeight.w500),
              labelStyle: widget.hintStyle ??
                  CustomTextStyle.robotoSemiBoldTextStyle(fontSize: 16).copyWith(
                      color: widget.hintColor ?? CustomColors.labelColor,
                      fontSize: widget.fontsize ?? 15,
                      fontWeight: FontWeight.w500),
              prefixStyle: widget.prefixIconStyle ??
                  CustomTextStyle.robotoSemiBoldTextStyle(fontSize: 16).copyWith(
                      color: widget.hintColor ?? CustomColors.blackColor,
                      fontSize: widget.fontsize ?? 15,
                      fontWeight: FontWeight.w500),
              errorStyle: widget.errorStyle ??
                  CustomTextStyle.robotoMediumTextStyle(fontSize: 15)
                      .copyWith(color: CustomColors.errorRedColor),
              contentPadding: EdgeInsetsDirectional.only(
                  start: widget.isIcon ? 10 : 10,
                  end: 5,
                  top: 00.0,
                  bottom: 00),
              border: OutlineInputBorder(
                  borderSide:
                      BorderSide(color: widget.borderColor ?? CustomColors.whiteLightColor),
                  borderRadius: widget.borderRadius ?? const BorderRadius.all(Radius.circular(10))),
              focusedBorder: OutlineInputBorder(borderSide: BorderSide(width: widget.borderWidth ?? 1, color: widget.focusedBorder ?? CustomColors.primaryColor), borderRadius: widget.borderRadius ?? const BorderRadius.all(Radius.circular(10))),
              focusedErrorBorder: OutlineInputBorder(borderSide: BorderSide(width: widget.borderWidth ?? 1, color: widget.focusedBorder ?? CustomColors.primaryColor), borderRadius: widget.borderRadius ?? const BorderRadius.all(Radius.circular(10))),
              enabledBorder: OutlineInputBorder(borderSide: BorderSide(width: widget.borderWidth ?? 1, color: widget.borderColor ?? CustomColors.whiteLightColor), borderRadius: widget.borderRadius ?? const BorderRadius.all(Radius.circular(10))),
              errorBorder: OutlineInputBorder(borderSide: BorderSide(color: CustomColors.errorRedColor, width: widget.borderWidth ?? 1, style: BorderStyle.solid), borderRadius: widget.borderRadius ?? const BorderRadius.all(Radius.circular(10)))),
          style: widget.inputStyle ?? CustomTextStyle.robotoMediumTextStyle(fontSize: 16).copyWith(color: CustomColors.blackColor)),
    );
  }
}

// ignore: must_be_immutable
class CustomTextField extends StatelessWidget {
  TextEditingController? controller;
  bool? obscureText;
  String? hintText;
  double? textfieldWidth;
  String? lebleText;
  Color? fillColor;
  Color? txtColor;
  Color? borderColor;
  int? maxLine;
  int? maxLength;
  TextInputAction? textInputAction;
  List<TextInputFormatter>? textInputFormatter;
  TextInputType? textInputType;
  String? errorText;
  Widget? suffixIcon;
  double? borderRadius;
  Widget? prefixIcon;
  bool? readOnly;
  EdgeInsets? contentPadding;
  Function(String value)? onChanged;
  TextAlign? textAlign;
  TextStyle? txtStyle;
  String? prefixText;
  String? suffixText;
  final FocusNode? focusNode;
  void Function(String)? onFieldSubmitted;
  bool onFieldSubmittedTap = false;

  Function()? onTap;

  TextCapitalization? textCapitalization;

  String? Function(String? value)? validator;

  EdgeInsets? suffixIconPadding;

  CustomTextField(
      {super.key,
      this.textfieldWidth,
      this.lebleText,
      this.suffixIconPadding,
      this.controller,
      this.obscureText,
      this.hintText,
      this.textInputAction,
      this.textInputType,
      this.textInputFormatter,
      this.suffixIcon,
      this.prefixIcon,
      this.errorText,
      this.borderRadius,
      this.fillColor,
      this.txtColor,
      this.onChanged,
      this.maxLine,
      this.borderColor,
      this.maxLength,
      this.contentPadding,
      this.readOnly,
      this.txtStyle,
      this.textAlign,
      this.prefixText,
      this.suffixText,
      this.onTap,
      this.textCapitalization,
      this.validator,
      this.focusNode,
      this.onFieldSubmitted,
      this.onFieldSubmittedTap = false});
  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText ?? false,
      obscuringCharacter: "⁕",
      onChanged: onChanged,
      textInputAction: textInputAction,
      keyboardType: textInputType,
      textCapitalization: textCapitalization ?? TextCapitalization.none,
      maxLines: maxLine ?? 1,
      textAlign: textAlign ?? TextAlign.start,
      maxLength: maxLength,
      readOnly: readOnly ?? false,
      onTap: onTap,
      autocorrect: false,
      inputFormatters: textInputFormatter,
      validator: validator,
      focusNode: focusNode,
      // style: txtStyle ??
      //     robotoRegularTextStyle.copyWith(
      //         color: txtColor ??const Color(0xff474747), fontSize: 16.h),
      onFieldSubmitted: onFieldSubmitted ??
          (Platform.isIOS
              ? (s) {
                  FocusManager.instance.primaryFocus?.unfocus();
                }
              : onFieldSubmittedTap
                  ? (s) {
                      FocusManager.instance.primaryFocus?.unfocus();
                    }
                  : null),
      decoration: InputDecoration(
        contentPadding: contentPadding ??
            EdgeInsets.only(bottom: 20.h, left: 13.h, right: 13.h),
        isDense: true,
        border: OutlineInputBorder(
            borderSide: BorderSide(color: borderColor ?? Colors.transparent)),
        hintText: hintText,
        errorText: errorText,
        counterStyle: const TextStyle(fontSize: 0.0),
        suffixIconConstraints: const BoxConstraints(maxHeight: 30),
        prefixIconConstraints: const BoxConstraints(maxHeight: 50),
        prefixText: prefixText,
        suffixText: suffixText,
        // hintStyle: robotoRegularTextStyle.copyWith(color: const Color(0xff474747), fontSize: 13.h),
        labelText: lebleText,
        labelStyle: TextStyle(
            color: txtColor ?? const Color(0xff1A0B0B), fontSize: 13.h),
        filled: true,
        suffixIcon: Padding(
          padding: suffixIconPadding ?? const EdgeInsets.all(10.0),
          child: suffixIcon,
        ),
        // prefixStyle: openMediumTextStyle().copyWith(color: const Color(0xff6E6969), fontSize: 15.h,),
        prefixIcon: prefixIcon,
        errorMaxLines: 3,
        fillColor: fillColor ?? Colors.white,
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(
              color: borderColor ?? CustomColors.whiteColor, width: 1.0),
          borderRadius: BorderRadius.circular(borderRadius ?? 33.0),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(
              color: borderColor ?? CustomColors.whiteColor, width: 1.0),
          borderRadius: BorderRadius.circular(borderRadius ?? 33.0),
        ),
        errorBorder: OutlineInputBorder(
          // borderSide: BorderSide.none,
          borderSide:
              const BorderSide(color: CustomColors.errorRedColor, width: 1.0),
          borderRadius: BorderRadius.circular(borderRadius ?? 33.0),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderSide: BorderSide(color: borderColor ?? Colors.red, width: 1.0),
          // borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(borderRadius ?? 33.0),
        ),
      ),
    );
  }
}
