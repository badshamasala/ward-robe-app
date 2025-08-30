import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomSnackbars {
  static void showSuccessSnackbar(String msg,
      {String title = "Success", int seconds = 2}) {
    Get.closeAllSnackbars();
    Get.snackbar(
      title,
      msg,
      backgroundColor: Colors.green,
      colorText: Colors.white70,
      icon: const Icon(
        Icons.check,
        color: Colors.white,
      ),
      shouldIconPulse: false,
      animationDuration: Duration(seconds: seconds),
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(6),
    );
  }

  static void showErrorSnackbar(String msg,
      {String title = "Error",
      int seconds = 2,
      SnackPosition position = SnackPosition.BOTTOM}) {
    Get.closeAllSnackbars();
    Get.snackbar(
      title,
      msg,
      backgroundColor: Colors.red.withOpacity(0.9),
      colorText: Colors.white,
      icon: const Icon(
        Icons.error,
        color: Colors.white,
      ),
      shouldIconPulse: false,
      animationDuration: Duration(seconds: seconds),
      snackPosition: position,
      margin: const EdgeInsets.all(6),
    );
  }

  static void showInfoSnackbar(String msg,
      {String title = "Action Failed", int seconds = 0}) {
    Get.closeAllSnackbars();
    Get.snackbar(
      title,
      msg,
      backgroundColor: Colors.lightBlue,
      colorText: Colors.white,
      icon: const Icon(
        Icons.error,
        color: Colors.white,
      ),
      shouldIconPulse: false,
      animationDuration: Duration(seconds: seconds),
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(6),
    );
  }

  static void showCancelSnackbar(String msg,
      {String title = "",
      int seconds = 2,
      SnackPosition position = SnackPosition.BOTTOM}) {
    Get.closeAllSnackbars();
    Get.snackbar(
      padding: const EdgeInsets.all(5),
      "Payment Cancelled",
      "Please try again.",
      backgroundColor: Colors.red,
      colorText: Colors.white,
      icon: const Icon(
        Icons.error,
        color: Colors.white,
      ),
      shouldIconPulse: false,
      animationDuration: Duration(seconds: seconds),
      snackPosition: position,
      margin: const EdgeInsets.all(6),
    );
  }
}
