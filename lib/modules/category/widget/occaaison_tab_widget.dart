import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/modules/upload_post/screen/add_clothes_screen.dart';
import 'package:defalcor/utils/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import '../controller/place_category_controller.dart';

class OccasionsTabWidget extends StatelessWidget {
  const OccasionsTabWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PlaceCategoryController>(builder: (controller) {
      if (controller.isSeasonClothLoading) {
        return Center(
          child: loader(color: Colors.black),
        );
      }
      if (controller.occasionCloth == null ||
          controller.occasionCloth!.occasions!.isEmpty ||
          controller.occasionCloth!.occasions!
              .every((element) => element?.userClothings?.isEmpty == true)) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "No Occasion Cloth",
                  textAlign: TextAlign.center,
                  style: CustomTextStyle.robotoSemiBoldTextStyle(fontSize: 15),
                ),
              ],
            ),
            SizedBox(
              height: 10.h,
            ),
            ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white),
                onPressed: () {
                  Get.to(() => const AddClothesScreen(
                        clientId: null,
                      ));
                },
                child: const Text("Add Clothes"))
          ],
        );
      }
      return ListView.separated(
        padding: EdgeInsets.symmetric(vertical: 15.h),
        shrinkWrap: true,
        itemCount: controller.occasionCloth?.occasions?.length ?? 0,
        itemBuilder: (context, index) {
          final item = controller.occasionCloth?.occasions?[index];
          if (item!.userClothings!.isEmpty) {
            return const Offstage();
          }
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Select ${item.occasionName}",
                      style:
                          CustomTextStyle.robotoSemiBoldTextStyle(fontSize: 18))
                  .paddingOnly(left: 20.w),
              SizedBox(
                height: 100.h,
                child: ListView.separated(
                  padding: EdgeInsets.symmetric(vertical: 5.h),
                  scrollDirection: Axis.horizontal,
                  shrinkWrap: true,
                  itemCount: item.userClothings?.length ?? 0,
                  itemBuilder: (context, i) {
                    final subItem = item.userClothings?[i];
                    return GestureDetector(
                      onTap: () async {
                        /*   subItem.isSelected!
                                    ? null
                                    : controller
                                        .occasionCloth!.occasions
                                        ?.forEach((e) {
                                        e?.userClothings?.forEach((f) {
                                          f?.isSelected = false;
                                        });
                                      });
                                subItem.isSelected = !subItem.isSelected!;
                                controller.update();
                                return; */
                        // subItem.isSelected!
                        //     ? null
                        //     : item.userClothings?.forEach((element) {
                        //         element!.isSelected = false;
                        //       });
                        // subItem.isSelected = !subItem.isSelected!;
                        // controller.length = controller
                        //     .userClothing!.userClothingCategories!
                        //     .expand(
                        //         (category) => category!.userClothings!)
                        //     .where((clothing) =>
                        //         clothing!.isSelected == true)
                        //     .length;
                        // controller.update();
                      },
                      child: Stack(
                        alignment: Alignment.topRight,
                        children: [
                          Image.network(
                            subItem?.clothingImage ?? "",
                            height: 100.h,
                            width: 100.w,
                            fit: BoxFit.fill,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.grey.withOpacity(0.5),
                                height: 100.h,
                                width: 100.w,
                                child: const Center(child: Text("No Image")),
                                // fit: BoxFit.cover,
                              );
                            },
                          ),
                          subItem!.isSelected!
                              ? SvgPicture.asset(
                                  "assets/images/select_icon.svg")
                              : const Offstage()
                        ],
                      ),
                    );
                  },
                  separatorBuilder: (context, index) => SizedBox(
                    width: 10.w,
                  ),
                ),
              )
            ],
          );
        },
        separatorBuilder: (context, index) => SizedBox(
          height: 20.h,
        ),
      );
    });
  }
}
