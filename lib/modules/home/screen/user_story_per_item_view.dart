// ignore_for_file: library_private_types_in_public_api

import 'dart:async';
import 'dart:developer';
import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/models/stories_model.dart';
import 'package:defalcor/modules/home/controller/home_controller.dart';
import 'package:defalcor/modules/home/screen/home_screen.dart';
import 'package:defalcor/services/services.dart';
import 'package:defalcor/utils/custom_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

class UserStoryPerItemView extends StatefulWidget {
  // final List<StoriesModalStories?>? stories;
  final List<StoriesModalStoriesPostPostItems?>? postItems;
  final StoriesModalStories? singleStory;
  const UserStoryPerItemView(
      {super.key, required this.postItems, required this.singleStory});

  @override
  _UserStoryPerItemViewState createState() => _UserStoryPerItemViewState();
}

class _UserStoryPerItemViewState extends State<UserStoryPerItemView>
    with SingleTickerProviderStateMixin {
  final controller = Get.find<HomeController>();
  Timer? _debounceTimer;
  VideoPlayerController? videoController;
  @override
  void initState() {
    super.initState();

    controller.myLikedPosts();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    if (videoController != null) {
      videoController!.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.white, title: const Text('Post')),
      body: PageView.builder(
          itemCount: widget.postItems?.length ?? 0,
          itemBuilder: (context, index) {
            StoriesModalStoriesPostPostItems? story = widget.postItems?[index];
            if (story?.type == "image") {
              if (story?.url != null &&
                  story!.url!.isNotEmpty &&
                  story.type == "image") {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Image.network(
                      story.url!,
                      fit: BoxFit.cover,
                      height: MediaQuery.of(context).size.height / 1.5,
                      width: MediaQuery.of(context).size.width,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey.withOpacity(0.8),
                          child: const Center(child: Text("No Image")),
                        );
                      },
                    ),
                    SizedBox(
                      height: 20.h,
                    ),
                    widget.singleStory != null
                        ? Row(
                            children: [
                              GetBuilder<HomeController>(builder: (controller) {
                                return GestureDetector(
                                  onTap: () async {
                                    bool isAlreadyLiked = controller
                                        .likedPosts!.likedPostIds!
                                        .contains(widget.singleStory!.id);

                                    if (isAlreadyLiked) {
                                      // Prevent decreasing the likes below 0
                                      if (widget.singleStory?.post
                                                  ?.totalLikes !=
                                              null &&
                                          widget.singleStory!.post!
                                                  .totalLikes! >
                                              0) {
                                        widget.singleStory?.post?.totalLikes =
                                            (widget.singleStory!.post!
                                                    .totalLikes! -
                                                1);
                                      }
                                      controller.likedPosts?.likedPostIds
                                          ?.remove(widget.singleStory!.id);
                                    } else {
                                      // Prevent incrementing beyond the current value
                                      widget.singleStory!.post!
                                          .totalLikes = (widget
                                              .singleStory!.post!.totalLikes! +
                                          1); // To avoid null errors and start from 1 if null
                                      controller.likedPosts?.likedPostIds
                                          ?.add(widget.singleStory!.id);
                                    }

                                    controller.update();

                                    _debounceTimer?.cancel();

                                    // Set a new timer to wait for the user to stop pressing
                                    _debounceTimer =
                                        Timer(const Duration(milliseconds: 500),
                                            () async {
                                      Map<String, dynamic> body = {
                                        "post_id": widget.singleStory!.id,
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
                                                  .contains(widget
                                                      .singleStory!.id!) ??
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
                                          "${widget.singleStory!.post?.totalLikes}")
                                    ],
                                  ),
                                );
                              }),
                              SizedBox(
                                width: 14.w,
                              ),
                              GestureDetector(
                                onTap: () {
                                  controller
                                      .getPostComments(widget.singleStory!.id!);
                                  buildCommentSection(
                                      context, widget.singleStory!.id!);
                                },
                                child: Row(
                                  children: [
                                    SvgPicture.asset(
                                        "assets/images/Chat_icon.svg"),
                                    SizedBox(
                                      width: 5.w,
                                    ),
                                    Text(
                                        "${widget.singleStory!.post?.totalComments}")
                                  ],
                                ),
                              ),
                              SizedBox(
                                width: 14.w,
                              ),
                              SvgPicture.asset("assets/images/sendIcon.svg"),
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
                        widget.singleStory?.post?.description ?? "",
                        textAlign: TextAlign.start,
                        style: TextStyle(
                            overflow: TextOverflow.ellipsis,
                            color: CustomColors.descColor,
                            fontSize: 11.sp),
                      ).paddingSymmetric(horizontal: 15.w),
                    ),
                  ],
                );
              } else {
                return const Column(
                  children: [
                    Center(child: Text("No Image")),
                  ],
                );
              }
            } else {
              videoController =
                  VideoPlayerController.networkUrl(Uri.parse(story!.url!));
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  FutureBuilder(
                    future: videoController?.initialize(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.done) {
                        return StatefulBuilder(
                          builder: (context, setState) {
                            return Stack(
                              alignment: Alignment.center,
                              children: [
                                AspectRatio(
                                  aspectRatio:
                                      videoController!.value.aspectRatio,
                                  child: VideoPlayer(videoController!),
                                ),
                                IconButton(
                                  icon: Icon(
                                    videoController!.value.isPlaying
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
                        return SizedBox(
                          height: 300.h,
                          child:
                              const Center(child: CircularProgressIndicator()),
                        );
                      }
                    },
                  ),
                  SizedBox(
                    height: 20.h,
                  ),
                  widget.singleStory != null
                      ? Row(
                          children: [
                            GetBuilder<HomeController>(builder: (controller) {
                              return GestureDetector(
                                onTap: () async {
                                  bool isAlreadyLiked = controller
                                      .likedPosts!.likedPostIds!
                                      .contains(widget.singleStory!.id);

                                  if (isAlreadyLiked) {
                                    // Prevent decreasing the likes below 0
                                    if (widget.singleStory?.post?.totalLikes !=
                                            null &&
                                        widget.singleStory!.post!.totalLikes! >
                                            0) {
                                      widget.singleStory?.post?.totalLikes =
                                          (widget.singleStory!.post!
                                                  .totalLikes! -
                                              1);
                                    }
                                    controller.likedPosts?.likedPostIds
                                        ?.remove(widget.singleStory!.id);
                                  } else {
                                    // Prevent incrementing beyond the current value
                                    widget
                                        .singleStory!.post!.totalLikes = (widget
                                            .singleStory!.post!.totalLikes! +
                                        1); // To avoid null errors and start from 1 if null
                                    controller.likedPosts?.likedPostIds
                                        ?.add(widget.singleStory!.id);
                                  }

                                  controller.update();

                                  _debounceTimer?.cancel();

                                  // Set a new timer to wait for the user to stop pressing
                                  _debounceTimer =
                                      Timer(const Duration(milliseconds: 500),
                                          () async {
                                    Map<String, dynamic> body = {
                                      "post_id": widget.singleStory!.id,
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
                                                    widget.singleStory!.id!) ??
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
                                        "${widget.singleStory!.post?.totalLikes}")
                                  ],
                                ),
                              );
                            }),
                            SizedBox(
                              width: 14.w,
                            ),
                            GestureDetector(
                              onTap: () {
                                controller
                                    .getPostComments(widget.singleStory!.id!);
                                buildCommentSection(
                                    context, widget.singleStory!.id!);
                              },
                              child: Row(
                                children: [
                                  SvgPicture.asset(
                                      "assets/images/Chat_icon.svg"),
                                  SizedBox(
                                    width: 5.w,
                                  ),
                                  Text(
                                      "${widget.singleStory!.post?.totalComments}")
                                ],
                              ),
                            ),
                            SizedBox(
                              width: 14.w,
                            ),
                            SvgPicture.asset("assets/images/sendIcon.svg"),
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
                      widget.singleStory?.post?.description ?? "",
                      textAlign: TextAlign.start,
                      style: TextStyle(
                          overflow: TextOverflow.ellipsis,
                          color: CustomColors.descColor,
                          fontSize: 11.sp),
                    ).paddingSymmetric(horizontal: 15.w),
                  ),
                ],
              );
            }
            return null;
          }),
    );
  }
}
