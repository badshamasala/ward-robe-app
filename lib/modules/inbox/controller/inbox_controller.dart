import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/models/coupon_categories_model.dart';
import 'package:defalcor/models/coupon_detail_modal.dart';
import 'package:defalcor/models/coupon_list_modal.dart';
import 'package:defalcor/models/get_all_client_of_stylist.dart';
import 'package:defalcor/models/get_all_stylist_work.dart';
import 'package:defalcor/models/get_all_stylists_of_client.dart';
import 'package:defalcor/models/user_all_chat_list.dart';
import 'package:defalcor/models/user_none_sale_chat_list_model.dart';
import 'package:defalcor/models/user_post_model.dart';
import 'package:defalcor/models/user_sale_purchase.dart';
import 'package:defalcor/models/user_suggestion_model.dart';
import 'package:defalcor/services/services.dart';
import 'package:defalcor/utils/custom_snackbar.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class InboxController extends GetxController {
  RxString couponListType = ''.obs;
  UserSuggestion? suggestion;
  UserNoneSaleChatList? noneSaleChatList;
  UserAllChatList? allChatList;
  UserSalePurchase? salePurhaseChatList;
  List<UserSalePurchaseUserChats?>? salesChat;
  List<UserSalePurchaseUserChats?>? purchaseChat;
  GetAllClientsOfStylist? clients;
  GetAllStylistsOfClient? stylists;
  GetAllStylistWork? stylistWork;
  bool isUserAllChatListLoading = false;
  bool isUserSalesChatListLoading = false;
  bool isUserPurchaseChatListLoading = false;
  bool isSuggestionLoading = false;
  bool isClientsOfStylistLoading = false;
  bool isStylistsOfClientLoading = false;
  bool isStylistWorkLoading = false;
  TextEditingController suggestionController = TextEditingController();
  bool isPaymentLoading = false;
  bool isCreateSuggestionLoading = false;
  CouponList? coupons;
  bool isAllCouponsLoading = false;
  bool isCouponDetailLoading = false;
  bool isShareToChatLoading = false;
  CouponDetail? coupon;
  CouponCategories? couponCategories;
  bool isCouponCategoriesLoading = false;
  bool isRejectingLoads = false;

  //Chats

  getUserNonSaleChatList() async {
    try {
      isUserAllChatListLoading = true;
      update();
      final response = await Services.getUserNoneSaleChatList(getUserId());

      if (response.statusCode == 200 || response.statusCode == 201) {
        // final response.data = jsonDecode(response.body);

        noneSaleChatList = UserNoneSaleChatList.fromJson(response.data);

        isUserAllChatListLoading = false;
        update();
      } else {
        isUserAllChatListLoading = false;
        update();
      }
    } catch (e) {
      isUserAllChatListLoading = false;
      update();
    }
  }

  getUserAllChatList() async {
    try {
      isUserAllChatListLoading = true;
      update();
      final response = await Services.getUserAllChatList(getUserId());

      if (response.statusCode == 200 || response.statusCode == 201) {
        // final response.data = jsonDecode(response.body);

        allChatList = UserAllChatList.fromJson(response.data);

        isUserAllChatListLoading = false;
        update();
      } else {
        isUserAllChatListLoading = false;
        update();
      }
    } catch (e) {
      isUserAllChatListLoading = false;
      update();
    }
  }

  getUserSalesChatList() async {
    try {
      isUserSalesChatListLoading = true;
      update();
      final response = await Services.getUserSalePurchaseChatList(getUserId());

      if (response.statusCode == 200 || response.statusCode == 201) {
        // final response.data = jsonDecode(response.body);

        salePurhaseChatList = UserSalePurchase.fromJson(response.data);

        salesChat = salePurhaseChatList?.userChats
            ?.where((element) => element?.post?.userId == getUserId())
            .toList();

        isUserSalesChatListLoading = false;
        update();
      } else {
        isUserSalesChatListLoading = false;
        update();
      }
    } catch (e) {
      isUserSalesChatListLoading = false;
      update();
    }
  }

  getUserPurchaseChatList() async {
    try {
      isUserPurchaseChatListLoading = true;
      update();
      final response = await Services.getUserSalePurchaseChatList(getUserId());

      if (response.statusCode == 200 || response.statusCode == 201) {
        // final response.data = jsonDecode(response.body);

        salePurhaseChatList = UserSalePurchase.fromJson(response.data);

        purchaseChat = salePurhaseChatList?.userChats
            ?.where((element) => element?.post?.userId != getUserId())
            .toList();

        isUserPurchaseChatListLoading = false;
        update();
      } else {
        isUserPurchaseChatListLoading = false;
        update();
      }
    } catch (e) {
      isUserPurchaseChatListLoading = false;
      update();
    }
  }

  getUserSuggestion() async {
    try {
      isSuggestionLoading = true;
      update();
      final response = await Services.getSuggestion(getUserId());

      if (response.statusCode == 200 || response.statusCode == 201) {
        // final response.data = jsonDecode(response.body);

        suggestion = UserSuggestion.fromJson(response.data);

        isSuggestionLoading = false;
        update();
      } else {
        isSuggestionLoading = false;
        update();
      }
    } catch (e) {
      isSuggestionLoading = false;
      update();
    }
  }

  void createSuggestion() async {
    isCreateSuggestionLoading = true;
    update();
    Map<String, dynamic> body = {
      "user_id": getUserId(),
      "suggestion": suggestionController.text.trim()
    };
    final response = await Services.createSuggestion(body);
    if (response.statusCode == 201) {
      isCreateSuggestionLoading = false;
      update();
      Get.back();
      getUserSuggestion();
    } else {
      isCreateSuggestionLoading = false;
      update();
      CustomSnackbars.showErrorSnackbar("Error unknown");
    }
  }

  // Client List

  getAllClientsOfStylist() async {
    try {
      isClientsOfStylistLoading = true;
      update();
      final response = await Services.getAllClientsOfStylist(getUserId());

      if (response.statusCode == 200 || response.statusCode == 201) {
        // final response.data = jsonDecode(response.body);

        clients = GetAllClientsOfStylist.fromJson(response.data);

        isClientsOfStylistLoading = false;
        update();
      } else {
        isClientsOfStylistLoading = false;
        update();
      }
    } catch (e) {
      isClientsOfStylistLoading = false;
      update();
    }
  }

  // Stylist List

  getAllStylistOfClient() async {
    try {
      isStylistsOfClientLoading = true;
      update();
      final response = await Services.getAllStylistsOfClient(getUserId());

      if (response.statusCode == 200 || response.statusCode == 201) {
        // final response.data = jsonDecode(response.body);

        stylists = GetAllStylistsOfClient.fromJson(response.data);

        isStylistsOfClientLoading = false;
        update();
      } else {
        isStylistsOfClientLoading = false;
        update();
      }
    } catch (e) {
      isStylistsOfClientLoading = false;
      update();
    }
  }

// Stylist Work By CLient

  getAllStylistWorkByClient(int clientId) async {
    try {
      isStylistWorkLoading = true;
      update();
      final response = await Services.getAllStylistWorkByClient(clientId);

      if (response.statusCode == 200 || response.statusCode == 201) {
        // final response.data = jsonDecode(response.body);

        stylistWork = GetAllStylistWork.fromJson(response.data);

        isStylistWorkLoading = false;
        update();
      } else {
        isStylistWorkLoading = false;
        update();
      }
    } catch (e) {
      isStylistWorkLoading = false;
      update();
    }
  }

  // Stylist Work by Stylist
  getAllStylistWorkByStylist(int stylistId) async {
    try {
      isStylistWorkLoading = true;
      update();
      final response = await Services.getAllStylistWorkByStylist(stylistId);

      if (response.statusCode == 200 || response.statusCode == 201) {
        // final response.data = jsonDecode(response.body);

        stylistWork = GetAllStylistWork.fromJson(response.data);

        isStylistWorkLoading = false;
        update();
      } else {
        isStylistWorkLoading = false;
        update();
      }
    } catch (e) {
      isStylistWorkLoading = false;
      update();
    }
  }

  void getAllCouponsByCategoryId({required int categoryId}) async {
    try {
      isAllCouponsLoading = true;
      update();
      final response = await Services.getAllCouponsByCategoryId(categoryId);

      if (response.statusCode == 200 || response.statusCode == 201) {
        // final response.data = jsonDecode(response.body);

        coupons = CouponList.fromJson(response.data);

        isAllCouponsLoading = false;
        update();
      } else {
        isAllCouponsLoading = false;
        update();
      }
    } catch (e) {
      isAllCouponsLoading = false;
      update();
    }
  }

  void getCouponCategories() async {
    try {
      isCouponCategoriesLoading = true;
      update();
      final response = await Services.getCouponCategories();

      if (response.statusCode == 200) {
        couponCategories = CouponCategories.fromJson(response.data);

        isCouponCategoriesLoading = false;
        update();
      } else {
        isCouponCategoriesLoading = false;
        update();
      }
    } catch (e) {
      isCouponCategoriesLoading = false;
      update();
    }
  }

  void getCouponDetail(int couponId) async {
    try {
      isCouponDetailLoading = true;
      update();
      final response = await Services.getCouponDetail(couponId);

      if (response.statusCode == 201) {
        // final response.data = jsonDecode(response.body);

        coupon = CouponDetail.fromJson(response.data);
        isCouponDetailLoading = false;
        update();
      } else {
        isCouponDetailLoading = false;
        update();
      }
    } catch (e) {
      isCouponDetailLoading = false;
      update();
    }
  }

  // reject stylist work
  rejectStylistWork(int receiverId) async {
    isRejectingLoads = true;
    update();
    Map<String, dynamic> body = {
      "work_status": "rejected",
      "user_id": getUserId(),
      "stylist_id": null,
      "stylist_work_id": stylistWork?.stylistWorks?[0]?.id
    };
    final response = await Services.updateStylistWork(body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      isRejectingLoads = true;
      update();
      getAllStylistWorkByStylist(receiverId);
      Get.back();

      CustomSnackbars.showSuccessSnackbar("${response.data["message"]}");
    } else {
      Get.back();

      CustomSnackbars.showSuccessSnackbar("${response.data["message"]}");
      isRejectingLoads = true;
      update();
    }
  }

  shareToChat(UserAllChatListUserChatsUser? data, UserPostsModalPosts? post,
      UserAllChatListUserChats? item) async {
    try {
      if (isShareToChatLoading) {
        return;
      }
      isShareToChatLoading = true;
      update();
      Map<String, dynamic> body = {
        "sender_id": getUserId(),
        "receiver_id": data!.id,
        "message": post!.description,
        "is_sale_chat": item!.isSaleChat,
        "shared_post_id": post.id,
        "post_id": item.isSaleChat! ? item.postId : null
      };

      final response = await Services.sharePostToChat(body);
      Get.back();
      if (response.statusCode == 200 || response.statusCode == 201) {
        isShareToChatLoading = false;
        update();
        CustomSnackbars.showSuccessSnackbar(response.data["message"]);
      } else {
        isShareToChatLoading = false;
        update();
        CustomSnackbars.showInfoSnackbar(response.data["message"]);
      }
    } catch (e) {
      isShareToChatLoading = false;
      update();
      if (e is DioException) {
        CustomSnackbars.showInfoSnackbar("${e.response?.data["message"]}");
        return;
      }
      CustomSnackbars.showInfoSnackbar("$e");
    }
  }
}
