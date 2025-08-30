import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/modules/profile/controller/profile_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../utils/custom_colors.dart';
import '../../../utils/text_style.dart';

class BottomSheetContent extends StatelessWidget {
  const BottomSheetContent({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const Text(
          'Become a stylist',
          style: TextStyle(fontSize: 24.0, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 20.h),
        GetBuilder<ProfileController>(builder: (controller) {
          return ElevatedButton(
              onPressed: () async {
                controller.becomeStylist();
              },
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 35.h),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30.sp)),
                backgroundColor: CustomColors.blackColor,
                foregroundColor: Colors.white,
              ),
              child: controller.isBecomingStylistLoading
                  ? loader()
                  : Text(
                      "Save",
                      style: CustomTextStyle.robotoMediumTextStyle(
                          fontSize: 16, textColor: Colors.white),
                    ));
        })
      ],
    ).paddingSymmetric(horizontal: 20.w, vertical: 30.h);
  }
}
