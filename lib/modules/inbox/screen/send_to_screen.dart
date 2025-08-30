import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/constant/custom_appbar.dart';
import 'package:defalcor/models/user_all_chat_list.dart';
import 'package:defalcor/models/user_post_model.dart';
import 'package:defalcor/modules/chat/controller/chat_controller.dart';
import 'package:defalcor/modules/inbox/controller/inbox_controller.dart';
import 'package:defalcor/utils/custom_colors.dart';
import 'package:defalcor/utils/images_path.dart';
import 'package:defalcor/utils/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

class SendToScreen extends StatefulWidget {
  final UserPostsModalPosts? post;
  const SendToScreen({super.key, required this.post});

  @override
  State<SendToScreen> createState() => _SendToScreenState();
}

class _SendToScreenState extends State<SendToScreen> {
  final controller = Get.put(InboxController());
  final chatController = Get.put(ChatController());
  @override
  void initState() {
    super.initState();
    controller.getUserAllChatList();
  }

  UserAllChatListUserChatsUser? getRecieverData(
      UserAllChatListUserChats? item) {
    if (item?.userId_1 == getUserId()) {
      return item?.user_2;
    }
    return item?.user_1;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Send to',
        leadingIcon: '',
        // showBackIcon: true,
        isBackBtnOnPressed: () {
          Get.back();
        },
        trailingOnPressed: () {},

        centerTitle: false,
        isProfilePic: false,
        isBackBtnVisible: true,
        onPressed: () {},
      ),
      body: GetBuilder<InboxController>(builder: (controller) {
        if (controller.isUserAllChatListLoading) {
          return Center(child: loader(color: Colors.black));
        }
        if (controller.allChatList?.userChats?.isEmpty ?? true) {
          return Center(
              child: Text(
            "No Available Chats",
            style: CustomTextStyle.robotoSemiBoldTextStyle(fontSize: 20),
          ));
        }
        return ListView.separated(
          separatorBuilder: (context, index) => SizedBox(
            height: 10.h,
          ),
          padding: EdgeInsets.only(
              left: 15.w, right: 15.w, top: 20.h, bottom: 100.h),
          itemCount: controller.allChatList?.userChats?.length ?? 0,
          itemBuilder: (context, index) {
            final item = controller.allChatList?.userChats?[index];

            final data = getRecieverData(item);

            return ListTile(
              onTap: () {
                // Get.to(() => ChatPage(
                //       isSaleChat: item.isSaleChat!,
                //       receiverId: data.id!,
                //       postId: item.postId,
                //       receiverName: data.username,
                //       profilePicture: data.profilePicture,
                //       postUserId: item.post?.userId,
                //       isStylist: data.isStylist!,
                //     ));
              },
              tileColor: CustomColors.pageBackground,
              leading: (data?.profilePicture == null)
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
                        data!.profilePicture!,
                      ),
                    ),
              title: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(data?.username ?? ""),
                  data!.isStylist!
                      ? SvgPicture.asset(ImagesPath.stylist)
                          .paddingOnly(left: 10.w)
                      : const Offstage(),
                  SizedBox(
                    width: 5.w,
                  ),
                  item!.isSaleChat!
                      ? const Icon(Icons.monetization_on_outlined)
                      : const Offstage()
                ],
              ),
              // subtitle: ,
              trailing: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      minimumSize: Size(60.w, 20.h)),
                  onPressed: () async {
                    controller.shareToChat(data, widget.post, item);
                  },
                  child: /* controller.isShareToChatLoading
                      ? loader()
                      : */
                      const Text("Send")),
            );
          },
        );
      }),
    );
  }
}
