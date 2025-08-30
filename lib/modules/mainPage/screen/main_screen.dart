// ignore_for_file: deprecated_member_use

import 'package:animated_notch_bottom_bar/animated_notch_bottom_bar/animated_notch_bottom_bar.dart';
import 'package:defalcor/modules/inbox/screen/inbox_screen.dart';
import 'package:defalcor/modules/profile/screen/profile_screen.dart';
import 'package:defalcor/utils/custom_colors.dart';
import 'package:defalcor/utils/images_path.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../../explore/screen/explore_search_screen.dart';
import '../../home/screen/home_screen.dart';
import '../../upload_post/screen/uploads_post_screen.dart';
import '../controller/main_controller.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late final MainController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.find<MainController>();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Widget _getScreen(int index) {
    switch (index) {
      case 0:
        return const HomeScreen();
      case 1:
        return const ExploreScreen();
      case 2:
        return const UploadPostScreen();
      case 3:
        return const InboxScreen();
      case 4:
        return const ProfileScreen();
      default:
        return const HomeScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        alignment: AlignmentDirectional.bottomCenter,
        children: [
          Obx(() {
            return _getScreen(controller.selectedIndex.value);
          }),
          bottomNavBar(),
        ],
      ),
    );
  }

  bottomNavBar() {
    return GetBuilder<MainController>(
        builder: (controller) => LayoutBuilder(
              builder: (context, constraints) {
                return AnimatedNotchBottomBar(
                  kIconSize: 20.sp,
                  kBottomRadius: 20.sp,
                  notchBottomBarController: controller.notchBottomBarController,
                  color: CustomColors.blackColor,
                  showLabel: false,
                  notchColor: Colors.black,
                  removeMargins: false,
                  bottomBarWidth: constraints.maxWidth * 0.9,
                  showShadow: false,
                  durationInMilliSeconds: 300,
                  bottomBarItems: [
                    BottomBarItem(
                      inActiveItem: SvgPicture.asset(
                        ImagesPath.tab1,
                      ),
                      activeItem: SvgPicture.asset(ImagesPath.tab1),
                    ),
                    BottomBarItem(
                      inActiveItem: SvgPicture.asset(ImagesPath.tab2),
                      activeItem: SvgPicture.asset(ImagesPath.tab2),
                    ),
                    BottomBarItem(
                      inActiveItem: SvgPicture.asset(ImagesPath.tab3),
                      activeItem: SvgPicture.asset(ImagesPath.tab3),
                    ),
                    BottomBarItem(
                      inActiveItem: Icon(
                        Icons.chat_bubble_outline_outlined,
                        color: Colors.white,
                        size: 20.sp,
                      ),
                      activeItem: Icon(
                        Icons.chat_bubble_outline_outlined,
                        color: Colors.white,
                        size: 20.sp,
                      ),
                    ),
                    BottomBarItem(
                      inActiveItem: SvgPicture.asset(ImagesPath.tab5),
                      activeItem: SvgPicture.asset(ImagesPath.tab5),
                    ),
                  ],
                  onTap: (index) {
                    controller.selectedIndex.value = index;
                    controller.update();
                  },
                );
              },
            ));
  }
}
