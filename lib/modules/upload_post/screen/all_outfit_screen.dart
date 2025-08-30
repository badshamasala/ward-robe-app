import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/models/user_outfit_model.dart';
import 'package:defalcor/modules/profile/screen/others_profile_screen.dart';
import 'package:defalcor/modules/upload_post/screen/drag_edit.dart';
import 'package:defalcor/modules/upload_post/screen/favorite_screen.dart';
import 'package:defalcor/modules/upload_post/screen/schedule_outfit_screen.dart';
import 'package:defalcor/modules/upload_post/screen/view_schedule_outfit.dart';
import 'package:defalcor/services/services.dart';
import 'package:defalcor/utils/custom_snackbar.dart';
import 'package:defalcor/utils/images_path.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../../../constant/custom_appbar.dart';
import '../../../utils/custom_colors.dart';
import '../../../utils/text_style.dart';
import '../controller/upload_post_controller.dart';

class AllOutFitScreen extends StatefulWidget {
  final int? clientId;
  final bool isFromPostItem;
  const AllOutFitScreen(
      {super.key, this.isFromPostItem = false, this.clientId});

  @override
  State<AllOutFitScreen> createState() => AllOutFitScreenState();
}

class AllOutFitScreenState extends State<AllOutFitScreen> {
  final controller = Get.find<UploadPostController>();

  @override
  void initState() {
    super.initState();
    controller.getAllOutfitByUser(widget.clientId ?? getUserId());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: CustomAppBar(
            title: 'All Outfit',
            leadingIcon: '',
            isProfilePic: false,
            isBtnShow: true,
            isBackBtnOnPressed: () {
              Navigator.of(context).pop();
            },
            trailingOnPressed: () {},
            onPressed: () {
              if (widget.isFromPostItem) {
                controller.wardrobeImageToPost = null;
                if (controller.outfitByUser!.userOutfits!
                    .any((element) => element!.isSelected == true)) {
                  UserOutfitModalUserOutfits? clothing = controller
                      .outfitByUser!.userOutfits!
                      .firstWhere((element) => element!.isSelected == true);

                  controller.wardrobeImageToPost = clothing?.outfitImage;

                  controller.update();
                  Get.back();
                  return;
                }
                CustomSnackbars.showInfoSnackbar(
                    "Please select atleast one item");

                return;
              }

              Get.to(() => FavoriteScreen(
                    clientId: widget.clientId,
                  ));
            },
            btnChild: Container(
                width: 120,
                height: 41,
                margin: EdgeInsets.zero,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    color: CustomColors.blackColor,
                    borderRadius: BorderRadius.circular(32)),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    widget.isFromPostItem
                        ? const Offstage()
                        : SvgPicture.asset(ImagesPath.createIdeaIC,
                            // ignore: deprecated_member_use
                            color: CustomColors.whiteColor,
                            height: 20,
                            width: 20),
                    widget.isFromPostItem
                        ? const Offstage()
                        : const SizedBox(width: 5),
                    Text(
                      widget.isFromPostItem ? "Confirm" : 'Favorite',
                      textAlign: TextAlign.center,
                      style: CustomTextStyle.robotoMediumTextStyle(
                        fontSize: 15,
                      ).copyWith(
                          fontWeight: FontWeight.w400,
                          color: CustomColors.whiteColor),
                    )
                  ],
                ))),
        body: GetBuilder<UploadPostController>(builder: (controller) {
          if (controller.isAllOutfitLoading) {
            return Center(
              child: loader(color: Colors.black),
            );
          }
          if (controller.outfitByUser == null ||
              controller.outfitByUser!.userOutfits!.isEmpty) {
            return const Center(
              child: Text("No Outfits"),
            );
          }
          return Column(
            children: [
              Expanded(
                child: GridView.builder(
                  padding:
                      EdgeInsets.symmetric(horizontal: 15.w, vertical: 25.h),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisExtent: 200.h,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10),
                  shrinkWrap: true,
                  physics: const ScrollPhysics(),
                  itemCount: controller.outfitByUser?.userOutfits?.length ?? 0,
                  itemBuilder: (context, index) {
                    return Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.topRight,
                      children: [
                        GestureDetector(
                            onTap: () {
                              controller.outfitByUser!.userOutfits![index]!
                                      .isSelected!
                                  ? null
                                  : controller.outfitByUser!.userOutfits
                                      ?.forEach((element) {
                                      element!.isSelected = false;
                                    });
                              controller.outfitByUser!.userOutfits![index]!
                                      .isSelected =
                                  !controller.outfitByUser!.userOutfits![index]!
                                      .isSelected!;
                              controller.update();
                              return;
                            },
                            child: controller.outfitByUser?.userOutfits?[index]
                                        ?.outfitImage ==
                                    null
                                ? Container(
                                    height: 200.h,
                                    width: double.infinity,
                                    color: Colors.grey.withOpacity(0.4),
                                    child: const Icon(
                                      Icons.cancel_outlined,
                                      color: Colors.grey,
                                    ),
                                  )
                                : Container(
                                    decoration: BoxDecoration(
                                        border: Border.all(
                                            color: Colors.black, width: 0.4)),
                                    child: Image.network(
                                      controller.outfitByUser!
                                          .userOutfits![index]!.outfitImage!,
                                      fit: BoxFit.fill,
                                      height: 200.h,
                                      width: double.infinity,
                                      loadingBuilder:
                                          (context, child, loadingProgress) {
                                        if (loadingProgress == null) {
                                          return child;
                                        } else {
                                          return Container(
                                              height: 200.h,
                                              width: double.infinity,
                                              color:
                                                  Colors.grey.withOpacity(0.4),
                                              child:
                                                  loader(color: Colors.black));
                                        }
                                      },
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                        return Container(
                                          height: 200.h,
                                          width: double.infinity,
                                          color: Colors.grey.withOpacity(0.4),
                                          child: const Icon(
                                            Icons.cancel_outlined,
                                            color: Colors.grey,
                                          ),
                                        );
                                      },
                                    ),
                                  )),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                controller.outfitByUser!.userOutfits![index]!
                                        .isSelected!
                                    ? SvgPicture.asset(
                                            "assets/images/select_icon.svg")
                                        .paddingOnly(left: 5.w)
                                    : GestureDetector(
                                        onTap: () async {
                                          if (controller
                                              .outfitByUser!
                                              .userOutfits![index]!
                                              .isFavorite!) {
                                            final response = await Services
                                                .makeOutfitUnFavourite(
                                                    controller
                                                        .outfitByUser!
                                                        .userOutfits![index]!
                                                        .userClothingOutfits![
                                                            0]!
                                                        .userOutfitId!);
                                            if (response.statusCode == 200 ||
                                                response.statusCode == 201) {
                                              controller.getAllOutfitByUser(
                                                  widget.clientId ??
                                                      getUserId());
                                            }
                                          } else {
                                            final response = await Services
                                                .makeOutfitFavourite(controller
                                                    .outfitByUser!
                                                    .userOutfits![index]!
                                                    .userClothingOutfits![0]!
                                                    .userOutfitId!);
                                            if (response.statusCode == 200 ||
                                                response.statusCode == 201) {
                                              controller.getAllOutfitByUser(
                                                  widget.clientId ??
                                                      getUserId());
                                            }
                                          }
                                        },
                                        child: Icon(
                                          controller
                                                  .outfitByUser!
                                                  .userOutfits![index]!
                                                  .isFavorite!
                                              ? Icons.favorite
                                              : Icons.favorite_border,
                                          size: 20.sp,
                                        )).paddingOnly(left: 5.w),
                                PopupMenuButton(
                                  splashRadius: 1,
                                  constraints: const BoxConstraints(),
                                  padding: EdgeInsets.zero,
                                  elevation: 0,
                                  color: Colors.white,
                                  icon: const Icon(
                                    Icons.more_vert,
                                    color: Colors.black,
                                  ),
                                  itemBuilder: (context) {
                                    return [
                                      PopupMenuItem(
                                          onTap: () {
                                            final draggableItems = controller
                                                .outfitByUser
                                                ?.userOutfits?[index]
                                                ?.userClothingOutfits!
                                                .asMap()
                                                .entries
                                                .map((entry) =>
                                                    DraggableClothingEdit(
                                                      clothing: entry.value!,
                                                      position: Offset(
                                                          40.0 * entry.key,
                                                          40.0 * entry.key),
                                                    ))
                                                .toList();
                                            List<int> list = controller
                                                .outfitByUser!
                                                .userOutfits![index]!
                                                .userClothingOutfits!
                                                .map((e) => e!.userClothingId)
                                                .whereType<int>()
                                                .toList();
                                            Get.to(() =>
                                                ClothingCanvasEditorEdit(
                                                  clothings: draggableItems!,
                                                  clientId: widget.clientId,
                                                  selectedClothingids: list,
                                                  outfitId: controller
                                                      .outfitByUser!
                                                      .userOutfits![index]!
                                                      .id!,
                                                ));
                                          },
                                          value: 's',
                                          child: Row(
                                            children: [
                                              const Icon(
                                                Icons.edit,
                                                color: Colors.black,
                                              ),
                                              SizedBox(
                                                width: 5.w,
                                              ),
                                              Text("Edit",
                                                  style: CustomTextStyle
                                                          .robotoRegularTextStyle(
                                                              fontSize: 16,
                                                              textColor:
                                                                  CustomColors
                                                                      .blackColor)
                                                      .copyWith(
                                                          fontWeight:
                                                              FontWeight.w400)),
                                            ],
                                          )),
                                      PopupMenuItem(
                                          onTap: () {
                                            showDialog(
                                              context: context,
                                              builder: (context) => AlertDialog(
                                                backgroundColor: Colors.white,
                                                title: Text(
                                                  "Do you want to delete this outfit. ?",
                                                  style: CustomTextStyle
                                                      .robotoRegularTextStyle(
                                                          fontSize: 16),
                                                ),
                                                actions: [
                                                  TextButton(
                                                      onPressed: () {
                                                        Get.back();
                                                      },
                                                      child: Text(
                                                        "Cancel",
                                                        style: CustomTextStyle
                                                            .robotoMediumTextStyle(
                                                                fontSize: 16,
                                                                textColor:
                                                                    Colors
                                                                        .green),
                                                      )),
                                                  GetBuilder<
                                                          UploadPostController>(
                                                      builder: (controller) {
                                                    return TextButton(
                                                        onPressed: () {
                                                          controller.deleteOutfit(
                                                              widget.clientId,
                                                              controller
                                                                  .outfitByUser!
                                                                  .userOutfits![
                                                                      index]!
                                                                  .id!);
                                                        },
                                                        child: controller
                                                                .isDeletingOutfitLoading
                                                            ? loader(
                                                                color:
                                                                    Colors.red)
                                                            : Text(
                                                                "Delete",
                                                                style: CustomTextStyle
                                                                    .robotoMediumTextStyle(
                                                                        fontSize:
                                                                            16,
                                                                        textColor:
                                                                            Colors.red),
                                                              ));
                                                  })
                                                ],
                                              ),
                                            );
                                          },
                                          value: '',
                                          child: Row(
                                            children: [
                                              const Icon(
                                                Icons.delete_outline,
                                                color: Colors.red,
                                              ),
                                              SizedBox(
                                                width: 5.w,
                                              ),
                                              Text("Delete",
                                                  style: CustomTextStyle
                                                          .robotoRegularTextStyle(
                                                              fontSize: 16,
                                                              textColor:
                                                                  CustomColors
                                                                      .redColor)
                                                      .copyWith(
                                                          fontWeight:
                                                              FontWeight.w400)),
                                            ],
                                          )),
                                    ];
                                  },
                                  onSelected: (String value) {
                                    // log('You Click on po up menu item');
                                  },
                                )
                              ],
                            ),
                            controller.outfitByUser!.userOutfits![index]!
                                        .stylistId !=
                                    null
                                ? GestureDetector(
                                    onTap: () {
                                      Get.to(() => OtherProfileScreen(
                                          id: controller
                                              .outfitByUser!
                                              .userOutfits![index]!
                                              .stylistId!));
                                    },
                                    child: SvgPicture.asset(ImagesPath.stylist))
                                : const Offstage()
                          ],
                        )
                      ],
                    );
                  },
                ),
              ),
              widget.isFromPostItem
                  ? const Offstage()
                  : ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white,
                          minimumSize: Size(double.infinity, 35.h)),
                      onPressed: controller.outfitByUser!.userOutfits!
                              .any((element) => element?.isSelected == true)
                          ? () {
                              UserOutfitModalUserOutfits? selectedOutfit =
                                  controller.outfitByUser?.userOutfits
                                      ?.firstWhere((element) =>
                                          element?.isSelected == true);

                              Get.to(
                                () => ScheduleOutfit(
                                  clientId: widget.clientId,
                                ),
                                arguments: selectedOutfit,
                              );
                            }
                          : () {
                              Get.to(() => ViewScheduleOutfit(
                                    clientId: widget.clientId,
                                  ));
                            },
                      child: Text(
                        controller.outfitByUser!.userOutfits!
                                .any((element) => element?.isSelected == true)
                            ? "Schedule Outfit"
                            : "View Outfit",
                        style:
                            CustomTextStyle.robotoMediumTextStyle(fontSize: 14),
                      )).paddingSymmetric(horizontal: 15.w, vertical: 30.h)
            ],
          );
        }));
  }
}
