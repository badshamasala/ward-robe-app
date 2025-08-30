import 'dart:developer';
import 'dart:io';
import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/models/color_cloth_modal.dart';
import 'package:defalcor/models/occasion_cloth_modal.dart';
import 'package:defalcor/models/season_cloth_modal.dart';
import 'package:defalcor/models/user_clothing_model.dart';
import 'package:defalcor/services/services.dart';
import 'package:defalcor/utils/custom_snackbar.dart';
import 'package:get/get.dart';
import '../../../models/brand_cloth_modal.dart';

class PlaceCategoryController extends GetxController {
  UserClothingModal? userClothing;
  bool isClothingLoading = false;
  BrandCloth? brandCloth;
  bool isBrandClothLoading = false;
  ColorCloth? colorCloth;
  bool isColorClothLoading = false;
  SeasonCloth? seasonCloth;
  bool isSeasonClothLoading = false;
  OccasionCloth? occasionCloth;
  bool isOccasionClothLoading = false;
  int length = 0;
  @override
  void onInit() {
    super.onInit();
    getAllCloth();
    getSeasonCloth();
    getOccasionCloth();
    getColorCloth();
    getBrandCloth();
  }

  getAllCloth() async {
    try {
      isClothingLoading = true;
      update();
      final response = await Services.getUserCloths(getUserId());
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

  void getBrandCloth() async {
    try {
      isBrandClothLoading = true;
      update();
      final response = await Services.getBrandCloth(getUserId());
      if (response.statusCode == 200 || response.statusCode == 201) {
        // final response.data = jsonDecode(response.body);
        brandCloth = BrandCloth.fromJson(response.data);
        isBrandClothLoading = false;
        update();
      } else {
        isBrandClothLoading = false;
        update();
      }
    } catch (e) {
      log("$e");
    }
  }

  void getColorCloth() async {
    try {
      isColorClothLoading = true;
      update();
      final response = await Services.getColorCloth(getUserId());
      if (response.statusCode == 200 || response.statusCode == 201) {
        // final response.data = jsonDecode(response.body);
        colorCloth = ColorCloth.fromJson(response.data);
        isColorClothLoading = false;
        update();
      } else {
        isColorClothLoading = false;
        update();
      }
    } catch (e) {
      log("$e");
    }
  }

  void getSeasonCloth() async {
    try {
      isSeasonClothLoading = true;
      update();
      final response = await Services.getSeasonCloth(getUserId());
      if (response.statusCode == 200 || response.statusCode == 201) {
        // final response.data = jsonDecode(response.body);
        seasonCloth = SeasonCloth.fromJson(response.data);
        isSeasonClothLoading = false;
        update();
      } else {
        isSeasonClothLoading = false;
        update();
      }
    } catch (e) {
      log("$e");
    }
  }

  void getOccasionCloth() async {
    try {
      isOccasionClothLoading = true;
      update();
      final response = await Services.getOccasionCloth(getUserId());
      if (response.statusCode == 200 || response.statusCode == 201) {
        // final response.data = jsonDecode(response.body);
        occasionCloth = OccasionCloth.fromJson(response.data);
        isOccasionClothLoading = false;
        update();
      } else {
        isOccasionClothLoading = false;
        update();
      }
    } catch (e) {
      log("$e");
    }
  }

  bool isCreatingOutfit = false;
  createUserOutfit(int? clientId, UserClothingModal? clothing) async {
    try {
      isCreatingOutfit = true;
      update();
      List<int?> selectedClothingIds = clothing!.userClothingCategories!
          .expand((category) => category!.userClothings!)
          .where((clothing) => clothing!.isSelected == true)
          .map((clothing) =>
              clothing!.id) // Extract the id of the selected clothing
          .toList();
      Map<String, dynamic> body = {
        "user_id": clientId ?? getUserId(),
        // "stylist_id": null,
        // "scheduled_date": "2025-03-23",
        "user_clothing_ids": selectedClothingIds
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
          userClothing?.userClothingCategories?[i]!.userClothings
              ?.forEach((element) {
            element!.isSelected = false;
          });
        }
        length = 0;

        isCreatingOutfit = false;
        update();
        CustomSnackbars.showSuccessSnackbar(response.data["message"]);
      } else {
        isCreatingOutfit = false;
        update();
        CustomSnackbars.showErrorSnackbar(response.data["message"]);
      }
    } catch (e) {
      isCreatingOutfit = false;
      update();
      if (e is HttpException) {
        CustomSnackbars.showErrorSnackbar("Network error: ${e.message}");
      } else {
        CustomSnackbars.showErrorSnackbar("Something went wrong: $e");
      }
    }
  }
}
