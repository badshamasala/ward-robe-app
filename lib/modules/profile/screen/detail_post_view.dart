// ignore_for_file: library_private_types_in_public_api

import 'dart:async';
import 'dart:developer';
import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/models/user_post_model.dart';
import 'package:defalcor/modules/home/controller/home_controller.dart';
import 'package:defalcor/modules/home/screen/home_screen.dart';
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

class DetailPostView extends StatefulWidget {
  final List<UserPostsModalPostsPostItems?>? postItems;
  final UserPostsModalPosts? singlePost;
  final bool showTimer;
  const DetailPostView(
      {super.key,
      required this.postItems,
      this.singlePost,
      required this.showTimer});

  @override
  _DetailPostViewState createState() => _DetailPostViewState();
}

class _DetailPostViewState extends State<DetailPostView>
    with SingleTickerProviderStateMixin {
  final controller = Get.find<HomeController>();
  Timer? _debounceTimer;
  PageController? _pageController;
  AnimationController? _animationController;
  int _currentPage = 0;
  VideoPlayerController? videoController;
  @override
  void initState() {
    super.initState();
    if (widget.postItems?[0]?.type == "video") {
      videoController = VideoPlayerController.networkUrl(
          Uri.parse(widget.postItems?[0]!.videoMetadata?.processedUrl ?? ""));
    }

    if (widget.showTimer) {
      _pageController = PageController();
      _animationController = AnimationController(
        vsync: this,
        duration: const Duration(seconds: 10),
      );
      _animationController?.forward();
      _animationController?.addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _goToNextPage();
        }
      });
    }

    controller.myLikedPosts();
  }

  @override
  void dispose() {
    if (widget.showTimer) {
      _pageController?.dispose();
      _animationController?.dispose();
    }
    if (videoController != null) {
      videoController!.dispose();
    }
    super.dispose();
  }

  void _goToNextPage() {
    if (_currentPage < (widget.postItems?.length ?? 0) - 1) {
      _currentPage++;
      _pageController?.animateToPage(_currentPage,
          duration: const Duration(milliseconds: 500), curve: Curves.easeIn);
      _animationController?.reset();
      _animationController?.forward();
    } else {
      // Optionally: close or loop
      Navigator.pop(context); // or reset to page 0
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.postItems == null || widget.postItems!.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Post')),
        body: const Center(child: Text("No items to display.")),
      );
    }

    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.white, title: const Text('Post')),
      body: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          widget.showTimer
              ? AnimatedBuilder(
                  animation: _animationController!,
                  builder: (context, child) {
                    return LinearProgressIndicator(
                      value: _animationController?.value,
                      backgroundColor: Colors.grey[300],
                      valueColor: AlwaysStoppedAnimation<Color>(
                          Colors.grey.withOpacity(0.7)),
                    );
                  },
                )
              : const Offstage(),
          Expanded(
            child: PageView.builder(
              controller: widget.showTimer ? _pageController : null,
              onPageChanged: widget.showTimer
                  ? (index) {
                      setState(() {
                        _currentPage = index;
                        _animationController?.reset();
                        _animationController?.forward();
                      });
                    }
                  : null,
              itemCount: widget.postItems?.length ?? 0,
              scrollDirection: Axis.horizontal,
              itemBuilder: (context, index) {
                UserPostsModalPostsPostItems? post = widget.postItems?[index];

                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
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
                                            "Do you want to ${widget.singlePost!.isArchived! ? "unarchive" : "archive"} this post?",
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
                    post?.type == 'image'
                        ? Image.network(
                            post!.url!,
                            fit: BoxFit.cover,
                            width: MediaQuery.of(context).size.width,
                          )
                        : videoWidget(post),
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
                                  await controller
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
                              SvgPicture.asset("assets/images/sendIcon.svg"),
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
                                                        "post_id": post?.id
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
                      height: 10.h,
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        maxLines: 3,
                        widget.singlePost?.description ?? "",
                        textAlign: TextAlign.start,
                        style: TextStyle(
                            overflow: TextOverflow.ellipsis,
                            color: CustomColors.blackColor,
                            fontSize: 11.sp),
                      ).paddingSymmetric(horizontal: 15.w),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget videoWidget(UserPostsModalPostsPostItems? post) {
    return FutureBuilder(
      future: videoController!.value.isInitialized
          ? null
          : videoController?.initialize(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          return StatefulBuilder(
            builder: (context, setState) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  AspectRatio(
                    aspectRatio: (videoController?.value.aspectRatio ?? 1 / 1),
                    child: (videoController?.value.isPlaying ?? false)
                        ? VideoPlayer(videoController!)
                        : Image.network(
                            post?.videoMetadata?.thumbnailUrl ?? "",
                            errorBuilder: (context, error, stackTrace) {
                              return const Center(
                                child: Text("No Image"),
                              );
                            },
                          ),
                  ),
                  IconButton(
                    icon: Icon(
                      (videoController?.value.isPlaying ?? false)
                          ? Icons.pause
                          : Icons.play_arrow,
                    ),
                    onPressed: () {
                      setState(() {
                        if (videoController!.value.isPlaying) {
                          videoController?.pause();
                        } else {
                          videoController?.play();
                        }
                      });
                    },
                  ),
                ],
              );
            },
          );
        } else {
          return const AspectRatio(
              aspectRatio: 1 / 1,
              child: Center(child: CircularProgressIndicator()));
        }
      },
    );
  }
}
