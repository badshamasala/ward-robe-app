import 'dart:developer';
import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/models/chat_msg_list_model.dart';
import 'package:defalcor/modules/inbox/controller/inbox_controller.dart';
import 'package:defalcor/services/payment_gateway.dart';
import 'package:defalcor/services/services.dart';
import 'package:defalcor/utils/custom_snackbar.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../constant/page_manager.dart';
import '../../../constant/service_locator.dart';

class ChatController extends GetxController {
  RxBool chatListLoading = true.obs, firstTime = true.obs;

  final pageManager = getIt<PageManager>();
  late ScrollController scrollController;

  ChatMsgListModal? chatMessages;
  // ChatMsgListModal? chatMessages;
  bool isUserChatMessagesLoading = false;
  TextEditingController chatMessageController = TextEditingController();
  TextEditingController defalcorFeesController = TextEditingController();
  TextEditingController outfitCountController = TextEditingController();
  TextEditingController amountController = TextEditingController();
  final TextEditingController messageController = TextEditingController();

  List<ChatMsgListModalChatMessages?>? chatList = [];

  @override
  void onInit() async {
    super.onInit();
    socket?.on('new-chat-msg', (data) {
      chatList?.add(ChatMsgListModalChatMessages(
        createdAt: DateTime.now().toUtc().toString(),
        updatedAt: DateTime.now().toUtc().toString(),
        id: data["id"],
        isDelivered: false,
        isViewed: false,
        message: data["message"].toString().trim(),
        userChatId: data["user_chat_id"],
        senderId: data["sender_id"],
      ));
      chatMessages?.chatMessages = chatList?.reversed.toList();
      update();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (listController.hasClients) {
          listController.animateTo(
              curve: Curves.easeOut,
              duration: const Duration(milliseconds: 200),
              listController.position.maxScrollExtent);
        }
      });
    });
    socket?.on("all-msgs-delivered", (data) {
      for (var e in chatList!) {
        e!.isDelivered = true;
      }
      update();
    });
    socket?.on("recipient-viewed-msgs", (data) {
      for (var e in chatList!) {
        e!.isViewed = true;
      }
      update();
    });
    socket?.on("msg-delivered-to-recipient", (data) {
      int index = chatList!.indexWhere((e) => e!.id == data["message_id"]);
      if (index != -1) {
        chatList![index]?.isDelivered = true;
        update();
      }
    });
    socket?.on("recipient-viewed-msg", (data) {
      int index = chatList!.indexWhere((e) => e!.id == data["message_id"]);
      if (index != -1) {
        chatList![index]?.isViewed = true;
        update();
      }
    });
  }

  @override
  void dispose() {
    super.dispose();
    if (socket != null && socket!.connected) {
      socket!.disconnected;
      log("socket disconnected dispose method");
    }
  }

  getUserChatMessages(bool isSaleChat, int receiverId, int? postId) async {
    try {
      isUserChatMessagesLoading = true;
      update();
      final response = await Services.getUserChatMessages(
          isSaleChat, getUserId(), receiverId, postId);

      if (response.statusCode == 200 || response.statusCode == 201) {
        chatMessages = ChatMsgListModal.fromJson(response.data);
        isUserChatMessagesLoading = false;
        update();
        Future.delayed(const Duration(milliseconds: 500), () {
          if (listController.hasClients) {
            listController.animateTo(
              listController.position.maxScrollExtent,
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOut,
            );
          }
        });
        socket!.emit("all-messages-viewed", {
          "recipient_id": getUserId(),
          "sender_id": receiverId,
          "user_chat_id": chatMessages?.chat?.id
        });
      } else {
        isUserChatMessagesLoading = false;
        update();
      }
    } catch (e) {
      isUserChatMessagesLoading = false;
      update();
    }
  }

  ScrollController listController = ScrollController();
  bool isSendingMessage = false;

  sendChatMessage(
    int receiverId,
    bool isSaleChat,
    int? postId,
  ) async {
    if (isSendingMessage) {
      return;
    }
    isSendingMessage = true;
    update();
    Map<String, dynamic> body = {
      "sender_id": getUserId(),
      "receiver_id": receiverId,
      "message": chatMessageController.text.trim(),
      "is_sale_chat": isSaleChat,
      "post_id": isSaleChat ? postId : null,
      "shared_post_id": null
    };
    try {
      final response = await Services.sendChatMessage(body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        if ((chatMessages == null && isSaleChat) ||
            (chatMessages == null && isSaleChat == false)) {
          getUserChatMessages(isSaleChat, receiverId, postId);
          chatMessageController.clear();
          isSendingMessage = false;
          update();
          return;
        }
        chatMessageController.clear();
        isSendingMessage = false;
        update();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (listController.hasClients) {
            listController.animateTo(
                curve: Curves.easeOut,
                duration: const Duration(milliseconds: 200),
                listController.position.maxScrollExtent);
          }
        });
      } else {
        isSendingMessage = false;
        update();
        CustomSnackbars.showInfoSnackbar(response.data["message"]);
      }
    } catch (e) {
      isSendingMessage = false;
      update();
      if (e is DioException) {
        CustomSnackbars.showInfoSnackbar("${e.response?.data["message"]}");
        return;
      }
      CustomSnackbars.showInfoSnackbar("$e");

      log(e.toString());
    }
  }

  bool isSendingOfferLoading = false;
  sendOfferToClient(
    int receiverId,
  ) async {
    if (isSendingOfferLoading) {
      return;
    }
    isSendingOfferLoading = true;
    update();

    Map<String, dynamic> body = {
      "user_id": receiverId,
      "stylist_id": getUserId(),
      "total_scheduled_outfits": int.parse(outfitCountController.text),
      "work_amount": int.parse(amountController.text),
      "defalcor_fees": 10
    };

    final response = await Services.sendOfferToClient(body);

    if (response.statusCode == 201) {
      final inboxController = Get.find<InboxController>();

      await inboxController.getAllStylistWorkByClient(receiverId);
      Get.back();
      isSendingOfferLoading = false;
      update();
      CustomSnackbars.showSuccessSnackbar(response.data["message"]);
    } else {
      Get.back();
      isSendingOfferLoading = false;
      update();
      CustomSnackbars.showErrorSnackbar(response.data["message"]);
    }
  }

  editfferToClient(int workId) async {
    if (isSendingOfferLoading) {
      return;
    }
    isSendingOfferLoading = true;
    update();

    Map<String, dynamic> body = {
      "total_scheduled_outfits": int.parse(outfitCountController.text),
      "work_amount": int.parse(amountController.text),
      "defalcor_fees": 10
    };

    final response = await Services.editOfferToClient(body, workId);
    if (response.statusCode == 200 || response.statusCode == 201) {
      Get.back();
      isSendingOfferLoading = false;
      update();
      CustomSnackbars.showSuccessSnackbar("${response.data["message"]}");
    } else {
      Get.back();
      isSendingOfferLoading = false;
      update();
      CustomSnackbars.showErrorSnackbar("${response.data["message"]}");
    }
  }

  bool isPayDefalcorFeesLoading = false;
  bool isPayStylistFeesLoading = false;
  void payDefalcorFees(
      {required String paymentFrom,
      required int chatId,
      required int receiverId,
      required int postId}) async {
    try {
      isPayDefalcorFeesLoading = true;
      update();
      Map<String, dynamic> body = {
        "payment_amount": double.tryParse(defalcorFeesController.text),
        "customer_name": getUserData().name,
        "customer_email": getUserData().email,
        "is_apple_pay": true // optional
      };
      final response = await Services.paymentExecute(body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        isPayDefalcorFeesLoading = false;
        update();
        Get.back();
        // final response.data = jsonDecode(response.body);
        Get.to(() => PaymentGatewayScreen(
            stylistWorkId: null,
            chatId: chatId,
            receiverId: receiverId,
            postId: postId,
            itemSalePayment: true,
            paymentUrl: response.data["data"]["Data"]["PaymentURL"],
            paymentAmount: double.tryParse(defalcorFeesController.text)!,
            paymentFrom: paymentFrom));
      } else {
        isPayDefalcorFeesLoading = false;
        update();
        CustomSnackbars.showErrorSnackbar(response.data["message"]);
      }
    } catch (e) {
      isPayDefalcorFeesLoading = false;
      update();
      CustomSnackbars.showErrorSnackbar("$e");
    }
  }

  void payStylistFees(
      {required String paymentFrom,
      required int receiverId,
      required double paymentAmount,
      required int stylistWorkId}) async {
    isPayStylistFeesLoading = true;
    update();
    Map<String, dynamic> body = {
      "payment_amount": paymentAmount,
      "customer_name": getUserData().name,
      "customer_email": getUserData().email,
      "is_apple_pay": true // optional
    };
    final response = await Services.paymentExecute(body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      isPayStylistFeesLoading = false;
      update();
      Get.back();
      // final response.data = jsonDecode(response.body);
      Get.to(() => PaymentGatewayScreen(
          stylistWorkId: stylistWorkId,
          chatId: null,
          receiverId: receiverId,
          postId: null,
          itemSalePayment: false,
          paymentUrl: response.data["data"]["Data"]["PaymentURL"],
          paymentAmount: paymentAmount,
          paymentFrom: paymentFrom));
    } else {
      isPayStylistFeesLoading = false;
      update();
      CustomSnackbars.showErrorSnackbar("Execution Error");
    }
  }
}
