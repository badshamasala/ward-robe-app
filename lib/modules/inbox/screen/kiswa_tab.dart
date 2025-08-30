import 'package:defalcor/utils/custom_snackbar.dart';
import 'package:defalcor/utils/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../utils/custom_colors.dart';

class KiswaTabScreen extends StatefulWidget {
  const KiswaTabScreen({super.key});

  @override
  State<KiswaTabScreen> createState() => _ChatTabScreenState();
}

class _ChatTabScreenState extends State<KiswaTabScreen> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(20.sp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 20.h,
          ),
          Text(
            'Give Your Clothes a Second Life with Kiswa',
            style: CustomTextStyle.robotoSemiBoldTextStyle(
                    fontSize: 15, textColor: CustomColors.blackColor)
                .copyWith(fontWeight: FontWeight.w400),
          ),
          SizedBox(
            height: 10.h,
          ),
          Text(
            'Join the movement to protect the planet and support those in need. Kiswa makes it easy to donate your unwanted clothes through the link — just tap, schedule, and give.',
            style: CustomTextStyle.robotoLightTextStyle(
                    fontSize: 13, textColor: CustomColors.blackColor)
                .copyWith(fontWeight: FontWeight.w400),
          ),
          SizedBox(
            height: 10.h,
          ),
          Text(
            'Kiswa specialize in clothing recycling to reduce textile waste and its harmful impact on the environment. Your donations not only help keep our planet clean but also support local charities through the funds generated from recycled items.',
            style: CustomTextStyle.robotoLightTextStyle(
                    fontSize: 13, textColor: CustomColors.blackColor)
                .copyWith(fontWeight: FontWeight.w400),
          ),
          SizedBox(
            height: 20.h,
          ),
          Text(
            'Got clothes you no longer wear?',
            style: CustomTextStyle.robotoSemiBoldTextStyle(
                    fontSize: 15, textColor: CustomColors.blackColor)
                .copyWith(fontWeight: FontWeight.w400),
          ),
          SizedBox(
            height: 10.h,
          ),
          Text(
            'Visit Kiswa website through the Link below and donate today — your wardrobe can make a world of difference',
            style: CustomTextStyle.robotoLightTextStyle(
                    fontSize: 13, textColor: CustomColors.blackColor)
                .copyWith(fontWeight: FontWeight.w400),
          ),
          SizedBox(
            height: 10.h,
          ),
          Align(
            alignment: Alignment.center,
            child: GestureDetector(
                onTap: () {
                  try {
                    launchUrl(Uri.parse(
                        "https://kiswame.com/ar-sa?utm_source=partner&utm_medium=defalcor&utm_campaign=adha_campaign"));
                  } catch (e) {
                    CustomSnackbars.showInfoSnackbar("Error in Url");
                  }
                },
                child: Text('Kiswa',
                    style: CustomTextStyle.robotoMediumTextStyle(fontSize: 16)
                        .copyWith(
                            decoration: TextDecoration.underline,
                            color: Colors.blue))),
          ),
        ],
      ),
    );
  }
}
