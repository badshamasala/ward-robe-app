import 'dart:async';
import 'dart:developer';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/modules/home/controller/home_controller.dart';
import 'package:defalcor/modules/home/screen/home_screen.dart';
import 'package:defalcor/modules/profile/screen/others_profile_screen.dart';
import 'package:defalcor/services/services.dart';
import 'package:defalcor/utils/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import 'package:video_player/video_player.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../../utils/custom_colors.dart';
import '../../../utils/images_path.dart';
import '../../../utils/text_style.dart';

class SavedPostScreen extends StatefulWidget {
  const SavedPostScreen({
    super.key,
  });

  @override
  State<SavedPostScreen> createState() => _SavedPostScreenState();
}

class _SavedPostScreenState extends State<SavedPostScreen> {
  final controller = Get.find<HomeController>();
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.getUserSavedPosts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: CustomColors.pageBackground,
      appBar: AppBar(
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: CustomColors.pageBackground,
          title: Text(
            'Saved Post',
            style: CustomTextStyle.robotoRegularTextStyle(
                    fontSize: 22, textColor: CustomColors.blackColor)
                .copyWith(fontWeight: FontWeight.w400),
          )),
      body: GetBuilder<HomeController>(builder: (controller) {
        if (controller.isUserSavedPostsLoading) {
          return _buildLoadingShimmer();
        }

        if (controller.savedPost?.savedPosts == null ||
            controller.savedPost!.savedPosts!.isEmpty) {
          return const Center(
            child: Text("No Saved Post"),
          );
        }
        return RefreshIndicator(
          color: Colors.black,
          onRefresh: () {
            controller.getUserSavedPosts();
            return Future.value();
          },
          child: ListView(
            children: [
              ListView.separated(
                  shrinkWrap: true,
                  padding: EdgeInsets.only(bottom: 100.h),
                  physics: const BouncingScrollPhysics(),
                  itemBuilder: (context, postIndex) {
                    final post = controller.savedPost?.savedPosts?[postIndex];
                    return Container(
                      padding: EdgeInsets.only(bottom: 10.h),
                      decoration: BoxDecoration(
                          color: CustomColors.whiteColor,
                          borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(15.sp),
                              topRight: Radius.circular(15.sp))),
                      child: Column(children: [
                        Row(
                          children: [
                            GestureDetector(
                                onTap: () {
                                  Get.to(() => OtherProfileScreen(
                                        id: post!.post!.userId!,
                                      ));
                                },
                                child: (post?.user?.profilePicture
                                            ?.isNotEmpty ??
                                        false)
                                    ? CircleAvatar(
                                        radius: 20.sp,
                                        backgroundColor: Colors.black,
                                        child: CircleAvatar(
                                          radius: 18.sp,
                                          backgroundColor: Colors.white,
                                          child: CircleAvatar(
                                            radius: 16.sp,
                                            backgroundImage: NetworkImage(
                                              post!.user!.profilePicture!,
                                              // Ensures the image fits within the circle without being cropped
                                            ),
                                          ),
                                        ))
                                    : CircleAvatar(
                                        radius: 20.sp,
                                        backgroundColor: Colors.black,
                                        child: CircleAvatar(
                                          radius: 18.sp,
                                          backgroundColor: Colors.white,
                                          child: CircleAvatar(
                                            radius: 16.sp,
                                            backgroundColor:
                                                Colors.grey.withOpacity(0.5),
                                            child: const Icon(
                                              Icons.person,
                                              color:
                                                  CustomColors.grayDisableColor,
                                            ),
                                          ),
                                        ))),
                            SizedBox(
                              width: 10.w,
                            ),
                            GestureDetector(
                              onTap: () {
                                Get.to(() => OtherProfileScreen(
                                      id: post.post!.userId!,
                                    ));
                              },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(post!.user?.name ?? "",
                                          style: CustomTextStyle
                                              .robotoMediumTextStyle(
                                                  fontSize: 12,
                                                  textColor:
                                                      CustomColors.blackColor)),
                                      SizedBox(
                                        width: 10.w,
                                      ),
                                      post.user!.isStylist!
                                          ? SvgPicture.asset(ImagesPath.stylist)
                                          : const Offstage()
                                    ],
                                  ),
                                  // post.post!.user?.city != null
                                  //     ? Row(
                                  //         mainAxisSize: MainAxisSize.min,
                                  //         children: [
                                  //           Icon(Icons.location_on,
                                  //               size: 16.sp),
                                  //           Text(
                                  //               post.post!.user!.city?.cityNameEn ??
                                  //                   "",
                                  //               style: CustomTextStyle
                                  //                   .robotoRegularTextStyle(
                                  //                       fontSize: 10,
                                  //                       textColor: CustomColors
                                  //                           .blackColor))
                                  //         ],
                                  //       )
                                  //     : const Offstage()
                                ],
                              ),
                            ),
                            const Spacer(),
                            (post.post!.isForSale ?? false)
                                ? getUserId() == post.post!.userId
                                    ? const Offstage()
                                    : GestureDetector(
                                            onTap: () async {
                                              controller
                                                  .saveItemSaleGoToChatPage(
                                                      context, post);
                                            },
                                            child: SvgPicture.asset(
                                                "assets/images/pin_Icon.svg"))
                                        .paddingOnly(right: 10.w)
                                : const Offstage()
                          ],
                        ).paddingSymmetric(horizontal: 10.w, vertical: 7.h),
                        CarouselSlider.builder(
                            itemCount: post.post!.postItems?.length ?? 0,
                            itemBuilder: (context, i, realIndex) {
                              final item = post.post!.postItems?[i];
                              if (item?.type == "image") {
                                return (item?.url?.isNotEmpty ?? false)
                                    ? Image.network(
                                        fit: BoxFit.cover,
                                        width:
                                            MediaQuery.of(context).size.width,
                                        item!.url!,
                                        errorBuilder:
                                            (context, error, stackTrace) {
                                          return Container(
                                            color: Colors.grey.withOpacity(0.8),
                                            child: const Center(
                                                child: Text("No Image")),
                                          );
                                        },
                                      )
                                    : const Placeholder();
                              } else {
                                int videoIndex = controller
                                    .saveListOfVideoPosts[postIndex]!
                                    .indexOf(item); // Index in the video list

                                if (videoIndex != -1 &&
                                    videoIndex <
                                        controller
                                            .listOfVideoController[postIndex]!
                                            .length) {
                                  // Get the correct controller
                                  VideoPlayerController? cntr = controller
                                          .listOfVideoController[postIndex]
                                      ?[videoIndex];

                                  // Using FutureBuilder to initialize the video
                                  return cntr!.value.isInitialized
                                      ? Stack(
                                          alignment: Alignment.center,
                                          children: [
                                            AspectRatio(
                                              aspectRatio:
                                                  cntr.value.aspectRatio,
                                              child: VideoPlayer(cntr),
                                            ),
                                            IconButton(
                                                onPressed: () {
                                                  if (cntr.value.isPlaying) {
                                                    cntr.pause();
                                                    return;
                                                  }
                                                  cntr.play();
                                                  controller.update();
                                                },
                                                icon: cntr.value.isPlaying
                                                    ? const Offstage()
                                                    : const Icon(
                                                        Icons.play_arrow))
                                          ],
                                        )
                                      : const Center(
                                          child: CircularProgressIndicator());
                                } else {
                                  return const Center(
                                      child: Text('Video not playable'));
                                }
                              }
                            },
                            options: CarouselOptions(
                              aspectRatio: 1 / 1,
                              onPageChanged: (activeIndex, reason) {},
                              enableInfiniteScroll: false,
                              scrollPhysics: const BouncingScrollPhysics(),
                              viewportFraction: 1,
                            )),
                        SizedBox(
                          height: 5.h,
                        ),
                        post.post!.postItems?.length == 1
                            ? const Offstage()
                            : AnimatedSmoothIndicator(
                                activeIndex:
                                    controller.activeIndices[postIndex],
                                count: post.post!.postItems?.length ?? 0,
                                effect:
                                    const WormEffect(dotHeight: 8, dotWidth: 8),
                              ),
                        SizedBox(
                          height: 5.h,
                        ),
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () async {
                                bool isAlreadyLiked = controller
                                    .likedPosts!.likedPostIds!
                                    .contains(post.post!.id);

                                if (isAlreadyLiked) {
                                  // Prevent decreasing the likes below 0
                                  if (post.post!.totalLikes != null &&
                                      post.post!.totalLikes! > 0) {
                                    post.post!.totalLikes =
                                        post.post!.totalLikes! - 1;
                                  }
                                  controller.likedPosts?.likedPostIds
                                      ?.remove(post.post!.id);
                                } else {
                                  // Prevent incrementing beyond the current value
                                  post.post!.totalLikes = post
                                          .post!.totalLikes! +
                                      1; // To avoid null errors and start from 1 if null
                                  controller.likedPosts?.likedPostIds
                                      ?.add(post.post!.id);
                                }

                                controller.update();

                                controller.debounceTimer?.cancel();

                                // Set a new timer to wait for the user to stop pressing
                                controller.debounceTimer =
                                    Timer(const Duration(milliseconds: 500),
                                        () async {
                                  Map<String, dynamic> body = {
                                    "post_id": post.post!.id,
                                    "liked_by": getUserId()
                                  };
                                  if (isAlreadyLiked) {
                                    try {
                                      await Services.unLikePost(body);

                                      controller.myLikedPosts();
                                    } catch (e) {
                                      log("$e");
                                    }
                                  } else {
                                    try {
                                      await Services.likePost(body);

                                      controller.myLikedPosts();
                                    } catch (e) {
                                      log("$e");
                                    }
                                  }
                                });
                              },
                              child: Row(
                                children: [
                                  (controller.likedPosts?.likedPostIds!
                                              .contains(post.post!.id) ??
                                          false)
                                      ? const Icon(
                                          Icons.favorite,
                                          color: Colors.red,
                                        )
                                      : const Icon(
                                          Icons.favorite_outline,
                                        ),
                                  SizedBox(
                                    width: 5.w,
                                  ),
                                  Text("${post.post!.totalLikes}")
                                ],
                              ),
                            ),
                            SizedBox(
                              width: 14.w,
                            ),
                            GestureDetector(
                              onTap: () {
                                controller.getPostComments(post.post!.id!);
                                buildCommentSection(context, post.post!.id!);
                              },
                              child: Row(
                                children: [
                                  SvgPicture.asset(
                                      "assets/images/Chat_icon.svg"),
                                  SizedBox(
                                    width: 5.w,
                                  ),
                                  Text("${post.post!.totalComments}")
                                ],
                              ),
                            ),
                            SizedBox(
                              width: 14.w,
                            ),
                            /*  SvgPicture.asset("assets/images/sendIcon.svg"),
                            SizedBox(
                              width: 14.w,
                            ), */
                            GestureDetector(
                              onTap: () {
                                showAdaptiveDialog(
                                  context: context,
                                  builder: (context) {
                                    return AlertDialog(
                                      title: Text(
                                        "Want to add this post.post! as your story ?",
                                        style: CustomTextStyle
                                            .robotoMediumTextStyle(
                                                fontSize: 14),
                                      ),
                                      actions: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceEvenly,
                                          children: [
                                            TextButton(
                                                style: TextButton.styleFrom(
                                                  foregroundColor: Colors.red,
                                                ),
                                                onPressed: () {
                                                  Get.back();
                                                },
                                                child: const Text("No")),
                                            TextButton(
                                                style: TextButton.styleFrom(
                                                  foregroundColor: Colors.green,
                                                ),
                                                onPressed: () async {
                                                  Map<String, dynamic> body = {
                                                    "user_id": getUserId(),
                                                    "post_id": post.post!.id
                                                  };
                                                  final response =
                                                      await Services
                                                          .createStory(body);
                                                  if (response.statusCode ==
                                                      201) {
                                                    controller.getUserStories();
                                                    Get.back();
                                                    CustomSnackbars
                                                        .showSuccessSnackbar(
                                                            response.data[
                                                                'message']);
                                                  } else {
                                                    Get.back();
                                                    CustomSnackbars
                                                        .showInfoSnackbar(
                                                            response.data[
                                                                'message']);
                                                  }
                                                },
                                                child: const Text("Yes"))
                                          ],
                                        )
                                      ],
                                    );
                                  },
                                );
                              },
                              child: Row(
                                children: [
                                  SvgPicture.asset(
                                      "assets/images/store_icon.svg"),
                                  SizedBox(
                                    width: 5.w,
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            IconButton(
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                visualDensity: VisualDensity.compact,
                                onPressed: () {
                                  controller.savePost(post.post!.id!);
                                },
                                icon: Icon(
                                  (controller.savedPosts?.savedPostIds
                                              ?.contains(post.post!.id) ??
                                          false)
                                      ? Icons.star_rounded
                                      : Icons.star_border_rounded,
                                  color: Colors.black,
                                ))
                          ],
                        ).paddingSymmetric(horizontal: 15.w),
                        // post.post!.likes!.isEmpty
                        //     ? const Offstage()
                        //     : SizedBox(
                        //         height: 20.h,
                        //         child: Row(
                        //           children: [
                        //             ListView.builder(
                        //               shrinkWrap: true,
                        //               scrollDirection: Axis.horizontal,
                        //               itemCount: post.post!.likes!.length > 3
                        //                   ? 3
                        //                   : post.post!.likes?.length,
                        //               itemBuilder: (context, index) {
                        //                 double offset = index * 4.sp;
                        //                 return SizedBox(
                        //                   width: 25
                        //                       .sp, // Width of the profile pictures container
                        //                   child: Stack(
                        //                     alignment: Alignment.centerRight,
                        //                     children: [
                        //                       Positioned(
                        //                         right: offset,
                        //                         child: CircleAvatar(
                        //                             radius: 12.sp,
                        //                             backgroundColor:
                        //                                 Colors.white,
                        //                             child: (post
                        //                                         .post!
                        //                                         .likes?[index]
                        //                                         ?.likedBy
                        //                                         ?.profilePicture
                        //                                         ?.isNotEmpty ??
                        //                                     false)
                        //                                 ? CircleAvatar(
                        //                                     radius: 10.sp,
                        //                                     backgroundImage:
                        //                                         NetworkImage(
                        //                                       post
                        //                                               .post!
                        //                                               .likes?[
                        //                                                   index]
                        //                                               ?.likedBy
                        //                                               ?.profilePicture ??
                        //                                           "",
                        //                                       // Ensures the image fits within the circle without being cropped
                        //                                     ),
                        //                                   )
                        //                                 : const Offstage()),
                        //                       ),
                        //                     ],
                        //                   ),
                        //                 );
                        //               },
                        //             ),
                        //             SizedBox(
                        //               width: 10.w,
                        //             ),
                        //             RichText(
                        //               maxLines: 1,
                        //               text: TextSpan(
                        //                 children: [
                        //                   const TextSpan(
                        //                     text: 'Liked by ',
                        //                     style: TextStyle(
                        //                         fontWeight: FontWeight.w400,
                        //                         color: CustomColors.blackColor,
                        //                         fontSize: 14),
                        //                   ),
                        //                   TextSpan(
                        //                     text: post.post!.likes?[0]?.likedBy!
                        //                             .name ??
                        //                         '',
                        //                     style: CustomTextStyle
                        //                             .robotoSemiBoldTextStyle(
                        //                                 fontSize: 12)
                        //                         .copyWith(
                        //                       color: CustomColors.blackColor,
                        //                       fontWeight: FontWeight.w600,
                        //                     ),
                        //                   ),
                        //                   TextSpan(
                        //                     text: post.post!.likes?.length == 1
                        //                         ? ""
                        //                         : ' and ',
                        //                     style: const TextStyle(
                        //                         fontWeight: FontWeight.w400,
                        //                         color: CustomColors.blackColor,
                        //                         fontSize: 14),
                        //                   ),
                        //                   TextSpan(
                        //                     text: post.post!.likes?.length == 1
                        //                         ? ""
                        //                         : 'Others',
                        //                     style: CustomTextStyle
                        //                             .robotoSemiBoldTextStyle(
                        //                                 fontSize: 12)
                        //                         .copyWith(
                        //                             color:
                        //                                 CustomColors.blackColor,
                        //                             fontWeight:
                        //                                 FontWeight.w600),
                        //                   ),
                        //                 ],
                        //               ),
                        //             ),
                        //           ],
                        //         ),
                        //       ).paddingSymmetric(
                        //         horizontal: 10.w, vertical: 10.h),
                        SizedBox(
                          height: 5.h,
                        ),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            maxLines: 3,
                            post.post!.description ?? "",
                            textAlign: TextAlign.start,
                            style: TextStyle(
                                color: CustomColors.descColor, fontSize: 11.sp),
                          ).paddingSymmetric(horizontal: 15.w),
                        ),
                        post.post!.totalComments!.isEqual(0)
                            ? const Offstage()
                            : Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton(
                                    style: TextButton.styleFrom(
                                        padding: EdgeInsets.zero,
                                        visualDensity: VisualDensity.compact,
                                        elevation: 0,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap),
                                    onPressed: () {
                                      controller
                                          .getPostComments(post.post!.id!);
                                      buildCommentSection(
                                          context, post.post!.id!);
                                    },
                                    child: Text(
                                        "View${post.post!.totalComments!.isEqual(1) ? "" : " All"} ${post.post!.totalComments} Comments",
                                        style: CustomTextStyle
                                            .robotoMediumTextStyle(
                                                fontSize: 12,
                                                textColor: Colors.black))),
                              ).paddingOnly(left: 15.w)
                      ]),
                    );
                  },
                  separatorBuilder: (context, index) => SizedBox(
                        height: 10.h,
                      ),
                  itemCount: controller.savedPost?.savedPosts?.length ?? 0),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildLoadingShimmer() {
    return ListView.builder(
      itemCount: 5,
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (index == 0)
                  SizedBox(
                      height: 100,
                      child: ListView.builder(
                        itemCount: 10,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        scrollDirection: Axis.horizontal,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: EdgeInsets.symmetric(
                                vertical: 8.0.h, horizontal: 16.0.w),
                            child: Shimmer.fromColors(
                              baseColor: Colors.grey[300]!,
                              highlightColor: Colors.grey[100]!,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Container(
                                    width: 68.0,
                                    height: 68.0,
                                    decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius:
                                            BorderRadius.circular(100)),
                                  ),
                                  Padding(
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 8.0.w),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      )),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                  leading: CircleAvatar(
                    radius: 20.sp,
                    backgroundColor: Colors.white,
                  ),
                  title: Container(
                    // width: 120,
                    height: 16.h,
                    color: Colors.white,
                  ),
                  subtitle: Container(
                    // width: 80,
                    height: 16.h,
                    color: Colors.white,
                  ),
                  trailing: const Icon(Icons.more_vert, color: Colors.white),
                ),
                SizedBox(height: 8.h),
                Container(
                  width: double.infinity,
                  height: 250.h, // Height of the shimmering image placeholder
                  color: Colors.white,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    SizedBox(width: 8.w),
                    const Icon(Icons.favorite_border, color: Colors.white),
                    SizedBox(width: 8.w),
                    const Text('0', style: TextStyle(color: Colors.white)),
                    SizedBox(width: 8.h),
                    const Icon(Icons.chat_bubble_outline, color: Colors.white),
                    SizedBox(width: 8.h),
                    const Text('0', style: TextStyle(color: Colors.white)),
                    SizedBox(width: 8.h),
                    SvgPicture.asset(ImagesPath.sendIC),
                    const Spacer(),
                    const Icon(Icons.star_border, color: Colors.white),
                    SizedBox(width: 8.h),
                  ],
                ),
                SizedBox(height: 8.h),
                Container(
                  width: double.infinity,
                  height: 16.h, // Height of the shimmering caption placeholder
                  color: Colors.white,
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }
}
