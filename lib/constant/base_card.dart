import 'package:flutter/material.dart';

import '../utils/custom_colors.dart';

Widget baseCard(
    {VoidCallback? onTap,
    Widget child = const SizedBox(),
    double borderRadius = 20,
    Color? color,
    Color? firstColor,
    Color? secondColor,
    Color? firstColor1,
    Color? secondColor1,
    Color? borderColor,
    double? height,
    double? width,
    double firstContainerLeftPadding = 5.0,
    double firstContainerRightPadding = 5.0,
    double firstContainerTopPadding = 5.0,
    double firstContainerBottomPadding = 5.0,
    bool transparent = false,
    Gradient? gradient,
    Gradient? gradientSecond,
    double? borderWidth,
    topPadding,
    rightPadding,
    bottomPadding,
    leftPadding}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      padding: EdgeInsets.only(
          left: firstContainerLeftPadding,
          right: firstContainerRightPadding,
          top: firstContainerTopPadding,
          bottom: firstContainerBottomPadding),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          gradient: gradient ??
              LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    firstColor ?? CustomColors.orangeColor,
                    secondColor ?? CustomColors.primaryColor
                  ])),
      child: Container(
        clipBehavior: Clip.none,
        width: width,
        height: height,
        padding: EdgeInsets.only(
            top: topPadding ?? 0,
            right: rightPadding ?? 0,
            bottom: bottomPadding ?? 0,
            left: leftPadding ?? 0),
        decoration: BoxDecoration(
          border: Border.all(
            color: borderColor ?? Colors.transparent,
            width: borderWidth ?? 3,
          ),
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        child: child,
      ),
    ),
  );
}
