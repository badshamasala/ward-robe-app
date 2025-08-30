import 'package:defalcor/modules/upload_post/screen/wardrode_list_screen.dart';
import 'package:defalcor/utils/images_path.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../constant/base_card.dart';
import '../../../constant/custom_appbar.dart';
import '../../../constant/custom_button.dart';
import '../../../constant/custom_dialog.dart';
import '../../../routes/route_name.dart';
import '../../../utils/custom_colors.dart';
import '../../../utils/text_style.dart';
import '../controller/upload_post_controller.dart';
import '../widget/comman_method.dart';

class UploadPostScreen extends StatefulWidget {
  const UploadPostScreen({super.key});

  @override
  State<UploadPostScreen> createState() => _UploadPostScreenState();
}

class _UploadPostScreenState extends State<UploadPostScreen> {
  final controller = Get.find<UploadPostController>();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Upload Post',
        leadingIcon: '',
        isBackBtnVisible: false,
        isProfilePic: false,
        isBackBtnOnPressed: () {},
        trailingOnPressed: () {},
        onPressed: () {},
      ),
      body: SingleChildScrollView(
          child: Column(
        children: [
          const SizedBox(height: 20),
          titleWidget(titleName: 'Clothes'),
          const SizedBox(height: 10),
          Row(children: [
            cardViewWidget(
                image: ImagesPath.femaleClothIC,
                title: 'Add clothes',
                onTap: () {
                  Get.toNamed(RouteName.addClothesScreen);
                }),
            const SizedBox(width: 20),
            cardViewWidget(
                image: ImagesPath.wardRopIC1,
                title: 'Wardrobe',
                onTap: () {
                  Get.toNamed(RouteName.wardRodeListScreen);
                }),
          ]),
          const SizedBox(height: 20),
          titleWidget(titleName: 'Outfit'),
          const SizedBox(height: 10),
          Row(children: [
            cardViewWidget(
                image: ImagesPath.createIdeaIC,
                title: 'Create Idea ',
                onTap: () {
                  showDialogMethod(context);
                }),
            const SizedBox(width: 20),
            cardViewWidget(
                image: ImagesPath.calenderIC,
                title: 'Schedule outfit',
                onTap: () {
                  Get.toNamed(RouteName.scheduleOutfit, arguments: null);
                }),
          ]),
          const SizedBox(height: 20),
          titleWidget(titleName: 'Post Items'),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                  child: Container(
                padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 8, vertical: 0),
                width: MediaQuery.of(context).size.width,
                child: baseCard(
                  borderWidth: 1,
                  firstContainerLeftPadding: 0,
                  firstContainerRightPadding: 0,
                  firstContainerTopPadding: 0,
                  firstContainerBottomPadding: 0,
                  color: CustomColors.containerColorColor,
                  leftPadding: 0.0,
                  topPadding: 0.0,
                  rightPadding: 0.0,
                  bottomPadding: 0.0,
                  borderRadius: 32,
                  gradient: const LinearGradient(colors: [
                    CustomColors.containerColorColor,
                    CustomColors.containerColorColor,
                    CustomColors.containerColorColor,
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
                        CustomColors.containerColorColor,
                        CustomColors.containerColorColor,
                        CustomColors.containerColorColor,
                      ]),
                      onPressed: () {
                        Get.back();
                        Get.toNamed(RouteName.sellItemScreen);
                      },
                      child: Center(
                          child: Text("Post Your Items",
                              style: CustomTextStyle.robotoMediumTextStyle(
                                      fontSize: 17)
                                  .copyWith(
                                      letterSpacing: 1,
                                      color: CustomColors.blackColor)
                                  .copyWith(fontWeight: FontWeight.w600)))),
                ),
              )),
            ],
          )
        ],
      ).marginOnly(left: 20, right: 20)),
    );
  }

  void showDialogMethod(BuildContext context) {
    showCustomDialog(
      Get.context,
      title: '',
      isCenter: true,
      children: [
        const SizedBox(height: 0),
        Text(
          'How do you want to create an outfit idea?',
          textAlign: TextAlign.center,
          style: CustomTextStyle.robotoRegularTextStyle(
                  fontSize: 20, textColor: CustomColors.blackColor)
              .copyWith(fontWeight: FontWeight.w600),
        ).marginSymmetric(horizontal: 10),
        const SizedBox(height: 15),
        Obx(() => IntrinsicHeight(
                child: Row(children: [
              Expanded(
                  child: InkWell(
                      onTap: () {
                        if (!controller.outfitIdeaSelect.value) {
                          controller.outfitIdeaSelect.value = true;
                        }
                      },
                      child: Stack(
                        children: [
                          Image.asset(ImagesPath.placeFreeIC),
                          Visibility(
                              visible: controller.outfitIdeaSelect.value,
                              child: Positioned(
                                  right: 0,
                                  top: 0,
                                  child:
                                      SvgPicture.asset(ImagesPath.selectIC))),
                        ],
                      ))),
              const VerticalDivider(
                color: CustomColors.containerBGColor,
                thickness: 2,
              ),
              Expanded(
                  child: InkWell(
                      onTap: () {
                        if (controller.outfitIdeaSelect.value) {
                          controller.outfitIdeaSelect.value = false;
                        }
                      },
                      child: Stack(
                        children: [
                          Image.asset(ImagesPath.selectByCategoryIC),
                          Visibility(
                              visible: !controller.outfitIdeaSelect.value,
                              child: Positioned(
                                  right: 0,
                                  top: 0,
                                  child:
                                      SvgPicture.asset(ImagesPath.selectIC))),
                        ],
                      )))
            ]))),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
                child: Text("Place free",
                    textAlign: TextAlign.center,
                    style: CustomTextStyle.robotoMediumTextStyle(fontSize: 16)
                        .copyWith(
                            letterSpacing: 1, color: CustomColors.blackColor))),
            Expanded(
                child: Text("Select by category",
                    textAlign: TextAlign.center,
                    style: CustomTextStyle.robotoMediumTextStyle(fontSize: 16)
                        .copyWith(
                            letterSpacing: 1, color: CustomColors.blackColor))),
          ],
        ),
        const SizedBox(height: 15),
        Row(
          children: [
            Expanded(
                child: Container(
              padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 8, vertical: 0),
              width: MediaQuery.of(context).size.width,
              child: baseCard(
                borderWidth: 1,
                firstContainerLeftPadding: 0,
                firstContainerRightPadding: 0,
                firstContainerTopPadding: 0,
                firstContainerBottomPadding: 0,
                color: CustomColors.blackColor,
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
                    onPressed: () {
                      Get.back();
                      if (controller.outfitIdeaSelect.value) {
                        Get.to(() => const WardrobeScreen());
                        // Get.toNamed(RouteName.wardRodeListScreen);
                      } else {
                        Get.toNamed(RouteName.placeCategoryScreen);
                      }
                    },
                    child: Center(
                        child: Text("Continue",
                            style: CustomTextStyle.robotoMediumTextStyle(
                                    fontSize: 16)
                                .copyWith(
                                    letterSpacing: 1,
                                    color: CustomColors.whiteColor)))),
              ),
            )),
          ],
        )
      ],
    );
  }
}
