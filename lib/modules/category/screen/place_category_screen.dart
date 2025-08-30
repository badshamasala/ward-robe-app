// ignore_for_file: use_build_context_synchronously, duplicate_ignore

import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/modules/category/widget/all_cloths_tab_widget.dart';
import 'package:defalcor/modules/category/widget/brand_tab_widget.dart';
import 'package:defalcor/modules/category/widget/color_tab_widget.dart';
import 'package:defalcor/modules/category/widget/occaaison_tab_widget.dart';
import 'package:defalcor/modules/category/widget/season_tab_widget.dart';
import 'package:defalcor/modules/upload_post/screen/all_outfit_screen.dart';
import 'package:defalcor/modules/upload_post/screen/drag.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../constant/custom_appbar.dart';
import '../../../utils/custom_colors.dart';
import '../../../utils/text_style.dart';
import '../controller/place_category_controller.dart';

class PlaceCategoryScreen extends StatefulWidget {
  const PlaceCategoryScreen({super.key});

  @override
  State<PlaceCategoryScreen> createState() => PlaceCategoryScreenState();
}

class PlaceCategoryScreenState extends State<PlaceCategoryScreen>
    with SingleTickerProviderStateMixin {
  final controller = Get.put(PlaceCategoryController());

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
        length: 5,
        child: Scaffold(
            appBar: CustomAppBar(
                title: 'Place by Category',
                leadingIcon: '',
                isProfilePic: false,
                isBtnShow: true,
                isBackBtnOnPressed: () {
                  Navigator.of(context).pop();
                },
                trailingOnPressed: () {},
                onPressed: () {
                  if (controller.length.isGreaterThan(1)) {
                    final selected = controller
                        .userClothing!.userClothingCategories!
                        .expand((cat) => cat!.userClothings!)
                        .where((c) => c!.isSelected == true)
                        .toList();

                    final draggableItems = selected
                        .asMap()
                        .entries
                        .map((entry) => DraggableClothing(
                              clothing: entry.value!,
                              position:
                                  Offset(80.0 * entry.key, 80.0 * entry.key),
                            ))
                        .toList();

                    Get.to(() => ClothingCanvasEditor(
                          clothings: draggableItems,
                          clientId: null,
                          clothing: controller.userClothing!,
                        ));
                  } else {
                    Get.to(() => const AllOutFitScreen(
                          clientId: null,
                        ));
                  }
                },
                btnChild:
                    GetBuilder<PlaceCategoryController>(builder: (controller) {
                  return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      height: 40,
                      margin: EdgeInsets.zero,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                          color: CustomColors.blackColor,
                          borderRadius: BorderRadius.circular(32)),
                      child: controller.isCreatingOutfit
                          ? loader(color: Colors.white)
                          : Text(
                              controller.length.isGreaterThan(1)
                                  ? 'Save Outfit'
                                  : 'All Outfit',
                              style: CustomTextStyle.robotoMediumTextStyle(
                                fontSize: 13,
                              ).copyWith(
                                  fontWeight: FontWeight.w400,
                                  color: CustomColors.whiteColor),
                            ));
                })),
            body: Column(
              children: [
                TabBar(
                  indicatorColor: Colors.black,
                  dividerColor: Colors.transparent,
                  indicatorWeight: 1,
                  labelStyle: CustomTextStyle.robotoMediumTextStyle(
                      fontSize: 15, textColor: CustomColors.blackColor),
                  unselectedLabelStyle: CustomTextStyle.robotoLightTextStyle(
                      fontSize: 14, textColor: CustomColors.blackColor),
                  indicatorSize: TabBarIndicatorSize.label,
                  labelPadding: EdgeInsets.zero,
                  tabs: const <Widget>[
                    Tab(
                      text: "All",
                    ),
                    Tab(
                      text: "Season",
                    ),
                    Tab(
                      text: "Occasion",
                    ),
                    Tab(
                      text: "Color",
                    ),
                    Tab(
                      text: "Brand",
                    ),
                  ],
                ),
                const Expanded(
                  child: TabBarView(children: [
                    AllClothesWidget(),
                    SeasonTabWidget(),
                    OccasionsTabWidget(),
                    ColorTabWidget(),
                    BrandTabWidget()
                  ]),
                )
              ],
            )));
  }
}
