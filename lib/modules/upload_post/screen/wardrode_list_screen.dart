import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/models/user_clothing_model.dart';
import 'package:defalcor/modules/upload_post/screen/add_clothes_screen.dart';
import 'package:defalcor/modules/upload_post/screen/all_outfit_screen.dart';
import 'package:defalcor/modules/upload_post/screen/drag.dart';
import 'package:defalcor/utils/custom_colors.dart';
import 'package:defalcor/utils/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import '../../../constant/custom_appbar.dart';
import '../../../utils/text_style.dart';
import '../controller/upload_post_controller.dart';

class WardrobeScreen extends StatefulWidget {
  final bool isFromPostItem;
  final int? clientId;
  const WardrobeScreen({super.key, this.clientId, this.isFromPostItem = false});

  @override
  State<WardrobeScreen> createState() => WardrobeScreenState();
}

class WardrobeScreenState extends State<WardrobeScreen> {
  final controller = Get.find<UploadPostController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      controller.getUserClothing(widget.clientId);
      controller.length = 0;
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: CustomAppBar(
            title: 'Wardrobe',
            leadingIcon: '',
            isProfilePic: false,
            isBtnShow: true,
            isBackBtnOnPressed: () {
              Get.back();
            },
            trailingOnPressed: () {},
            onPressed: () async {
              if (widget.isFromPostItem) {
                if (controller.userClothing!.userClothingCategories!
                    .expand((category) => category!.userClothings!)
                    .any((clothing) => clothing!.isSelected == true)) {
                  UserClothingModalUserClothingCategoriesUserClothings?
                      clothing = controller
                          .userClothing!.userClothingCategories!
                          .expand((category) => category!.userClothings!)
                          .firstWhere(
                              (clothing) => clothing!.isSelected == true);
                  controller.wardrobeImageToPost = clothing?.clothingImage;
                  controller.update();
                  Get.back();
                  return;
                }
                CustomSnackbars.showInfoSnackbar(
                    "Please select atleast one item");

                return;
              }
              if (controller.isCreatingOutfit) {
                return;
              }
              if (controller.length.isGreaterThan(1)) {
                final selected = controller
                    .userClothing!.userClothingCategories!
                    .expand((cat) => cat!.userClothings!)
                    .where((c) => c!.isSelected == true)
                    .toList();

                final draggableItems = selected
                    .asMap()
                    .entries
                    .map((entry) => DraggableClothing(
                          clothing: entry.value!,
                          position: Offset(40.0 * entry.key, 40.0 * entry.key),
                        ))
                    .toList();

                Get.to(() => ClothingCanvasEditor(
                      clothings: draggableItems,
                      clientId: widget.clientId,
                      clothing: controller.userClothing!,
                    ));
              } else {
                Get.to(() => AllOutFitScreen(
                      clientId: widget.clientId,
                    ));
              }
            },
            btnChild: GetBuilder<UploadPostController>(builder: (controller) {
              return Container(
                  // width: 100,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  height: 40,
                  margin: EdgeInsets.zero,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      color: CustomColors.blackColor,
                      borderRadius: BorderRadius.circular(32)),
                  child: controller.isCreatingOutfit
                      ? loader(color: Colors.white)
                      : Text(
                          widget.isFromPostItem
                              ? "Confirm"
                              : controller.length.isGreaterThan(1)
                                  ? 'Save OutFit'
                                  : 'All OutFit',
                          style: CustomTextStyle.robotoMediumTextStyle(
                            fontSize: 13,
                          ).copyWith(
                              fontWeight: FontWeight.w400,
                              color: CustomColors.whiteColor),
                        ));
            })),
        body: GetBuilder<UploadPostController>(builder: (controller) {
          if (controller.isClothingLoading) {
            return Center(
              child: loader(color: Colors.black),
            );
          }
          if (controller.userClothing == null ||
              controller.userClothing!.userClothingCategories!.isEmpty ||
              controller.userClothing!.userClothingCategories!.every(
                  (element) => element?.userClothings?.isEmpty == true)) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Wardrobe is Empty!",
                      textAlign: TextAlign.center,
                      style:
                          CustomTextStyle.robotoSemiBoldTextStyle(fontSize: 15),
                    ),
                  ],
                ),
                SizedBox(
                  height: 10.h,
                ),
                ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white),
                    onPressed: () {
                      Get.to(() => AddClothesScreen(
                            clientId: widget.clientId,
                          ));
                    },
                    child: const Text("Add Clothes"))
              ],
            );
          }
          return ListView.separated(
            padding: EdgeInsets.symmetric(vertical: 15.h),
            shrinkWrap: true,
            itemCount:
                controller.userClothing?.userClothingCategories?.length ?? 0,
            itemBuilder: (context, index) {
              final item =
                  controller.userClothing?.userClothingCategories?[index];
              if (item!.userClothings!.isEmpty) {
                return const Offstage();
              }
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Select ${item.clothingCategoryName}",
                          style: CustomTextStyle.robotoSemiBoldTextStyle(
                              fontSize: 18))
                      .paddingOnly(left: 20.w),
                  SizedBox(
                    height: 100.h,
                    child: ListView.separated(
                      padding: EdgeInsets.symmetric(vertical: 5.h),
                      scrollDirection: Axis.horizontal,
                      shrinkWrap: true,
                      itemCount: item.userClothings?.length ?? 0,
                      itemBuilder: (context, i) {
                        final subItem = item.userClothings?[i];
                        return GestureDetector(
                          onTap: () async {
                            if (widget.isFromPostItem) {
                              subItem.isSelected!
                                  ? null
                                  : controller
                                      .userClothing!.userClothingCategories
                                      ?.forEach((e) {
                                      e?.userClothings?.forEach((f) {
                                        f?.isSelected = false;
                                      });
                                    });
                              subItem.isSelected = !subItem.isSelected!;
                              controller.update();
                              return;
                            }
                            subItem.isSelected!
                                ? null
                                : item.userClothings?.forEach((element) {
                                    element!.isSelected = false;
                                  });
                            subItem.isSelected = !subItem.isSelected!;
                            controller.length = controller
                                .userClothing!.userClothingCategories!
                                .expand((category) => category!.userClothings!)
                                .where(
                                    (clothing) => clothing!.isSelected == true)
                                .length;
                            controller.update();
                          },
                          child: Stack(
                            alignment: Alignment.topRight,
                            children: [
                              Image.network(
                                subItem?.clothingImage ?? "",
                                height: 100.h,
                                width: 100.w,
                                fit: BoxFit.fill,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    color: Colors.grey.withOpacity(0.5),
                                    height: 100.h,
                                    width: 100.w,
                                    child:
                                        const Center(child: Text("No Image")),
                                    // fit: BoxFit.cover,
                                  );
                                },
                              ),
                              subItem!.isSelected!
                                  ? SvgPicture.asset(
                                      "assets/images/select_icon.svg")
                                  : const Offstage()
                            ],
                          ),
                        );
                      },
                      separatorBuilder: (context, index) => SizedBox(
                        width: 10.w,
                      ),
                    ),
                  )
                ],
              );
            },
            separatorBuilder: (context, index) => SizedBox(
              height: 20.h,
            ),
          );
        }));
  }
}
