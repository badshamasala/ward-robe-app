import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/models/user_none_sale_chat_list_model.dart';
import 'package:defalcor/modules/chat/screen/chat_page.dart';
import 'package:defalcor/modules/inbox/controller/inbox_controller.dart';
import 'package:defalcor/services/push_notification.dart';
import 'package:defalcor/utils/images_path.dart';
import 'package:defalcor/utils/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import '../../../utils/custom_colors.dart';
import '../../chat/controller/chat_controller.dart';

class ChatTabScreen extends StatefulWidget {
  const ChatTabScreen({super.key});

  @override
  State<ChatTabScreen> createState() => _ChatTabScreenState();
}

class _ChatTabScreenState extends State<ChatTabScreen> {
  ChatController controller = Get.find<ChatController>();

  UserNoneSaleChatListUserChatsUser? getRecieverData(
      UserNoneSaleChatListUserChats? item) {
    if (item?.userId_1 == getUserId()) {
      return item?.user_2;
    }
    return item?.user_1;
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    socket?.on('new-chat-msg', (payload) {
      if (PushNotifications.isOnChatPage.value) return;
      final inboxController = Get.find<InboxController>();
      int i = inboxController.noneSaleChatList!.userChats!.indexWhere((e) {
        var recieverData = getRecieverData(e);
        return payload["sender_id"] == recieverData!.id!;
      });
      final chats = inboxController.noneSaleChatList!.userChats!;
      chats[i]!.unseenCount = chats[i]!.unseenCount! + 1;
      inboxController.noneSaleChatList!.userChats = List.from(chats);
      inboxController.update(); // this will now rebuild the UI
    });
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<InboxController>(builder: (controller) {
      if (controller.isUserAllChatListLoading) {
        return loader(color: Colors.black);
      }
      if (controller.noneSaleChatList?.userChats?.isEmpty ?? true) {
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
        padding:
            EdgeInsets.only(left: 15.w, right: 15.w, top: 20.h, bottom: 100.h),
        itemCount: controller.noneSaleChatList?.userChats?.length ?? 0,
        itemBuilder: (context, index) {
          final item = controller.noneSaleChatList?.userChats?[index];

          final data = getRecieverData(item);

          return ListTile(
            onTap: () {
              Get.to(() => ChatPage(
                    isSaleChat: item?.isSaleChat ?? false,
                    receiverId: data.id!,
                    postId: null,
                    receiverName: data.username,
                    profilePicture: data.profilePicture,
                    postUserId: null,
                    isStylist: data.isStylist!,
                  ));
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
              children: [
                Text(data?.username ?? ""),
                // Text(item?.postId.toString() ?? ""),
                data!.isStylist!
                    ? SvgPicture.asset(ImagesPath.stylist)
                        .paddingOnly(left: 10.w)
                    : const Offstage()
              ],
            ),
            trailing: (item?.unseenCount?.isGreaterThan(0) ?? false)
                ? CircleAvatar(
                    backgroundColor: Colors.black,
                    radius: 11.sp,
                    child: Text(
                      "${item?.unseenCount}",
                      style: const TextStyle(color: Colors.white),
                    ))
                : const Offstage(),
          );
        },
      );
    });
  }
}
