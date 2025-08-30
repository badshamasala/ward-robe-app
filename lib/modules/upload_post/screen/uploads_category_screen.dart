// ignore_for_file: must_be_immutable

import 'dart:io';

import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/routes/route_name.dart';
import 'package:defalcor/services/services.dart';
import 'package:defalcor/utils/custom_snackbar.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../constant/custom_appbar.dart';
import '../../../utils/custom_colors.dart';
import '../../../utils/text_style.dart';
import '../controller/upload_post_controller.dart';

class UploadsCategoryScreen extends StatefulWidget {
  final int? clientId;
  bool? isEdit = false;
  String? categoryName = '', clotheId;
  File? file;
  int? userClothingCategoryId;
  String? fileName;
  Uint8List? uploadImage;
  UploadsCategoryScreen(
      {super.key,
      this.isEdit = false,
      this.file,
      this.userClothingCategoryId,
      this.fileName,
      this.clientId,
      this.uploadImage});

  @override
  State<UploadsCategoryScreen> createState() => UploadsCategoryScreenState();
}

class UploadsCategoryScreenState extends State<UploadsCategoryScreen> {
  final controller = Get.find<UploadPostController>();

  int? selectedSeasonId;
  int? selectedOccasionId;
  int? selectedColorId;
  int? selectedBrandId;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getDropDownValues();
  }

  bool isLoadingDropDownValues = true;
  getDropDownValues() async {
    await Future.wait([
      controller.getSeasonListData(),
      controller.getOccasionListData(),
      controller.getColorListData(),
      controller.getBrandListData()
    ]);
    setState(() {
      isLoadingDropDownValues = false;
    });
  }

  bool isImageUploading = false;
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Add Clothing',
        leadingIcon: '',
        isProfilePic: false,
        isBackBtnOnPressed: () {
          Navigator.of(context).pop();
        },
        trailingOnPressed: () {},
        onPressed: () {},
      ),
      body: SingleChildScrollView(
          child: isLoadingDropDownValues
              ? loader()
              : Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Image.memory(
                        widget.uploadImage!,
                        height: 250.h,
                        width: double.infinity,
                        fit: BoxFit.fill,
                      ),
                      const SizedBox(height: 20),
                      Text('When will you wear it?',
                          style: CustomTextStyle.robotoMediumTextStyle(
                                  fontSize: 16,
                                  textColor: CustomColors.blackColor)
                              .copyWith(fontWeight: FontWeight.w400)),
                      DropdownButtonFormField2<int>(
                        isExpanded: true,
                        value: selectedSeasonId,
                        hint: Text('Select Season'.tr),
                        dropdownStyleData: DropdownStyleData(
                            elevation: 5,
                            decoration: BoxDecoration(
                                color: Colors.white,
                                border:
                                    Border.all(color: const Color(0xff050315)),
                                borderRadius: BorderRadius.circular(10.sp))),
                        iconStyleData: const IconStyleData(
                            icon: Icon(Icons.keyboard_arrow_down),
                            iconDisabledColor: CustomColors.primaryColor,
                            iconEnabledColor: CustomColors.primaryColor),
                        items: controller.seasonList!
                            .map((item) => DropdownMenuItem(
                                  value: item?.id,
                                  child: Text(
                                    item?.seasonName ?? "",
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w500,
                                        color: CustomColors.blackColor
                                        /*  fontSize: 18.sp */
                                        ),
                                  ),
                                ))
                            .toList(),
                        onChanged: (newValue) {
                          setState(() {
                            selectedSeasonId = newValue;
                          });
                        },
                        autovalidateMode: AutovalidateMode.onUnfocus,
                        validator: (value) {
                          if (value == null) {
                            return 'please select Season'.tr;
                          }
                          return null;
                        },
                        decoration: InputDecoration(
                          isDense: true,
                          // The decoration to apply to the field
                          focusColor: CustomColors.priceColor,
                          border: OutlineInputBorder(
                              borderSide:
                                  const BorderSide(color: Color(0xff050315)),
                              borderRadius: BorderRadius.circular(20.sp)),
                          focusedBorder: OutlineInputBorder(
                            borderSide:
                                const BorderSide(color: Color(0xff050315)),
                            borderRadius: BorderRadius.circular(20.sp),
                          ),
                        ),
                      ),
                      SizedBox(height: 10.h),
                      Text('Occasions',
                          style: CustomTextStyle.robotoMediumTextStyle(
                                  fontSize: 16,
                                  textColor: CustomColors.blackColor)
                              .copyWith(fontWeight: FontWeight.w400)),
                      DropdownButtonFormField2<int>(
                        isExpanded: true,
                        value: selectedOccasionId,
                        hint: Text('Select Occasion'.tr),
                        dropdownStyleData: DropdownStyleData(
                            elevation: 5,
                            decoration: BoxDecoration(
                                color: Colors.white,
                                border:
                                    Border.all(color: const Color(0xff050315)),
                                borderRadius: BorderRadius.circular(10.sp))),
                        iconStyleData: const IconStyleData(
                            icon: Icon(Icons.keyboard_arrow_down),
                            iconDisabledColor: CustomColors.primaryColor,
                            iconEnabledColor: CustomColors.primaryColor),
                        items: controller.occasionList!
                            .map((item) => DropdownMenuItem(
                                  value: item?.id,
                                  child: Text(
                                    item?.occasionName ?? "",
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w500,
                                        color: CustomColors.blackColor
                                        /*  fontSize: 18.sp */
                                        ),
                                  ),
                                ))
                            .toList(),
                        onChanged: (newValue) {
                          setState(() {
                            selectedOccasionId = newValue;
                          });
                        },
                        autovalidateMode: AutovalidateMode.onUnfocus,
                        validator: (value) {
                          if (value == null) {
                            return 'please select Occasion'.tr;
                          }
                          return null;
                        },
                        decoration: InputDecoration(
                          isDense: true,
                          // The decoration to apply to the field
                          focusColor: CustomColors.priceColor,
                          border: OutlineInputBorder(
                              borderSide:
                                  const BorderSide(color: Color(0xff050315)),
                              borderRadius: BorderRadius.circular(20.sp)),
                          focusedBorder: OutlineInputBorder(
                            borderSide:
                                const BorderSide(color: Color(0xff050315)),
                            borderRadius: BorderRadius.circular(20.sp),
                          ),
                        ),
                      ),
                      SizedBox(height: 10.h),
                      Text('Color',
                          style: CustomTextStyle.robotoMediumTextStyle(
                                  fontSize: 16,
                                  textColor: CustomColors.blackColor)
                              .copyWith(fontWeight: FontWeight.w400)),
                      DropdownButtonFormField2<int>(
                        isExpanded: true,
                        value: selectedColorId,
                        hint: Text('Select Color'.tr),
                        dropdownStyleData: DropdownStyleData(
                            elevation: 5,
                            decoration: BoxDecoration(
                                color: Colors.white,
                                border:
                                    Border.all(color: const Color(0xff050315)),
                                borderRadius: BorderRadius.circular(10.sp))),
                        iconStyleData: const IconStyleData(
                            icon: Icon(Icons.keyboard_arrow_down),
                            iconDisabledColor: CustomColors.primaryColor,
                            iconEnabledColor: CustomColors.primaryColor),
                        items: controller.colorList!
                            .map((item) => DropdownMenuItem(
                                  value: item?.id,
                                  child: Text(
                                    item?.colorName ?? "",
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w500,
                                        color: CustomColors.blackColor
                                        /*  fontSize: 18.sp */
                                        ),
                                  ),
                                ))
                            .toList(),
                        onChanged: (newValue) {
                          setState(() {
                            selectedColorId = newValue;
                          });
                        },
                        autovalidateMode: AutovalidateMode.onUnfocus,
                        validator: (value) {
                          if (value == null) {
                            return 'please select Color'.tr;
                          }
                          return null;
                        },
                        decoration: InputDecoration(
                          isDense: true,
                          // The decoration to apply to the field
                          focusColor: CustomColors.priceColor,
                          border: OutlineInputBorder(
                              borderSide:
                                  const BorderSide(color: Color(0xff050315)),
                              borderRadius: BorderRadius.circular(20.sp)),
                          focusedBorder: OutlineInputBorder(
                            borderSide:
                                const BorderSide(color: Color(0xff050315)),
                            borderRadius: BorderRadius.circular(20.sp),
                          ),
                        ),
                      ),
                      SizedBox(height: 10.h),
                      Text('Brand',
                          style: CustomTextStyle.robotoMediumTextStyle(
                                  fontSize: 16,
                                  textColor: CustomColors.blackColor)
                              .copyWith(fontWeight: FontWeight.w400)),
                      DropdownButtonFormField2<int>(
                        isExpanded: true,
                        value: selectedBrandId,
                        hint: Text('Select Season'.tr),
                        dropdownStyleData: DropdownStyleData(
                            elevation: 5,
                            decoration: BoxDecoration(
                                color: Colors.white,
                                border:
                                    Border.all(color: const Color(0xff050315)),
                                borderRadius: BorderRadius.circular(10.sp))),
                        iconStyleData: const IconStyleData(
                            icon: Icon(Icons.keyboard_arrow_down),
                            iconDisabledColor: CustomColors.primaryColor,
                            iconEnabledColor: CustomColors.primaryColor),
                        items: controller.brandList!
                            .map((item) => DropdownMenuItem(
                                  value: item?.id,
                                  child: Text(
                                    item?.brandName ?? "",
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w500,
                                        color: CustomColors.blackColor
                                        /*  fontSize: 18.sp */
                                        ),
                                  ),
                                ))
                            .toList(),
                        onChanged: (newValue) {
                          setState(() {
                            selectedBrandId = newValue;
                          });
                        },
                        autovalidateMode: AutovalidateMode.onUnfocus,
                        validator: (value) {
                          if (value == null) {
                            return 'please select Brand'.tr;
                          }
                          return null;
                        },
                        decoration: InputDecoration(
                          isDense: true,
                          // The decoration to apply to the field
                          focusColor: CustomColors.priceColor,
                          border: OutlineInputBorder(
                              borderSide:
                                  const BorderSide(color: Color(0xff050315)),
                              borderRadius: BorderRadius.circular(20.sp)),
                          focusedBorder: OutlineInputBorder(
                            borderSide:
                                const BorderSide(color: Color(0xff050315)),
                            borderRadius: BorderRadius.circular(20.sp),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 20.h,
                      ),
                      ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              minimumSize: Size(double.infinity, 35.h),
                              alignment: Alignment.center,
                              foregroundColor: Colors.white,
                              backgroundColor: Colors.black),
                          child:
                              isImageUploading ? loader() : const Text("Save"),
                          onPressed: () async {
                            if (isImageUploading) {
                              return;
                            }
                            if (formKey.currentState!.validate()) {
                              setState(() {
                                isImageUploading = true;
                              });
                              String type = widget.file!.path
                                  .split('.')
                                  .last
                                  .toLowerCase();
                              Map<String, dynamic> mediaBody = {
                                "file_name": "clothing/${widget.fileName}",
                                "file_type": "image/$type"
                              };

                              final mediaResponse =
                                  await Services.getMediaUploadUrl(mediaBody);

                              if (mediaResponse.statusCode == 200) {
                                // final decodedReponse =
                                //     jsonDecode(mediaResponse.body);

                                // File imageFile = File(widget.file!.path);
                                // List<int> imageBytes =
                                //     await imageFile.readAsBytes();

                                final uploadResponse =
                                    await Services.uploadImageToS3(
                                        widget.uploadImage!,
                                        mediaResponse.data["uploadUrl"],
                                        type);

                                if (uploadResponse.statusCode == 200) {
                                  Map<String, dynamic> body = {
                                    "user_id": widget.clientId ?? getUserId(),
                                    "user_clothing_category_id":
                                        widget.userClothingCategoryId,
                                    "clothing_image":
                                        mediaResponse.data["fileUrl"],
                                    "season_id": selectedSeasonId,
                                    "occasion_id": selectedOccasionId,
                                    "brand_id": selectedBrandId,
                                    "color_id": selectedColorId
                                  };

                                  final response =
                                      await Services.addUserClothing(body);

                                  if (response.statusCode == 201) {
                                    setState(() {
                                      isImageUploading = false;
                                    });
                                    Get.back();
                                    Get.back();
                                    Get.toNamed(RouteName.wardRodeListScreen);
                                    CustomSnackbars.showSuccessSnackbar(
                                        "${response.data["message"]}");
                                  } else {
                                    setState(() {
                                      isImageUploading = false;
                                    });
                                    CustomSnackbars.showErrorSnackbar(
                                        "${response.data["message"]}");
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
                          })
                    ],
                  ).paddingSymmetric(horizontal: 20.w),
                )),
    );
  }
}
