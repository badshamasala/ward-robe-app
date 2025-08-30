import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import '../utils/custom_colors.dart';

final box = GetStorage();

showCustomDialog(
  context, {
  required String title,
  List<Widget> children = const [],
  double height = 200,
  padding = const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
  bool isCenter = true,
  bool isTitleCenter = true,
  cancelOrder = false,
  TextStyle? titleStyle,
}) async {
  await showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        backgroundColor: CustomColors.whiteColor,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(24))),
        insetPadding: const EdgeInsets.symmetric(horizontal: 14),
        child: SingleChildScrollView(
          child: Stack(
            clipBehavior: Clip.none,
            alignment: AlignmentDirectional.center,
            children: [
              Container(
                // color: Colors.cyanAccent,
                margin:
                    EdgeInsetsDirectional.only(top: cancelOrder ? 30.h : 10.h),
                child: Padding(
                  padding: padding,
                  child: Column(
                    crossAxisAlignment: isCenter
                        ? CrossAxisAlignment.center
                        : CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: children,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
