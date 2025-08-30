// ignore_for_file: must_be_immutable

import 'dart:developer';
import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/main.dart';
import 'package:defalcor/models/chat_msg_list_model.dart';
import 'package:defalcor/models/company_details.dart';
import 'package:defalcor/modules/chat/controller/chat_controller.dart';
import 'package:defalcor/modules/inbox/controller/inbox_controller.dart';
import 'package:defalcor/modules/profile/screen/others_profile_screen.dart';
import 'package:defalcor/services/push_notification.dart';
import 'package:defalcor/services/services.dart';
import 'package:defalcor/utils/custom_colors.dart';
import 'package:defalcor/utils/custom_snackbar.dart';
import 'package:defalcor/utils/images_path.dart';
import 'package:defalcor/utils/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class ChatPage extends StatefulWidget {
  final bool isSaleChat;
  bool? isStylist;
  String? receiverName;
  String? profilePicture;
  final int receiverId;
  final int? postId;

  final int? postUserId;
  ChatPage(
      {super.key,
      required this.isSaleChat,
      required this.isStylist,
      required this.receiverId,
      required this.receiverName,
      required this.profilePicture,
      required this.postUserId,
      this.postId});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> with RouteAware {
  final ChatController chatController = Get.put(ChatController());
  final FocusNode _messageFocusNode = FocusNode();
  final inboxController = Get.put(InboxController());
  CompanyDetails? companyDetails;
  ChatMsgListModalChatUser? getRecieverData(ChatMsgListModalChat? chat) {
    if (chat?.userId_1 == getUserId()) {
      return chat?.user_2;
    }
    return chat?.user_1;
  }

  @override
  void initState() {
    super.initState();

    PushNotifications.isOnChatPage.value = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      getUserChatMessagesandUpdate();
      if (getUserData().isStylist!) {
        inboxController.getAllStylistWorkByClient(widget.receiverId);
      } else {
        inboxController.getAllStylistWorkByStylist(widget.receiverId);
      }
      getCompanyDetails();
    });
    _messageFocusNode.addListener(() {
      if (_messageFocusNode.hasFocus) {
        // Keyboard is showing, scroll to bottom after a short delay
        Future.delayed(const Duration(milliseconds: 300), () {
          if (chatController.listController.hasClients) {
            chatController.listController.animateTo(
              chatController.listController.position.maxScrollExtent,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        });
      }
    });

    socket?.on('new-chat-msg', _handleNewChatMessage);
  }

  getUserChatMessagesandUpdate() async {
    await chatController.getUserChatMessages(
        widget.isSaleChat, widget.receiverId, widget.postId);
    if (widget.receiverName == null &&
        widget.profilePicture == null &&
        widget.isStylist == null) {
      // code for username and profile picture
      ChatMsgListModalChatUser? recieverData =
          getRecieverData(chatController.chatMessages!.chat);

      widget.receiverName = recieverData?.username;
      widget.profilePicture = recieverData?.profilePicture;
      widget.isStylist = recieverData?.isStylist;
      chatController.update();
    }
  }

  // Define the handler function so it can be referenced in both on and off
  void _handleNewChatMessage(dynamic data) {
    if (widget.receiverId == data["sender_id"]) {
      socket!.emit("message-viewed", {
        "sender_id": widget.receiverId,
        "message_id": data["id"],
        "user_chat_id": data["user_chat_id"]
      });
    }
  }

  @override
  void dispose() {
    // Remove the socket listener when leaving the page
    socket?.off('new-chat-msg', _handleNewChatMessage);
    PushNotifications.isOnChatPage.value = false;
    // Clean up the focus node
    _messageFocusNode.dispose();
    routeObserver.unsubscribe(this);

    super.dispose();
  }

  void getCompanyDetails() async {
    try {
      final response = await Services.getCompanyDetails();
      if (response.statusCode == 200 || response.statusCode == 201) {
        // final response.data = jsonDecode(res.body);
        companyDetails = CompanyDetails.fromJson(response.data);
      } else {
        log("$response");
      }
    } catch (e) {
      log("$e");
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final route = ModalRoute.of(context);
    if (route is PageRoute) {
      routeObserver.subscribe(this, route);
    }
  }

  @override
  void didPush() {
    PushNotifications.isOnChatPage.value = true;
  }

  @override
  void didPop() {
    PushNotifications.isOnChatPage.value = false;
  }

  @override
  void didPopNext() {
    // User navigated back to ChatPage
    PushNotifications.isOnChatPage.value = true;
  }

  @override
  void didPushNext() {
    // User navigated away from ChatPage
    PushNotifications.isOnChatPage.value = false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: CustomColors.pageBackground,
        appBar: AppBar(
          backgroundColor: CustomColors.pageBackground,
          title: GestureDetector(
            onTap: () {
              Get.to(() => OtherProfileScreen(
                    id: widget.receiverId,
                  ));
            },
            child: GetBuilder<ChatController>(builder: (controller) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    widget.receiverName ?? "",
                    style: CustomTextStyle.robotoSemiBoldTextStyle(
                        fontSize: 18, textColor: Colors.black),
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(
                    width: 10.w,
                  ),
                  (widget.isStylist ?? false)
                      ? SvgPicture.asset(ImagesPath.stylist)
                      : const Offstage()
                ],
              );
            }),
          ),
          scrolledUnderElevation: 0,
          centerTitle: true,
          leading: Transform.scale(
            scale: 0.7,
            child: IconButton(
                style: IconButton.styleFrom(
                    backgroundColor: Colors.black,
                    padding: EdgeInsets.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    elevation: 0),
                onPressed: () {
                  inboxController.getUserNonSaleChatList();
                  Get.back();
                },
                icon: Icon(
                  Icons.arrow_back,
                  size: 25.sp,
                  color: Colors.white,
                )),
          ),
          actions: [
            (widget.isSaleChat && widget.postUserId != null)
                ? GetBuilder<ChatController>(builder: (controller) {
                    if (controller.chatMessages?.chat?.itemSalePayments ==
                        null) {
                      return const Offstage();
                    }
                    return Transform.scale(
                      scale: 0.9,
                      child: IconButton(
                        style: IconButton.styleFrom(
                            backgroundColor: Colors.black,
                            padding: EdgeInsets.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            elevation: 0,
                            disabledBackgroundColor:
                                Colors.grey.withOpacity(0.5)),
                        onPressed: ((widget.postUserId != getUserId()
                                ? ((controller
                                    .chatMessages?.chat?.itemSalePayments!
                                    .any((e) => e?.paymentFrom == "buyer"))!)
                                : ((controller
                                    .chatMessages?.chat?.itemSalePayments!
                                    .any((e) => e?.paymentFrom == "seller"))!)))
                            ? null
                            : () async {
                                buildPayDefalcorFees();
                              },
                        icon: Image.asset(
                          "assets/images/send.png",
                          color: CustomColors.whiteColor,
                          height: 20.sp,
                          width: 20.sp,
                        ),
                      ),
                    ).paddingOnly(right: 20.w);
                  })
                : const Offstage(),
            GetBuilder<InboxController>(builder: (controller) {
              if (widget.isSaleChat ||
                  (getUserData().isStylist == false &&
                      widget.isStylist == false)) {
                return const Offstage();
              }
              // if (getUserData().isStylist == true && widget.isStylist == true) {
              //   return const Offstage();
              // }

              return TextButton(
                  onPressed: () async {
                    await viewOffer();
                  },
                  child: Text(
                    "View Offer",
                    style: CustomTextStyle.robotoMediumTextStyle(
                        fontSize: 10, textColor: Colors.black),
                  ));
            })
          ],
        ),
        body: Padding(
          padding: MediaQuery.of(context).viewInsets,
          child: Column(
            children: [
              GetBuilder<ChatController>(
                builder: (controller) {
                  if (controller.chatMessages?.chat?.itemSalePayments == null) {
                    return const Offstage();
                  }
                  return widget.isSaleChat
                      ? ((widget.postUserId != getUserId()
                              ? ((chatController
                                  .chatMessages?.chat?.itemSalePayments!
                                  .any((e) => e?.paymentFrom == "buyer"))!)
                              : ((chatController
                                  .chatMessages?.chat?.itemSalePayments!
                                  .any((e) => e?.paymentFrom == "seller"))!)))
                          ? const Offstage()
                          : Material(
                              elevation: 20.sp,
                              color: const Color(0xffe9e9e9),
                              child: Container(
                                  color: const Color(0xffe9e9e9),
                                  child: GestureDetector(
                                    onTap: () {
                                      buildPayDefalcorFees();
                                    },
                                    child: RichText(
                                      text: TextSpan(
                                          style: CustomTextStyle
                                              .robotoLightTextStyle(
                                                  fontSize: 10,
                                                  textColor: Colors.black),
                                          text:
                                              "To help maintain a safe and secure marketplace, please ensure that the commission fee is paid to Defalcor after the deal is closed.",
                                          children: [
                                            TextSpan(
                                              text: " Pay Now!",
                                              style: CustomTextStyle
                                                  .robotoLightTextStyle(
                                                      fontSize: 10,
                                                      textColor:
                                                          CustomColors.blue),
                                            )
                                          ]),
                                      textAlign: TextAlign.center,
                                    ),
                                  )).paddingSymmetric(vertical: 10.h),
                            )
                      : const Offstage();
                },
              ),
              Expanded(
                child: GetBuilder<ChatController>(builder: (controller) {
                  if (controller.isUserChatMessagesLoading) {
                    return Center(
                      child: loader(color: Colors.black),
                    );
                  }
                  if ((controller.chatMessages == null) ||
                      (controller.chatMessages?.chatMessages == null) ||
                      ((controller.chatMessages?.chatMessages?.isEmpty ??
                          true))) {
                    return const Center(
                      child: Text("No Chats"),
                    );
                  }

                  controller.chatList = controller
                          .chatMessages?.chatMessages?.reversed
                          .toList() ??
                      [];

                  return ListView.separated(
                    controller: controller.listController,
                    padding:
                        EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                    shrinkWrap: true,
                    itemCount: (controller.chatList?.length ?? 0),
                    itemBuilder: (context, index) {
                      final chatMsg = (controller.chatList?[index]);
                      return Row(
                        mainAxisAlignment: getUserId() == chatMsg?.senderId
                            ? MainAxisAlignment.end
                            : MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          getUserId() == chatMsg?.senderId
                              ? const Offstage()
                              : widget.profilePicture == null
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
                                        widget.profilePicture!,
                                        // Ensures the image fits within the circle without being cropped
                                      ),
                                    ),
                          SizedBox(
                            width: 10.w,
                          ),
                          Column(
                            crossAxisAlignment: getUserId() == chatMsg?.senderId
                                ? CrossAxisAlignment.end
                                : CrossAxisAlignment.start,
                            children: [
                              Container(
                                  width: MediaQuery.of(context).size.width / 2,
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 10.w, vertical: 4.h),
                                  decoration: BoxDecoration(
                                      color: getUserId() == chatMsg?.senderId
                                          ? CustomColors.chatContainerCl
                                          : CustomColors.dropBGColor,
                                      borderRadius: BorderRadius.only(
                                          topLeft: Radius.circular(
                                              getUserId() == chatMsg?.senderId
                                                  ? 8.sp
                                                  : 0),
                                          topRight: Radius.circular(8.sp),
                                          bottomLeft: Radius.circular(8.sp),
                                          bottomRight: Radius.circular(
                                              getUserId() == chatMsg?.senderId
                                                  ? 0
                                                  : 8.sp))),
                                  child: Text(chatMsg?.message ?? "",
                                      maxLines: null,
                                      style: CustomTextStyle.robotoRegularTextStyle(
                                          fontSize: 14,
                                          textColor: CustomColors.whiteColor))),
                              (chatMsg?.post != null &&
                                      chatMsg!.post?.postItems != null &&
                                      chatMsg.post!.postItems!.isNotEmpty)
                                  ? GestureDetector(
                                      onTap: () {
                                        // Get.to(()=> DetailPostView(postItems: postItems));
                                      },
                                      child: Image.network(
                                        chatMsg.post!.postItems![0]!.url!,
                                        height: 200.h,
                                        fit: BoxFit.cover,
                                        width:
                                            MediaQuery.of(context).size.width /
                                                2,
                                      ),
                                    )
                                  : const Offstage(),
                              Row(
                                children: [
                                  Text(
                                    chatMsg?.createdAt != null
                                        ? DateFormat("dd MMM hh:mm a").format(
                                            DateTime.parse(chatMsg!.createdAt!)
                                                .toLocal())
                                        : "",
                                    style:
                                        CustomTextStyle.robotoMediumTextStyle(
                                            fontSize: 10,
                                            textColor:
                                                CustomColors.timeChatColor),
                                  ),
                                  getUserId() == chatMsg?.senderId
                                      ? Icon(
                                          chatMsg!.isViewed!
                                              ? Icons.done_all_rounded
                                              : chatMsg.isDelivered!
                                                  ? Icons.done_all
                                                  : Icons.check,
                                          color: chatMsg.isViewed!
                                              ? Colors.blue
                                              : Colors.grey,
                                        )
                                      : const Offstage()
                                ],
                              )
                            ],
                          ),
                        ],
                      );
                    },
                    separatorBuilder: (context, index) => SizedBox(
                      height: 10.h,
                    ),
                  );
                }),
              ),
              GetBuilder<ChatController>(builder: (controller) {
                return Container(
                  color: Colors.black,
                  child: TextFormField(
                          focusNode: _messageFocusNode,
                          style: CustomTextStyle.robotoRegularTextStyle(
                              fontSize: 15, textColor: Colors.white),
                          onChanged: (text) {
                            controller.update();
                          },
                          controller: controller.chatMessageController,
                          cursorColor: Colors.white,
                          decoration: InputDecoration(
                              prefixIcon: /* (getUserData().isStylist == true &&
                                      widget.isStylist == true)
                                  ? null
                                  : */
                                  !widget.isSaleChat && getUserData().isStylist!
                                      ? GestureDetector(
                                          onTap: () async {
                                            buildSendOfferPopUp(controller);
                                          },
                                          child: CircleAvatar(
                                            backgroundColor: Colors.black,
                                            child: Padding(
                                              padding: EdgeInsets.all(2.sp),
                                              child: const Icon(
                                                Icons.attach_money_sharp,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ).paddingOnly(left: 10))
                                      : null,
                              fillColor: CustomColors.dropBGColor,
                              filled: true,
                              isDense: true,
                              hintStyle: CustomTextStyle.robotoLightTextStyle(
                                  fontSize: 14,
                                  textColor: CustomColors.hintColor1),
                              contentPadding: const EdgeInsets.symmetric(
                                  vertical: 15, horizontal: 20),
                              hintText: "Type your message here...",
                              enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(25.sp)),
                              focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(25.sp)),
                              errorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(25.sp)),
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(25.sp)),
                              suffixIcon: GestureDetector(
                                  onTap: controller
                                          .chatMessageController.text.isEmpty
                                      ? null
                                      : () async {
                                          controller.sendChatMessage(
                                            widget.receiverId,
                                            widget.isSaleChat,
                                            widget.postId,
                                          );
                                        },
                                  child: CircleAvatar(
                                    backgroundColor: Colors.black,
                                    child: Padding(
                                      padding: EdgeInsets.all(2.sp),
                                      child: controller.isSendingMessage
                                          ? Transform.scale(
                                              scale: 0.5, child: loader())
                                          : Image.asset(
                                              "assets/images/send.png",
                                              color: controller
                                                      .chatMessageController
                                                      .text
                                                      .isEmpty
                                                  ? Colors.grey
                                                  : CustomColors.whiteColor,
                                              height: 20,
                                              width: 20,
                                            ),
                                    ),
                                  ).paddingOnly(right: 10))))
                      .paddingSymmetric(horizontal: 20, vertical: 10),
                );
              })
            ],
          ),
        ));
  }

  Future<dynamic> buildPayDefalcorFees() {
    chatController.defalcorFeesController.clear();
    return showAdaptiveDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          titlePadding: EdgeInsets.zero,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                    constraints: const BoxConstraints(),
                    visualDensity: VisualDensity.compact,
                    // padding: EdgeInsets.zero,
                    onPressed: () {
                      Get.back();
                    },
                    icon: const Icon(Icons.cancel)),
              ),
              Text(
                "Defalcor Fees",
                textAlign: TextAlign.center,
                style: CustomTextStyle.robotoMediumTextStyle(fontSize: 18),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              GetBuilder<ChatController>(builder: (controller) {
                return TextFormField(
                    onChanged: (text) {
                      // Trigger a rebuild to update the suffix icon color
                      controller.update();
                      // This will rebuild the UI and check the text condition.
                    },
                    controller: controller.defalcorFeesController,
                    cursorColor: Colors.black,
                    keyboardType: TextInputType.datetime,
                    decoration: InputDecoration(
                      // fillColor: CustomColors.dropBGColor,
                      // filled: true,
                      isDense: true,
                      hintStyle: CustomTextStyle.robotoMediumTextStyle(
                          fontSize: 14, textColor: CustomColors.hintColor),
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: 10, horizontal: 20),
                      enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.sp)),
                      focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.sp)),
                      errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.sp)),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.sp)),
                      hintText: "Enter Amount",
                    ));
              }),
              SizedBox(
                height: 10.h,
              ),
              Text(
                "${widget.postUserId != getUserId() ? companyDetails?.company?.buyerFees : companyDetails?.company?.sellerFees}% of the deal amount",
                style: CustomTextStyle.robotoLightTextStyle(
                  fontSize: 10,
                ),
              ),
              SizedBox(
                height: 10.h,
              ),
              GetBuilder<ChatController>(builder: (controller) {
                return ElevatedButton(
                    onPressed: controller.defalcorFeesController.text.isEmpty
                        ? null
                        : () async {
                            controller.payDefalcorFees(
                                paymentFrom: widget.postUserId != getUserId()
                                    ? "buyer"
                                    : "seller",
                                chatId: controller.chatMessages!.chat!.id!,
                                receiverId: widget.receiverId,
                                postId: widget.postId!);
                          },
                    style: ElevatedButton.styleFrom(
                      minimumSize: Size(double.infinity, 25.h),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30.sp)),
                      backgroundColor: CustomColors.blackColor,
                      foregroundColor: Colors.white,
                    ),
                    child: controller.isPayDefalcorFeesLoading
                        ? loader()
                        : Text(
                            "Pay Now",
                            style: CustomTextStyle.robotoMediumTextStyle(
                                fontSize: 14, textColor: Colors.white),
                          ));
              })
            ],
          ),
        );
      },
    );
  }

  buildSendOfferPopUp(ChatController controller) async {
    await inboxController.getAllStylistWorkByClient(widget.receiverId);

    if (inboxController.stylistWork != null) {
      if (inboxController.stylistWork!.stylistWorks!.isNotEmpty &&
          inboxController.stylistWork!.stylistWorks![0]!.workStatus! ==
              "pending") {
        controller.outfitCountController.text = inboxController
            .stylistWork!.stylistWorks![0]!.totalScheduledOutfits!
            .toString();
        controller.amountController.text = inboxController
            .stylistWork!.stylistWorks![0]!.workAmount!
            .toString();
      }
      if (inboxController.stylistWork!.stylistWorks!.isNotEmpty &&
          (inboxController.stylistWork!.stylistWorks![0]!.workStatus! ==
                  "accepted" ||
              inboxController.stylistWork!.stylistWorks![0]!.workStatus! ==
                  "confirmed")) {
        CustomSnackbars.showInfoSnackbar(
            "Your current work is ${inboxController.stylistWork!.stylistWorks![0]!.workStatus!}",
            title: "Access Denied");

        return;
      }
    } else {
      controller.amountController.clear();
      controller.outfitCountController.clear();
    }

    showAdaptiveDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Send Offer",
                textAlign: TextAlign.center,
                style: CustomTextStyle.robotoMediumTextStyle(fontSize: 18),
              ),
              IconButton(
                  onPressed: () {
                    Get.back();
                  },
                  icon: const Icon(Icons.cancel))
            ],
          ),
          content: GetBuilder<ChatController>(builder: (controller) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                TextFormField(
                    onChanged: (text) {
                      // Trigger a rebuild to update the suffix icon color
                      controller.update();
                      // This will rebuild the UI and check the text condition.
                    },
                    controller: controller.outfitCountController,
                    cursorColor: Colors.black,
                    keyboardType: TextInputType.datetime,
                    decoration: InputDecoration(
                      // fillColor: CustomColors.dropBGColor,
                      // filled: true,
                      isDense: true,
                      hintStyle: CustomTextStyle.robotoMediumTextStyle(
                          fontSize: 14, textColor: CustomColors.hintColor),
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: 10, horizontal: 20),
                      enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.sp)),
                      focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.sp)),
                      errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.sp)),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.sp)),
                      hintText: "Enter Outfit Count",
                    )),
                SizedBox(
                  height: 10.h,
                ),
                TextFormField(
                    onChanged: (text) {
                      // Trigger a rebuild to update the suffix icon color
                      controller.update();
                      // This will rebuild the UI and check the text condition.
                    },
                    controller: controller.amountController,
                    cursorColor: Colors.black,
                    keyboardType: TextInputType.datetime,
                    decoration: InputDecoration(
                      // fillColor: CustomColors.dropBGColor,
                      // filled: true,
                      isDense: true,
                      hintStyle: CustomTextStyle.robotoMediumTextStyle(
                          fontSize: 14, textColor: CustomColors.hintColor),
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: 10, horizontal: 20),
                      enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.sp)),
                      focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.sp)),
                      errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.sp)),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.sp)),
                      hintText: "Enter Amount",
                    )),
                SizedBox(
                  height: 10.h,
                ),
                ElevatedButton(
                    onPressed: controller.outfitCountController.text.isEmpty ||
                            controller.amountController.text.isEmpty
                        ? null
                        : () async {
                            if (inboxController
                                    .stylistWork!.stylistWorks!.isNotEmpty &&
                                inboxController.stylistWork!.stylistWorks![0]!
                                        .workStatus! ==
                                    "pending") {
                              controller.editfferToClient(inboxController
                                  .stylistWork!.stylistWorks![0]!.id!);

                              inboxController
                                  .getAllStylistWorkByClient(widget.receiverId);
                            } else {
                              controller.sendOfferToClient(widget.receiverId);
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      minimumSize: Size(double.infinity, 25.h),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30.sp)),
                      backgroundColor: CustomColors.blackColor,
                      foregroundColor: Colors.white,
                    ),
                    child: controller.isSendingOfferLoading
                        ? loader()
                        : Text(
                            (inboxController.stylistWork != null &&
                                    inboxController.stylistWork!.stylistWorks!
                                        .isNotEmpty &&
                                    inboxController.stylistWork!
                                            .stylistWorks![0]!.workStatus! ==
                                        "pending")
                                ? "Edit"
                                : "Send",
                            style: CustomTextStyle.robotoMediumTextStyle(
                                fontSize: 14, textColor: Colors.white),
                          ))
              ],
            );
          }),
        );
      },
    );
  }

  bool isOfferLoading = false;
  viewOffer() async {
    if (isOfferLoading) {
      return;
    }
    isOfferLoading = true;
    chatController.update();
    if (getUserData().isStylist == true) {
      await inboxController.getAllStylistWorkByClient(widget.receiverId);
    } else {
      await inboxController.getAllStylistWorkByStylist(widget.receiverId);
    }
    isOfferLoading = false;
    chatController.update();
    showAdaptiveDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                getUserData().isStylist! ? "My Offer" : "Offer",
                textAlign: TextAlign.center,
                style: CustomTextStyle.robotoMediumTextStyle(fontSize: 18),
              ),
              const Spacer(),
              IconButton(
                  onPressed: () {
                    Get.back();
                  },
                  icon: const Icon(Icons.cancel))
            ],
          ),
          content: GetBuilder<InboxController>(builder: (controller) {
            if (controller.isStylistWorkLoading) {
              return Center(child: loader(color: Colors.black));
            }
            if (controller.stylistWork!.stylistWorks!.isEmpty ||
                controller.stylistWork!.stylistWorks![0]!.workStatus ==
                    "rejected") {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                      child: Text(
                    "No Offer",
                    style: CustomTextStyle.robotoMediumTextStyle(fontSize: 12),
                  )),
                ],
              );
            }
            final isStylist = getUserData().isStylist ?? false;
            final workStatus =
                controller.stylistWork?.stylistWorks?[0]?.workStatus;
            final isConfirmed = workStatus == "confirmed";
            final stylistWorkId = controller.stylistWork?.stylistWorks?[0]?.id;

// Determine if button should be enabled
            final isButtonEnabled =
                (isStylist && !isConfirmed) || (!isStylist && isConfirmed);
            Future<void> handleConfirm() async {
              if (controller
                      .stylistWork?.stylistWorks?[0]?.totalScheduledOutfits !=
                  controller.stylistWork?.stylistWorks?[0]?.userScheduledOutfits
                      ?.length) {
                CustomSnackbars.showInfoSnackbar(
                    "You have not scheduled ${controller.stylistWork?.stylistWorks?[0]?.totalScheduledOutfits} outfits.");
                return;
              }
              Map<String, dynamic> body = {
                "work_status": isStylist ? "confirmed" : "completed",
                "user_id": isStylist ? null : getUserId(),
                "stylist_id": isStylist ? getUserId() : null,
                "stylist_work_id": stylistWorkId,
              };

              final response = await Services.updateStylistWork(body);
              Get.back();

              final message = response.data["message"];
              if (response.statusCode == 200 || response.statusCode == 201) {
                CustomSnackbars.showSuccessSnackbar(message);
              } else {
                CustomSnackbars.showErrorSnackbar(message);
              }
            }

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Oufit Count :"),
                    Text(
                      "${controller.stylistWork?.stylistWorks?[0]?.totalScheduledOutfits}",
                      style:
                          CustomTextStyle.robotoSemiBoldTextStyle(fontSize: 20),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Amount :"),
                    Text(
                        "${controller.stylistWork?.stylistWorks?[0]?.workAmount}",
                        style: CustomTextStyle.robotoSemiBoldTextStyle(
                            fontSize: 20)),
                  ],
                ),
                getUserData().isStylist!
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Defalcor Fees :"),
                          Text(
                              "${controller.stylistWork?.stylistWorks?[0]?.defalcorFees}",
                              style: CustomTextStyle.robotoSemiBoldTextStyle(
                                  fontSize: 20)),
                        ],
                      )
                    : const Offstage(),
                SizedBox(
                  height: 10.h,
                ),
                controller.stylistWork!.stylistWorks![0]!.workStatus ==
                        "completed"
                    ? Text(
                        "Completed",
                        style: CustomTextStyle.robotoSemiBoldTextStyle(
                            fontSize: 15),
                      )
                    : (controller.stylistWork!.stylistWorks![0]!.workStatus ==
                                "accepted" ||
                            controller.stylistWork!.stylistWorks![0]!
                                    .workStatus ==
                                "confirmed")
                        ? ElevatedButton(
                            onPressed: isButtonEnabled ? handleConfirm : null,
                            style: ElevatedButton.styleFrom(
                              minimumSize: Size(double.infinity, 25.h),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30.sp)),
                              backgroundColor: CustomColors.blackColor,
                              foregroundColor: Colors.white,
                            ),
                            child: Text(
                              "Confirm",
                              style: CustomTextStyle.robotoMediumTextStyle(
                                  fontSize: 14, textColor: Colors.white),
                            ))
                        : (controller.stylistWork!.stylistWorks![0]!
                                        .workStatus ==
                                    "pending" &&
                                getUserData().isStylist! == false)
                            ? Column(
                                children: [
                                  ElevatedButton(
                                      onPressed: () async {
                                        chatController.payStylistFees(
                                            stylistWorkId: controller
                                                .stylistWork!
                                                .stylistWorks![0]!
                                                .id!,
                                            paymentFrom: "client",
                                            receiverId: widget.receiverId,
                                            paymentAmount: double.parse(
                                                ((controller
                                                        .stylistWork!
                                                        .stylistWorks![0]!
                                                        .workAmount))
                                                    .toString()));
                                      },
                                      style: ElevatedButton.styleFrom(
                                        minimumSize:
                                            Size(double.infinity, 25.h),
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(30.sp)),
                                        backgroundColor:
                                            CustomColors.blackColor,
                                        foregroundColor: Colors.white,
                                      ),
                                      child: controller.isPaymentLoading
                                          ? loader()
                                          : Text(
                                              "Pay Now",
                                              style: CustomTextStyle
                                                  .robotoMediumTextStyle(
                                                      fontSize: 14,
                                                      textColor: Colors.white),
                                            )),
                                  SizedBox(
                                    height: 10.h,
                                  ),
                                  ElevatedButton(
                                      onPressed: () async {
                                        controller.rejectStylistWork(
                                            widget.receiverId);
                                      },
                                      style: ElevatedButton.styleFrom(
                                        minimumSize:
                                            Size(double.infinity, 25.h),
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(30.sp)),
                                        backgroundColor: CustomColors.redColor,
                                        foregroundColor: Colors.white,
                                      ),
                                      child: controller.isRejectingLoads
                                          ? loader()
                                          : Text(
                                              "Reject",
                                              style: CustomTextStyle
                                                  .robotoMediumTextStyle(
                                                      fontSize: 14,
                                                      textColor: Colors.white),
                                            )),
                                ],
                              )
                            : ElevatedButton(
                                onPressed: () async {
                                  Get.back();
                                  await Future.delayed(
                                      const Duration(milliseconds: 200));
                                  final controller1 =
                                      Get.find<ChatController>();
                                  buildSendOfferPopUp(controller1);
                                },
                                style: ElevatedButton.styleFrom(
                                  minimumSize: Size(double.infinity, 25.h),
                                  shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(30.sp)),
                                  backgroundColor: CustomColors.blackColor,
                                  foregroundColor: Colors.white,
                                ),
                                child: Text(
                                  "Edit",
                                  style: CustomTextStyle.robotoMediumTextStyle(
                                      fontSize: 14, textColor: Colors.white),
                                ))
              ],
            );
          }),
        );
      },
    );
  }
}
