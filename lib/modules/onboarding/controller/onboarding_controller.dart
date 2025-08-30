import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/images_path.dart';

class OnBoardingController extends GetxController {
  Rx<PageController> pageController = PageController().obs;
  RxInt currentPage = 0.obs;

  List<String> lottieFiles = [
    ImagesPath.onBoarding1,
    ImagesPath.onBoarding2,
    ImagesPath.onBoarding3,
  ];

  List<Map<String, dynamic>> onboardingTextList = [
    {
      "title": "Find Your Partner With Us",
      "title1": "Commence",
      "description": "Join us and socialise with millions of people."
    },
    {
      "title": "Interact Around The World",
      "title1": "rêve",
      "description": "Send direct message to your matches"
    },
    {
      "title": "More Profiles, More Dates",
      "title1": "secrètes",
      "description": "Connecting you with more profiles"
    }
  ];
}
