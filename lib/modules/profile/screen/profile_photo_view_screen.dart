import 'package:defalcor/models/user_profile_modal.dart';
import 'package:defalcor/utils/utils_method.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../constant/base_image_network.dart';
import '../../../constant/custom_appbar.dart';

class ProfilePictureView extends StatefulWidget {
  final UserProfileModal currentUser;

  const ProfilePictureView({super.key, required this.currentUser});

  @override
  State<ProfilePictureView> createState() => _ProfilePictureViewState();
}

class _ProfilePictureViewState extends State<ProfilePictureView> {
  late UserProfileModal user;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    user = widget.currentUser;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: CustomAppBar(
          title: 'Profile Picture',
          leadingIcon: '',
          isProfilePic: false,
          isBackBtnOnPressed: () {
            Navigator.of(context).pop();
          },
          trailingOnPressed: () {},
          onPressed: () {},
        ),
        body: Center(
            child: BaseImageNetwork(
          link: user.user?.profilePicture ?? '',
          boxShape: BoxShape.rectangle,
          height: mediaQueryHeight(context, 1) / 3,
          width: mediaQueryWidth(context, 1) / 3,
          fit: BoxFit.fill,
        ).marginOnly(left: 20, right: 20)));
  }
}
