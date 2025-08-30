import 'package:defalcor/models/user_login_model.dart';
import 'package:defalcor/routes/route_name.dart';
import 'package:defalcor/utils/text_style.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

Widget loader({Color color = Colors.white, double radius = 15}) {
  return CupertinoActivityIndicator(
    color: color,
    radius: radius.sp,
  );
}

final box = GetStorage();

int getUserId() {
  Map<String, dynamic> jsonMap = box.read('user');
  UserLoginModal loggedInUser = UserLoginModal.fromJson(jsonMap);

  return loggedInUser.user!.id!;
}

UserLoginModalUser getUserData() {
  Map<String, dynamic> jsonMap = box.read('user');
  UserLoginModal loggedInUser = UserLoginModal.fromJson(jsonMap);
  return loggedInUser.user!;
}

String getRefreshToken() {
  Map<String, dynamic> jsonMap = box.read('user');
  UserLoginModal loggedInUser = UserLoginModal.fromJson(jsonMap);
  return loggedInUser.refreshToken!;
}

String getAccessToken() {
  Map<String, dynamic> jsonMap = box.read('user');
  UserLoginModal loggedInUser = UserLoginModal.fromJson(jsonMap);
  return loggedInUser.accessToken!;
}

settingPopup(BuildContext context, String access) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: Colors.white,
      title: Text(
        "You previously denied access to the $access. To enable it, please go to your device settings and allow $access access for Defalcor.",
        style: CustomTextStyle.robotoRegularTextStyle(fontSize: 16),
      ),
      actions: [
        TextButton(
            onPressed: () {
              Get.back();
            },
            child: Text(
              "Cancel",
              style: CustomTextStyle.robotoMediumTextStyle(
                  fontSize: 16, textColor: Colors.red),
            )),
        TextButton(
            onPressed: () {
              Get.back();
              openAppSettings();
            },
            child: Text(
              "Go to Setting",
              style: CustomTextStyle.robotoMediumTextStyle(
                  fontSize: 16, textColor: Colors.green),
            ))
      ],
    ),
  );
}

logout() {
  box.write("isLogin", false);
  box.write("user", null);
  Get.offAllNamed(RouteName.loginScreen);
}

io.Socket? socket;
