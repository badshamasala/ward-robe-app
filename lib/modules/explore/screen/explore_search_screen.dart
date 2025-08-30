import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/models/user_post_model.dart';
import 'package:defalcor/modules/explore/controller/explore_search_controller.dart';
import 'package:defalcor/modules/explore/screen/search_user_screen.dart';
import 'package:defalcor/modules/profile/screen/detail_multiple_post.dart';
import 'package:defalcor/utils/custom_colors.dart';
import 'package:defalcor/utils/images_path.dart';
import 'package:defalcor/utils/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final controller = Get.find<ExploreSearchController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: AppBar(
          titleSpacing: 0,
          backgroundColor: CustomColors.pageBackground,
          title: GestureDetector(
            onTap: () {
              Get.to(() => const SearchUserScreen());
            },
            child: Container(
                margin: EdgeInsets.symmetric(horizontal: 20.w),
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: CustomColors.textFieldBGColor,
                  borderRadius: BorderRadius.circular(32.sp),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Search...",
                      style: CustomTextStyle.robotoMediumTextStyle(
                          fontSize: 15, textColor: Colors.grey),
                    ),
                    const Icon(Icons.search),
                  ],
                )),
          ),
          scrolledUnderElevation: 0,
          centerTitle: true,
        ),
        body: GetBuilder<ExploreSearchController>(builder: (controller) {
          if (controller.isExplorePostLoading) {
            return Center(
              child: loader(color: Colors.black),
            );
          }
          if (controller.explorePosts?.posts == null ||
              controller.explorePosts!.posts!.isEmpty) {
            return const Center(
              child: Text("Nothing to Explore"),
            );
          }
          return GridView.builder(
              controller: controller.scrollController,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisExtent: 100.h,
                  crossAxisSpacing: 0,
                  mainAxisSpacing: 0),
              shrinkWrap: true,
              physics: const BouncingScrollPhysics(),
              itemCount: controller.explorePosts?.posts?.length == null
                  ? 0
                  : controller.explorePosts!.posts!.length +
                      (controller.isFetchingMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index < (controller.explorePosts?.posts?.length ?? 0)) {
                  final postItems =
                      controller.explorePosts!.posts![index]!.postItems!;
                  final singlePost = controller.explorePosts!.posts![index]!;
                  var imageUrl = getFirstImageUrlOrNullforPost(postItems);
                  if (imageUrl != null) {
                    return Container(
                      color: Colors.white,
                      child: GestureDetector(
                        onTap: () {
                          Get.to(() => DetailMultiplePost(
                                postItems: postItems,
                                singlePost: singlePost,
                                showTimer: false,
                              ));
                        },
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Image.network(
                              imageUrl,
                              fit: BoxFit.cover,
                              height: 100.h,
                              width: MediaQuery.of(context).size.width / 3,
                              errorBuilder: (context, error, stackTrace) {
                                return const Center(
                                  child: Text("No Image"),
                                );
                              },
                            ),
                            (postItems.length == 1 &&
                                    postItems[0]?.type == "video")
                                ? const Icon(
                                    Icons.camera,
                                    color: Colors.white,
                                  )
                                : (postItems.length == 1 &&
                                        postItems[0]?.type == "image")
                                    ? const Offstage()
                                    : Positioned(
                                        top: 5.h,
                                        right: 20.w,
                                        child: const Icon(
                                          Icons.content_copy_rounded,
                                          color: Colors.white,
                                        ),
                                      )
                          ],
                        ),
                      ),
                    );
                  } else {
                    return GestureDetector(
                      onTap: () {
                        Get.to(() => DetailMultiplePost(
                              postItems: postItems,
                              singlePost: singlePost,
                              showTimer: true,
                            ));
                      },
                      child: Stack(
                        alignment: Alignment.topRight,
                        children: [
                          Image.network(
                            postItems[0]?.videoMetadata?.thumbnailUrl ?? "",
                            fit: BoxFit.cover,
                            height: 100.h,
                            width: MediaQuery.of(context).size.width / 3,
                            errorBuilder: (context, error, stackTrace) {
                              return const Center(
                                child: Text("No Image"),
                              );
                            },
                          ),
                          (postItems.length == 1 &&
                                  postItems[0]?.type == "video")
                              ? SvgPicture.asset(
                                  ImagesPath.profileTab2,
                                  color: Colors.grey,
                                )
                              : const Icon(
                                  Icons.content_copy_rounded,
                                  color: Colors.grey,
                                )
                        ],
                      ),
                    );
                  }
                } else {
                  return Center(child: loader(color: Colors.black));
                }
              });
        }));
  }

  String? getFirstImageUrlOrNullforPost(
      List<UserPostsModalPostsPostItems?> postItems) {
    try {
      // Use firstWhere to find the first postItem with type "image"
      UserPostsModalPostsPostItems? imageItem = postItems.firstWhereOrNull(
          (item) =>
              item?.type == 'image' // if no "image" type, return an empty map
          );
      return imageItem?.url;
    } catch (e) {
      // If there's an error (like no "image" found), return null
      return null;
    }
  }
}
