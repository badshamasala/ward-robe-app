import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/custom_colors.dart';
import '../../../utils/text_style.dart';
import '../controller/onboarding_controller.dart';

final controller = Get.find<OnBoardingController>();

class OnBoardingWidget extends StatelessWidget {
  const OnBoardingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() => Stack(
      children: [
        Image.asset(
          controller.lottieFiles[controller.currentPage.value],
          fit: BoxFit.fill,
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height,
        ),
        Positioned(
            left: 20,
            top: 50,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('GET\nREADY\nTO\nSLAY\nIN\nSTYLE',
                    style: CustomTextStyle.robotoRegularTextStyle(
                        fontSize: 25, textColor: CustomColors.whiteColor)
                        .copyWith(fontWeight: FontWeight.w400)),
                // Row(
                //   mainAxisAlignment: MainAxisAlignment.center,
                //   children: List.generate(3, (index1) {
                //     bool isFirstContainer =
                //         index1 == controller.currentPage.value;
                //     Color containerColor = isFirstContainer
                //         ? index1 != 0
                //         ? CustomColors.whiteColor
                //         : CustomColors.whiteColor
                //         : CustomColors.whiteColor;
                //     double containerWidth = isFirstContainer ? 25 : 7;
                //     double containerHeight = isFirstContainer ? 7 : 7;
                //     return Container(
                //       width: containerWidth,
                //       height: containerHeight,
                //       margin: const EdgeInsets.all(4),
                //       decoration: BoxDecoration(
                //         color: containerColor,
                //         borderRadius: BorderRadius.circular(20),
                //       ),
                //     );
                //   }),
                // )
              ],
            ))
        // controller.lottieFiles[controller.currentPage.value],
        // Image.asset(
        //   controller.lottieFiles[controller.currentPage.value],
        //   fit: BoxFit.fill,
        //   width: MediaQuery.of(context).size.width + 10,
        //   height: MediaQuery.of(context).size.height * 0.69,
        // ),
        // Positioned(
        //     bottom: 0,
        //     left: 0,
        //     right: 0,
        //     child: Container(
        //       alignment: Alignment.center,
        //         width: MediaQuery.of(context).size.width,
        //         height: MediaQuery.of(context).size.height * 0.35,
        //         padding: EdgeInsets.symmetric(horizontal: 10.sp),
        //         decoration: const BoxDecoration(
        //             color: CustomColors.bottomBGColor,
        //             borderRadius: BorderRadius.only(
        //                 topLeft: Radius.circular(32),
        //                 topRight: Radius.circular(32))),
        //         child: Column(
        //           mainAxisAlignment: MainAxisAlignment.center,
        //           crossAxisAlignment: CrossAxisAlignment.center,
        //           children: [
        //             SizedBox(
        //               height: mediaQueryHeight(context, 0.1),
        //             ),
        //             Text(
        //               'Lorem Ipsum is simply dummy',
        //               textAlign: TextAlign.center,
        //               style: CustomTextStyle.interSemiBoldTextStyle(
        //                   fontSize: 20, textColor: CustomColors.whiteColor),
        //             ),
        //             SizedBox(
        //               height: mediaQueryHeight(context, 0.03),
        //             ),
        //             Text(
        //               "Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry's standard dummy text ever since the",
        //               textAlign: TextAlign.center,
        //               style: CustomTextStyle.interSemiBoldTextStyle(
        //                   fontSize: 14,
        //                   textColor: CustomColors.whiteLightColor),
        //             ).paddingSymmetric(horizontal: 10),
        //             const Spacer(),
        //             Padding(
        //                 padding: const EdgeInsets.all(16),
        //                 child: Row(
        //                     mainAxisAlignment:
        //                         MainAxisAlignment.spaceBetween,
        //                     children: [
        //                       Row(
        //                           mainAxisAlignment: MainAxisAlignment.end,
        //                           children: [
        //                             controller.currentPage.value != 2
        //                                 ? InkWell(
        //                                     onTap: () {
        //                                       // Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context)=> const SignInScreen()));
        //                                     },
        //                                     child: Text(
        //                                       'Skip  ',
        //                                       style: CustomTextStyle
        //                                           .interMediumTextStyle(
        //                                               fontSize: 18,
        //                                               textColor:
        //                                                   CustomColors
        //                                                       .whiteColor),
        //                                     ))
        //                                 : const SizedBox.shrink()
        //                           ]),
        //                       const SizedBox(
        //                         height: 32,
        //                       ),
        //                       CustomButton(
        //                           gradient: const LinearGradient(colors: [
        //                             CustomColors.primaryColor,
        //                             CustomColors.primaryColor,
        //                             CustomColors.primaryColor,
        //                           ]),
        //                           radius: 28.0,
        //                           onPressed: () {
        //                             if (controller.currentPage.value != 2) {
        //                               controller.currentPage.value += 1;
        //                               controller.pageController.value.animateToPage(controller.currentPage.value,
        //                                   duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
        //
        //                               // controller.pageController.call()
        //                             } else {
        //                               // Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context)=> const SignInScreen()));
        //                             }
        //                           },
        //                           width: 18.w,
        //                           height: 18.w,
        //                           child: Center(
        //                               child: Icon(
        //                             Icons.arrow_forward,
        //                             size: 9.w,
        //                             color: CustomColors.whiteColor,
        //                           )))
        //                     ]))
        //           ],
        //         ).paddingSymmetric())),
      ],
    ));
  }
}
class OnBoardingWidget1 extends StatelessWidget {
  const OnBoardingWidget1({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Image.asset(
          controller.lottieFiles[0],
          fit: BoxFit.fill,
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height,
        ),
        Positioned(
            left: 20,
            top: 50,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('GET\nREADY\nTO\nSLAY\nIN\nSTYLE',
                    style: CustomTextStyle.robotoRegularTextStyle(
                        fontSize: 25, textColor: CustomColors.whiteColor)
                        .copyWith(fontWeight: FontWeight.w400)),
                // Row(
                //   mainAxisAlignment: MainAxisAlignment.center,
                //   children: List.generate(3, (index1) {
                //     bool isFirstContainer =
                //         index1 == controller.currentPage.value;
                //     Color containerColor = isFirstContainer
                //         ? index1 != 0
                //         ? CustomColors.whiteColor
                //         : CustomColors.whiteColor
                //         : CustomColors.whiteColor;
                //     double containerWidth = isFirstContainer ? 25 : 7;
                //     double containerHeight = isFirstContainer ? 7 : 7;
                //     return Container(
                //       width: containerWidth,
                //       height: containerHeight,
                //       margin: const EdgeInsets.all(4),
                //       decoration: BoxDecoration(
                //         color: containerColor,
                //         borderRadius: BorderRadius.circular(20),
                //       ),
                //     );
                //   }),
                // )
              ],
            ))
      ],
    );
  }
}
class OnBoardingWidget2 extends StatelessWidget {
  const OnBoardingWidget2({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Image.asset(
          controller.lottieFiles[1],
          fit: BoxFit.fill,
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height,
        ),
        Positioned(
            left: 20,
            top: 50,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('GET\nREADY\nTO\nSLAY\nIN\nSTYLE',
                    style: CustomTextStyle.robotoRegularTextStyle(
                        fontSize: 25, textColor: CustomColors.whiteColor)
                        .copyWith(fontWeight: FontWeight.w400))
              ],
            ))
      ],
    );
  }
}
class OnBoardingWidget3 extends StatelessWidget {
  const OnBoardingWidget3({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Image.asset(
          controller.lottieFiles[2],
          fit: BoxFit.fill,
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height,
        ),
        Positioned(
            left: 20,
            top: 50,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('GET\nREADY\nTO\nSLAY\nIN\nSTYLE',
                    style: CustomTextStyle.robotoRegularTextStyle(
                        fontSize: 25, textColor: CustomColors.whiteColor)
                        .copyWith(fontWeight: FontWeight.w400))
              ],
            ))
      ],
    );
  }
}
