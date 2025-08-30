import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import '../../../utils/custom_colors.dart';
import '../../../utils/text_style.dart';

Widget titleWidget({String? titleName, double fontSize = 20}) {
  return Row(
    children: [
      Text('$titleName',
          style: CustomTextStyle.robotoMediumTextStyle(
                  fontSize: fontSize, textColor: CustomColors.blackColor)
              .copyWith(fontWeight: FontWeight.w500)),
    ],
  );
}

Widget titleBtnWidget(
    {String? titleName, icon, onTap, onPressed, bool viewAll = false}) {
  return Row(
    children: [
      Expanded(
          child: Row(
        children: [
          ConstrainedBox(
              constraints: BoxConstraints(
                  minWidth: 0,
                  maxWidth: MediaQuery.of(Get.context!).size.width - 140),
              child: Text('$titleName'.capitalize!,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: CustomTextStyle.robotoMediumTextStyle(
                          fontSize: 20, textColor: CustomColors.blackColor)
                      .copyWith(fontWeight: FontWeight.w500))),
          const SizedBox(width: 7),
          icon != '' && icon != null
              ? InkWell(onTap: onTap, child: SvgPicture.asset(icon))
              : const SizedBox.shrink(),
        ],
      )),
      Visibility(
          visible: viewAll,
          child: Container(
            height: 30,
            margin: const EdgeInsets.symmetric(vertical: 0),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
                color: CustomColors.transparentColor),
            child: TextButton(
              onPressed: onPressed,
              child: Text('View All',
                  style: CustomTextStyle.robotoMediumTextStyle(
                          fontSize: 14, textColor: CustomColors.blackColor)
                      .copyWith(fontWeight: FontWeight.w400)),
            ),
          ))
    ],
    // mainAxisAlignment: MainAxisAlignment.spaceBetween,
    // children: [
    //   Expanded(child: Row(
    //     children: [

    //     ],
    //   )),

    // ],
  );
}

Widget cardViewWidget(
    {required String image,
    title,
    subTitle,
    onTap,
    double fontSize = 16,
    double? height,
    double? width}) {
  return Expanded(
      child: InkWell(
    onTap: onTap,
    child: Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      decoration: BoxDecoration(
        color: CustomColors.containerColorColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SvgPicture.asset(
            image,
            height: height?.sp,
            width: width?.sp,
          ),
          const SizedBox(height: 10),
          Text('$title',
              textAlign: TextAlign.center,
              style: CustomTextStyle.robotoMediumTextStyle(
                      fontSize: fontSize, textColor: CustomColors.blackColor)
                  .copyWith(fontWeight: FontWeight.w400)),
          subTitle != '' && subTitle != null
              ? const SizedBox(height: 5)
              : const SizedBox.shrink(),
          subTitle != '' && subTitle != null
              ? Text('$subTitle',
                  textAlign: TextAlign.center,
                  style: CustomTextStyle.robotoRegularTextStyle(
                          fontSize: 14, textColor: CustomColors.darkWhiteColor)
                      .copyWith(fontWeight: FontWeight.w400))
              : const SizedBox.shrink(),
        ],
      ),
    ),
  ));
}
