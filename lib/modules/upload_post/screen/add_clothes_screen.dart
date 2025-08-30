// ignore_for_file: use_build_context_synchronously, must_be_immutable

import 'dart:io';
import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/models/user_clothing_category_model.dart';
import 'package:defalcor/modules/upload_post/screen/uploads_category_screen.dart';
import 'package:defalcor/services/services.dart';
import 'package:defalcor/utils/custom_snackbar.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../constant/custom_appbar.dart';
import '../../../constant/textfieldwidget.dart';
import '../../../utils/custom_colors.dart';
import '../../../utils/images_path.dart';
import '../../../utils/text_style.dart';
import '../../../utils/utils_method.dart';
import '../controller/upload_post_controller.dart';
import '../widget/comman_method.dart';
import 'package:http/http.dart' as http;

class AddClothesScreen extends StatefulWidget {
  final int? clientId;
  const AddClothesScreen({super.key, this.clientId});

  @override
  State<AddClothesScreen> createState() => _AddClothesScreenState();
}

class _AddClothesScreenState extends State<AddClothesScreen> {
  final controller = Get.find<UploadPostController>();
  int? userClothingCategoryId;
  XFile? file;
  bool isRemoveImgBgGenerating = false;
  UserClothingCategoryModal? userClothingCategoryModal;
  bool isClothingCateogryLoading = true;

  @override
  void initState() {
    super.initState();
    getUserClothingCategory();
    file = null;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      controller.categoryController.addListener(() {
        if (controller.categoryController.text.isEmpty) {
          controller.categorySaveVisible.value = false;
        } else {
          controller.categorySaveVisible.value = true;
        }
      });
    });
  }

  getUserClothingCategory() async {
    try {
      final response = await Services.getUserClothingCategory(
          widget.clientId ?? getUserId());

      if (response.statusCode == 200 || response.statusCode == 201) {
        // final response.data = jsonDecode(response.body);
        setState(() {
          userClothingCategoryModal =
              UserClothingCategoryModal.fromJson(response.data);
          isClothingCateogryLoading = false;
        });
      } else {
        setState(() {
          userClothingCategoryModal = null;
          isClothingCateogryLoading = false;
        });
      }
    } catch (e) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Add Wardrobe Clothes',
        leadingIcon: '',
        isProfilePic: false,
        isBackBtnOnPressed: () {
          Navigator.of(context).pop();
        },
        trailingOnPressed: () {},
        onPressed: () {},
      ),
      body: Column(
        children: [
          SizedBox(height: 10.h),
          isClothingCateogryLoading
              ? const Offstage()
              : userClothingCategoryModal!.userClothingCategories!.isEmpty
                  ? const Offstage()
                  : titleWidget(titleName: 'Select category', fontSize: 15)
                      .marginOnly(left: 20, right: 20),
          isClothingCateogryLoading
              ? loader(color: Colors.black)
              : userClothingCategoryModal!.userClothingCategories!.isEmpty
                  ? const Offstage()
                  : Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: DropdownButtonFormField2<int>(
                        isDense: true,
                        isExpanded: true,
                        value: userClothingCategoryId,
                        hint: Text('Select Category'.tr),
                        dropdownStyleData: DropdownStyleData(
                            // elevation: 5,
                            decoration: BoxDecoration(
                                color: Colors.white,
                                border:
                                    Border.all(color: const Color(0xff050315)),
                                borderRadius: BorderRadius.circular(10.sp))),
                        iconStyleData: const IconStyleData(
                            icon: Icon(Icons.keyboard_arrow_down),
                            iconDisabledColor: CustomColors.primaryColor,
                            iconEnabledColor: CustomColors.primaryColor),
                        items:
                            userClothingCategoryModal!.userClothingCategories!
                                .map((item) => DropdownMenuItem(
                                      value: item?.id,
                                      child: Text(
                                        item?.clothingCategoryName ?? "",
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w500,
                                            color: CustomColors.blackColor
                                            /*  fontSize: 18.sp */
                                            ),
                                      ),
                                    ))
                                .toList(),
                        onMenuStateChange: (isOpen) {
                          // print("---------");
                          // if (userClothingCategoryModal!
                          //     .userClothingCategories!.isEmpty) {
                          //   CustomSnackbars.showInfoSnackbar(
                          //       "Please Add Category");
                          // }
                        },
                        onChanged: (newValue) {
                          setState(() {
                            userClothingCategoryId = newValue;
                          });
                        },
                        autovalidateMode: AutovalidateMode.onUnfocus,
                        validator: (value) {
                          if (value == null) {
                            return 'please select category'.tr;
                          }
                          return null;
                        },
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.only(
                              top: 8.h, bottom: 8.h, right: 10.w),
                          // The decoration to apply to the field
                          focusColor: CustomColors.priceColor,
                          border: OutlineInputBorder(
                              borderSide:
                                  const BorderSide(color: Color(0xff050315)),
                              borderRadius: BorderRadius.circular(10.sp)),
                          focusedBorder: OutlineInputBorder(
                            borderSide:
                                const BorderSide(color: Color(0xff050315)),
                            borderRadius: BorderRadius.circular(10.sp),
                          ),
                        ),
                      ),
                    ),
          Obx(
            () => TextFieldWidget(
              isValidate: false,
              // height: 30,
              borderRadius: BorderRadius.circular(32),
              margin: const EdgeInsets.symmetric(vertical: 10),
              borderWidth: 1,
              controller: controller.categoryController,
              focusNode: controller.categoryFocusNode,
              labelText: 'Add Category',

              readOnly: false,
              isEmail: false,
              inputAction: TextInputAction.next,
              onFieldSubmitted: (val) {
                FocusScope.of(context).unfocus();
              },
              // validationMessage: 'Please Enter Valid Category',
              sufficIcon: Container(
                height: 30.h,
                margin: const EdgeInsets.symmetric(vertical: 5),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    color: controller.categorySaveVisible.value
                        ? CustomColors.blackColor
                        : CustomColors.btnBGColor),
                child: TextButton(
                  onPressed: controller.categorySaveVisible.value == true
                      ? () async {
                          Map<String, dynamic> body = {
                            "user_id": getUserId(),
                            "clothing_category_name":
                                controller.categoryController.text.trim()
                          };
                          final response =
                              await Services.addUserClothingCategory(body);
                          if (response.statusCode == 201) {
                            controller.categoryController.clear();
                            await getUserClothingCategory();
                            CustomSnackbars.showSuccessSnackbar(
                                response.data["message"]);
                          } else {
                            CustomSnackbars.showErrorSnackbar(
                                response.data["message"]);
                          }
                        }
                      : null,
                  child: Text('Add',
                      style: CustomTextStyle.robotoMediumTextStyle(
                              fontSize: 17, textColor: CustomColors.whiteColor)
                          .copyWith(fontWeight: FontWeight.w400)),
                ),
              ),
              hintText: '',
            ).marginOnly(left: 20.w, right: 20.w),
          ),
          const SizedBox(height: 10),
          Row(children: [
            cardViewWidget(
                image: ImagesPath.cameraIC,
                title: 'Camera',
                onTap: () async {
                  var status = await Permission.camera.request();
                  if (status == PermissionStatus.granted) {
                    final res = await getImageFromCamera();
                    if (res != null) {
                      final chooseFile = await cropImage(
                        File(res.path),
                      );
                      if (chooseFile != null) {
                        file = XFile(chooseFile.path.toString());
                        controller.update();
                      }
                    }
                    return;
                  } else {
                    // settingPopup(context, "camera");
                  }
                }),
            const SizedBox(width: 20),
            cardViewWidget(
                image: ImagesPath.galleryIC,
                title: 'Gallery',
                onTap: () async {
                  final status = await Permission.photos.request();

                  if (status == PermissionStatus.granted) {
                    file = await getImageFromGallery();
                    if (file != null) {
                      final cropFile = await cropImage(
                        File(file!.path),
                      );
                      if (cropFile != null) {
                        file = XFile(cropFile.path.toString());
                        controller.update();
                      }
                    }
                    return;
                  } else {
                    // settingPopup(context, "photo libraray");
                  }
                }),
          ]).marginOnly(left: 20, right: 20),
          SizedBox(height: 20.h),
          GetBuilder<UploadPostController>(builder: (controller) {
            return file != null
                ? Stack(
                    alignment: AlignmentDirectional.center,
                    children: [
                      Image.file(
                        File(file!.path),
                        fit: BoxFit.cover,
                        height: 250.h,
                        width: MediaQuery.of(context).size.width,
                      ),
                      Positioned(
                          right: 10,
                          top: 10,
                          child: InkWell(
                              onTap: () {
                                file = null;
                                controller.update();
                              },
                              child: const Padding(
                                  padding: EdgeInsets.only(left: 5, bottom: 5),
                                  child: Icon(Icons.delete_forever_rounded,
                                      size: 20,
                                      color: CustomColors.errorRedColor)))),
                    ],
                  )
                : const Offstage();
          }),
          SizedBox(
            height: 10.h,
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 35.h),
                alignment: Alignment.center,
                foregroundColor: Colors.white,
                backgroundColor: Colors.black),
            onPressed: () async {
              if (userClothingCategoryId == null) {
                CustomSnackbars.showInfoSnackbar("Please select category");
                return;
              }
              if (file == null) {
                CustomSnackbars.showInfoSnackbar("Please select image");
                return;
              }
              if (file != null) {
                setState(() {
                  isRemoveImgBgGenerating = true;
                });
                var request = http.MultipartRequest(
                    "POST", Uri.parse("https://api.remove.bg/v1.0/removebg"));
                request.files.add(await http.MultipartFile.fromPath(
                    "image_file", file?.path ?? ""));
                request.headers
                    .addAll({"X-API-Key": "LoUGbwJKCHesAeDFB8VX4yma"});
                final response = await request.send();
                if (response.statusCode == 200 || response.statusCode == 201) {
                  http.Response imgRes =
                      await http.Response.fromStream(response);
                  setState(() {
                    isRemoveImgBgGenerating = false;
                  });
                  Get.to(() => UploadsCategoryScreen(
                        clientId: widget.clientId,
                        userClothingCategoryId: userClothingCategoryId,
                        file: File(file!.path),
                        fileName: file!.name,
                        uploadImage: imgRes.bodyBytes,
                      ));
                } else {
                  setState(() {
                    isRemoveImgBgGenerating = false;
                  });
                  CustomSnackbars.showErrorSnackbar("Cannot Remove Background");
                  // throw Exception(
                  //     "Error occurred with response ${response.statusCode}");
                }
              } else {
                CustomSnackbars.showErrorSnackbar('Please Select Image');
              }
            },
            child: isRemoveImgBgGenerating
                ? loader()
                : Text(
                    "Add",
                    style: CustomTextStyle.robotoMediumTextStyle(fontSize: 16),
                  ),
          ).paddingSymmetric(horizontal: 20.w)
        ],
      ),
    );
  }
}
