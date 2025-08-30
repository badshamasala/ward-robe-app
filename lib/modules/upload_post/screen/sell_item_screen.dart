import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/models/company_details.dart';
import 'package:defalcor/models/search_user_modal.dart';
import 'package:defalcor/modules/mainPage/controller/main_controller.dart';
import 'package:defalcor/modules/upload_post/screen/all_outfit_screen.dart';
import 'package:defalcor/modules/upload_post/screen/wardrode_list_screen.dart';
import 'package:defalcor/modules/upload_post/widget/comman_method.dart';
import 'package:defalcor/services/services.dart';
import 'package:defalcor/utils/custom_snackbar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:video_player/video_player.dart';
import '../../../constant/custom_appbar.dart';
import '../../../constant/custom_button.dart';
import '../../../utils/custom_colors.dart';
import '../../../utils/images_path.dart';
import '../../../utils/text_style.dart';
import '../../../utils/utils_method.dart';
import '../controller/upload_post_controller.dart';

class SellItemScreen extends StatefulWidget {
  const SellItemScreen({super.key});

  @override
  State<SellItemScreen> createState() => SellItemScreenState();
}

class SellItemScreenState extends State<SellItemScreen> {
  final controller = Get.find<UploadPostController>();
  final addPostFormKey = GlobalKey<FormState>();

  // final Trimmer _trimmer = Trimmer();

  List videosPrices = [];
  List imagesPrices = [];
  List imagesPost = [];
  List videosPost = [];
  CompanyDetails? companyDetails;

  @override
  void initState() {
    super.initState();
    controller.captionAndMentionController.clear();
    controller.mentionsList.clear();
    controller.itemPostList.clear();
    controller.file = null;
    controller.videoFile = null;
    controller.wardrobeImageToPost = null;
    getCompanyDetails();
  }

  bool isImageUploading = false;

  getCompanyDetails() async {
    final res = await Services.getCompanyDetails();
    if (res.statusCode == 200) {
      companyDetails = CompanyDetails.fromJson(res.data);
    }
  }

  SearchUserModal? result;
  Timer? _debounce;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: CustomAppBar(
          title: 'Post Item',
          leadingIcon: '',
          isBackBtnOnPressed: () {
            Navigator.of(context).pop();
          },
          trailingOnPressed: () {},
          onPressed: () {},
          isProfilePic: false,
          isBtnShow: false,
        ),
        body: Form(
            key: addPostFormKey,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 20.h,
                    ),
                    GetBuilder<UploadPostController>(builder: (controller) {
                      return DottedBorder(
                        borderType: BorderType.RRect,
                        dashPattern: const [8, 2],
                        color: const Color(0xffC2C2C2),
                        radius: const Radius.circular(12),
                        child: Container(
                          height: 200.h,
                          decoration: const BoxDecoration(
                              color: CustomColors.uploadPhoto,
                              borderRadius:
                                  BorderRadius.all(Radius.circular(12))),
                          alignment: Alignment.center,
                          width: double.infinity,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: (controller.videoFile != null &&
                                    controller.videoController != null &&
                                    controller
                                        .videoController!.value.isInitialized)
                                ? VideoPlayer(
                                    controller.videoController!,
                                  )
                                : controller.wardrobeImageToPost != null
                                    ? Image.network(
                                        controller.wardrobeImageToPost!,
                                        errorBuilder:
                                            (context, error, stackTrace) {
                                        return const Center(
                                            child: Text("No Image "));
                                      },
                                        fit: BoxFit.fill,
                                        width: double.infinity,
                                        height: double.infinity)
                                    : controller.file != null
                                        ? Image.file(
                                            File(controller.file!.path),
                                            fit: BoxFit.fill,
                                            width: double.infinity,
                                            height: double.infinity)
                                        : Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              SvgPicture.asset(
                                                  ImagesPath.femaleClothIC),
                                              SizedBox(height: 10.h),
                                              Text(
                                                'No image/video selected',
                                                style: CustomTextStyle
                                                        .robotoRegularTextStyle(
                                                            fontSize: 14,
                                                            textColor: CustomColors
                                                                .uploadTextColor)
                                                    .copyWith(
                                                        fontWeight:
                                                            FontWeight.w400),
                                              ),
                                            ],
                                          ),
                          ),
                        ),
                      );
                      // }
                      // );
                    }),
                    SizedBox(
                      height: 20.h,
                    ),
                    Row(children: [
                      cardViewWidget(
                          fontSize: 12,
                          height: 20,
                          width: 20,
                          image: ImagesPath.cameraIC,
                          title: 'Camera',
                          onTap: () async {
                            // final status = await Permission.photos.request();

                            // if (status == PermissionStatus.granted) {
                            //   controller.videoFile = null;
                            //   // Get.back();
                            //   controller.file = await getImageFromCamera();
                            //   if (controller.file != null) {
                            //     final cropFile = await cropImage(
                            //       File(controller.file!.path),
                            //     );
                            //     if (cropFile != null) {
                            //       controller.file =
                            //           XFile(cropFile.path.toString());
                            //       controller.update();
                            //     }
                            //   }
                            // } else {
                            //   Get.back();
                            //   // settingPopup(
                            //   //     context, "photo libraray");
                            // }
                            showDialog(
                              context: context,
                              builder: (context) {
                                return AlertDialog(
                                  backgroundColor: Colors.white,
                                  title: const Text("Upload"),
                                  actions: [
                                    TextButton(
                                        style: TextButton.styleFrom(
                                          foregroundColor: Colors.black,
                                        ),
                                        onPressed: () async {
                                          final status =
                                              await Permission.photos.request();

                                          if (status ==
                                              PermissionStatus.granted) {
                                            controller.videoFile = null;
                                            Get.back();
                                            controller.file =
                                                await getImageFromCamera();
                                            if (controller.file != null) {
                                              final cropFile = await cropImage(
                                                File(controller.file!.path),
                                              );
                                              if (cropFile != null) {
                                                controller.file = XFile(
                                                    cropFile.path.toString());
                                                controller.update();
                                              }
                                            }
                                          } else {
                                            Get.back();
                                            // settingPopup(
                                            //     context, "photo libraray");
                                          }
                                        },
                                        child: const Text("Image")),
                                    TextButton(
                                        style: TextButton.styleFrom(
                                          foregroundColor: Colors.black,
                                        ),
                                        onPressed: () async {
                                          final status =
                                              await Permission.photos.request();

                                          if (status ==
                                              PermissionStatus.granted) {
                                            try {
                                              controller.file = null;
                                              Get.back();
                                              controller.videoFile =
                                                  await getVideoFromGallery(
                                                      context);
                                              if (controller.videoFile !=
                                                  null) {
                                                controller.videoController =
                                                    VideoPlayerController.file(
                                                  videoPlayerOptions:
                                                      VideoPlayerOptions(),
                                                  File(controller
                                                      .videoFile!.path),
                                                );

                                                await controller
                                                    .videoController!
                                                    .initialize();
                                                controller.videoController!
                                                    .play();
                                                controller.update();
                                              }
                                            } catch (e) {
                                              log("------video pick error $e");
                                            }
                                          } else {
                                            Get.back();
                                            // You can show permission dialog here
                                          }
                                        },
                                        child: const Text("Video"))
                                  ],
                                );
                              },
                            );
                          }),
                      SizedBox(width: 10.w),
                      cardViewWidget(
                          fontSize: 12,
                          height: 20,
                          width: 20,
                          image: ImagesPath.galleryIC,
                          title: 'Gallery',
                          onTap: () async {
                            // final status = await Permission.photos.request();

                            // if (status == PermissionStatus.granted) {
                            //   // Get.back();
                            //   controller.videoFile = null;
                            //   controller.update();
                            //   controller.file = await getImageFromGallery();
                            //   if (controller.file != null) {
                            //     final cropFile = await cropImage(
                            //       File(controller.file!.path),
                            //     );
                            //     if (cropFile != null) {
                            //       controller.file =
                            //           XFile(cropFile.path.toString());
                            //       controller.update();
                            //     }
                            //   }
                            // } else {
                            //   // Get.back();
                            //   // settingPopup(
                            //   //     context, "photo libraray");
                            // }
                            showDialog(
                              context: context,
                              builder: (context) {
                                return AlertDialog(
                                  backgroundColor: Colors.white,
                                  title: const Text("Upload"),
                                  actions: [
                                    TextButton(
                                        style: TextButton.styleFrom(
                                          foregroundColor: Colors.black,
                                        ),
                                        onPressed: () async {
                                          final status =
                                              await Permission.photos.request();

                                          if (status ==
                                              PermissionStatus.granted) {
                                            Get.back();
                                            controller.videoFile = null;
                                            controller.update();
                                            controller.file =
                                                await getImageFromGallery();
                                            if (controller.file != null) {
                                              final cropFile = await cropImage(
                                                File(controller.file!.path),
                                              );
                                              if (cropFile != null) {
                                                controller.file = XFile(
                                                    cropFile.path.toString());
                                                controller.update();
                                              }
                                            }
                                          } else {
                                            Get.back();
                                            // settingPopup(
                                            //     context, "photo libraray");
                                          }
                                        },
                                        child: const Text("Image")),
                                    TextButton(
                                        style: TextButton.styleFrom(
                                          foregroundColor: Colors.black,
                                        ),
                                        onPressed: () async {
                                          final status =
                                              await Permission.photos.request();

                                          if (status ==
                                              PermissionStatus.granted) {
                                            controller.file = null;
                                            try {
                                              Get.back();
                                              controller.videoFile =
                                                  await getVideoFromGallery(
                                                      context);
                                              if (controller.videoFile !=
                                                  null) {
                                                controller.videoController =
                                                    VideoPlayerController.file(
                                                  File(controller
                                                      .videoFile!.path),
                                                );

                                                await controller
                                                    .videoController!
                                                    .initialize();
                                                controller.videoController!
                                                    .play();
                                                controller.update();
                                              }
                                            } catch (e) {
                                              log("------video pick error $e");
                                            }
                                          } else {
                                            Get.back();
                                            // You can show permission dialog here
                                          }
                                        },
                                        child: const Text("Video"))
                                  ],
                                );
                              },
                            );
                          }),
                      SizedBox(width: 10.w),
                      cardViewWidget(
                          fontSize: 10,
                          height: 22,
                          width: 25,
                          image: ImagesPath.wardRopIC1,
                          title: 'Wardrobe',
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (context) {
                                return AlertDialog(
                                  backgroundColor: Colors.white,
                                  title: Text(
                                    "From",
                                    style: CustomTextStyle.robotoLightTextStyle(
                                        fontSize: 20),
                                  ),
                                  actions: [
                                    TextButton(
                                        style: TextButton.styleFrom(
                                            foregroundColor: Colors.white,
                                            backgroundColor: Colors.black,
                                            minimumSize: Size(100.w, 30.h)),
                                        onPressed: () {
                                          Get.back();
                                          Get.to(() => const WardrobeScreen(
                                                isFromPostItem: true,
                                              ));
                                        },
                                        child: const Text("Wardrobe")),
                                    TextButton(
                                        style: TextButton.styleFrom(
                                          minimumSize: Size(100.w, 30.h),
                                          foregroundColor: Colors.white,
                                          backgroundColor: Colors.black,
                                        ),
                                        onPressed: () {
                                          Get.back();
                                          Get.to(() => const AllOutFitScreen(
                                                isFromPostItem: true,
                                              ));
                                        },
                                        child: const Text("Outfit")),
                                  ],
                                );
                              },
                            );
                          }),
                    ]),
                    SizedBox(
                      height: 8.h,
                    ),
                    Stack(
                      alignment: Alignment.topCenter,
                      clipBehavior: Clip.none,
                      children: [
                        GetBuilder<UploadPostController>(builder: (controller) {
                          return TextFormField(
                              controller:
                                  controller.captionAndMentionController,
                              validator: (value) {
                                if (value!.isEmpty) {
                                  return '* Required';
                                } else if (value.length < 4) {
                                  return '* Minimum 4 character';
                                }
                                return null;
                              },
                              onChanged: (value) {
                                if (_debounce?.isActive ?? false) {
                                  _debounce?.cancel();
                                }
                                _debounce =
                                    Timer(const Duration(milliseconds: 300),
                                        () async {
                                  final trimmedValue = value.trim();

                                  // Check if the text contains "@" followed by some characters
                                  final mentionPattern = RegExp(r'@(\w+)$');
                                  final match =
                                      mentionPattern.firstMatch(trimmedValue);
                                  if (match != null) {
                                    final query = match.group(1);
                                    if (query != null && query.isNotEmpty) {
                                      final response =
                                          await Services.searchUsers(query);
                                      if (response.statusCode == 200) {
                                        result = SearchUserModal.fromJson(
                                            response.data);
                                      } else {
                                        result = null;
                                      }
                                    } else {
                                      result = null;
                                    }
                                  } else {
                                    result = null;
                                  }

                                  controller.update();
                                });
                              },
                              maxLines: 3,
                              cursorColor: Colors.black,
                              decoration: InputDecoration(
                                // fillColor: CustomColors.textFieldBGColor,
                                // filled: true,
                                isDense: true,
                                hintStyle: CustomTextStyle.robotoLightTextStyle(
                                    fontSize: 14,
                                    textColor: CustomColors.black54),
                                contentPadding: const EdgeInsets.symmetric(
                                    vertical: 10, horizontal: 20),
                                hintText: "Add Caption*",
                                enabledBorder: OutlineInputBorder(
                                    borderSide: const BorderSide(
                                        color: Colors.black, width: 0.5),
                                    borderRadius: BorderRadius.circular(10.sp)),
                                focusedBorder: OutlineInputBorder(
                                    borderSide:
                                        const BorderSide(color: Colors.black),
                                    borderRadius: BorderRadius.circular(10.sp)),
                                errorBorder: OutlineInputBorder(
                                    borderSide:
                                        const BorderSide(color: Colors.black),
                                    borderRadius: BorderRadius.circular(10.sp)),
                                border: OutlineInputBorder(
                                    borderSide:
                                        const BorderSide(color: Colors.black),
                                    borderRadius: BorderRadius.circular(10.sp)),
                              )).paddingSymmetric(vertical: 10.h);
                        }),
                        GetBuilder<UploadPostController>(builder: (controller) {
                          return (controller.captionAndMentionController.value
                                      .text.isNotEmpty &&
                                  result != null)
                              ? Container(
                                  margin: const EdgeInsets.symmetric(
                                      horizontal: 20),
                                  decoration: BoxDecoration(
                                      color: CustomColors.pageBackground,
                                      border: Border.all(color: Colors.black)),
                                  height: 200.h,
                                  child: ListView.separated(
                                    shrinkWrap: true,
                                    physics: const ScrollPhysics(),
                                    separatorBuilder: (context, index) =>
                                        SizedBox(
                                      height: 10.h,
                                    ),
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 15.w, vertical: 20.h),
                                    itemCount: result?.results?.length ?? 0,
                                    itemBuilder: (context, index) {
                                      final item = result?.results?[index];

                                      return Column(
                                        children: [
                                          ListTile(
                                            onTap: () {
                                              if (controller.mentionsList
                                                  .contains(item)) {
                                                controller.mentionsList
                                                    .remove(item);
                                              } else {
                                                controller.mentionsList
                                                    .add(item);
                                              }
                                              result = null;
                                              controller.update();
                                            },
                                            tileColor:
                                                CustomColors.pageBackground,
                                            leading: (item?.profilePicture !=
                                                        null &&
                                                    item!.profilePicture!.length
                                                        .isGreaterThan(10))
                                                ? CircleAvatar(
                                                    radius: 14.sp,
                                                    backgroundColor:
                                                        Colors.black,
                                                    backgroundImage:
                                                        NetworkImage(
                                                      item.profilePicture!,
                                                      // Ensures the image fits within the circle without being cropped
                                                    ),
                                                  )
                                                : CircleAvatar(
                                                    radius: 14.sp,
                                                    backgroundColor:
                                                        Colors.white,
                                                    child: const Icon(
                                                      Icons.person,
                                                      color: Colors.grey,
                                                    )),
                                            title: Row(
                                              children: [
                                                Text(
                                                  item?.username ?? "",
                                                  style: CustomTextStyle
                                                      .robotoSemiBoldTextStyle(
                                                          fontSize: 16,
                                                          textColor:
                                                              CustomColors
                                                                  .blackColor),
                                                ),
                                                item!.isStylist!
                                                    ? SvgPicture.asset(
                                                            ImagesPath.stylist)
                                                        .paddingOnly(left: 10.w)
                                                    : const Offstage()
                                              ],
                                            ),
                                            trailing: const Icon(
                                                Icons.check_circle_outline),
                                          ),
                                          const Divider(
                                            height: 1,
                                          )
                                        ],
                                      );
                                    },
                                  ),
                                )
                              : const Offstage();
                        })
                      ],
                    ),
                    GetBuilder<UploadPostController>(builder: (controller) {
                      return controller.mentionsList.isNotEmpty
                          ? Wrap(
                              spacing: 10,
                              children: List.generate(
                                  controller.mentionsList.length,
                                  (int i) => Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            "@${controller.mentionsList[i]!.username!}",
                                            style: CustomTextStyle
                                                .robotoRegularTextStyle(
                                                    fontSize: 15,
                                                    textColor: Colors.blue),
                                          ),
                                          GestureDetector(
                                              onTap: () {
                                                controller.mentionsList.remove(
                                                    controller.mentionsList[i]);
                                                controller.update();
                                              },
                                              child: const Icon(
                                                Icons.close,
                                                color: Colors.blue,
                                              ))
                                        ],
                                      )),
                            )
                          : const Offstage();
                    }),
                    GetBuilder<UploadPostController>(builder: (controller) {
                      return Column(
                        children: [
                          SwitchListTile.adaptive(
                              contentPadding: EdgeInsets.zero,
                              activeColor: Colors.white,
                              activeTrackColor: Colors.black,
                              title: Text(
                                "Is for Sale ?",
                                style: CustomTextStyle.robotoMediumTextStyle(
                                    fontSize: 15),
                              ),
                              value: controller.isForSale,
                              inactiveTrackColor: CustomColors.pageBackground,
                              onChanged: (val) {
                                controller.toggleIsForSale();
                              }),
                          controller.isForSale
                              ? GestureDetector(
                                  onTap: () {},
                                  child: RichText(
                                    text: TextSpan(
                                      style:
                                          CustomTextStyle.robotoLightTextStyle(
                                              fontSize: 10,
                                              textColor: Colors.black),
                                      text:
                                          "By proceeding further, you agree to pay a nominal commission fee of ${companyDetails?.company?.sellerFees}% of the item sale amount to Defalcor upon successful completion of the item sale.",
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ).paddingSymmetric(vertical: 5.h)
                              : const Offstage(),
                        ],
                      );
                    }),
                    SizedBox(
                      height: 10.h,
                    ),
                    CustomButton(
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
                        onPressed: () async {
                          if (controller.file == null &&
                              controller.wardrobeImageToPost == null &&
                              controller.videoFile == null) {
                            CustomSnackbars.showInfoSnackbar(
                                "Please add Image");
                            return;
                          }
                          if (isImageUploading) {
                            return;
                          }
                          if (addPostFormKey.currentState!.validate()) {
                            setState(() {
                              isImageUploading = true;
                            });
                            if (controller.wardrobeImageToPost != null) {
                              Map<String, dynamic> body = {
                                "user_id": getUserId(),
                                "is_for_sale": controller.isForSale,
                                "description":
                                    controller.captionAndMentionController.text,
                                "post_items": [
                                  {
                                    "url": controller.wardrobeImageToPost,
                                    "type": "image"
                                  }
                                ],
                                "mentions": controller.mentionsList.isNotEmpty
                                    ? controller.mentionsList
                                        .map((e) => e?.id)
                                        .toList()
                                    : null
                              };

                              final response = await Services.createPost(body);

                              if (response.statusCode == 201) {
                                Get.back();
                                final controller = Get.find<MainController>();
                                controller.notchBottomBarController.jumpTo(0);
                                controller.selectedIndex.value = 0;
                                CustomSnackbars.showSuccessSnackbar(
                                    response.data["message"]);
                                // setState(() {
                                isImageUploading = false;
                                // });
                              } else {
                                CustomSnackbars.showErrorSnackbar(
                                    response.data["message"]);
                                setState(() {
                                  isImageUploading = false;
                                });
                              }
                              return;
                            }
                            String type = controller.videoFile != null
                                ? controller.videoFile!.path
                                    .split('.')
                                    .last
                                    .toLowerCase()
                                : controller.file!.path
                                    .split('.')
                                    .last
                                    .toLowerCase();
                            Map<String, dynamic> mediaBody = {
                              "file_name": controller.videoFile != null
                                  ? controller.videoFile!.name
                                  : controller.file!.name,
                              "file_type": controller.videoFile != null
                                  ? "video/$type"
                                  : "image/$type"
                            };
                            final mediaResponse =
                                await Services.getMediaUploadUrl(mediaBody);

                            if (mediaResponse.statusCode == 200) {
                              File imageFile = controller.videoFile != null
                                  ? File(controller.videoFile!.path)
                                  : File(controller.file!.path);
                              List<int> imageBytes =
                                  await imageFile.readAsBytes();

                              final uploadResponse =
                                  await Services.uploadImageToS3(imageBytes,
                                      mediaResponse.data["uploadUrl"], type,
                                      mediaType: controller.videoFile != null
                                          ? "video"
                                          : "image");

                              if (uploadResponse.statusCode == 200) {
                                Map<String, dynamic> body = {
                                  "user_id": getUserId(),
                                  "is_for_sale": controller.isForSale,
                                  "description": controller
                                      .captionAndMentionController.text,
                                  "post_items": [
                                    {
                                      "url": mediaResponse.data["fileUrl"],
                                      "type": controller.videoFile != null
                                          ? "video"
                                          : "image"
                                    }
                                  ],
                                  "mentions": controller.mentionsList.isNotEmpty
                                      ? controller.mentionsList
                                          .map((e) => e?.id)
                                          .toList()
                                      : null
                                };
                                final response =
                                    await Services.createPost(body);

                                if (response.statusCode == 201) {
                                  Get.back();
                                  final controller = Get.find<MainController>();
                                  controller.notchBottomBarController.jumpTo(0);
                                  controller.selectedIndex.value = 0;
                                  // Get.back();
                                  // Get.offAllNamed(RouteName.mainScreen);
                                  CustomSnackbars.showSuccessSnackbar(
                                      response.data["message"]);
                                  // setState(() {
                                  isImageUploading = false;
                                  // });
                                } else {
                                  CustomSnackbars.showErrorSnackbar(
                                      response.data["message"]);
                                  setState(() {
                                    isImageUploading = false;
                                  });
                                }
                              } else {
                                setState(() {
                                  isImageUploading = false;
                                });
                                CustomSnackbars.showErrorSnackbar(
                                    "Upload Api Failure");
                              }
                            } else {
                              setState(() {
                                isImageUploading = false;
                              });
                              CustomSnackbars.showErrorSnackbar(
                                  "Media Api Failure");
                            }
                          }
                        },
                        child: Center(
                            child: isImageUploading
                                ? loader()
                                : Text("Post",
                                    style:
                                        CustomTextStyle.robotoRegularTextStyle(
                                            fontSize: 18,
                                            textColor: Colors.white)))),
                  ],
                ),
              ),
            )));
  }
}
