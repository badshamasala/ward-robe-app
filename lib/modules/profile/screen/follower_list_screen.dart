import 'package:defalcor/constant/custom_appbar.dart';
import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/modules/profile/controller/profile_controller.dart';
import 'package:defalcor/modules/profile/screen/others_profile_screen.dart';
import 'package:defalcor/utils/images_path.dart';
import 'package:defalcor/utils/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import '../../../utils/custom_colors.dart';

class Followers extends StatefulWidget {
  final int id;
  const Followers({super.key, required this.id});

  @override
  State<Followers> createState() => _FollowersState();
}

class _FollowersState extends State<Followers> {
  ProfileController controller = Get.find<ProfileController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.getFollowers(widget.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        leadingIcon: "",
        title: "Followers",
        isBackBtnOnPressed: () {
          Get.back();
        },
        trailingOnPressed: () {},
        onPressed: () {},
        isProfilePic: false,
      ),
      body: GetBuilder<ProfileController>(builder: (controller) {
        if (controller.isFollowerLoading) {
          return Center(child: loader(color: Colors.black));
        }
        if (controller.followers?.userFollowers == null ||
            (controller.followers!.userFollowers!.isEmpty)) {
          return Center(
              child: Text(
            "No Available Followers",
            style: CustomTextStyle.robotoLightTextStyle(fontSize: 15),
          ));
        }
        return ListView.separated(
          separatorBuilder: (context, index) => SizedBox(
            height: 10.h,
          ),
          padding: EdgeInsets.only(
              left: 15.w, right: 15.w, top: 20.h, bottom: 100.h),
          itemCount: controller.followers?.userFollowers?.length ?? 0,
          itemBuilder: (context, index) {
            final item = controller.followers?.userFollowers?[index]?.follower;

            return ListTile(
              onTap: () {
                Get.to(() => OtherProfileScreen(
                      id: item.id!,
                    ));
              },
              tileColor: CustomColors.pageBackground,
              leading: (item?.profilePicture == null)
                  ? CircleAvatar(
                      radius: 14.sp,
                      backgroundColor: Colors.white,
                      child: const Icon(
                        Icons.person,
                        color: Colors.grey,
                      ))
                  : CircleAvatar(
                      radius: 14.sp,
                      backgroundColor: Colors.black,
                      backgroundImage: NetworkImage(
                        item!.profilePicture!,
                      ),
                    ),
              title: Row(
                children: [
                  Text(item?.username ?? ""),
                  item!.isStylist!
                      ? SvgPicture.asset(ImagesPath.stylist)
                          .paddingOnly(left: 10.w)
                      : const Offstage()
                ],
              ),
              trailing: const Offstage(),
            );
          },
        );
      }),
    );
  }
}
