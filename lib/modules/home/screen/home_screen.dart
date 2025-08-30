import 'dart:async';
//
import 'dart:developer';
import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/models/comment_model.dart';
import 'package:defalcor/models/search_user_modal.dart';
import 'package:defalcor/modules/home/controller/home_controller.dart';
import 'package:defalcor/modules/home/screen/my_following_stories_detail_view.dart';
import 'package:defalcor/modules/home/screen/stories_detail_view.dart';
import 'package:defalcor/modules/inbox/screen/send_to_screen.dart';
import 'package:defalcor/modules/profile/screen/others_profile_screen.dart';
import 'package:defalcor/routes/route_name.dart';
import 'package:defalcor/services/services.dart';
import 'package:defalcor/utils/custom_snackbar.dart';
import 'package:dio/dio.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import 'package:video_player/video_player.dart';
import '../../../utils/custom_colors.dart';
import '../../../utils/images_path.dart';
import '../../../utils/text_style.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final homeController = Get.find<HomeController>();

  // @override
  // void dispose() {
  //   for (var controller in homeController.videoControllers) {
  //     controller?.dispose();
  //   }
  //   super.dispose();
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: CustomColors.pageBackground,
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: CustomColors.pageBackground,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'DEFALCOR',
              style: CustomTextStyle.nicoMojiTextStyle(
                      fontSize: 22, textColor: CustomColors.blackColor)
                  .copyWith(fontWeight: FontWeight.w400),
            ),
            InkWell(
              onTap: () {
                Get.find<HomeController>().clear();
                Get.toNamed(RouteName.notificationListScreen);
              },
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  SvgPicture.asset(ImagesPath.notificationIC),
                  Positioned(
                    right: -2,
                    top: -8,
                    child: Obx(() {
                      final count =
                          Get.find<HomeController>().notificationCount.value;
                      return count > 0
                          ? Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 10,
                                minHeight: 10,
                              ),
                              child: Text(
                                '$count',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 8,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            )
                          : const SizedBox(); // Empty when count is 0
                    }),
                  ),
                ],
              ),
            )
          ],
        ).paddingSymmetric(horizontal: 10),
      ),
      body: GetBuilder<HomeController>(builder: (controller) {
        if (controller.isUserPostsLoading) {
          return _buildLoadingShimmer();
        }
        if (controller.userPosts == null ||
            controller.userPosts?.posts == null ||
            controller.userPosts!.posts!.isEmpty) {
          return const Center(
            child: Text("No Feed"),
          );
        }
        return RefreshIndicator(
          color: Colors.black,
          onRefresh: () {
            controller.getUserFeed();
            return Future.value();
          },
          child: ListView(
            controller: controller.scrollController,
            children: [
              Row(
                children: [
                  (controller.userStories?.stories?.isEmpty ?? true)
                      ? const Offstage()
                      : SizedBox(
                          height: 95.h,
                          child: ListView.separated(
                            separatorBuilder: (context, storyIndex) => SizedBox(
                              width: 10.w,
                            ),
                            shrinkWrap: true,
                            scrollDirection: Axis.horizontal,
                            padding: EdgeInsets.symmetric(
                                horizontal: 12.w, vertical: 10.h),
                            itemCount: 1,
                            itemBuilder: (context, storyIndex) {
                              var imageUrl = controller.getFirstImageUrlOrNull(
                                  controller.userStories?.stories?[storyIndex]
                                      ?.post?.postItems);
                              if (imageUrl != null) {
                                return GestureDetector(
                                  onTap: () {
                                    Get.to(() => const StoriesDetailView());
                                  },
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      CircleAvatar(
                                          radius: 30.sp,
                                          backgroundColor: Colors.black,
                                          child: CircleAvatar(
                                            radius: 28.sp,
                                            backgroundColor: Colors.white,
                                            child: CircleAvatar(
                                              radius: 26.sp,
                                              backgroundImage: NetworkImage(
                                                imageUrl,
                                                // Ensures the image fits within the circle without being cropped
                                              ),
                                            ),
                                          )),
                                      SizedBox(
                                        width: 55.w,
                                        child: Text(
                                          "My Story",
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                              overflow: TextOverflow.ellipsis,
                                              fontSize: 10.sp),
                                        ),
                                      ).paddingOnly(top: 4.h)
                                    ],
                                  ),
                                );
                              } else {
                                return GestureDetector(
                                  onTap: () {
                                    Get.to(() => const StoriesDetailView());
                                  },
                                  child: Column(
                                    children: [
                                      CircleAvatar(
                                          radius: 30.sp,
                                          backgroundColor: Colors.black,
                                          child: CircleAvatar(
                                            radius: 28.sp,
                                            backgroundColor: Colors.white,
                                            child: CircleAvatar(
                                              backgroundColor:
                                                  Colors.grey.withOpacity(0.5),
                                              radius: 26.sp,
                                              child: Icon(
                                                Icons.person,
                                                size: 30.sp,
                                                color: Colors.black,
                                              ),
                                            ),
                                          )),
                                      SizedBox(
                                        width: 60.w,
                                        child: Text(
                                          "My Story",
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                              overflow: TextOverflow.ellipsis,
                                              fontSize: 10.sp),
                                        ),
                                      )
                                    ],
                                  ),
                                );
                              }
                            },
                          ),
                        ),
                  (controller.myFollowingStories?.stories?.isEmpty ?? true)
                      ? const Offstage()
                      : SizedBox(
                          height: 90.h,
                          child: ListView.separated(
                            separatorBuilder: (context, storyIndex) => SizedBox(
                              width: 10.w,
                            ),
                            shrinkWrap: true,
                            scrollDirection: Axis.horizontal,
                            padding: EdgeInsets.symmetric(
                                horizontal: 12.w, vertical: 10.h),
                            itemCount: controller
                                    .myFollowingStories?.stories?.length ??
                                0,
                            itemBuilder: (context, storyIndex) {
                              var imageUrl = controller.getFirstImageUrlOrNull(
                                  controller.myFollowingStories
                                      ?.stories?[storyIndex]?.post?.postItems);

                              if (imageUrl != null) {
                                return GestureDetector(
                                  onTap: () {
                                    Get.to(() => MyFollowingStoriesDetailView(
                                          postItems: controller
                                              .myFollowingStories!
                                              .stories?[storyIndex]
                                              ?.post
                                              ?.postItems,
                                          singleStory: controller
                                              .myFollowingStories
                                              ?.stories?[storyIndex],
                                        ));
                                  },
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      CircleAvatar(
                                          radius: 30.sp,
                                          backgroundColor: Colors.black,
                                          child: CircleAvatar(
                                            radius: 28.sp,
                                            backgroundColor: Colors.white,
                                            child: CircleAvatar(
                                              radius: 26.sp,
                                              backgroundImage: NetworkImage(
                                                imageUrl,
                                                // Ensures the image fits within the circle without being cropped
                                              ),
                                            ),
                                          )),
                                      SizedBox(
                                        width: 60.w,
                                        child: Text(
                                          controller
                                                  .myFollowingStories!
                                                  .stories![storyIndex]!
                                                  .user
                                                  ?.username ??
                                              "",
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                              overflow: TextOverflow.ellipsis,
                                              fontSize: 10.sp),
                                        ),
                                      )
                                    ],
                                  ),
                                );
                              } else {
                                return GestureDetector(
                                  onTap: () {
                                    Get.to(() => MyFollowingStoriesDetailView(
                                          postItems: controller
                                              .myFollowingStories!
                                              .stories?[storyIndex]
                                              ?.post
                                              ?.postItems,
                                          singleStory: controller
                                              .myFollowingStories
                                              ?.stories?[storyIndex],
                                        ));
                                  },
                                  child: Column(
                                    children: [
                                      CircleAvatar(
                                          radius: 30.sp,
                                          backgroundColor: Colors.black,
                                          child: CircleAvatar(
                                            radius: 28.sp,
                                            backgroundColor: Colors.white,
                                            child: CircleAvatar(
                                              backgroundColor:
                                                  Colors.grey.withOpacity(0.5),
                                              radius: 26.sp,
                                              child: Icon(
                                                Icons.person,
                                                size: 30.sp,
                                                color: Colors.black,
                                              ),
                                            ),
                                          )),
                                      SizedBox(
                                        width: 60.w,
                                        child: Text(
                                          controller
                                                  .myFollowingStories!
                                                  .stories![storyIndex]!
                                                  .user
                                                  ?.username ??
                                              "",
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                              overflow: TextOverflow.ellipsis,
                                              fontSize: 10.sp),
                                        ),
                                      )
                                    ],
                                  ),
                                );
                              }
                            },
                          ),
                        ),
                ],
              ),
              ListView.separated(
                  shrinkWrap: true,
                  // controller: controller.scrollController,
                  padding: EdgeInsets.only(bottom: 100.h),
                  physics: const BouncingScrollPhysics(),
                  itemBuilder: (context, postIndex) {
                    if (postIndex <
                        (controller.userPosts?.posts?.length ?? 0)) {
                      final post = controller.userPosts?.posts?[postIndex];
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
                                          id: post!.userId!,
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
                                                color: CustomColors
                                                    .grayDisableColor,
                                              ),
                                            ),
                                          ))),
                              SizedBox(
                                width: 10.w,
                              ),
                              GestureDetector(
                                onTap: () {
                                  Get.to(() => OtherProfileScreen(
                                        id: post.userId!,
                                      ));
                                },
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(post?.user?.name ?? "",
                                            style: CustomTextStyle
                                                .robotoMediumTextStyle(
                                                    fontSize: 12,
                                                    textColor: CustomColors
                                                        .blackColor)),
                                        SizedBox(
                                          width: 10.w,
                                        ),
                                        post!.user!.isStylist!
                                            ? SvgPicture.asset(
                                                ImagesPath.stylist)
                                            : const Offstage()
                                      ],
                                    ),
                                    post.user?.city != null
                                        ? Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(Icons.location_on,
                                                  size: 16.sp),
                                              Text(
                                                  post.user!.city?.cityNameEn ??
                                                      "",
                                                  style: CustomTextStyle
                                                      .robotoRegularTextStyle(
                                                          fontSize: 10,
                                                          textColor:
                                                              CustomColors
                                                                  .blackColor))
                                            ],
                                          )
                                        : const Offstage()
                                  ],
                                ),
                              ),
                              const Spacer(),
                              (post.isForSale ?? false)
                                  ? getUserId() == post.userId
                                      ? const Offstage()
                                      : GestureDetector(
                                              onTap: () async {
                                                controller.itemSaleGoToChatPage(
                                                    context, post);
                                              },
                                              child: SvgPicture.asset(
                                                  "assets/images/pin_Icon.svg"))
                                          .paddingOnly(right: 10.w)
                                  : const Offstage(),
                              PopupMenuButton(
                                color: Colors.white,
                                icon: const Icon(
                                  Icons.more_vert,
                                  color: Colors.black,
                                ),
                                itemBuilder: (context) {
                                  return [
                                    PopupMenuItem(
                                        onTap: () {
                                          controller.savePost(post.id!);
                                        },
                                        value: 's',
                                        child: Row(
                                          children: [
                                            Icon(
                                              (controller.savedPosts
                                                          ?.savedPostIds
                                                          ?.contains(post.id) ??
                                                      false)
                                                  ? Icons.save_rounded
                                                  : Icons.save_outlined,
                                              color: Colors.black,
                                            ),
                                            SizedBox(
                                              width: 5.w,
                                            ),
                                            Text(
                                                (controller.savedPosts
                                                            ?.savedPostIds
                                                            ?.contains(
                                                                post.id) ??
                                                        false)
                                                    ? "Saved"
                                                    : "Save",
                                                style: CustomTextStyle
                                                        .robotoRegularTextStyle(
                                                            fontSize: 16,
                                                            textColor:
                                                                CustomColors
                                                                    .blackColor)
                                                    .copyWith(
                                                        fontWeight:
                                                            FontWeight.w400)),
                                          ],
                                        )),
                                    PopupMenuItem(
                                        onTap: () {
                                          showDialog(
                                            context: context,
                                            builder: (context) {
                                              return AlertDialog(
                                                backgroundColor: Colors.white,
                                                title: Text(
                                                  "Report this post?",
                                                  style: CustomTextStyle
                                                      .robotoMediumTextStyle(
                                                          fontSize: 14),
                                                ),
                                                content: TextFormField(
                                                    controller: controller
                                                        .reasonController,
                                                    maxLines: 3,
                                                    cursorColor: Colors.black,
                                                    decoration: InputDecoration(
                                                      // fillColor: CustomColors.textFieldBGColor,
                                                      // filled: true,
                                                      isDense: true,
                                                      hintStyle: CustomTextStyle
                                                          .robotoLightTextStyle(
                                                              fontSize: 14,
                                                              textColor:
                                                                  CustomColors
                                                                      .black54),
                                                      contentPadding:
                                                          const EdgeInsets
                                                              .symmetric(
                                                              vertical: 10,
                                                              horizontal: 20),
                                                      hintText: "Reason",
                                                      enabledBorder: OutlineInputBorder(
                                                          borderSide:
                                                              const BorderSide(
                                                                  color: Colors
                                                                      .black,
                                                                  width: 0.5),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      10.sp)),
                                                      focusedBorder: OutlineInputBorder(
                                                          borderSide:
                                                              const BorderSide(
                                                                  color: Colors
                                                                      .black),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      10.sp)),
                                                      errorBorder: OutlineInputBorder(
                                                          borderSide:
                                                              const BorderSide(
                                                                  color: Colors
                                                                      .black),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      10.sp)),
                                                      border: OutlineInputBorder(
                                                          borderSide:
                                                              const BorderSide(
                                                                  color: Colors
                                                                      .black),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      10.sp)),
                                                    )),
                                                actions: [
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceEvenly,
                                                    children: [
                                                      TextButton(
                                                          style: TextButton
                                                              .styleFrom(
                                                            foregroundColor:
                                                                Colors.red,
                                                          ),
                                                          onPressed: () {
                                                            Get.back();
                                                          },
                                                          child: const Text(
                                                              "Cancel")),
                                                      GetBuilder<
                                                              HomeController>(
                                                          builder:
                                                              (controller) {
                                                        return TextButton(
                                                            style: TextButton
                                                                .styleFrom(
                                                              foregroundColor:
                                                                  Colors.green,
                                                            ),
                                                            onPressed:
                                                                () async {
                                                              controller
                                                                  .reportAPost(
                                                                      post.id!);
                                                            },
                                                            child: controller
                                                                    .isReportingAPostLoading
                                                                ? loader(
                                                                    color: Colors
                                                                        .black)
                                                                : const Text(
                                                                    "Report"));
                                                      })
                                                    ],
                                                  )
                                                ],
                                              );
                                            },
                                          );
                                        },
                                        value: '',
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.report_gmailerrorred,
                                              color: Colors.red,
                                            ),
                                            SizedBox(
                                              width: 5.w,
                                            ),
                                            Text("Report",
                                                style: CustomTextStyle
                                                        .robotoRegularTextStyle(
                                                            fontSize: 16,
                                                            textColor:
                                                                CustomColors
                                                                    .redColor)
                                                    .copyWith(
                                                        fontWeight:
                                                            FontWeight.w400)),
                                          ],
                                        )),
                                  ];
                                },
                                onSelected: (String value) {
                                  log('You Click on po up menu item');
                                },
                              )
                            ],
                          ).paddingSymmetric(horizontal: 10.w, vertical: 7.h),
                          post.postItems?[0]?.type == "image"
                              ? (post.postItems?[0]?.url?.isNotEmpty ?? false)
                                  ? Image.network(
                                      fit: BoxFit.cover,
                                      width: MediaQuery.of(context).size.width,
                                      post.postItems![0]!.url!,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                        return Container(
                                          color: Colors.grey.withOpacity(0.8),
                                          child: const Center(
                                              child: Text("No Image")),
                                        );
                                      },
                                      loadingBuilder:
                                          (context, child, loadingProgress) {
                                        if (loadingProgress == null) {
                                          return child;
                                        } else {
                                          return loader(color: Colors.black);
                                        }
                                      },
                                    )
                                  : const Offstage()
                              : GetBuilder<HomeController>(
                                  builder: (controller) {
                                  return (controller.videoControllers[postIndex]
                                              ?.value.isPlaying ??
                                          false)
                                      ? GestureDetector(
                                          onTap: () {
                                            if (controller
                                                .videoControllers[postIndex]!
                                                .value
                                                .isPlaying) {
                                              controller
                                                  .videoControllers[postIndex]
                                                  ?.pause();
                                            } else {
                                              controller
                                                  .videoControllers[postIndex]
                                                  ?.play();
                                            }
                                            controller.update();
                                          },
                                          child: AspectRatio(
                                            aspectRatio: controller
                                                .videoControllers[postIndex]!
                                                .value
                                                .aspectRatio,
                                            child: VideoPlayer(controller
                                                .videoControllers[postIndex]!),
                                          ),
                                        )
                                      : GestureDetector(
                                          onTap: () {
                                            if (controller.videoControllers[
                                                    postIndex] ==
                                                null) {
                                              return;
                                            }
                                            if (controller
                                                .videoControllers[postIndex]!
                                                .value
                                                .isPlaying) {
                                              controller
                                                  .videoControllers[postIndex]
                                                  ?.pause();
                                            } else {
                                              controller
                                                  .videoControllers[postIndex]
                                                  ?.play();
                                            }
                                            controller.update();
                                          },
                                          child: Image.network(
                                            post.postItems?[0]?.videoMetadata
                                                    ?.thumbnailUrl ??
                                                "",
                                            errorBuilder:
                                                (context, error, stackTrace) {
                                              return const AspectRatio(
                                                aspectRatio: 1 / 1,
                                                child: Center(
                                                  child: Text("No image"),
                                                ),
                                              );
                                            },
                                          ),
                                        );
                                }),
                          SizedBox(
                            height: 5.h,
                          ),
                          Row(
                            children: [
                              IconButton(
                                padding: EdgeInsets.zero,
                                visualDensity: VisualDensity.compact,
                                style: IconButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  visualDensity: VisualDensity.compact,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                onPressed: () async {
                                  bool isAlreadyLiked = controller
                                      .likedPosts!.likedPostIds!
                                      .contains(post.id);

                                  if (isAlreadyLiked) {
                                    // Prevent decreasing the likes below 0
                                    if (post.totalLikes != null &&
                                        post.totalLikes! > 0) {
                                      post.totalLikes = post.totalLikes! - 1;
                                    }
                                    controller.likedPosts?.likedPostIds
                                        ?.remove(post.id);
                                  } else {
                                    // Prevent incrementing beyond the current value
                                    post.totalLikes = post.totalLikes! +
                                        1; // To avoid null errors and start from 1 if null
                                    controller.likedPosts?.likedPostIds
                                        ?.add(post.id);
                                  }

                                  controller.update();

                                  controller.debounceTimer?.cancel();

                                  // Set a new timer to wait for the user to stop pressing
                                  controller.debounceTimer =
                                      Timer(const Duration(milliseconds: 500),
                                          () async {
                                    Map<String, dynamic> body = {
                                      "post_id": post.id,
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
                                icon: Row(
                                  children: [
                                    (controller.likedPosts?.likedPostIds!
                                                .contains(post.id) ??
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
                                    Text("${post.totalLikes}")
                                  ],
                                ),
                              ),
                              SizedBox(
                                width: 14.w,
                              ),
                              GestureDetector(
                                onTap: () async {
                                  controller.getPostComments(post.id!);
                                  await controller.myLikedComments(post.id!);
                                  buildCommentSection(context, post.id!);
                                },
                                child: Row(
                                  children: [
                                    SvgPicture.asset(
                                        "assets/images/Chat_icon.svg"),
                                    SizedBox(
                                      width: 5.w,
                                    ),
                                    Text("${post.totalComments}")
                                  ],
                                ),
                              ),
                              SizedBox(
                                width: 14.w,
                              ),
                              GestureDetector(
                                  onTap: () {
                                    Get.to(() => SendToScreen(
                                          post: post,
                                        ));
                                  },
                                  child: SvgPicture.asset(
                                      "assets/images/sendIcon.svg")),
                              SizedBox(
                                width: 14.w,
                              ),
                              GestureDetector(
                                onTap: () {
                                  showDialog(
                                    context: context,
                                    builder: (context) {
                                      return AlertDialog(
                                        backgroundColor: Colors.white,
                                        title: Text(
                                          "Want to add this post as your story ?",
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
                                                    foregroundColor:
                                                        Colors.green,
                                                  ),
                                                  onPressed: () async {
                                                    try {
                                                      Map<String, dynamic>
                                                          body = {
                                                        "user_id": getUserId(),
                                                        "post_id": post.id
                                                      };
                                                      final response =
                                                          await Services
                                                              .createStory(
                                                                  body);
                                                      if (response.statusCode ==
                                                          201) {
                                                        controller
                                                            .getUserStories();
                                                        Get.back();
                                                        CustomSnackbars
                                                            .showSuccessSnackbar(
                                                                response.data[
                                                                    "message"]);
                                                      } else {
                                                        Get.back();
                                                        CustomSnackbars
                                                            .showInfoSnackbar(
                                                                response.data[
                                                                    "message"]);
                                                      }
                                                    } catch (e) {
                                                      if (e is DioException) {
                                                        Get.back();
                                                        CustomSnackbars
                                                            .showInfoSnackbar(
                                                                "${e.response?.data["message"]}");
                                                        return;
                                                      }
                                                      CustomSnackbars
                                                          .showInfoSnackbar(
                                                              "$e");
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
                                child: SvgPicture.asset(
                                    "assets/images/store_icon.svg"),
                              ),
                            ],
                          ).paddingSymmetric(horizontal: 15.w),
                          post.likes!.isEmpty
                              ? const Offstage()
                              : SizedBox(
                                  height: 20.h,
                                  child: Row(
                                    children: [
                                      ListView.builder(
                                        shrinkWrap: true,
                                        scrollDirection: Axis.horizontal,
                                        itemCount: post.likes!.length > 3
                                            ? 3
                                            : post.likes?.length,
                                        itemBuilder: (context, index) {
                                          double offset = index * 4.sp;
                                          return SizedBox(
                                            width: 25
                                                .sp, // Width of the profile pictures container
                                            child: Stack(
                                              alignment: Alignment.centerRight,
                                              children: [
                                                Positioned(
                                                  right: offset,
                                                  child: CircleAvatar(
                                                      radius: 12.sp,
                                                      backgroundColor:
                                                          Colors.white,
                                                      child: (post
                                                                  .likes?[index]
                                                                  ?.likedBy
                                                                  ?.profilePicture
                                                                  ?.isNotEmpty ??
                                                              false)
                                                          ? CircleAvatar(
                                                              radius: 10.sp,
                                                              backgroundImage:
                                                                  NetworkImage(
                                                                post
                                                                        .likes?[
                                                                            index]
                                                                        ?.likedBy
                                                                        ?.profilePicture ??
                                                                    "",
                                                                // Ensures the image fits within the circle without being cropped
                                                              ),
                                                            )
                                                          : const Offstage()),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                      SizedBox(
                                        width: 10.w,
                                      ),
                                      RichText(
                                        maxLines: 1,
                                        text: TextSpan(
                                          children: [
                                            const TextSpan(
                                              text: 'Liked by ',
                                              style: TextStyle(
                                                  fontWeight: FontWeight.w400,
                                                  color:
                                                      CustomColors.blackColor,
                                                  fontSize: 14),
                                            ),
                                            TextSpan(
                                              text: post.likes?[0]?.likedBy!
                                                      .name ??
                                                  '',
                                              style: CustomTextStyle
                                                      .robotoSemiBoldTextStyle(
                                                          fontSize: 12)
                                                  .copyWith(
                                                color: CustomColors.blackColor,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            TextSpan(
                                              text: post.likes?.length == 1
                                                  ? ""
                                                  : ' and ',
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w400,
                                                  color:
                                                      CustomColors.blackColor,
                                                  fontSize: 14),
                                            ),
                                            TextSpan(
                                              text: post.likes?.length == 1
                                                  ? ""
                                                  : 'Others',
                                              style: CustomTextStyle
                                                      .robotoSemiBoldTextStyle(
                                                          fontSize: 12)
                                                  .copyWith(
                                                      color: CustomColors
                                                          .blackColor,
                                                      fontWeight:
                                                          FontWeight.w600),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ).paddingSymmetric(
                                  horizontal: 10.w, vertical: 10.h),
                          SizedBox(
                            height: 5.h,
                          ),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              maxLines: 3,
                              post.description ?? "",
                              textAlign: TextAlign.start,
                              style: TextStyle(
                                  color: CustomColors.blackColor,
                                  fontSize: 14.sp),
                            ).paddingSymmetric(horizontal: 15.w),
                          ),
                          post.totalComments!.isEqual(0)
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
                                      onPressed: () async {
                                        controller.getPostComments(post.id!);
                                        await controller
                                            .myLikedComments(post.id!);
                                        buildCommentSection(context, post.id!);
                                      },
                                      child: Text(
                                          "View${post.totalComments!.isEqual(1) ? "" : " All"} ${post.totalComments} Comments",
                                          style: CustomTextStyle
                                              .robotoMediumTextStyle(
                                                  fontSize: 12,
                                                  textColor: Colors.black))),
                                ).paddingOnly(left: 15.w),
                          (post.userMentions != null &&
                                  post.userMentions!.isNotEmpty)
                              ? Container(
                                  width: double.infinity,
                                  padding:
                                      EdgeInsets.symmetric(horizontal: 15.w),
                                  child: Wrap(
                                    spacing: 10,
                                    runSpacing: 10,
                                    children: List.generate(
                                        post.userMentions!.length,
                                        (int i) => GestureDetector(
                                              onTap: () {
                                                Get.to(() => OtherProfileScreen(
                                                    id: post.userMentions![i]!
                                                        .user!.id!));
                                              },
                                              child: Text(
                                                "@${post.userMentions![i]!.user!.username!}",
                                                textAlign: TextAlign.start,
                                                style: CustomTextStyle
                                                    .robotoRegularTextStyle(
                                                        fontSize: 11,
                                                        textColor: Colors.blue),
                                              ),
                                            )),
                                  ),
                                )
                              : const Offstage()
                        ]),
                      );
                    } else {
                      return Center(child: loader(color: Colors.black));
                    }
                  },
                  separatorBuilder: (context, index) => SizedBox(
                        height: 10.h,
                      ),
                  itemCount: controller.userPosts?.posts?.length == null
                      ? 0
                      : controller.userPosts!.posts!.length +
                          (controller.isFetchingMore ? 1 : 0)),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildLoadingShimmer() {
    return ListView.builder(
      itemCount: 5, // Display 5 shimmering placeholders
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

buildCommentSection(BuildContext context, int postId) {
  SearchUserModal? result;
  Timer? debounce;
  return showModalBottomSheet(
    context: context,
    backgroundColor: Colors.white,
    isScrollControlled: true,
    builder: (context) {
      return Padding(
        padding: MediaQuery.of(context).viewInsets,
        child: SizedBox(
          height: MediaQuery.of(context).size.height / 2,
          child: Column(
            children: [
              SizedBox(
                height: 15.h,
              ),
              Text(
                "Comments",
                style: CustomTextStyle.robotoSemiBoldTextStyle(fontSize: 12),
              ),
              const Divider(),
              GetBuilder<HomeController>(builder: (controller) {
                if (controller.isPostCommentLoading) {
                  return Expanded(
                    child: Center(child: loader(color: Colors.black)),
                  );
                }
                if (controller.commentOfPost!.comments!.isEmpty) {
                  return Expanded(
                    child: Stack(
                      children: [
                        const Center(
                          child: Text("No Comments"),
                        ),
                        GetBuilder<HomeController>(builder: (controller) {
                          return (controller.commentController.value.text
                                      .isNotEmpty &&
                                  result != null)
                              ? Container(
                                  margin: const EdgeInsets.symmetric(
                                      horizontal: 20),
                                  decoration: BoxDecoration(
                                      color: CustomColors.pageBackground,
                                      border: Border.all(color: Colors.black)),
                                  height: 200.h,
                                  child: ListView.separated(
                                    shrinkWrap: true,
                                    physics: const ScrollPhysics(),
                                    separatorBuilder: (context, index) =>
                                        SizedBox(
                                      height: 10.h,
                                    ),
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 15.w, vertical: 20.h),
                                    itemCount: result?.results?.length ?? 0,
                                    itemBuilder: (context, index) {
                                      final item = result?.results?[index];

                                      return Column(
                                        children: [
                                          ListTile(
                                            onTap: () {
                                              if (controller.mentionsIds
                                                  .contains(item.id)) {
                                                controller.mentionsIds
                                                    .remove(item.id);
                                              }
                                              controller.mentionsIds
                                                  .add(item.id!);

                                              final text = controller
                                                  .commentController.text;
                                              final cursorPos = controller
                                                  .commentController
                                                  .selection
                                                  .base
                                                  .offset;

                                              if (cursorPos == -1) {
                                                return; // no cursor, can't proceed
                                              }

                                              final beforeCursor =
                                                  text.substring(0, cursorPos);
                                              final afterCursor =
                                                  text.substring(cursorPos);

                                              // Match the last @mention before the cursor
                                              final regex = RegExp(r'@[\w]*$');
                                              final match = regex
                                                  .firstMatch(beforeCursor);

                                              if (match != null) {
                                                final mentionStart =
                                                    match.start;
                                                final newText =
                                                    beforeCursor.replaceRange(
                                                            mentionStart,
                                                            beforeCursor.length,
                                                            "@${item.username!}") +
                                                        afterCursor;

                                                controller.commentController
                                                    .text = newText;

                                                // Move cursor to after the inserted username
                                                controller.commentController
                                                        .selection =
                                                    TextSelection.collapsed(
                                                  offset: mentionStart +
                                                      item.username!.length +
                                                      1,
                                                );
                                              } else {
                                                // If no match, just append normally
                                                controller.commentController
                                                        .text +=
                                                    "@${item.username!}";
                                                controller.commentController
                                                        .selection =
                                                    TextSelection.collapsed(
                                                  offset: controller
                                                      .commentController
                                                      .text
                                                      .length,
                                                );
                                              }

                                              result = null;
                                              controller.update();
                                            },
                                            tileColor:
                                                CustomColors.pageBackground,
                                            leading: (item?.profilePicture !=
                                                        null &&
                                                    item!.profilePicture!.length
                                                        .isGreaterThan(10))
                                                ? CircleAvatar(
                                                    radius: 14.sp,
                                                    backgroundColor:
                                                        Colors.black,
                                                    backgroundImage:
                                                        NetworkImage(
                                                      item.profilePicture!,
                                                      // Ensures the image fits within the circle without being cropped
                                                    ),
                                                  )
                                                : CircleAvatar(
                                                    radius: 14.sp,
                                                    backgroundColor:
                                                        Colors.white,
                                                    child: const Icon(
                                                      Icons.person,
                                                      color: Colors.grey,
                                                    )),
                                            title: Row(
                                              children: [
                                                Text(
                                                  item?.username ?? "",
                                                  style: CustomTextStyle
                                                      .robotoSemiBoldTextStyle(
                                                          fontSize: 16,
                                                          textColor:
                                                              CustomColors
                                                                  .blackColor),
                                                ),
                                                item!.isStylist!
                                                    ? SvgPicture.asset(
                                                            ImagesPath.stylist)
                                                        .paddingOnly(left: 10.w)
                                                    : const Offstage()
                                              ],
                                            ),
                                            trailing: const Icon(
                                                Icons.check_circle_outline),
                                          ),
                                          const Divider(
                                            height: 1,
                                          )
                                        ],
                                      );
                                    },
                                  ),
                                )
                              : const Offstage();
                        })
                      ],
                    ),
                  );
                }

                return Expanded(
                  child: Stack(
                    children: [
                      ListView.separated(
                          // reverse: true,
                          padding: EdgeInsets.symmetric(horizontal: 10.w),
                          shrinkWrap: true,
                          itemBuilder: (context, index) {
                            final comment = controller
                                .commentOfPost?.comments?[index]?.commentedBy;
                            return GestureDetector(
                              onLongPress: () {
                                if (getUserId() ==
                                    controller.commentOfPost?.comments?[index]
                                        ?.commentedBy?.id) {
                                  controller.commentController.text = controller
                                          .commentOfPost
                                          ?.comments?[index]
                                          ?.comment ??
                                      "";
                                  controller.isEdit = true;
                                  controller.commentId = controller
                                      .commentOfPost?.comments?[index]?.id;
                                  controller.update();
                                }
                              },
                              child: Row(
                                // mainAxisSize: MainAxisSize.min,
                                children: [
                                  CircleAvatar(
                                      radius: 20.sp,
                                      backgroundColor: Colors.black,
                                      child: CircleAvatar(
                                          radius: 18.sp,
                                          backgroundColor: Colors.white,
                                          child: (comment?.profilePicture
                                                      ?.isNotEmpty ??
                                                  false)
                                              ? CircleAvatar(
                                                  radius: 16.sp,
                                                  backgroundImage: ResizeImage(
                                                      NetworkImage(
                                                        comment!
                                                            .profilePicture!,
                                                        // Ensures the image fits within the circle without being cropped
                                                      ),
                                                      height: 32,
                                                      width: 32))
                                              : const Offstage())),
                                  SizedBox(
                                    width: 10.w,
                                  ),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(comment?.name ?? "No name",
                                          style: CustomTextStyle
                                              .robotoMediumTextStyle(
                                                  fontSize: 13,
                                                  textColor:
                                                      CustomColors.blackColor)),
                                      SizedBox(
                                        width: 190.w,
                                        child: buildCommentText(
                                            controller
                                                    .commentOfPost
                                                    ?.comments?[index]
                                                    ?.comment ??
                                                "",
                                            controller.commentOfPost
                                                ?.comments?[index]?.mentions)

                                        /*   Text(
                                            controller
                                                    .commentOfPost
                                                    ?.comments?[index]
                                                    ?.comment ??
                                                "",
                                            maxLines: 7,
                                            style: CustomTextStyle
                                                .robotoRegularTextStyle(
                                                    fontSize: 12,
                                                    textColor: CustomColors
                                                        .blackColor)) */
                                        ,
                                      )
                                    ],
                                  ),
                                  const Spacer(),
                                  Column(
                                    children: [
                                      Text(DateFormat("MMM dd").format(
                                          DateTime.parse(controller
                                              .commentOfPost!
                                              .comments![index]!
                                              .createdAt!))),
                                      IconButton(
                                        padding: EdgeInsets.zero,
                                        visualDensity: VisualDensity.compact,
                                        style: IconButton.styleFrom(
                                          padding: EdgeInsets.zero,
                                          visualDensity: VisualDensity.compact,
                                          tapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                        ),
                                        onPressed: () async {
                                          bool isAlreadyLiked = controller
                                              .likedComments!.likedCommentIds!
                                              .contains(controller
                                                  .commentOfPost!
                                                  .comments![index]!
                                                  .id);

                                          if (isAlreadyLiked) {
                                            // Prevent decreasing the likes below 0
                                            if (controller
                                                        .commentOfPost!
                                                        .comments![index]!
                                                        .totalLikes !=
                                                    null &&
                                                controller
                                                        .commentOfPost!
                                                        .comments![index]!
                                                        .totalLikes! >
                                                    0) {
                                              controller
                                                  .commentOfPost!
                                                  .comments![index]!
                                                  .totalLikes = controller
                                                      .commentOfPost!
                                                      .comments![index]!
                                                      .totalLikes! -
                                                  1;
                                            }
                                            controller
                                                .likedComments?.likedCommentIds
                                                ?.remove(controller
                                                    .commentOfPost!
                                                    .comments![index]!
                                                    .id);
                                          } else {
                                            // Prevent incrementing beyond the current value
                                            controller
                                                .commentOfPost!
                                                .comments![index]!
                                                .totalLikes = controller
                                                    .commentOfPost!
                                                    .comments![index]!
                                                    .totalLikes! +
                                                1; // To avoid null errors and start from 1 if null
                                            controller
                                                .likedComments?.likedCommentIds
                                                ?.add(controller.commentOfPost!
                                                    .comments![index]!.id);
                                          }

                                          controller.update();

                                          controller.debounceTimer?.cancel();

                                          // Set a new timer to wait for the user to stop pressing
                                          controller.debounceTimer = Timer(
                                              const Duration(milliseconds: 500),
                                              () async {
                                            Map<String, dynamic> body = {
                                              "post_id": postId,
                                              "comment_id": controller
                                                  .commentOfPost!
                                                  .comments![index]!
                                                  .id,
                                              "liked_by": getUserId()
                                            };
                                            if (isAlreadyLiked) {
                                              try {
                                                await Services.unLikeComment(
                                                    body);

                                                controller.myLikedComments(
                                                    controller
                                                        .commentOfPost!
                                                        .comments![index]!
                                                        .postId!);
                                              } catch (e) {
                                                log("$e");
                                              }
                                            } else {
                                              try {
                                                await Services.likeComment(
                                                    body);

                                                controller.myLikedComments(
                                                    controller
                                                        .commentOfPost!
                                                        .comments![index]!
                                                        .postId!);
                                              } catch (e) {
                                                log("$e");
                                              }
                                            }
                                          });
                                        },
                                        icon: Row(
                                          children: [
                                            (controller.likedComments
                                                        ?.likedCommentIds!
                                                        .contains(controller
                                                            .commentOfPost!
                                                            .comments![index]!
                                                            .id) ??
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
                                            Text(
                                                "${controller.commentOfPost!.comments![index]!.totalLikes}")
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  getUserId() !=
                                          controller
                                              .commentOfPost
                                              ?.comments?[index]
                                              ?.commentedBy
                                              ?.id
                                      ? const Offstage()
                                      : PopupMenuButton(
                                          color: Colors.white,
                                          icon: const Icon(
                                            Icons.more_vert,
                                            color: Colors.black,
                                          ),
                                          itemBuilder: (context) {
                                            return [
                                              PopupMenuItem(
                                                  onTap: () {
                                                    if (getUserId() ==
                                                        controller
                                                            .commentOfPost
                                                            ?.comments?[index]
                                                            ?.commentedBy
                                                            ?.id) {
                                                      controller
                                                          .commentController
                                                          .text = controller
                                                              .commentOfPost
                                                              ?.comments?[index]
                                                              ?.comment ??
                                                          "";
                                                      controller.isEdit = true;
                                                      controller.commentId =
                                                          controller
                                                              .commentOfPost
                                                              ?.comments?[index]
                                                              ?.id;
                                                      controller.update();
                                                    }
                                                  },
                                                  value: '',
                                                  child: Row(
                                                    children: [
                                                      const Icon(
                                                        Icons.edit,
                                                        color: Colors.black,
                                                      ),
                                                      SizedBox(
                                                        width: 5.w,
                                                      ),
                                                      Text("Edit",
                                                          style: CustomTextStyle
                                                                  .robotoRegularTextStyle(
                                                                      fontSize:
                                                                          16,
                                                                      textColor:
                                                                          CustomColors
                                                                              .blackColor)
                                                              .copyWith(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w400)),
                                                    ],
                                                  )),
                                              PopupMenuItem(
                                                  onTap: () async {
                                                    final response = await Services
                                                        .deleteComment(
                                                            controller
                                                                .commentOfPost!
                                                                .comments![
                                                                    index]!
                                                                .id!);
                                                    if (response.statusCode ==
                                                            201 ||
                                                        response.statusCode ==
                                                            200) {
                                                      controller
                                                          .commentController
                                                          .clear();
                                                      controller.isEdit = false;
                                                      controller.update();
                                                      controller
                                                          .getPostComments(
                                                              postId);
                                                    }
                                                  },
                                                  value: '',
                                                  child: Row(
                                                    children: [
                                                      const Icon(
                                                        Icons.delete_outline,
                                                        color: Colors.red,
                                                      ),
                                                      SizedBox(
                                                        width: 5.w,
                                                      ),
                                                      Text("Delete",
                                                          style: CustomTextStyle
                                                                  .robotoRegularTextStyle(
                                                                      fontSize:
                                                                          16,
                                                                      textColor:
                                                                          CustomColors
                                                                              .blackColor)
                                                              .copyWith(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w400)),
                                                    ],
                                                  )),
                                            ];
                                          },
                                          onSelected: (String value) {
                                            log('You Click on po up menu item');
                                          },
                                        )
                                ],
                              ),
                            );
                          },
                          separatorBuilder: (context, index) => SizedBox(
                                height: 10.h,
                              ),
                          itemCount:
                              controller.commentOfPost?.comments?.length ?? 0),
                      GetBuilder<HomeController>(builder: (controller) {
                        return (controller
                                    .commentController.value.text.isNotEmpty &&
                                result != null)
                            ? Container(
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 20),
                                decoration: BoxDecoration(
                                    color: CustomColors.pageBackground,
                                    border: Border.all(color: Colors.black)),
                                height: 200.h,
                                child: ListView.separated(
                                  shrinkWrap: true,
                                  physics: const ScrollPhysics(),
                                  separatorBuilder: (context, index) =>
                                      SizedBox(
                                    height: 10.h,
                                  ),
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 15.w, vertical: 20.h),
                                  itemCount: result?.results?.length ?? 0,
                                  itemBuilder: (context, index) {
                                    final item = result?.results?[index];

                                    return Column(
                                      children: [
                                        ListTile(
                                          onTap: () {
                                            if (controller.mentionsIds
                                                .contains(item.id)) {
                                              controller.mentionsIds
                                                  .remove(item.id);
                                            } else {
                                              controller.mentionsIds
                                                  .add(item.id!);
                                            }

                                            final text = controller
                                                .commentController.text;
                                            final cursorPos = controller
                                                .commentController
                                                .selection
                                                .base
                                                .offset;

                                            if (cursorPos == -1) {
                                              return; // no cursor, can't proceed
                                            }

                                            final beforeCursor =
                                                text.substring(0, cursorPos);
                                            final afterCursor =
                                                text.substring(cursorPos);

                                            // Match the last @mention before the cursor
                                            final regex = RegExp(r'@[\w]*$');
                                            final match =
                                                regex.firstMatch(beforeCursor);

                                            if (match != null) {
                                              final mentionStart = match.start;
                                              final newText =
                                                  beforeCursor.replaceRange(
                                                          mentionStart,
                                                          beforeCursor.length,
                                                          "@${item.username!}") +
                                                      afterCursor;

                                              controller.commentController
                                                  .text = newText;

                                              // Move cursor to after the inserted username
                                              controller.commentController
                                                      .selection =
                                                  TextSelection.collapsed(
                                                offset: mentionStart +
                                                    item.username!.length +
                                                    1,
                                              );
                                            } else {
                                              // If no match, just append normally
                                              controller.commentController
                                                  .text += "@${item.username!}";
                                              controller.commentController
                                                      .selection =
                                                  TextSelection.collapsed(
                                                offset: controller
                                                    .commentController
                                                    .text
                                                    .length,
                                              );
                                            }

                                            result = null;
                                            controller.update();
                                          },
                                          tileColor:
                                              CustomColors.pageBackground,
                                          leading: (item?.profilePicture !=
                                                      null &&
                                                  item!.profilePicture!.length
                                                      .isGreaterThan(10))
                                              ? CircleAvatar(
                                                  radius: 14.sp,
                                                  backgroundColor: Colors.black,
                                                  backgroundImage: NetworkImage(
                                                    item.profilePicture!,
                                                    // Ensures the image fits within the circle without being cropped
                                                  ),
                                                )
                                              : CircleAvatar(
                                                  radius: 14.sp,
                                                  backgroundColor: Colors.white,
                                                  child: const Icon(
                                                    Icons.person,
                                                    color: Colors.grey,
                                                  )),
                                          title: Row(
                                            children: [
                                              Text(
                                                item?.username ?? "",
                                                style: CustomTextStyle
                                                    .robotoSemiBoldTextStyle(
                                                        fontSize: 16,
                                                        textColor: CustomColors
                                                            .blackColor),
                                              ),
                                              item!.isStylist!
                                                  ? SvgPicture.asset(
                                                          ImagesPath.stylist)
                                                      .paddingOnly(left: 10.w)
                                                  : const Offstage()
                                            ],
                                          ),
                                          trailing: const Icon(
                                              Icons.check_circle_outline),
                                        ),
                                        const Divider(
                                          height: 1,
                                        )
                                      ],
                                    );
                                  },
                                ),
                              )
                            : const Offstage();
                      })
                    ],
                  ),
                );
              }),
              GetBuilder<HomeController>(builder: (controller) {
                if (controller.isPostCommentLoading) {
                  return const Offstage();
                }
                return TextFormField(
                  onChanged: (text) {
                    if (text.isEmpty && controller.isEdit == false) {
                      controller.isEdit = false;
                    }

                    if (debounce?.isActive ?? false) {
                      debounce?.cancel();
                    }
                    debounce =
                        Timer(const Duration(milliseconds: 300), () async {
                      final trimmedValue = text.trim();

                      // Check if the text contains "@" followed by some characters
                      final mentionPattern = RegExp(r'@(\w+)$');
                      final match = mentionPattern.firstMatch(trimmedValue);
                      if (match != null) {
                        final query = match.group(1);
                        if (query != null && query.isNotEmpty) {
                          final response = await Services.searchUsers(query);
                          if (response.statusCode == 200) {
                            result = SearchUserModal.fromJson(response.data);
                          } else {
                            result = null;
                          }
                        } else {
                          result = null;
                        }
                      } else {
                        result = null;
                      }

                      controller.update();
                    });
                    // Trigger a rebuild to update the suffix icon color
                    controller.update();
                    // This will rebuild the UI and check the text condition.
                  },
                  controller: controller.commentController,
                  decoration: InputDecoration(
                      // fillColor: Colors.red,
                      // filled: true,
                      isDense: true,
                      hintStyle: TextStyle(color: Colors.grey.withOpacity(0.8)),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      hintText: "Add a Comment",
                      prefixIcon: Transform.scale(
                        scale: 0.5,
                        child: SvgPicture.asset(
                          "assets/images/Chat_icon.svg",
                          height: 10,
                          width: 10,
                        ),
                      ),
                      suffixIcon: GestureDetector(
                        onTap: controller.commentController.text.isEmpty
                            ? null
                            : () async {
                                controller.createComment(postId);
                              },
                        child: Transform.scale(
                          scale: 0.5,
                          child: Image.asset(
                            "assets/images/send.png",
                            color: controller.commentController.text.isEmpty
                                ? Colors.grey
                                : CustomColors.appPrimaryColor,
                            height: 10,
                            width: 10,
                          ),
                        ),
                      )),
                ).paddingSymmetric(horizontal: 15.w, vertical: 10.h);
              })
            ],
          ),
        ),
      );
    },
  );
}

Widget buildCommentText(
    String comment, List<CommentModalCommentsMentions?>? mentions) {
  final RegExp mentionRegex = RegExp(r'@\w+');

  List<TextSpan> spans = [];
  int start = 0;

  final matches = mentionRegex.allMatches(comment);

  for (final match in matches) {
    // Add text before the mention
    if (match.start > start) {
      spans.add(TextSpan(
        text: comment.substring(start, match.start),
        style: const TextStyle(color: Colors.black),
      ));
    }

    final String mentionText = comment.substring(match.start, match.end);

    // Add mention with gesture
    spans.add(
      TextSpan(
        text: mentionText,
        style: const TextStyle(color: Colors.blue),
        recognizer: TapGestureRecognizer()
          ..onTap = () {
            final username = mentionText.substring(1); // remove '@'
            CommentModalCommentsMentions? mention = mentions!
                .firstWhereOrNull((e) => e!.user!.username! == username);
            Get.back();
            Get.to(() => OtherProfileScreen(
                  id: mention!.userId!,
                ));
          },
      ),
    );

    start = match.end;
  }

  // Add the rest of the text after last mention
  if (start < comment.length) {
    spans.add(TextSpan(
      text: comment.substring(start),
      style: const TextStyle(color: Colors.black),
    ));
  }

  return RichText(
    text: TextSpan(
      style: const TextStyle(
        fontSize: 12,
        // fontFamily: 'Roboto',
      ),
      children: spans,
    ),
    maxLines: 7,
    overflow: TextOverflow.ellipsis,
  );
}
