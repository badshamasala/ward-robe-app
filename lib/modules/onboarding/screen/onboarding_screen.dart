import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../utils/custom_colors.dart';
import '../../../routes/route_name.dart';
import '../../../utils/images_path.dart';
import '../../../utils/text_style.dart';
import '../controller/onboarding_controller.dart';
import '../widget/onboarding_widget.dart';

class OnBoardingScreen extends StatefulWidget {
  const OnBoardingScreen({super.key});

  @override
  State<OnBoardingScreen> createState() => _OnBoardingScreenState();
}

class _OnBoardingScreenState extends State<OnBoardingScreen> {
  final controller = Get.put(OnBoardingController());

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        // backgroundColor: CustomColors.appBarBG,
        body: Container(
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height,
            decoration: const BoxDecoration(
              image: DecorationImage(
                  image: AssetImage(ImagesPath.onBoarding2), fit: BoxFit.cover),
            ),
            child: Stack(
              children: [
                // Image.asset(ImagesPath.onBoarding2, height: MediaQuery.of(context).size.height, width: MediaQuery.of(context).size.width)
                Column(
                  children: [
                    Flexible(
                      child: PageView.builder(
                        controller: controller.pageController.value,
                        itemCount: 3,
                        onPageChanged: (index) async {
                          await controller.pageController.value.animateToPage(
                              index,
                              duration: const Duration(milliseconds: 200),
                              curve: Curves.easeInOut);
                          controller.currentPage.value = index;
                        },
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return const OnBoardingWidget1();
                          } else if (index == 1) {
                            return const OnBoardingWidget2();
                          } else {
                            return const OnBoardingWidget3();
                          }
                          // return const OnBoardingWidget();
                        },
                      ),
                    ),
                  ],
                ),
                Positioned(
                    bottom: 20,
                    left: 0,
                    child: Obx(() => Container(
                        padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: 20, vertical: 20),
                        width: MediaQuery.of(context).size.width,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: List.generate(3, (index1) {
                                bool isFirstContainer =
                                    index1 == controller.currentPage.value;
                                Color containerColor = isFirstContainer
                                    ? index1 != 0
                                        ? CustomColors.whiteColor
                                        : CustomColors.whiteColor
                                    : CustomColors.whiteColor;
                                double containerWidth =
                                    isFirstContainer ? 25 : 7;
                                double containerHeight =
                                    isFirstContainer ? 7 : 7;
                                return Container(
                                  width: containerWidth,
                                  height: containerHeight,
                                  margin: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: containerColor,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                );
                              }),
                            ),
                            Obx(() => Visibility(
                                visible: controller.currentPage.value == 2,
                                child: InkWell(
                                    onTap: () {
                                      Get.offAllNamed(RouteName.loginScreen);
                                    },
                                    child: Row(
                                      children: [
                                        Text("Get Started",
                                            style: CustomTextStyle
                                                    .robotoRegularTextStyle(
                                                        fontSize: 16)
                                                .copyWith(
                                                    fontSize: 16,
                                                    color: CustomColors
                                                        .whiteColor)),
                                        Container(
                                          padding: const EdgeInsets.all(8),
                                          margin:
                                              const EdgeInsets.only(left: 10),
                                          decoration: BoxDecoration(
                                              color: CustomColors.whiteColor,
                                              borderRadius:
                                                  BorderRadius.circular(100)),
                                          child: const Icon(
                                            Icons.arrow_forward_ios_outlined,
                                            size: 20,
                                          ),
                                        )
                                      ],
                                    ))))
                          ],
                        ))))
              ],
            )));
  }
}
