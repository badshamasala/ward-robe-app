import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/models/user_none_sale_chat_list_model.dart';
import 'package:defalcor/modules/inbox/controller/inbox_controller.dart';
import 'package:defalcor/modules/inbox/screen/servicetab_screen.dart';
import 'package:defalcor/modules/inbox/screen/chattab_screen.dart';
import 'package:defalcor/utils/text_style.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../constant/custom_appbar.dart';
import '../../../utils/custom_colors.dart';
import '../../chat/controller/chat_controller.dart';
import 'kiswa_tab.dart';

class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  final controller = Get.put(InboxController());
  final chatController = Get.put(ChatController());

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    controller.getUserNonSaleChatList();
  }

  UserNoneSaleChatListUserChatsUser? getRecieverData(
      UserNoneSaleChatListUserChats? item) {
    if (item?.userId_1 == getUserId()) {
      return item?.user_2;
    }
    return item?.user_1;
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: CustomAppBar(
          title: 'Inbox',
          leadingIcon: '',
          showBackIcon: false,
          isBackBtnOnPressed: () {},
          trailingOnPressed: () {},
          centerTitle: true,
          isProfilePic: false,
          isBackBtnVisible: false,
          onPressed: () {},
        ),
        body: Column(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TabBar(
                  isScrollable: false,
                  padding: EdgeInsets.zero,
                  indicatorPadding: EdgeInsets.zero,
                  indicatorColor: Colors.black,
                  labelPadding: const EdgeInsets.only(
                    right: 15,
                  ),
                  // tabAlignment: TabAlignment.start,
                  tabs: <Widget>[
                    Tab(
                        child: Text(
                      'Chat',
                      style: CustomTextStyle.robotoRegularTextStyle(
                              fontSize: 16, textColor: CustomColors.blackColor)
                          .copyWith(fontWeight: FontWeight.w500),
                    )),
                    Tab(
                        child: Text(
                      'Service',
                      style: CustomTextStyle.robotoRegularTextStyle(
                              fontSize: 16, textColor: CustomColors.blackColor)
                          .copyWith(fontWeight: FontWeight.w500),
                    )),
                    Tab(
                      child: Text(
                        'Kiswa',
                        style: CustomTextStyle.robotoRegularTextStyle(
                                fontSize: 16,
                                textColor: CustomColors.blackColor)
                            .copyWith(fontWeight: FontWeight.w500),
                      ),
                    )
                  ],
                )
              ],
            ).marginOnly(left: 20, right: 20),
            const Expanded(
              child: TabBarView(children: [
                ChatTabScreen(),
                ServiceTabScreen(),
                KiswaTabScreen(),
              ]),
            )
          ],
        ),
      ),
    );
  }
}
