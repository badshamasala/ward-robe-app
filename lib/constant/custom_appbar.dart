import 'package:defalcor/constant/textfieldwidget.dart';
import 'package:defalcor/utils/images_path.dart';
import 'package:defalcor/utils/utils_method.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../utils/custom_colors.dart';
import '../utils/text_style.dart';
import 'base_image_network.dart';
import 'page_manager.dart';
import 'service_locator.dart';

// ignore: must_be_immutable
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String leadingIcon, title;
  final VoidCallback isBackBtnOnPressed;
  final VoidCallback trailingOnPressed, onPressed;
  final VoidCallback? payClick;
  final bool? centerTitle;
  final bool? isAction;
  Widget? btnChild = const SizedBox();
  PreferredSize? bottom;
  final bool showBackIcon,
      isBackBtnVisible,
      isTitleVisible,
      isProfilePic,
      isPayShow,
      isBtnShow,
      isTitleCenter;

  CustomAppBar(
      {super.key,
      required this.leadingIcon,
      required this.title,
      required this.isBackBtnOnPressed,
      required this.trailingOnPressed,
      this.centerTitle,
      this.bottom,
      this.isAction = true,
      this.showBackIcon = true,
      this.isTitleVisible = true,
      this.isBackBtnVisible = true,
      this.isTitleCenter = false,
      this.isProfilePic = true,
      this.isBtnShow = false,
      this.isPayShow = false,
      required this.onPressed,
      this.payClick,
      this.btnChild});

  @override
  Widget build(BuildContext context) {
    final pageManager = getIt<PageManager>();
    return AppBar(
        backgroundColor: CustomColors.whiteColor,
        elevation: 0,
        scrolledUnderElevation: 0.0,
        automaticallyImplyLeading: false,
        centerTitle: isTitleCenter,
        title: Row(
          children: [
            isBackBtnVisible
                ? InkWell(
                    onTap: isBackBtnOnPressed,
                    child: Container(
                      height: 40,
                      width: 40,
                      decoration: const BoxDecoration(
                          color: Colors.black, shape: BoxShape.circle),
                      child: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                      ),
                    ))
                : const SizedBox.shrink(),
            isBackBtnVisible
                ? Container(
                    width: 20,
                  )
                : const SizedBox.shrink(),
            isTitleVisible
                ? Text(
                    title,
                    style: CustomTextStyle.robotoSemiBoldTextStyle(
                      fontSize: 18,
                    ).copyWith(
                        fontWeight: FontWeight.w600,
                        color: CustomColors.blackColor),
                  )
                : const SizedBox.shrink(),
            const Spacer(),
          ],
        ),
        actions: [
          isProfilePic
              ? ValueListenableBuilder(
                  valueListenable: pageManager.profileImage,
                  builder: (context, String profileImage, child) {
                    // if (profileImage != '' && profileImage.isNotEmpty) {
                    return BaseImageNetwork(
                        link: profileImage,
                        height: 40,
                        width: 40,
                        fit: BoxFit.cover,
                        borderRadius: 100,
                        borderColor: CustomColors.blackColor,
                        boxDecoration: true,
                        errorWidget: const Icon(Icons.person,
                            size: 30, color: CustomColors.whiteColor));
                  })
              : const SizedBox.shrink(),
          isPayShow ? const SizedBox(width: 10) : const SizedBox.shrink(),
          isPayShow
              ? InkWell(
                  onTap: payClick,
                  child: Image.asset(ImagesPath.sendMoneyIC, height: 40),
                )
              : const SizedBox.shrink(),
          isProfilePic ? const SizedBox(width: 20) : const SizedBox.shrink(),
          isBtnShow
              ? TextButton(onPressed: onPressed, child: btnChild!)
              : const SizedBox.shrink(),
        ],
        bottom: bottom ??
            PreferredSize(
              preferredSize: const Size.fromHeight(4.0),
              child: Container(
                color: CustomColors.dividerColor,
                height: 1.5,
                width: mediaQueryWidth(context, 1),
              ),
            ));
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

// ignore: must_be_immutable
class CustomAppBarSearch extends StatelessWidget
    implements PreferredSizeWidget {
  final VoidCallback isBackBtnOnPressed;
  final VoidCallback trailingOnPressed, onPressed;
  final VoidCallback? onTap;
  final void Function(String)? onChanged;
  final bool? centerTitle;
  final bool? isAction, readOnly;
  TextEditingController expController;
  void Function(String)? onFieldSubmitted;
  Widget? btnChild = const SizedBox();
  final bool showBackIcon,
      isBackBtnVisible,
      isTitleVisible,
      isProfilePic,
      isBtnShow,
      isTitleCenter;

  CustomAppBarSearch(
      {super.key,
      required this.isBackBtnOnPressed,
      required this.trailingOnPressed,
      required this.expController,
      this.onTap,
      this.onChanged,
      this.centerTitle,
      this.onFieldSubmitted,
      this.isAction = true,
      this.showBackIcon = true,
      this.isTitleVisible = true,
      this.isBackBtnVisible = true,
      this.isTitleCenter = false,
      this.isProfilePic = true,
      this.isBtnShow = false,
      this.readOnly,
      required this.onPressed,
      this.btnChild});

  @override
  Widget build(BuildContext context) {
    return AppBar(
        backgroundColor: CustomColors.transparentColor,
        elevation: 0,
        scrolledUnderElevation: 0.0,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            isBackBtnVisible
                ? InkWell(
                    onTap: isBackBtnOnPressed,
                    child: Container(
                      height: 40,
                      width: 40,
                      decoration: const BoxDecoration(
                          color: Colors.black, shape: BoxShape.circle),
                      child: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                      ),
                    ))
                : const SizedBox.shrink(),
            isBackBtnVisible
                ? Container(
                    width: 20,
                  )
                : const SizedBox.shrink(),
            isTitleVisible
                ? Expanded(
                    child: TextFieldSearchWidget(
                    onTap: onTap,
                    fillColor: CustomColors.textFieldBGColor,
                    borderColor: CustomColors.textFieldBGColor,
                    focusedBorder: CustomColors.textFieldBGColor,
                    borderWidth: 0,
                    hintText: 'Explore',
                    readOnly: readOnly,
                    controller: expController,
                    onChanged: onChanged,
                    sufficIcon: GestureDetector(
                        onTap: onPressed,
                        child: const Icon(
                          Icons.search,
                          color: Color(0xFF323436),
                          size: 30,
                        )),
                    onFieldSubmitted: onFieldSubmitted,
                    borderRadius: const BorderRadius.all(Radius.circular(32)),
                  ))
                : const SizedBox.shrink()
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4.0),
          child: Container(
            color: CustomColors.dividerColor,
            height: 1.5,
            width: mediaQueryWidth(context, 1),
          ),
        )).marginOnly(left: 0, right: 0);
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
