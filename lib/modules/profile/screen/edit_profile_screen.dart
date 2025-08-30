import 'dart:io';
import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/modules/profile/controller/profile_controller.dart';
import 'package:defalcor/services/services.dart';
import 'package:defalcor/utils/custom_snackbar.dart';
import 'package:defalcor/utils/utils_method.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shimmer/shimmer.dart';

import '../../../constant/base_card.dart';
import '../../../constant/custom_appbar.dart';
import '../../../constant/custom_button.dart';
import '../../../constant/textfieldwidget.dart';
import '../../../utils/custom_colors.dart';
import '../../../utils/text_style.dart';

class EditProfileScreen extends StatefulWidget {
  final ProfileController controller;
  const EditProfileScreen({super.key, required this.controller});

  @override
  State<EditProfileScreen> createState() => EditProfileScreenState();
}

class EditProfileScreenState extends State<EditProfileScreen> {
  ValueNotifier<bool> isImageUpload = ValueNotifier(true);
  ValueNotifier<String> isNewImageUpload = ValueNotifier('');

  final editProfileFormKey = GlobalKey<FormState>();

  final FocusNode fullNameFocusNode = FocusNode(),
      userNameFocusNode = FocusNode(),
      bioFocusNode = FocusNode(),
      emailFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    widget.controller.fullNameController.text =
        widget.controller.userProfile?.user?.name ?? '';
    widget.controller.userNameController.text =
        widget.controller.userProfile?.user?.username ?? '';
    widget.controller.emailController.text =
        widget.controller.userProfile?.user?.email ?? '';
    widget.controller.bioController.text =
        widget.controller.userProfile?.user?.bio ?? '';
    widget.controller.selectedCityId =
        widget.controller.userProfile?.user?.cityId;
    widget.controller.selectedGender =
        widget.controller.userProfile?.user?.gender;
  }

  @override
  void dispose() {
    isImageUpload.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // resizeToAvoidBottomInset: false,
      appBar: CustomAppBar(
        isProfilePic: false,
        title: 'Edit Profile',
        leadingIcon: '',
        isBackBtnOnPressed: () {
          Navigator.of(context).pop();
        },
        trailingOnPressed: () {},
        onPressed: () {},
      ),
      body: GetBuilder<ProfileController>(builder: (controller) {
        if (widget.controller.isUserProfileLoading) {
          return Center(child: loader(color: Colors.black));
        }
        return SingleChildScrollView(
          reverse: true,
          child: Form(
            key: editProfileFormKey,
            child: Column(
              children: [
                const SizedBox(height: 20),
                Center(
                    child: Stack(
                  clipBehavior: Clip.none,
                  alignment: AlignmentDirectional.center,
                  children: <Widget>[
                    Container(
                        width: mediaQueryWidth(context, 0.32),
                        // Width of the container
                        height: mediaQueryWidth(context, 0.32),
                        // Height of the container
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          // Make it a circle
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.red,
                              Colors.indigo
                            ], // Gradient colors
                          ),
                        )),
                    Container(
                      width: mediaQueryWidth(context, 0.3),
                      height: mediaQueryWidth(context, 0.3),
                      decoration: const BoxDecoration(
                          shape: BoxShape.circle, color: Colors.white),
                      child: userCircleAvatarImage(),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: InkWell(
                        onTap: () {
                          _addPictureFromCameraOrGallery(context);
                        },
                        child: Container(
                            width: 30.w,
                            height: 30.h,
                            decoration: BoxDecoration(
                                border:
                                    Border.all(color: Colors.white, width: 2),
                                shape: BoxShape.circle,
                                color: Colors.indigo),
                            child: Icon(
                              Icons.add,
                              color: Colors.white,
                              size: 16.sp,
                            )),
                      ),
                    ),
                  ],
                )),
                SizedBox(height: 10.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      width: MediaQuery.of(context).size.width / 2.5,
                      child: TextFieldWidget(
                        height: 45,
                        borderRadius: BorderRadius.circular(32),
                        margin: const EdgeInsets.symmetric(vertical: 10),
                        borderWidth: 1,
                        controller: widget.controller.fullNameController,
                        focusNode: fullNameFocusNode,
                        labelText: 'Name',
                        maxLength: 50,
                        readOnly: false,
                        isEmail: false,
                        inputAction: TextInputAction.next,
                        onFieldSubmitted: (val) {
                          FocusScope.of(context)
                              .requestFocus(userNameFocusNode);
                        },
                        validationMessage: 'Please Enter Valid Name',
                        onTap: () {},
                        hintText: '',
                      ),
                    ),
                    SizedBox(
                      width: MediaQuery.of(context).size.width / 2.5,
                      child: TextFieldWidget(
                        height: 45,
                        borderRadius: BorderRadius.circular(32),
                        margin: const EdgeInsets.symmetric(vertical: 10),
                        borderWidth: 1,
                        controller: widget.controller.userNameController,
                        focusNode: userNameFocusNode,
                        labelText: 'User Name',
                        maxLength: 50,
                        readOnly: false,
                        isEmail: false,
                        inputAction: TextInputAction.next,
                        onFieldSubmitted: (val) {
                          FocusScope.of(context).requestFocus(emailFocusNode);
                        },
                        validationMessage: 'Please Enter Valid Name',
                        onTap: () {},
                        hintText: '',
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                TextFieldWidget(
                  height: 45,
                  borderRadius: BorderRadius.circular(32),
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  borderWidth: 1,
                  controller: widget.controller.emailController,
                  focusNode: emailFocusNode,
                  labelText: 'Email',
                  maxLength: 50,
                  readOnly: false,
                  isEmail: true,
                  inputAction: TextInputAction.next,
                  onFieldSubmitted: (val) {
                    FocusScope.of(context).requestFocus(bioFocusNode);
                  },
                  validationMessage: 'Please Enter Valid Email',
                  onTap: () {},
                  hintText: '',
                ),
                SizedBox(height: 10.h),
                TextFieldWidget(
                  height: 45,
                  borderRadius: BorderRadius.circular(32),
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  borderWidth: 1,
                  controller: widget.controller.bioController,
                  focusNode: bioFocusNode,
                  labelText: 'Bio',
                  maxLength: 50,
                  readOnly: false,
                  isEmail: false,
                  inputAction: TextInputAction.next,
                  onFieldSubmitted: (val) {
                    // FocusScope.of(context).requestFocus(bioFocusNode);
                  },
                  validationMessage: 'Please Enter Valid Email',
                  onTap: () {},
                  hintText: '',
                ),
                SizedBox(height: 10.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      width: MediaQuery.of(context).size.width / 2.5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Gender",
                            style: CustomTextStyle.robotoRegularTextStyle(
                                fontSize: 12),
                          ),
                          DropdownButtonFormField2<String>(
                            isExpanded: true,
                            isDense: true,
                            value: widget.controller.selectedGender,
                            hint: const Text('Select Gender'),
                            dropdownStyleData: DropdownStyleData(
                                elevation: 5,
                                decoration: BoxDecoration(
                                    color: Colors.white,
                                    border: Border.all(
                                        color: const Color(0xff050315)),
                                    borderRadius:
                                        BorderRadius.circular(10.sp))),
                            iconStyleData: const IconStyleData(
                                icon: Icon(Icons.keyboard_arrow_down),
                                iconDisabledColor: CustomColors.blackColor,
                                iconEnabledColor: CustomColors.blackColor),
                            items: widget.controller.genderlist
                                .map((item) => DropdownMenuItem(
                                      value: item,
                                      child: Text(
                                        item.toUpperCase(),
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w500,
                                            color: CustomColors.blackColor
                                            /*  fontSize: 18.sp */
                                            ),
                                      ),
                                    ))
                                .toList(),
                            onChanged: (newValue) {
                              widget.controller.selectedGender = newValue;
                              widget.controller.update();
                            },
                            decoration: InputDecoration(
                              isDense: true,

                              hintStyle: TextStyle(fontSize: 10.sp),
                              // The decoration to apply to the field
                              focusColor: CustomColors.priceColor,
                              border: OutlineInputBorder(
                                  borderSide: const BorderSide(
                                      color: Color(0xff050315)),
                                  borderRadius: BorderRadius.circular(10.sp)),
                              focusedBorder: OutlineInputBorder(
                                borderSide:
                                    const BorderSide(color: Color(0xff050315)),
                                borderRadius: BorderRadius.circular(10.sp),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: MediaQuery.of(context).size.width / 2.5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "City",
                            style: CustomTextStyle.robotoRegularTextStyle(
                                fontSize: 12),
                          ),
                          DropdownButtonFormField2<int>(
                            isExpanded: true,
                            isDense: true,
                            value: widget.controller.selectedCityId,
                            hint: const Text('Select City'),
                            dropdownStyleData: DropdownStyleData(
                                elevation: 5,
                                decoration: BoxDecoration(
                                    color: Colors.white,
                                    border: Border.all(
                                        color: const Color(0xff050315)),
                                    borderRadius:
                                        BorderRadius.circular(10.sp))),
                            iconStyleData: const IconStyleData(
                                icon: Icon(Icons.keyboard_arrow_down),
                                iconDisabledColor: CustomColors.blackColor,
                                iconEnabledColor: CustomColors.blackColor),
                            items: widget.controller.cities!.cities!
                                .map((item) => DropdownMenuItem(
                                      value: item?.id,
                                      child: Text(
                                        item?.cityNameEn ?? "",
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w500,
                                            color: CustomColors.blackColor
                                            /*  fontSize: 18.sp */
                                            ),
                                      ),
                                    ))
                                .toList(),
                            onChanged: (newValue) {
                              widget.controller.selectedCityId = newValue;
                              widget.controller.update();
                            },
                            decoration: InputDecoration(
                              isDense: true,
                              hintStyle: TextStyle(fontSize: 10.sp),
                              focusColor: CustomColors.priceColor,
                              border: OutlineInputBorder(
                                  borderSide: const BorderSide(
                                      color: Color(0xff050315)),
                                  borderRadius: BorderRadius.circular(10.sp)),
                              focusedBorder: OutlineInputBorder(
                                borderSide:
                                    const BorderSide(color: Color(0xff050315)),
                                borderRadius: BorderRadius.circular(10.sp),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20.h),
                Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 20, vertical: 20),
                  width: MediaQuery.of(context).size.width,
                  child: baseCard(
                    borderWidth: 1,
                    firstContainerLeftPadding: 0,
                    firstContainerRightPadding: 0,
                    firstContainerTopPadding: 0,
                    firstContainerBottomPadding: 0,
                    color: CustomColors.primaryColor,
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
                        onPressed: () async {
                          if (editProfileFormKey.currentState!.validate()) {
                            widget.controller.editProfile();
                          }
                        },
                        child: Center(
                            child: widget.controller.isEditProfileLoading
                                ? loader()
                                : Text("Update",
                                    style:
                                        CustomTextStyle.robotoRegularTextStyle(
                                                fontSize: 18)
                                            .copyWith(
                                                fontSize: 16,
                                                color:
                                                    CustomColors.whiteColor)))),
                  ),
                ),
              ],
            ).marginOnly(left: 20, right: 20),
          ),
        );
      }),
    );
  }

  void _addPictureFromCameraOrGallery(BuildContext context) {
    showCupertinoModalPopup<void>(
      context: context,
      barrierColor: CustomColors.blackColor.withOpacity(0.70),
      builder: (BuildContext context) => CupertinoActionSheet(
        title: Text('Select Image '.tr,
            style: CustomTextStyle.robotoMediumTextStyle(
                fontSize: 19, textColor: CustomColors.blackColor)),
        cancelButton: Container(
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: CustomColors.whiteColor, width: 2)),
            child: CupertinoActionSheetAction(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text(
                'Cancel'.tr,
                style: CustomTextStyle.robotoMediumTextStyle(
                        fontSize: 16, textColor: CustomColors.blackColor)
                    .copyWith(fontWeight: FontWeight.w600),
              ),
            )),
        actions: <CupertinoActionSheetAction>[
          CupertinoActionSheetAction(
              onPressed: () async {
                Navigator.of(context).pop();
                final status = await Permission.photos.request();

                if (status == PermissionStatus.granted) {
                  final res = await getImageFromGallery();
                  if (res != null) {
                    CroppedFile? chooseFile = await cropImage(File(res.path),
                        initAspectRatio: CropAspectRatioPreset.square,
                        aspectRatioPresets: CropAspectRatioPreset.square);

                    String type =
                        chooseFile!.path.split('.').last.toLowerCase();
                    Map<String, dynamic> mediaBody = {
                      "file_name": res.name,
                      "file_type": "image/$type"
                    };

                    final mediaResponse =
                        await Services.getMediaUploadUrl(mediaBody);

                    if (mediaResponse.statusCode == 200) {
                      // final decodedReponse = jsonDecode(mediaResponse.body);

                      File imageFile = File(chooseFile.path);
                      List<int> imageBytes = await imageFile.readAsBytes();

                      final uploadResponse = await Services.uploadImageToS3(
                          imageBytes, mediaResponse.data["uploadUrl"], type);

                      if (uploadResponse.statusCode == 200) {
                        Map<String, dynamic> body = {
                          "profile_picture": mediaResponse.data["fileUrl"],
                        };
                        final response =
                            await Services.updateProfile(body, getUserId());
                        if (response.statusCode == 200) {
                          CustomSnackbars.showSuccessSnackbar(
                              response.data["message"]);
                        } else {
                          CustomSnackbars.showErrorSnackbar(
                              response.data["message"]);
                        }
                      }
                    }

                    isImageUpload.value = false;
                    isNewImageUpload.value = chooseFile.path.toString();
                  }
                } else {
                  // settingPopup(context, "photo library");
                }
              },
              child: Text(
                'Take Photo From Gallery',
                style: CustomTextStyle.robotoMediumTextStyle(
                    fontSize: 16, textColor: CustomColors.blackColor),
              )),
          CupertinoActionSheetAction(
            onPressed: () async {
              Navigator.pop(context);
              final status = await Permission.camera.request();
              if (status == PermissionStatus.granted) {
                final res = await getImageFromCamera();
                if (res != null) {
                  final chooseFile = await cropImage(File(res.path),
                      initAspectRatio: CropAspectRatioPreset.square);

                  String type = chooseFile!.path.split('.').last.toLowerCase();
                  Map<String, dynamic> mediaBody = {
                    "file_name": res.name,
                    "file_type": "image/$type"
                  };

                  final mediaResponse =
                      await Services.getMediaUploadUrl(mediaBody);

                  if (mediaResponse.statusCode == 200) {
                    // final decodedReponse = jsonDecode(mediaResponse.body);

                    File imageFile = File(chooseFile.path);
                    List<int> imageBytes = await imageFile.readAsBytes();

                    final uploadResponse = await Services.uploadImageToS3(
                        imageBytes, mediaResponse.data["uploadUrl"], type);

                    if (uploadResponse.statusCode == 200) {
                      Map<String, dynamic> body = {
                        "profile_picture": mediaResponse.data["fileUrl"],
                      };
                      final response =
                          await Services.updateProfile(body, getUserId());
                      if (response.statusCode == 200) {
                        CustomSnackbars.showSuccessSnackbar(
                            response.data["message"]);
                      } else {
                        CustomSnackbars.showErrorSnackbar(
                            response.data["message"]);
                      }
                    }
                  }

                  isImageUpload.value = false;
                  isNewImageUpload.value = chooseFile.path.toString();
                } else {
                  // settingPopup(context, "camera");
                }
              }
            },
            child: Text(
              'Take Photo From Camera',
              style: CustomTextStyle.robotoMediumTextStyle(
                fontSize: 16,
                textColor: CustomColors.blackColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget userCircleAvatarImage() {
    bool hasUserPhoto =
        widget.controller.userProfile?.user?.profilePicture != null &&
            widget.controller.userProfile!.user!.profilePicture!.isNotEmpty;

    return GestureDetector(
      child: ValueListenableBuilder(
        valueListenable: isImageUpload,
        builder: (context, bool isImageUploadValue, child) => CircleAvatar(
          backgroundImage: isImageUploadValue && hasUserPhoto
              ? NetworkImage(
                  widget.controller.userProfile!.user!.profilePicture!)
              : null,
          // radius: 50,
          backgroundColor: Theme.of(context).focusColor,
          child: ClipOval(
            child: !isImageUploadValue
                ? ValueListenableBuilder(
                    valueListenable: isNewImageUpload,
                    builder: (context, String isImageUploadValue, child) =>
                        Image.file(
                          File(isImageUploadValue),
                          fit: BoxFit.cover,
                          width: mediaQueryWidth(context, 0.4),
                          height: mediaQueryHeight(context, 0.4),
                          errorBuilder: (context, error, stackTrace) {
                            return Shimmer.fromColors(
                              baseColor: Colors.grey[300]!,
                              highlightColor: Colors.grey[100]!,
                              child: Container(
                                width: mediaQueryWidth(context, 0.4),
                                height: mediaQueryHeight(context, 0.4),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            );
                          },
                        ))
                : (!hasUserPhoto
                    ? Icon(
                        Icons.person,
                        color: CustomColors.blackColor,
                        size: 80.sp,
                      )
                    : null),
          ),
        ),
      ),
    );
  }
}


// echo "# ward-robe-app" >> README.md
// git init
// git add README.md
// git commit -m "first commit"
// git branch -M main
// git remote add origin https://github.com/badshamasala/ward-robe-app.git
// git push -u origin main