import 'package:defalcor/constant/custom_appbar.dart';
import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/modules/profile/controller/profile_controller.dart';
import 'package:defalcor/utils/custom_colors.dart';
import 'package:defalcor/utils/images_path.dart';
import 'package:defalcor/utils/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

class BlockedUser extends StatefulWidget {
  const BlockedUser({super.key});

  @override
  State<BlockedUser> createState() => _BlockedUserState();
}

class _BlockedUserState extends State<BlockedUser> {
  final controller = Get.find<ProfileController>();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.getBlockedUser();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        leadingIcon: "",
        title: "Blocked Users",
        isBackBtnOnPressed: () {
          Get.back();
        },
        trailingOnPressed: () {},
        onPressed: () {},
        isProfilePic: false,
      ),
      body: GetBuilder<ProfileController>(builder: (controller) {
        if (controller.isBlockedUserLoading) {
          return Center(child: loader(color: Colors.black));
        }
        if (controller.blockedUser?.blockedUsers == null ||
            controller.blockedUser!.blockedUsers!.isEmpty) {
          return Center(
              child: Text(
            "You dont have any blocked user!",
            style: CustomTextStyle.robotoSemiBoldTextStyle(fontSize: 20),
          ));
        }
        return ListView.separated(
          separatorBuilder: (context, index) => SizedBox(
            height: 10.h,
          ),
          padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 20.h),
          itemCount: controller.blockedUser?.blockedUsers?.length ?? 0,
          itemBuilder: (context, index) {
            final item =
                controller.blockedUser?.blockedUsers?[index]?.blockedUser;

            return ListTile(
              tileColor: CustomColors.pageBackground,
              leading: (item?.profilePicture == null)
                  ? CircleAvatar(
                      radius: 14.sp,
                      backgroundColor: Colors.white,
                      backgroundImage: const AssetImage(
                        "assets/images/person.png",
                      ),
                    )
                  : CircleAvatar(
                      radius: 14.sp,
                      backgroundColor: Colors.black,
                      backgroundImage: NetworkImage(
                        item?.profilePicture ?? "",
                        // Ensures the image fits within the circle without being cropped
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
              trailing: TextButton(
                  style: TextButton.styleFrom(
                      foregroundColor: Colors.black,
                      backgroundColor: Colors.white),
                  onPressed: () {
                    controller.unBlockAUser(item.id!);
                  },
                  child: const Text("Unblock")),
            );
          },
        );
      }),
    );
  }
}
