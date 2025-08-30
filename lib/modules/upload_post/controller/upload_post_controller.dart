import 'dart:developer';
import 'dart:io';
import 'dart:typed_data';
import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/models/brand_modal.dart';
import 'package:defalcor/models/color_model.dart';
import 'package:defalcor/models/favorite_outfit_model.dart';
import 'package:defalcor/models/get_scheduled_outfit_by_work_id.dart';
import 'package:defalcor/models/occasion_model.dart';
import 'package:defalcor/models/schedule_outfit_user_model.dart';
import 'package:defalcor/models/search_user_modal.dart';
import 'package:defalcor/models/season_model.dart';
import 'package:defalcor/models/user_clothing_model.dart';
import 'package:defalcor/models/user_outfit_model.dart';
import 'package:defalcor/modules/category/controller/place_category_controller.dart';
import 'package:defalcor/modules/inbox/controller/inbox_controller.dart';
import 'package:defalcor/modules/upload_post/screen/view_schedule_outfit.dart';
import 'package:defalcor/services/services.dart';
import 'package:defalcor/utils/custom_snackbar.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:video_player/video_player.dart';

class UploadPostController extends GetxController {
  final outfitIdeaSelect = true.obs;
  final RxString selectedMonth = DateFormat('MMMM').format(DateTime.now()).obs;
  final categoryController = TextEditingController(),
      categoryNameController = TextEditingController();
  final categoryNameFocusNode = FocusNode();
  bool isScheduleOutfitLoading = false;
  final categorySaveVisible = false.obs;
  bool isAllOutfitLoading = true;
  RxList selectImageList = [].obs;
  RxList selectWardrobeList = [].obs;
  RxString selectColorId = ''.obs,
      selectSeasonsId = ''.obs,
      selectBrandId = ''.obs,
      selectOccasionId = ''.obs;
  final TextEditingController captionAndMentionController =
      TextEditingController();
  final RxList<SeasonModalSeasons?>? seasonList = <SeasonModalSeasons>[].obs;
  final RxList<OccasionModalOccasions?>? occasionList =
      <OccasionModalOccasions>[].obs;
  final RxList<ColorModalColors?>? colorList = <ColorModalColors>[].obs;
  final RxList<BrandModalBrands?>? brandList = <BrandModalBrands>[].obs;

  final Rx<DateTime> focusedDay = DateTime.now().obs;
  Rx<DateTime>? selectedDay;

  int length = 0;
  bool isForSale = false;
  String? wardrobeImageToPost;

  final categoryFocusNode = FocusNode();
  RxString gender = 'male'.obs;
  RxString profilePhotoPath = "".obs;
  late File image;
  XFile? file;

  List itemPostList = [
    {'thumbnail': '', 'video': '', 'image': '', 'price': '', 'type': ''}
  ].obs;

  List<SearchUserModalResults?> mentionsList = [];

  List<String> timeList = ["morning", "noon", "evening", "night"];
  String? selectedTime = "morning";
  XFile? videoFile;
  VideoPlayerController? videoController;
  //Upload Post

  UserOutfitModal? outfitByUser;
  FavoriteUserOutfitModal? favoriteUserOutfit;

  UserClothingModal? userClothing;
  bool isClothingLoading = false;
  getUserClothing(int? clientId) async {
    try {
      isClothingLoading = true;
      update();
      final response = await Services.getUserCloths(clientId ?? getUserId());
      if (response.statusCode == 200 || response.statusCode == 201) {
        // final response.data = jsonDecode(response.body);
        userClothing = UserClothingModal.fromJson(response.data);
        isClothingLoading = false;
        update();
      } else {
        isClothingLoading = false;
        update();
      }
    } catch (e) {
      isClothingLoading = false;
      update();
    }
  }

  bool isCreatingOutfit = false;
  createUserOutfit(
      int? clientId, UserClothingModal? clothing, Uint8List imageBytes) async {
    if (isCreatingOutfit) {
      return;
    }

    try {
      isCreatingOutfit = true;
      update();

      List<int?> selectedClothingIds = clothing!.userClothingCategories!
          .expand((category) => category!.userClothings!)
          .where((clothing) => clothing!.isSelected == true)
          .map((clothing) =>
              clothing!.id) // Extract the id of the selected clothing
          .toList();
      final res = await Services.checkOutfitExist(
          clientId ?? getUserId(), selectedClothingIds.join(","));
      if (res.statusCode == 200) {
        if (res.data["outfit_exist"]) {
          isCreatingOutfit = false;
          update();
          CustomSnackbars.showInfoSnackbar("Outfit already exist.");

          return;
        }
      }

      Map<String, dynamic> mediaBody = {
        "file_name": "outfitImage-${DateTime.now().microsecondsSinceEpoch}.png",
        "file_type": "image/png"
      };

      final mediaResponse = await Services.getMediaUploadUrl(mediaBody);

      if (mediaResponse.statusCode == 200) {
        final uploadResponse = await Services.uploadImageToS3(
            imageBytes, mediaResponse.data["uploadUrl"], "png");
        if (uploadResponse.statusCode == 200) {
          Map<String, dynamic> body = {
            "user_id": clientId ?? getUserId(),
            "user_clothing_ids": selectedClothingIds,
            "outfit_image": mediaResponse.data["fileUrl"]
          };
          if (clientId != null) {
            body["stylist_id"] = getUserId();
          }

          final response = clientId != null
              ? await Services.createOutfitByStylist(body)
              : await Services.createOutfitByUser(body);
          if (response.statusCode == 201) {
            // // final response.data = jsonDecode(response.body);
            for (var i = 0; i < clothing.userClothingCategories!.length; i++) {
              clothing.userClothingCategories?[i]!.userClothings
                  ?.forEach((element) {
                element!.isSelected = false;
              });
            }
            length = 0;
            Get.find<PlaceCategoryController>().length = 0;
            Get.find<PlaceCategoryController>().update();
            isCreatingOutfit = false;
            update();
            Get.back();
            CustomSnackbars.showSuccessSnackbar(response.data["message"]);
          } else {
            isCreatingOutfit = false;
            update();
            CustomSnackbars.showErrorSnackbar(response.data["message"]);
          }
        } else {
          isCreatingOutfit = false;
          update();
          CustomSnackbars.showErrorSnackbar(uploadResponse.data["message"]);
        }
      }
    } catch (e) {
      isCreatingOutfit = false;
      update();
      if (e is DioException) {
        CustomSnackbars.showErrorSnackbar("Network error: ${e.message}");
      } else {
        CustomSnackbars.showErrorSnackbar("Something went wrong: $e");
      }
    }
  }

  bool isEditingOutfit = false;

  editUserOutfit(int? clientId, List<int> selectedClothingIds,
      Uint8List imageBytes, int outfitId) async {
    if (isEditingOutfit) {
      return;
    }
    try {
      isEditingOutfit = true;
      update();

      Map<String, dynamic> mediaBody = {
        "file_name": "outfitImage-${DateTime.now().microsecondsSinceEpoch}.png",
        "file_type": "image/png"
      };

      final mediaResponse = await Services.getMediaUploadUrl(mediaBody);
      if (mediaResponse.statusCode == 200) {
        final uploadResponse = await Services.uploadImageToS3(
            imageBytes, mediaResponse.data["uploadUrl"], "png");
        if (uploadResponse.statusCode == 200) {
          final response = await Services.editOutfit(
              outfitId, mediaResponse.data["fileUrl"], selectedClothingIds);
          if (response.statusCode == 201 || response.statusCode == 200) {
            getAllOutfitByUser(clientId ?? getUserId());
            isEditingOutfit = false;
            update();
            Get.back();
            CustomSnackbars.showSuccessSnackbar(response.data["message"]);
          } else {
            isEditingOutfit = false;
            update();
            CustomSnackbars.showErrorSnackbar(response.data["message"]);
          }
        } else {
          isEditingOutfit = false;
          update();
          CustomSnackbars.showErrorSnackbar(uploadResponse.data["message"]);
        }
      }
    } catch (e) {
      isCreatingOutfit = false;
      update();
      if (e is DioException) {
        isCreatingOutfit = false;
        update();
        log("${e.error}");
        CustomSnackbars.showErrorSnackbar(
            "Network error: ${e.error} ${e.message}");
      } else {
        isCreatingOutfit = false;
        update();
        CustomSnackbars.showErrorSnackbar("Something went wrong: $e");
      }
    }
  }

  //toggle is for sale

  toggleIsForSale() {
    isForSale = !isForSale;
    update();
  }

  //Get All Oufits
  void getAllOutfitByUser(int userId) async {
    // isAllOutfitLoading = true;
    // update();
    try {
      final response = await Services.getOutfitByUser(userId);
      if (response.statusCode == 200 || response.statusCode == 201) {
        // final response.data = jsonDecode(response.body);
        outfitByUser = UserOutfitModal.fromJson(response.data);
        isAllOutfitLoading = false;
        update();
      } else {
        isAllOutfitLoading = false;
        update();
      }
    } catch (e) {
      isAllOutfitLoading = false;
      update();
    }
  }

  bool isFavoriteOutfitLoading = false;
  //Get Favroite Outfit List
  Future<void> getfavouriteOutfitByUser(int userId) async {
    isFavoriteOutfitLoading = true;
    update();
    final response = await Services.getFavouriteOutfitByUser(userId);

    if (response.statusCode == 200 || response.statusCode == 201) {
      // final response.data = jsonDecode(response.body);
      favoriteUserOutfit = FavoriteUserOutfitModal.fromJson(response.data);
      isFavoriteOutfitLoading = false;
      update();
    } else {
      isFavoriteOutfitLoading = false;
      update();
    }
  }
  //Get Season List

  Future<void> getSeasonListData() async {
    try {
      final response = await Services.getAllSeason();
      if (response.statusCode == 200 || response.statusCode == 201) {
        // final response.data = jsonDecode(response.body);
        SeasonModal data = SeasonModal.fromJson(response.data);
        if (data.seasons!.isNotEmpty) {
          seasonList?.value = data.seasons ?? [];
          update();
        }
      } else {
        seasonList?.value = [];
      }
    } catch (e) {
      log("$e");
    }
  }

  //Get Occasion List
  Future<void> getOccasionListData() async {
    final response = await Services.getAllOccasion();
    if (response.statusCode == 200 || response.statusCode == 201) {
      // final response.data = jsonDecode(response.body);
      OccasionModal data = OccasionModal.fromJson(response.data);
      if (data.occasions!.isNotEmpty) {
        occasionList?.value = data.occasions ?? [];
        update();
      }
    } else {
      occasionList?.value = [];
    }
  }

  //Get Color List
  Future<void> getColorListData() async {
    final response = await Services.getAllColor();
    if (response.statusCode == 200 || response.statusCode == 201) {
      // final response.data = jsonDecode(response.body);
      ColorModal data = ColorModal.fromJson(response.data);
      if (data.colors!.isNotEmpty) {
        colorList?.value = data.colors ?? [];
        update();
      }
    } else {
      colorList?.value = [];
    }
  }

  //Get Brand List
  Future<void> getBrandListData() async {
    final response = await Services.getAllBrand();
    if (response.statusCode == 200 || response.statusCode == 201) {
      // final response.data = jsonDecode(response.body);
      BrandModal data = BrandModal.fromJson(response.data);
      if (data.brands!.isNotEmpty) {
        brandList?.value = data.brands ?? [];
        update();
      }
    } else {
      brandList?.value = [];
    }
  }

  //schedule outfit by user
  void scheduleOutfit(int? outfitId, int? clientId) async {
    if (isScheduleOutfitLoading) {
      return;
    }
    isScheduleOutfitLoading = true;
    update();
    Map<String, dynamic> body = {
      "user_outfit_id": outfitId,
      "scheduled_date":
          DateFormat('yyyy-MM-dd').format(selectedDay?.value ?? DateTime.now()),
      "time": selectedTime //"morning", "noon", "evening", "night" (OPTIONAL)
    };
    if (clientId != null) {
      body["stylist_id"] = getUserId();
    }
    final response = clientId != null
        ? await Services.scheduleOutfitByStylist(body)
        : await Services.scheduleOutfitByUser(body);
    if (response.statusCode == 201) {
      if (clientId != null) {
        final controller = Get.find<InboxController>();
        Map<String, dynamic> body1 = {
          "stylist_id": getUserId(),
          "stylist_work_id": controller.stylistWork?.stylistWorks?[0]?.id,
          "user_scheduled_outfit_ids": [
            response.data["user_outfit_schedule_id"]
          ]
        };
        Services.addOutfitToStylistWork(body1);
      }
      outfitByUser!.userOutfits?.forEach((element) {
        element!.isSelected = false;
      });
      Get.back();
      Get.to(() => ViewScheduleOutfit(
            clientId: clientId,
          ));
      CustomSnackbars.showSuccessSnackbar(response.data["message"]);
      isScheduleOutfitLoading = false;
      update();
    } else {
      response.data["message"];
      CustomSnackbars.showInfoSnackbar(response.data["message"]);

      isScheduleOutfitLoading = false;
      update();
    }
  }

  ScheduledOutfitByUser? upcomingScheduledOutfit;
  GetScheduledOutfitByWorkId? outfitByWorkId;
  bool isUpcomingScheduledOutfitByUserLoading = true;
  bool isScheduledOutfitByWorkIdLoading = true;
  ScheduledOutfitByUser? pastScheduledOutfitByUser;
  bool isPastScheduledOutfitByUserLoading = true;
  getUpcomingScheduledOutfitByUser(int userId) async {
    final response = await Services.getUpcomingScheduledOutfitByUser(userId);
    if (response.statusCode == 200 || response.statusCode == 201) {
      // final response.data = jsonDecode(response.body);
      upcomingScheduledOutfit = ScheduledOutfitByUser.fromJson(response.data);
      isUpcomingScheduledOutfitByUserLoading = false;
      update();
    } else {
      isUpcomingScheduledOutfitByUserLoading = false;
      update();
    }
  }

  getScheduledOutfitByWorkId(int userId) async {
    final response = await Services.getScheduledOutfitByWorkId(userId);
    if (response.statusCode == 200 || response.statusCode == 201) {
      // final response.data = jsonDecode(response.body);
      outfitByWorkId = GetScheduledOutfitByWorkId.fromJson(response.data);
      isScheduledOutfitByWorkIdLoading = false;
      update();
    } else {
      isScheduledOutfitByWorkIdLoading = false;
      update();
    }
  }

  getPastScheduledOutfitByUser(int userId) async {
    final response = await Services.getPastScheduledOutfitByUser(userId);
    if (response.statusCode == 200 || response.statusCode == 201) {
      // final response.data = jsonDecode(response.body);
      pastScheduledOutfitByUser = ScheduledOutfitByUser.fromJson(response.data);
      isPastScheduledOutfitByUserLoading = false;
      update();
    } else {
      isPastScheduledOutfitByUserLoading = false;
      update();
    }
  }

  bool isDeletingOutfitLoading = false;
  deleteOutfit(int? clientId, int outfitId) async {
    if (isDeletingOutfitLoading) {
      return;
    }
    try {
      isDeletingOutfitLoading = true;
      update();
      final response = await Services.deleteOutfit(outfitId);
      Get.back();
      if (response.statusCode == 200 || response.statusCode == 201) {
        isDeletingOutfitLoading = false;
        update();
        getAllOutfitByUser(clientId ?? getUserId());
        CustomSnackbars.showSuccessSnackbar(response.data["message"]);
      } else {
        isDeletingOutfitLoading = false;
        update();
        CustomSnackbars.showInfoSnackbar(response.data["message"]);
      }
    } catch (e) {
      isDeletingOutfitLoading = false;
      update();
      CustomSnackbars.showInfoSnackbar(e.toString());
    }
  }
}
