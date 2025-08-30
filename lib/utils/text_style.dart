import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomTextStyle {
  static TextStyle robotoBoldTextStyle(
      {Color? textColor, required double fontSize}) {
    return TextStyle(
        fontFamily: 'RobotoBold',
        color: textColor,
        fontSize: fontSize.sp); //Weight : 700
  }

  static TextStyle robotoMediumTextStyle(
      {Color? textColor, required double fontSize}) {
    return TextStyle(
        fontFamily: 'RobotoMedium',
        color: textColor,
        fontSize: fontSize.sp); //Weight : 500
  }

  static TextStyle robotoRegularTextStyle(
      {Color? textColor, required double fontSize}) {
    return TextStyle(
        fontFamily: 'RobotoRegular',
        color: textColor,
        fontSize: fontSize.sp); //Weight : 400
  }

  static TextStyle robotoSemiBoldTextStyle(
      {Color? textColor, required double fontSize}) {
    return TextStyle(
        fontFamily: 'RobotoSemiBold',
        color: textColor,
        fontSize: fontSize.sp); ////Weight : 600
  }

  static TextStyle robotoLightTextStyle(
      {Color? textColor, required double fontSize}) {
    return TextStyle(
        fontFamily: 'RobotoLight',
        color: textColor,
        fontSize: fontSize.sp); //Weight : 300
  }

  static TextStyle nicoMojiTextStyle(
      {Color? textColor, required double fontSize}) {
    return TextStyle(
        fontFamily: 'NicoMoji',
        color: textColor,
        fontSize: fontSize.sp); //Weight : 300
  }
}
