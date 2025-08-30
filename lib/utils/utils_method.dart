import 'dart:developer';
import 'dart:io';
import 'package:defalcor/utils/custom_snackbar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import 'custom_colors.dart';

double mediaQueryWidth(BuildContext context, double width) {
  return MediaQuery.of(context).size.width * width;
}

double mediaQueryHeight(BuildContext context, double height) {
  return MediaQuery.of(context).size.height * height;
}

Future<CroppedFile?> cropImage(File imageFile,
    {CropAspectRatioPreset aspectRatioPresets = CropAspectRatioPreset.original,
    CropAspectRatioPreset initAspectRatio =
        CropAspectRatioPreset.original}) async {
  CroppedFile? croppedFile;
  await ImageCropper().cropImage(
    sourcePath: imageFile.path,
    uiSettings: [
      AndroidUiSettings(
          toolbarTitle: 'Cropper',
          activeControlsWidgetColor: Colors.black,
          toolbarColor: CustomColors.whiteColor,
          toolbarWidgetColor: Colors.black,
          initAspectRatio: initAspectRatio,
          lockAspectRatio: true),
      IOSUiSettings(
          title: 'Cropper',
          rotateButtonsHidden: true,
          aspectRatioLockEnabled: true),
    ],
  ).then((value) {
    croppedFile = value;
  });
  return croppedFile;
}

Future<XFile?> getImageFromCamera() async {
  final picker = ImagePicker();
  final pickedFile =
      await picker.pickImage(source: ImageSource.camera, imageQuality: 50);
  if (pickedFile != null) {
    // image = File(pickedFile.path);
    return pickedFile;
  } else {
    log('No image selected.');
    return null;
  }
}

Future<XFile?> getImageFromGallery() async {
  final picker = ImagePicker();
  final XFile? pickedFile;
  pickedFile =
      await picker.pickImage(source: ImageSource.gallery, imageQuality: 50);
  if (pickedFile != null) {
    return pickedFile;
  } else {
    if (kDebugMode) {
      print('No image selected.');
    }
    return null;
  }
}

Future<XFile?> getVideoFromCamera() async {
  final picker = ImagePicker();
  final XFile? pickedFile;
  pickedFile = await picker.pickVideo(
      source: ImageSource.camera, maxDuration: const Duration(seconds: 10));
  if (pickedFile != null) {
    return pickedFile;
  } else {
    if (kDebugMode) {
      print('No video selected.');
    }
    return null;
  }
}

Future<XFile?> getVideoFromGallery(BuildContext context) async {
  try {
    final picker = ImagePicker();
    final XFile? pickedFile;
    pickedFile = await picker.pickVideo(
        source: ImageSource.gallery, maxDuration: const Duration(seconds: 10));
    if (pickedFile != null) {
      final controller = VideoPlayerController.file(File(pickedFile.path));
      await controller.initialize(); // Load metadata

      final duration = controller.value.duration;
      controller.dispose(); // Clean up

      if (duration.inSeconds > 10) {
        CustomSnackbars.showInfoSnackbar("Please select video max 10 seconds");
        return null;
      }
      return pickedFile;
    } else {
      if (kDebugMode) {
        print('No video selected.');
      }
      return null;
    }
  } catch (e) {
    log("------getVideoFromGaller method ----$e");
  }
  return null;
}
