import 'package:defalcor/constant/custom_appbar.dart';
import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/models/user_sale_purchase.dart';
import 'package:defalcor/modules/chat/screen/chat_page.dart';
import 'package:defalcor/modules/inbox/controller/inbox_controller.dart';
import 'package:defalcor/utils/custom_colors.dart';
import 'package:defalcor/utils/images_path.dart';
import 'package:defalcor/utils/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

class PurchaseScreen extends StatefulWidget {
  const PurchaseScreen({super.key});

  @override
  State<PurchaseScreen> createState() => _PurchaseScreenState();
}

class _PurchaseScreenState extends State<PurchaseScreen> {
  final controller = Get.find<InboxController>();
  @override
  void initState() {
    super.initState();
    controller.getUserPurchaseChatList();
  }

  UserSalePurchaseUserChatsUser? getRecieverData(
      UserSalePurchaseUserChats? item) {
    if (item?.userId_1 == getUserId()) {
      return item?.user_2;
    }
    return item?.user_1;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        leadingIcon: "",
        title: "Purchase Chat",
        isBackBtnOnPressed: () {
          Get.back();
        },
        trailingOnPressed: () {},
        onPressed: () {},
        isProfilePic: false,
      ),
      body: GetBuilder<InboxController>(builder: (controller) {
        if (controller.isUserPurchaseChatListLoading) {
          return Center(child: loader(color: Colors.black));
        }
        if (controller.salePurhaseChatList!.userChats!.isEmpty ||
            (controller.purchaseChat?.isEmpty ?? true)) {
          return Center(
              child: Text(
            "You dont have any Purchase Chat!",
            style: CustomTextStyle.robotoSemiBoldTextStyle(fontSize: 20),
          ));
        }
        return ListView.separated(
          separatorBuilder: (context, index) => SizedBox(
            height: 10.h,
          ),
          padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 20.h),
          itemCount: controller.purchaseChat?.length ?? 0,
          itemBuilder: (context, index) {
            final item = controller.purchaseChat?[index];

            final data = getRecieverData(item);

            return ListTile(
              onTap: () {
                Get.to(() => ChatPage(
                      isSaleChat: item.isSaleChat!,
                      receiverId: data.id!,
                      postId: item.postId,
                      receiverName: data.username,
                      profilePicture: data.profilePicture,
                      postUserId: data.id,
                      isStylist: data.isStylist!,
                    ));
              },
              tileColor: CustomColors.pageBackground,
              leading: (data?.profilePicture == null)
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
                        data?.profilePicture ?? "",
                        // Ensures the image fits within the circle without being cropped
                      ),
                    ),
              title: Row(
                children: [
                  Text(data?.username ?? ""),
                  data!.isStylist!
                      ? SvgPicture.asset(ImagesPath.stylist)
                          .paddingOnly(left: 10.w)
                      : const Offstage()
                ],
              ),
              trailing: item!.isSaleChat!
                  ? const Icon(Icons.monetization_on_outlined)
                  : const Offstage(),
            );
          },
        );
      }),
    );
  }
}
