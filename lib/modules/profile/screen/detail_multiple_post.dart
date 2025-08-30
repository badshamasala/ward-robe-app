// ignore_for_file: library_private_types_in_public_api

import 'dart:async';
import 'dart:developer';
import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/models/user_post_model.dart';
import 'package:defalcor/modules/home/controller/home_controller.dart';
import 'package:defalcor/modules/home/screen/home_screen.dart';
import 'package:defalcor/modules/inbox/screen/send_to_screen.dart';
import 'package:defalcor/modules/profile/screen/others_profile_screen.dart';
import 'package:defalcor/services/services.dart';
import 'package:defalcor/utils/custom_colors.dart';
import 'package:defalcor/utils/custom_snackbar.dart';
import 'package:defalcor/utils/images_path.dart';
import 'package:defalcor/utils/text_style.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

class DetailMultiplePost extends StatefulWidget {
  final List<UserPostsModalPostsPostItems?>? postItems;
  final UserPostsModalPosts? singlePost;
  final bool showTimer;
  const DetailMultiplePost(
      {super.key,
      required this.postItems,
      required this.singlePost,
      required this.showTimer});

  @override
  _DetailMultiplePostState createState() => _DetailMultiplePostState();
}

class _DetailMultiplePostState extends State<DetailMultiplePost> {
  final controller = Get.find<HomeController>();
  Timer? _debounceTimer;
  List<VideoPlayerController?> videoControllers = [];
  final homeController = Get.find<HomeController>();

  @override
  void initState() {
    super.initState();
    getUserFeed();

    controller.myLikedPosts();
  }

  getUserFeed() async {
    videoControllers.clear();
    if (widget.postItems != null && widget.postItems!.isNotEmpty) {
      if (widget.postItems![0]?.type == "video") {
        final vc = VideoPlayerController.networkUrl(
          Uri.parse(widget.postItems![0]?.videoMetadata?.processedUrl ?? ""),
        );

        await vc.initialize();
        videoControllers.add(vc);
      } else {
        videoControllers.add(null);
      }
    }
    await controller.getUserFeed();
    final posts = controller.userPosts?.posts ?? [];
    for (var post in posts) {
      if (post?.postItems?[0]?.type == "video") {
        final controller = VideoPlayerController.networkUrl(
            Uri.parse(post?.postItems?[0]?.videoMetadata?.processedUrl ?? ""),
            videoPlayerOptions: VideoPlayerOptions());
        if (post?.postItems?[0]?.videoMetadata != null) {
          videoControllers.add(controller);
          if (!controller.value.hasError) {
            controller.initialize(); // no need to await here
          }
        } else {
          videoControllers.add(null);
        }
      } else {
        videoControllers.add(null); // For image posts, keep index consistent
      }
    }
  }

  @override
  void dispose() {
    for (var controller in videoControllers) {
      controller?.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.postItems == null || widget.postItems!.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Explore')),
        body: const Center(child: Text("No items to display.")),
      );
    }

    return Scaffold(
      // backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Explore'),
        scrolledUnderElevation: 0,
      ),
      body: GetBuilder<HomeController>(
        builder: (controller) {
          final isFetchingMore = homeController.isFetchingMore;
          final totalPages = videoControllers.length + (isFetchingMore ? 1 : 0);
          return PageView.builder(
            scrollDirection: Axis.vertical,
            physics: const BouncingScrollPhysics(),
            onPageChanged: (index) {
              // for (var i = 0; i < videoControllers.length; i++) {
              //   final vc = videoControllers[i];
              //   if (vc != null) {
              //     if (i == index) {
              //       vc.play();
              //     } else {
              //       vc.pause();
              //     }
              //   }
              // }
              if ((index >= (controller.userPosts?.posts!.length ?? 0) - 1) &&
                  !homeController.isFetchingMore &&
                  homeController.currentPage < homeController.totalPages) {
                homeController.fetchMorePostsForExplore(videoControllers);
              }
            },
            itemCount: totalPages,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                            onTap: () {
                              Get.to(() => OtherProfileScreen(
                                    id: widget.singlePost!.userId!,
                                  ));
                            },
                            child: (widget.singlePost?.user?.profilePicture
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
                                          backgroundImage: ResizeImage(
                                              NetworkImage(
                                                widget.singlePost!.user!
                                                    .profilePicture!,

                                                // Ensures the image fits within the circle without being cropped
                                              ),
                                              height: 32,
                                              width: 32)),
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
                                          color: CustomColors.grayDisableColor,
                                        ),
                                      ),
                                    ))),
                        SizedBox(
                          width: 10.w,
                        ),
                        GestureDetector(
                          onTap: () {
                            Get.to(() => OtherProfileScreen(
                                  id: widget.singlePost!.userId!,
                                ));
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(widget.singlePost?.user?.name ?? "",
                                      style:
                                          CustomTextStyle.robotoMediumTextStyle(
                                              fontSize: 12,
                                              textColor:
                                                  CustomColors.blackColor)),
                                  SizedBox(
                                    width: 10.w,
                                  ),
                                  widget.singlePost!.user!.isStylist!
                                      ? SvgPicture.asset(ImagesPath.stylist)
                                      : const Offstage()
                                ],
                              ),
                              widget.singlePost?.user?.city != null
                                  ? Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.location_on, size: 16.sp),
                                        Text(
                                            widget.singlePost?.user!.city
                                                    ?.cityNameEn ??
                                                "",
                                            style: CustomTextStyle
                                                .robotoRegularTextStyle(
                                                    fontSize: 10,
                                                    textColor: CustomColors
                                                        .blackColor))
                                      ],
                                    )
                                  : const Offstage()
                            ],
                          ),
                        ),
                        const Spacer(),
                        (widget.singlePost?.isForSale ?? false)
                            ? getUserId() == widget.singlePost?.userId
                                ? const Offstage()
                                : GestureDetector(
                                        onTap: () async {
                                          controller.itemSaleGoToChatPage(
                                              context, widget.singlePost);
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
                            List<PopupMenuEntry<String>> items = [];

                            items.add(
                              PopupMenuItem<String>(
                                value: 's',
                                onTap: () {
                                  controller.savePost(widget.singlePost!.id!);
                                },
                                child: Row(
                                  children: [
                                    Icon(
                                      (controller.savedPosts?.savedPostIds
                                                  ?.contains(
                                                      widget.singlePost!.id!) ??
                                              false)
                                          ? Icons.save_rounded
                                          : Icons.save_outlined,
                                      color: Colors.black,
                                    ),
                                    SizedBox(width: 5.w),
                                    Text(
                                      (controller.savedPosts?.savedPostIds
                                                  ?.contains(
                                                      widget.singlePost!.id!) ??
                                              false)
                                          ? "Saved"
                                          : "Save",
                                      style: CustomTextStyle
                                          .robotoRegularTextStyle(
                                        fontSize: 16,
                                        textColor: CustomColors.blackColor,
                                      ).copyWith(fontWeight: FontWeight.w400),
                                    ),
                                  ],
                                ),
                              ),
                            );

                            items.add(
                              PopupMenuItem<String>(
                                value: 'r',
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
                                          controller:
                                              controller.reasonController,
                                          maxLines: 3,
                                          cursorColor: Colors.black,
                                          decoration: InputDecoration(
                                            isDense: true,
                                            hintStyle: CustomTextStyle
                                                .robotoLightTextStyle(
                                              fontSize: 14,
                                              textColor: CustomColors.black54,
                                            ),
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                    vertical: 10,
                                                    horizontal: 20),
                                            hintText: "Reason",
                                            enabledBorder: OutlineInputBorder(
                                              borderSide: const BorderSide(
                                                  color: Colors.black,
                                                  width: 0.5),
                                              borderRadius:
                                                  BorderRadius.circular(10.sp),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderSide: const BorderSide(
                                                  color: Colors.black),
                                              borderRadius:
                                                  BorderRadius.circular(10.sp),
                                            ),
                                          ),
                                        ),
                                        actions: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceEvenly,
                                            children: [
                                              TextButton(
                                                style: TextButton.styleFrom(
                                                    foregroundColor:
                                                        Colors.red),
                                                onPressed: () {
                                                  Get.back();
                                                },
                                                child: const Text("Cancel"),
                                              ),
                                              GetBuilder<HomeController>(
                                                builder: (controller) {
                                                  return TextButton(
                                                    style: TextButton.styleFrom(
                                                        foregroundColor:
                                                            Colors.green),
                                                    onPressed: () async {
                                                      controller.reportAPost(
                                                          widget
                                                              .singlePost!.id!);
                                                    },
                                                    child: controller
                                                            .isReportingAPostLoading
                                                        ? loader(
                                                            color: Colors.black)
                                                        : const Text("Report"),
                                                  );
                                                },
                                              ),
                                            ],
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                },
                                child: Row(
                                  children: [
                                    const Icon(Icons.report_gmailerrorred,
                                        color: Colors.red),
                                    SizedBox(width: 5.w),
                                    Text(
                                      "Report",
                                      style: CustomTextStyle
                                          .robotoRegularTextStyle(
                                        fontSize: 16,
                                        textColor: CustomColors.redColor,
                                      ).copyWith(fontWeight: FontWeight.w400),
                                    ),
                                  ],
                                ),
                              ),
                            );

                            if (getUserId() == widget.singlePost!.user!.id) {
                              items.add(
                                PopupMenuItem<String>(
                                  value: 'd',
                                  onTap: () {
                                    showDialog(
                                      context: context,
                                      builder: (context) {
                                        return AlertDialog(
                                          backgroundColor: Colors.white,
                                          title: Text(
                                            "Do you want to archive this post?",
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
                                                      foregroundColor:
                                                          Colors.green),
                                                  onPressed: () {
                                                    Get.back();
                                                  },
                                                  child: const Text("Cancel"),
                                                ),
                                                GetBuilder<HomeController>(
                                                  builder: (controller) {
                                                    return TextButton(
                                                      style:
                                                          TextButton.styleFrom(
                                                              foregroundColor:
                                                                  Colors.red),
                                                      onPressed: () async {
                                                        controller.archiveAPost(
                                                            widget.singlePost!
                                                                .id!,
                                                            widget.singlePost!
                                                                .isArchived!);
                                                      },
                                                      child: controller
                                                              .isArchivePostLoading
                                                          ? loader(
                                                              color:
                                                                  Colors.black)
                                                          : Text(widget
                                                                  .singlePost!
                                                                  .isArchived!
                                                              ? "Unarchive"
                                                              : "Archive"),
                                                    );
                                                  },
                                                ),
                                              ],
                                            ),
                                          ],
                                        );
                                      },
                                    );
                                  },
                                  child: Row(
                                    children: [
                                      Icon(
                                          widget.singlePost!.isArchived!
                                              ? Icons.unarchive_outlined
                                              : Icons.archive_outlined,
                                          color: Colors.black),
                                      SizedBox(width: 5.w),
                                      Text(
                                        widget.singlePost!.isArchived!
                                            ? "Unarchive"
                                            : "Archive",
                                        style: CustomTextStyle
                                            .robotoRegularTextStyle(
                                          fontSize: 16,
                                          textColor: CustomColors.blackColor,
                                        ).copyWith(fontWeight: FontWeight.w400),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }

                            return items;
                          },
                        )
                      ],
                    ).paddingSymmetric(horizontal: 10.w, vertical: 7.h),
                    widget.postItems?[0]?.type == 'image'
                        ? Flexible(
                            child: Image.network(
                              widget.postItems?[0]?.url ?? "",
                              fit: BoxFit.cover,
                              width: MediaQuery.of(context).size.width,
                            ),
                          )
                        : videoWidget(widget.postItems?[0]),
                    SizedBox(
                      height: 20.h,
                    ),
                    widget.singlePost != null
                        ? Row(
                            children: [
                              GetBuilder<HomeController>(builder: (controller) {
                                return GestureDetector(
                                  onTap: () async {
                                    bool isAlreadyLiked = controller
                                        .likedPosts!.likedPostIds!
                                        .contains(widget.singlePost!.id);

                                    if (isAlreadyLiked) {
                                      // Prevent decreasing the likes below 0
                                      if (widget.singlePost?.totalLikes !=
                                              null &&
                                          widget.singlePost!.totalLikes! > 0) {
                                        widget.singlePost?.totalLikes =
                                            (widget.singlePost!.totalLikes! -
                                                1);
                                      }
                                      controller.likedPosts?.likedPostIds
                                          ?.remove(widget.singlePost!.id);
                                    } else {
                                      // Prevent incrementing beyond the current value
                                      widget.singlePost?.totalLikes = (widget
                                              .singlePost!.totalLikes! +
                                          1); // To avoid null errors and start from 1 if null
                                      controller.likedPosts?.likedPostIds
                                          ?.add(widget.singlePost!.id);
                                    }

                                    controller.update();

                                    _debounceTimer?.cancel();

                                    // Set a new timer to wait for the user to stop pressing
                                    _debounceTimer =
                                        Timer(const Duration(milliseconds: 500),
                                            () async {
                                      Map<String, dynamic> body = {
                                        "post_id": widget.singlePost!.id,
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
                                                  .contains(
                                                      widget.singlePost!.id!) ??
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
                                      Text("${widget.singlePost!.totalLikes}")
                                    ],
                                  ),
                                );
                              }),
                              SizedBox(
                                width: 14.w,
                              ),
                              GestureDetector(
                                onTap: () async {
                                  controller
                                      .getPostComments(widget.singlePost!.id!);
                                  controller
                                      .myLikedComments(widget.singlePost!.id!);
                                  buildCommentSection(
                                      context, widget.singlePost!.id!);
                                },
                                child: Row(
                                  children: [
                                    SvgPicture.asset(
                                        "assets/images/Chat_icon.svg"),
                                    SizedBox(
                                      width: 5.w,
                                    ),
                                    Text("${widget.singlePost!.totalComments}")
                                  ],
                                ),
                              ),
                              SizedBox(
                                width: 14.w,
                              ),
                              GestureDetector(
                                  onTap: () {
                                    Get.to(() =>
                                        SendToScreen(post: widget.singlePost));
                                  },
                                  child: SvgPicture.asset(
                                      "assets/images/sendIcon.svg")),
                              SizedBox(
                                width: 14.w,
                              ),
                              GestureDetector(
                                onTap: () {
                                  showAdaptiveDialog(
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
                                                        "post_id": widget
                                                            .singlePost?.id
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
                                                                    'message']);
                                                      } else {
                                                        Get.back();
                                                        CustomSnackbars
                                                            .showInfoSnackbar(
                                                                response.data[
                                                                    'message']);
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
                            ],
                          ).paddingSymmetric(horizontal: 15.w)
                        : const Offstage(),
                    SizedBox(
                      height: 5.h,
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        maxLines: 2,
                        widget.singlePost?.description ?? "",
                        textAlign: TextAlign.start,
                        style: TextStyle(
                            overflow: TextOverflow.ellipsis,
                            color: CustomColors.blackColor,
                            fontSize: 11.sp),
                      ).paddingOnly(left: 15.w, bottom: 30.h),
                    ),
                  ],
                );
              }
              final postIndex = index - 1;

              if (postIndex < (controller.userPosts?.posts?.length ?? 0)) {
                final post = controller.userPosts?.posts?[postIndex];
                final videoController = videoControllers[postIndex];
                return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          GestureDetector(
                              onTap: () {
                                Get.to(() => OtherProfileScreen(
                                      id: post!.userId!,
                                    ));
                              },
                              child: (post?.user?.profilePicture?.isNotEmpty ??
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
                                                textColor:
                                                    CustomColors.blackColor)),
                                    SizedBox(
                                      width: 10.w,
                                    ),
                                    post!.user!.isStylist!
                                        ? SvgPicture.asset(ImagesPath.stylist)
                                        : const Offstage()
                                  ],
                                ),
                                post.user?.city != null
                                    ? Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.location_on, size: 16.sp),
                                          Text(
                                              post.user!.city?.cityNameEn ?? "",
                                              style: CustomTextStyle
                                                  .robotoRegularTextStyle(
                                                      fontSize: 10,
                                                      textColor: CustomColors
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
                            color: Colors.black,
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
                                          (controller.savedPosts?.savedPostIds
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
                                            (controller.savedPosts?.savedPostIds
                                                        ?.contains(post.id) ??
                                                    false)
                                                ? "Saved"
                                                : "Save",
                                            style: CustomTextStyle
                                                    .robotoRegularTextStyle(
                                                        fontSize: 16,
                                                        textColor: CustomColors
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
                                            backgroundColor: Colors.black,
                                            title: Text(
                                              "Report this post?",
                                              style: CustomTextStyle
                                                  .robotoMediumTextStyle(
                                                      fontSize: 14),
                                            ),
                                            content: TextFormField(
                                                controller:
                                                    controller.reasonController,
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
                                                  enabledBorder:
                                                      OutlineInputBorder(
                                                          borderSide:
                                                              const BorderSide(
                                                                  color: Colors
                                                                      .black,
                                                                  width: 0.5),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      10.sp)),
                                                  focusedBorder:
                                                      OutlineInputBorder(
                                                          borderSide:
                                                              const BorderSide(
                                                                  color: Colors
                                                                      .black),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      10.sp)),
                                                  errorBorder:
                                                      OutlineInputBorder(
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
                                                              color:
                                                                  Colors.black),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              10.sp)),
                                                )),
                                            actions: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceEvenly,
                                                children: [
                                                  TextButton(
                                                      style:
                                                          TextButton.styleFrom(
                                                        foregroundColor:
                                                            Colors.red,
                                                      ),
                                                      onPressed: () {
                                                        Get.back();
                                                      },
                                                      child:
                                                          const Text("Cancel")),
                                                  GetBuilder<HomeController>(
                                                      builder: (controller) {
                                                    return TextButton(
                                                        style: TextButton
                                                            .styleFrom(
                                                          foregroundColor:
                                                              Colors.green,
                                                        ),
                                                        onPressed: () async {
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
                                                        textColor: CustomColors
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
                          ? Flexible(
                              child: Image.network(
                                fit: BoxFit.cover,
                                width: MediaQuery.of(context).size.width,
                                post.postItems![0]!.url!,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    color: Colors.grey.withOpacity(0.8),
                                    child:
                                        const Center(child: Text("No Image")),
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
                              ),
                            )
                          : GetBuilder<HomeController>(builder: (controller) {
                              return Stack(
                                alignment: Alignment.center,
                                children: [
                                  (videoController?.value.isPlaying ?? false)
                                      ? SizedBox(
                                          height: MediaQuery.of(context)
                                                  .size
                                                  .height /
                                              1.5,
                                          child: VideoPlayer(videoController!))
                                      : Image.network(
                                          post.postItems?[0]?.videoMetadata
                                                  ?.thumbnailUrl ??
                                              "",
                                          height: MediaQuery.of(context)
                                                  .size
                                                  .height /
                                              1.5,
                                          width:
                                              MediaQuery.of(context).size.width,
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                            return const Center(
                                              child: Text("No Image"),
                                            );
                                          },
                                        ),
                                  IconButton(
                                    icon: Icon(
                                      (videoControllers[0]?.value.isPlaying ??
                                              false)
                                          ? Icons.pause
                                          : Icons.play_arrow,
                                    ),
                                    onPressed: () {
                                      if (videoControllers[0]!
                                          .value
                                          .isPlaying) {
                                        videoControllers[0]?.pause();
                                      } else {
                                        videoControllers[0]?.play();
                                      }
                                      controller.update();
                                    },
                                  ),
                                ],
                              );
                            }),
                      SizedBox(
                        height: 15.h,
                      ),
                      Row(
                        children: [
                          IconButton(
                            padding: EdgeInsets.zero,
                            visualDensity: VisualDensity.compact,
                            style: IconButton.styleFrom(
                              padding: EdgeInsets.zero,
                              visualDensity: VisualDensity.compact,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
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
                              controller.debounceTimer = Timer(
                                  const Duration(milliseconds: 500), () async {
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
                                Text(
                                  "${post.totalLikes}",
                                  style: const TextStyle(color: Colors.black),
                                )
                              ],
                            ),
                          ),
                          SizedBox(
                            width: 20.w,
                          ),
                          GestureDetector(
                            onTap: () async {
                              controller.getPostComments(post.id!);
                              controller.myLikedComments(post.id!);
                              buildCommentSection(context, post.id!);
                            },
                            child: Row(
                              children: [
                                SvgPicture.asset(
                                  "assets/images/Chat_icon.svg",
                                ),
                                SizedBox(
                                  width: 5.w,
                                ),
                                Text(
                                  "${post.totalComments}",
                                  style: const TextStyle(color: Colors.black),
                                )
                              ],
                            ),
                          ),
                          SizedBox(
                            width: 20.w,
                          ),
                          GestureDetector(
                              onTap: () {
                                Get.to(() => SendToScreen(
                                      post: post,
                                    ));
                              },
                              child: SvgPicture.asset(
                                "assets/images/sendIcon.svg",
                                color: Colors.black,
                              )),
                          SizedBox(
                            width: 20.w,
                          ),
                          GestureDetector(
                            onTap: () {
                              showDialog(
                                context: context,
                                builder: (context) {
                                  return AlertDialog(
                                    backgroundColor: Colors.black,
                                    title: Text(
                                      "Want to add this post as your story ?",
                                      style:
                                          CustomTextStyle.robotoMediumTextStyle(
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
                                                try {
                                                  Map<String, dynamic> body = {
                                                    "user_id": getUserId(),
                                                    "post_id": post.id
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
                                                      .showInfoSnackbar("$e");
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
                              "assets/images/store_icon.svg",
                            ),
                          ),
                        ],
                      ).paddingSymmetric(horizontal: 15.w),
                      // SizedBox(
                      //   height: 5.h,
                      // ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: SizedBox(
                          width: 290.w,
                          child: Text(
                            maxLines: 3,
                            post.description ?? "",
                            textAlign: TextAlign.start,
                            style: TextStyle(
                                color: CustomColors.descColor, fontSize: 14.sp),
                          ),
                        ),
                      ).paddingOnly(left: 15.w, bottom: 30.h),
                      (post.userMentions != null &&
                              post.userMentions!.isNotEmpty)
                          ? Container(
                              width: MediaQuery.of(context).size.width,
                              padding: EdgeInsets.symmetric(horizontal: 15.w),
                              child: Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: List.generate(
                                    post.userMentions!.length,
                                    (int i) => GestureDetector(
                                          onTap: () {
                                            Get.to(() => OtherProfileScreen(
                                                id: post.userMentions![i]!.user!
                                                    .id!));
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
                          : const Offstage(),
                    ]);
              } else {
                return Center(child: loader(color: Colors.black));
              }
            },
          );
        },
      ),
    );
  }

  Widget videoWidget(UserPostsModalPostsPostItems? post) {
    try {
      return GetBuilder<HomeController>(
        builder: (controller) {
          return Stack(
            alignment: Alignment.center,
            children: [
              (videoControllers[0]?.value.isPlaying ?? false)
                  ? SizedBox(
                      height: MediaQuery.of(context).size.height / 1.6,
                      child: VideoPlayer(videoControllers[0]!))
                  : Image.network(
                      post?.videoMetadata?.thumbnailUrl ?? "",
                      height: MediaQuery.of(context).size.height / 1.6,
                      width: MediaQuery.of(context).size.width,
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Text("No Image"),
                        );
                      },
                    ),
              IconButton(
                icon: Icon(
                  (videoControllers[0]?.value.isPlaying ?? false)
                      ? Icons.pause
                      : Icons.play_arrow,
                ),
                onPressed: () {
                  if (videoControllers[0]!.value.isPlaying) {
                    videoControllers[0]?.pause();
                  } else {
                    videoControllers[0]?.play();
                  }
                  controller.update();
                },
              ),
            ],
          );
        },
      );
    } catch (e) {
      return const Offstage();
    }
  }
}
