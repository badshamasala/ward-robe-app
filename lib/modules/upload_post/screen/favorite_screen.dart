import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/services/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../constant/custom_appbar.dart';
import '../controller/upload_post_controller.dart';

class FavoriteScreen extends StatefulWidget {
  final int? clientId;

  const FavoriteScreen({super.key, this.clientId});

  @override
  State<FavoriteScreen> createState() => FavoriteScreenState();
}

class FavoriteScreenState extends State<FavoriteScreen>
    with SingleTickerProviderStateMixin {
  final controller = Get.find<UploadPostController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.getfavouriteOutfitByUser(widget.clientId ?? getUserId());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: CustomAppBar(
          title: 'Favorites',
          leadingIcon: '',
          isProfilePic: false,
          isBtnShow: false,
          isBackBtnOnPressed: () {
            Navigator.of(context).pop();
          },
          trailingOnPressed: () {},
          onPressed: () {},
        ),
        body: GetBuilder<UploadPostController>(builder: (controller) {
          if (controller.isFavoriteOutfitLoading) {
            return Center(
              child: loader(color: Colors.black),
            );
          }
          if (controller.favoriteUserOutfit == null ||
              (controller.favoriteUserOutfit?.userOutfits?.isEmpty ?? true)) {
            return const Center(
              child: Text("No Favourite Outfits"),
            );
          }
          return GridView.builder(
            padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 25.h),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisExtent: 200.h,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10),
            shrinkWrap: true,
            physics: const ScrollPhysics(),
            itemCount: controller.favoriteUserOutfit?.userOutfits?.length ?? 0,
            itemBuilder: (context, index) {
              return Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topRight,
                children: [
                  controller.favoriteUserOutfit?.userOutfits?[index]
                              ?.outfitImage ==
                          null
                      ? Container(
                          height: 200.h,
                          width: double.infinity,
                          color: Colors.grey.withOpacity(0.4),
                          child: const Icon(
                            Icons.cancel_outlined,
                            color: Colors.grey,
                          ),
                        )
                      : Container(
                          decoration: BoxDecoration(
                              border:
                                  Border.all(color: Colors.black, width: 0.4)),
                          child: Image.network(
                            controller.favoriteUserOutfit!.userOutfits![index]!
                                .outfitImage!,
                            fit: BoxFit.fill,
                            height: 200.h,
                            width: double.infinity,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) {
                                return child;
                              } else {
                                return Container(
                                    height: 200.h,
                                    width: double.infinity,
                                    color: Colors.grey.withOpacity(0.4),
                                    child: loader(color: Colors.black));
                              }
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                height: 200.h,
                                width: double.infinity,
                                color: Colors.grey.withOpacity(0.4),
                                child: const Icon(
                                  Icons.cancel_outlined,
                                  color: Colors.grey,
                                ),
                              );
                            },
                          ),
                        ),
                  GestureDetector(
                      onTap: () async {
                        final response = await Services.makeOutfitUnFavourite(
                            controller.favoriteUserOutfit!.userOutfits![index]!
                                .userClothingOutfits![0]!.userOutfitId!);
                        if (response.statusCode == 200 ||
                            response.statusCode == 201) {
                          controller.getfavouriteOutfitByUser(
                              widget.clientId ?? getUserId());
                        }
                      },
                      child: Icon(
                        Icons.favorite,
                        size: 20.sp,
                      )),
                ],
              );
            },
          );
        }));
  }
}
