import 'dart:developer';
import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/models/bank_details_modal.dart';
import 'package:defalcor/models/blocked_user_model.dart';
import 'package:defalcor/models/check_is_following_modal.dart';
import 'package:defalcor/models/cities_model.dart';
import 'package:defalcor/models/follower_modal.dart';
import 'package:defalcor/models/following_modal.dart';
import 'package:defalcor/models/highlight_model.dart';
import 'package:defalcor/models/user_post_model.dart';
import 'package:defalcor/models/user_profile_modal.dart';
import 'package:defalcor/modules/auth/screen/login_screen.dart';
import 'package:defalcor/services/services.dart';
import 'package:defalcor/utils/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../constant/page_manager.dart';
import '../../../constant/service_locator.dart';

class ProfileController extends GetxController {
  final pageManager = getIt<PageManager>();

  final currentPassController = TextEditingController(),
      newPassController = TextEditingController(),
      cnfPassController = TextEditingController();
  bool isUnBlockinggAUserLoading = false;

  final FocusNode currentFocusNode = FocusNode(),
      newPassFocusNode = FocusNode(),
      cnfPassFocusNode = FocusNode();
  CitiesModel? cities;
  UserProfileModal? userProfile;
  HighlightModal? userHighlights;
  UserPostsModal? userPosts;
  UserProfileModal? otherUserProfile;
  HighlightModal? otherUserHighlights;
  UserPostsModal? otherUserPosts;
  bool isUserProfileLoading = false;
  bool isUserHighlightLoading = false;
  bool isUserPostsLoading = false;
  bool isUserSavedPostsLoading = false;
  bool isOtherUserProfileLoading = false;
  bool isOtherUserHighlightLoading = false;
  bool isOtherUserPostsLoading = false;
  CheckIsFollowingModal? followingList;
  bool? isFollowing = false;
  GetStorage box = GetStorage();
  TextEditingController bankNameController = TextEditingController();
  TextEditingController accountHolderNameController = TextEditingController();
  TextEditingController accountNumberController = TextEditingController();
  TextEditingController ibanController = TextEditingController();
  TextEditingController deleteController = TextEditingController();
  final fullNameController = TextEditingController();
  final userNameController = TextEditingController();
  final emailController = TextEditingController();
  final bioController = TextEditingController();
  bool isBankDetailsLoading = false;
  bool isBlockedUserLoading = false;
  BankDetails? bankDetails;
  bool isUpdatingPasswordLoading = false;
  bool isDeletingAccountLoading = false;
  bool isEditProfileLoading = false;
  bool isFollowingLoading = false;
  bool isFollowerLoading = false;
  UserFollowing? following;
  UserFollowers? followers;
  bool isBecomingStylistLoading = false;
  List<String> genderlist = ["male", "female"];
  String? selectedGender;
  int? selectedCityId;
  BlockedUserModel? blockedUser;
  ScrollController scrollController = ScrollController();
  int currentPage = 1;
  int totalPages = 1;
  bool isFetchingMore = false;

  @override
  void onInit() {
    super.onInit();
    // Your initialization code here
    getUserProfileData();
    getUserHighlights();
    getUserPosts();
    getCitiesData();
    scrollController.addListener(() {
      if (scrollController.position.maxScrollExtent ==
              scrollController.offset &&
          !isFetchingMore &&
          currentPage < totalPages) {
        fetchMorePosts();
      }
    });
  }

  void getUserProfileData() async {
    try {
      isUserProfileLoading = true;
      update();
      final response = await Services.getUserProfile(getUserId());
      if (response.statusCode == 200 || response.statusCode == 201) {
        // final response.data = jsonDecode(response.body);
        userProfile = UserProfileModal.fromJson(response.data);
        pageManager.profileImage.value =
            userProfile!.user!.profilePicture ?? '';
        isUserProfileLoading = false;
        update();
      } else {
        isUserProfileLoading = false;
        update();
      }
    } catch (e) {
      isUserProfileLoading = false;
      update();
    }
  }

  void getCitiesData() async {
    try {
      final response = await Services.getCities();
      if (response.statusCode == 200 || response.statusCode == 201) {
        // final response.data = jsonDecode(response.body);
        cities = CitiesModel.fromJson(response.data);
      }
    } catch (e) {
      log("$e");
    }
  }

  void becomeStylist() async {
    if (isBecomingStylistLoading) {
      return;
    }

    try {
      isBecomingStylistLoading = true;
      update();
      Map<String, dynamic> body = {"is_stylist": true};
      final response = await Services.makeStylist(body, getUserId());
      Get.back();

      if (response.statusCode == 200 || response.statusCode == 201) {
        isBecomingStylistLoading = false;
        getUserProfileData();
        CustomSnackbars.showSuccessSnackbar(response.data["message"]);
      } else {
        isBecomingStylistLoading = false;
        update();
        CustomSnackbars.showErrorSnackbar(response.data["message"]);
      }
    } catch (e) {
      isBecomingStylistLoading = false;
      update();
    }
  }

  void getOtherUserProfileData(int id) async {
    try {
      isOtherUserProfileLoading = true;
      update();
      final response = await Services.getUserProfile(id);
      if (response.statusCode == 200 || response.statusCode == 201) {
        // final response.data = jsonDecode(response.body);
        otherUserProfile = UserProfileModal.fromJson(response.data);
        pageManager.profileImage.value =
            otherUserProfile!.user!.profilePicture ?? '';
        isOtherUserProfileLoading = false;
        update();
      } else {
        isOtherUserProfileLoading = false;
        update();
      }
    } catch (e) {
      isOtherUserProfileLoading = false;
      update();
    }
  }

  void getUserHighlights() async {
    try {
      isUserHighlightLoading = true;
      update();
      final response = await Services.getUserHighlights(getUserId());
      if (response.statusCode == 200 || response.statusCode == 201) {
        // final response.data = jsonDecode(response.body);

        userHighlights = HighlightModal.fromJson(response.data);
        isUserHighlightLoading = false;
        update();
      } else {
        isUserHighlightLoading = false;
        update();
      }
    } catch (e) {
      isUserHighlightLoading = false;
      update();
    }
  }

  void getOtherUserHighlights(int id) async {
    try {
      isOtherUserHighlightLoading = true;
      update();
      final response = await Services.getUserHighlights(id);
      if (response.statusCode == 200 || response.statusCode == 201) {
        // final response.data = jsonDecode(response.body);

        otherUserHighlights = HighlightModal.fromJson(response.data);
        isOtherUserHighlightLoading = false;
        update();
      } else {
        isOtherUserHighlightLoading = false;
        update();
      }
    } catch (e) {
      isOtherUserHighlightLoading = false;
      update();
    }
  }

  void getUserPosts() async {
    try {
      isUserPostsLoading = true;
      update();
      final response = await Services.getUserPosts(getUserId(), currentPage);
      if (response.statusCode == 200) {
        final data = UserPostsModal.fromJson(response.data);
        userPosts = data;
        totalPages = data.totalPages!;

        isUserPostsLoading = false;
        update();
      } else {
        isUserPostsLoading = false;
        update();
      }
    } catch (e) {
      isUserPostsLoading = false;
      update();
    }
  }

  void fetchMorePosts() async {
    if (currentPage >= totalPages) return;

    isFetchingMore = true;
    update();

    currentPage++;
    final response = await Services.getUserPosts(getUserId(), currentPage);
    if (response.statusCode == 200) {
      final data = UserPostsModal.fromJson(response.data);
      userPosts?.posts?.addAll(data.posts ?? []);
    }

    isFetchingMore = false;
    update();
  }

  void fetchMoreOtherPosts(int id) async {
    if (currentPage >= totalPages) return;

    isFetchingMore = true;
    update();

    currentPage++;
    final response = await Services.getUserPosts(id, currentPage);
    if (response.statusCode == 200) {
      final data = UserPostsModal.fromJson(response.data);
      otherUserPosts?.posts?.addAll(data.posts ?? []);
    }

    isFetchingMore = false;
    update();
  }

  void getFollowers(int id) async {
    try {
      isFollowerLoading = true;
      update();
      final response = await Services.getfollowers(id);
      if (response.statusCode == 200 || response.statusCode == 201) {
        // final response.data = jsonDecode(response.body);

        followers = UserFollowers.fromJson(response.data);
        isFollowerLoading = false;
        update();
      } else {
        isFollowerLoading = false;
        update();
      }
    } catch (e) {
      isFollowerLoading = false;
      update();
    }
  }

  void getFollowing(int id) async {
    try {
      isFollowingLoading = true;
      update();
      final response = await Services.getfollowing(id);
      if (response.statusCode == 200 || response.statusCode == 201) {
        // final response.data = jsonDecode(response.body);

        following = UserFollowing.fromJson(response.data);
        isFollowingLoading = false;
        update();
      } else {
        isFollowingLoading = false;
        update();
      }
    } catch (e) {
      isFollowingLoading = false;
      update();
    }
  }

  void getOtherUserPosts(int id) async {
    try {
      isOtherUserPostsLoading = true;
      update();
      final response = await Services.getUserPosts(id, currentPage);
      if (response.statusCode == 200 || response.statusCode == 201) {
        // final response.data = jsonDecode(response.body);

        final data = UserPostsModal.fromJson(response.data);
        otherUserPosts = data;
        totalPages = data.totalPages!;
        isOtherUserPostsLoading = false;
        update();
      } else {
        isOtherUserPostsLoading = false;
        update();
      }
    } catch (e) {
      isOtherUserPostsLoading = false;
      update();
    }
  }

  void getBankDetails() async {
    try {
      isBankDetailsLoading = true;
      update();
      final response = await Services.getBankDetails(getUserId());
      if (response.statusCode == 200 || response.statusCode == 201) {
        // final response.data = jsonDecode(response.body);

        bankDetails = BankDetails.fromJson(response.data);
        isBankDetailsLoading = false;
        update();
      } else {
        isBankDetailsLoading = false;
        update();
      }
    } catch (e) {
      isBankDetailsLoading = false;
      update();
    }
  }

  void getBlockedUser() async {
    try {
      isBlockedUserLoading = true;
      update();
      final response = await Services.getBlockedUser();
      if (response.statusCode == 200 || response.statusCode == 201) {
        // final response.data = jsonDecode(response.body);

        blockedUser = BlockedUserModel.fromJson(response.data);
        isBlockedUserLoading = false;
        update();
      } else {
        isBlockedUserLoading = false;
        update();
      }
    } catch (e) {
      isBlockedUserLoading = false;
      update();
    }
  }

  void createBankDetails(bool isEdit) async {
    if (isBankDetailsLoading) {
      return;
    }

    try {
      isBankDetailsLoading = true;
      update();

      Map<String, dynamic> body = {
        "bank_name": bankNameController.value.text.trim(),
        "account_holder_name": accountHolderNameController.value.text.trim(),
        "account_number": accountNumberController.value.text.trim(),
        "iban": ibanController.value.text.trim()
      };
      if (!isEdit) {
        body["user_id"] = getUserId();
      }
      final response = isEdit
          ? await Services.updateBankDetails(body, getUserId())
          : await Services.createBankDetails(body);
      Get.back();

      if (response.statusCode == 201 ||
          response.statusCode == 200 ||
          response.statusCode == 201) {
        isBankDetailsLoading = false;
        update();
        getBankDetails();
        CustomSnackbars.showSuccessSnackbar(response.data["message"]);
      } else {
        isBankDetailsLoading = false;
        update();
        CustomSnackbars.showErrorSnackbar(response.data["message"]);
      }
    } catch (e) {
      isBankDetailsLoading = false;
      update();
    }
  }

  void updatePassword(
    bool isFromReset,
    String email,
  ) async {
    if (isUpdatingPasswordLoading) {
      return;
    }
    isUpdatingPasswordLoading = true;
    update();
    if (isFromReset == false) {
      final box = GetStorage();
      if (currentPassController.text.trim() != box.read("currentPassword")) {
        CustomSnackbars.showInfoSnackbar("Current password mismatch.");
        isUpdatingPasswordLoading = false;
        update();
        return;
      }
    }
    Map<String, dynamic> body = {
      "email": isFromReset ? email : getUserData().email,
      "password": newPassController.text.trim()
    };
    final response = await Services.updatePassword(body);
    Get.back();

    if (response.statusCode == 200 || response.statusCode == 201) {
      isUpdatingPasswordLoading = false;
      update();
      box.write("currentPassword", newPassController.text.trim());
      CustomSnackbars.showSuccessSnackbar(response.data["message"]);
    } else {
      isUpdatingPasswordLoading = false;
      update();
      CustomSnackbars.showErrorSnackbar(response.data["message"]);
    }
  }

  void checkIsFollowing(int id) async {
    try {
      final response = await Services.checkIsFollowing(getUserId());
      if (response.statusCode == 200 || response.statusCode == 201) {
        // final response.data = jsonDecode(response.body);
        followingList = CheckIsFollowingModal.fromJson(response.data);
      }
      isFollowing = followingList?.userFollowingIds?.contains(id);
      update();
    } catch (e) {
      log("$e");
    }
  }

  void deleteAccount() async {
    if (isDeletingAccountLoading) {
      return;
    }
    try {
      isDeletingAccountLoading = true;
      update();
      Map<String, String> body = {"email": getUserData().email!};
      final response = await Services.deleteAccount(body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        isDeletingAccountLoading = false;
        update();
        Get.offAll(() => const LoginScreen());
      } else {
        isDeletingAccountLoading = false;
        update();
        CustomSnackbars.showInfoSnackbar(response.data["message"]);
      }
    } catch (e) {
      log("$e");
    }
  }

  void editProfile() async {
    if (isEditProfileLoading) {
      return;
    }
    isEditProfileLoading = true;
    update();
    try {
      Map<String, dynamic> body = {
        "name": fullNameController.text.trim(),
        "gender": selectedGender,
        "city_id": selectedCityId,
        "email": emailController.text.trim(),
        "username": userNameController.text.trim(),
        "bio": bioController.text.trim(),
      };
      final response = await Services.updateProfile(body, getUserId());
      if (response.statusCode == 200 || response.statusCode == 201) {
        isEditProfileLoading = false;
        update();
        getUserProfileData();
        CustomSnackbars.showSuccessSnackbar(response.data["message"]);
      } else {
        isEditProfileLoading = false;
        update();
        CustomSnackbars.showErrorSnackbar(response.data["message"]);
      }
    } catch (e) {
      isEditProfileLoading = false;
      update();
      log("$e");
    }
  }

  unBlockAUser(int userId) async {
    if (isUnBlockinggAUserLoading) {
      return;
    }
    try {
      isUnBlockinggAUserLoading = true;
      update();

      Map<String, dynamic> body = {
        "blocked_user_id": userId,
        "blocked_by_id": getUserId()
      };

      final response = await Services.unblockUser(body);
      if (response.statusCode == 201) {
        isUnBlockinggAUserLoading = false;
        update();
        Get.back();

        CustomSnackbars.showSuccessSnackbar(response.data["message"]);
      } else {
        isUnBlockinggAUserLoading = false;
        update();
        Get.back();
        CustomSnackbars.showInfoSnackbar(response.data["message"]);
      }
    } catch (e) {
      isUnBlockinggAUserLoading = false;
      update();
    }
  }
}
