import 'dart:async';
import 'dart:developer';
import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/models/stories_model.dart';
import 'package:defalcor/modules/chat/screen/chat_page.dart';
import 'package:defalcor/modules/home/controller/home_controller.dart';
import 'package:defalcor/modules/home/screen/user_story_per_item_view.dart';
import 'package:defalcor/services/services.dart';
import 'package:defalcor/utils/custom_colors.dart';
import 'package:defalcor/utils/custom_snackbar.dart';
import 'package:defalcor/utils/images_path.dart';
import 'package:defalcor/utils/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

class MyFollowingStoriesDetailView extends StatefulWidget {
  final List<StoriesModalStoriesPostPostItems?>? postItems;
  final StoriesModalStories? singleStory;
  const MyFollowingStoriesDetailView(
      {super.key, required this.postItems, required this.singleStory});

  @override
  _MyFollowingStoriesDetailViewState createState() =>
      _MyFollowingStoriesDetailViewState();
}

class _MyFollowingStoriesDetailViewState
    extends State<MyFollowingStoriesDetailView>
    with SingleTickerProviderStateMixin {
  late PageController _pageController;
  late AnimationController _animationController;
  int _currentPage = 0;
  VideoPlayerController? videoController;
  void _goToNextPage() {
    if (_currentPage < (widget.postItems?.length ?? 0) - 1) {
      _currentPage++;
      _pageController.animateToPage(_currentPage,
          duration: const Duration(milliseconds: 500), curve: Curves.easeIn);
      _animationController.reset();
      _animationController.forward();
    } else {
      // Optionally: close or loop
      Navigator.pop(context); // or reset to page 0
    }
  }

  @override
  void initState() {
    super.initState();

    _pageController = PageController();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    );

    _animationController.forward();

    _animationController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _goToNextPage();
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _animationController.dispose();
    if (videoController != null) {
      videoController!.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.postItems == null || widget.postItems!.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Stories')),
        body: const Center(child: Text("No items to display.")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          'Stories',
        ),
        actions: [
          IconButton(
              onPressed: () {
                Get.to(() => ChatPage(
                      isSaleChat: false,
                      receiverId: widget.singleStory!.user!.id!,
                      postId: null,
                      receiverName: widget.singleStory!.user?.username,
                      profilePicture: widget.singleStory!.user?.profilePicture,
                      postUserId: null,
                      isStylist: widget.singleStory!.user!.isStylist!,
                    ));
              },
              icon: SvgPicture.asset(
                ImagesPath.chatIC,
                height: 30,
                width: 30,
              ))
        ],
      ),
      body: GetBuilder<HomeController>(builder: (controller) {
        return Column(
          children: [
            AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return LinearProgressIndicator(
                  value: _animationController.value,
                  backgroundColor: Colors.grey[300],
                  valueColor: AlwaysStoppedAnimation<Color>(
                      Colors.grey.withOpacity(0.7)),
                );
              },
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                    _animationController.reset();
                    _animationController.forward();
                  });
                },
                itemCount: widget.postItems?.length ?? 0,
                itemBuilder: (context, index) {
                  StoriesModalStoriesPostPostItems? post =
                      widget.postItems?[index];

                  if (post?.type == 'image') {
                    // Display image if the type is "image"
                    return Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                                style: TextButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    visualDensity: VisualDensity.compact,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    foregroundColor: Colors.black),
                                onPressed: () {
                                  Get.to(() => UserStoryPerItemView(
                                        postItems: widget.postItems,
                                        singleStory: widget.singleStory,
                                      ));
                                },
                                child: const Text("View Post")),
                            SizedBox(
                              width: 5.w,
                            ),
                            GetBuilder<HomeController>(builder: (controller) {
                              return IconButton(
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
                                      .likedStories!.likedStoryIds!
                                      .contains(widget.singleStory!.id);

                                  if (isAlreadyLiked) {
                                    // Prevent decreasing the likes below 0
                                    if (widget.singleStory!.post!.totalLikes !=
                                            null &&
                                        widget.singleStory!.post!.totalLikes! >
                                            0) {
                                      widget.singleStory!.post!.totalLikes =
                                          widget.singleStory!.post!
                                                  .totalLikes! -
                                              1;
                                    }
                                    controller.likedStories?.likedStoryIds
                                        ?.remove(widget.singleStory!.id);
                                  } else {
                                    // Prevent incrementing beyond the current value
                                    widget
                                        .singleStory!.post!.totalLikes = widget
                                            .singleStory!.post!.totalLikes! +
                                        1; // To avoid null errors and start from 1 if null
                                    controller.likedStories?.likedStoryIds
                                        ?.add(widget.singleStory!.id);
                                  }

                                  controller.update();

                                  controller.debounceTimer?.cancel();

                                  // Set a new timer to wait for the user to stop pressing
                                  controller.debounceTimer =
                                      Timer(const Duration(milliseconds: 500),
                                          () async {
                                    Map<String, dynamic> body = {
                                      "story_id": widget.singleStory!.id,
                                      "liked_by": getUserId()
                                    };
                                    if (isAlreadyLiked) {
                                      try {
                                        await Services.unLikeStory(body);

                                        controller.myLikedPosts();
                                      } catch (e) {
                                        log("$e");
                                      }
                                    } else {
                                      try {
                                        await Services.likeStory(body);

                                        controller.myLikedPosts();
                                      } catch (e) {
                                        log("$e");
                                      }
                                    }
                                  });
                                },
                                icon: (controller.likedStories?.likedStoryIds!
                                            .contains(widget.singleStory!.id) ??
                                        false)
                                    ? const Icon(
                                        Icons.favorite,
                                        color: Colors.red,
                                      )
                                    : const Icon(
                                        Icons.favorite_outline,
                                      ),
                              );
                            }).paddingOnly(right: 20.w),
                          ],
                        ),
                        Image.network(
                          post!.url!,
                          fit: BoxFit.cover,
                          height: MediaQuery.of(context).size.height / 1.5,
                          width: MediaQuery.of(context).size.width,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              height: MediaQuery.of(context).size.height / 1.5,
                              color: Colors.grey.withOpacity(0.8),
                              child: const Center(child: Text("No Image")),
                            );
                          },
                        ),
                      ],
                    );
                  } else if (post?.type == 'video') {
                    videoController =
                        VideoPlayerController.networkUrl(Uri.parse(post!.url!));

                    return Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                                style: TextButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    visualDensity: VisualDensity.compact,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    foregroundColor: Colors.black),
                                onPressed: () {
                                  Get.to(() => UserStoryPerItemView(
                                        postItems: widget.postItems!,
                                        singleStory: widget.singleStory,
                                      ));
                                },
                                child: const Text("View Post")),
                            SizedBox(
                              width: 5.w,
                            ),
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
                                    .likedStories!.likedStoryIds!
                                    .contains(widget.singleStory!.id);

                                if (isAlreadyLiked) {
                                  // Prevent decreasing the likes below 0
                                  if (widget.singleStory!.post!.totalLikes !=
                                          null &&
                                      widget.singleStory!.post!.totalLikes! >
                                          0) {
                                    widget.singleStory!.post!.totalLikes =
                                        widget.singleStory!.post!.totalLikes! -
                                            1;
                                  }
                                  controller.likedStories?.likedStoryIds
                                      ?.remove(widget.singleStory!.id);
                                } else {
                                  // Prevent incrementing beyond the current value
                                  widget.singleStory!.post!.totalLikes = widget
                                          .singleStory!.post!.totalLikes! +
                                      1; // To avoid null errors and start from 1 if null
                                  controller.likedStories?.likedStoryIds
                                      ?.add(widget.singleStory!.id);
                                }

                                controller.update();

                                controller.debounceTimer?.cancel();

                                // Set a new timer to wait for the user to stop pressing
                                controller.debounceTimer =
                                    Timer(const Duration(milliseconds: 500),
                                        () async {
                                  Map<String, dynamic> body = {
                                    "story_id": widget.singleStory!.id,
                                    "liked_by": getUserId()
                                  };
                                  if (isAlreadyLiked) {
                                    try {
                                      await Services.unLikeStory(body);

                                      controller.myLikedPosts();
                                    } catch (e) {
                                      log("$e");
                                    }
                                  } else {
                                    try {
                                      await Services.likeStory(body);

                                      controller.myLikedPosts();
                                    } catch (e) {
                                      log("$e");
                                    }
                                  }
                                });
                              },
                              icon: (controller.likedStories?.likedStoryIds!
                                          .contains(widget.singleStory!.id) ??
                                      false)
                                  ? const Icon(
                                      Icons.favorite,
                                      color: Colors.red,
                                    )
                                  : const Icon(
                                      Icons.favorite_outline,
                                    ),
                            ),
                            PopupMenuButton(
                              color: Colors.white,
                              icon: const Icon(
                                Icons.more_vert,
                                color: Colors.black,
                              ),
                              itemBuilder: (context) {
                                return [
                                  PopupMenuItem(
                                      onTap: () async {
                                        final response =
                                            await Services.deleteStory(
                                                widget.singleStory!.id!);

                                        if (response.statusCode == 201 ||
                                            response.statusCode == 200) {
                                          Get.back();
                                          CustomSnackbars.showSuccessSnackbar(
                                              response.data["message"]);
                                        } else {
                                          Get.back();

                                          CustomSnackbars.showSuccessSnackbar(
                                              response.data["message"]);
                                        }
                                      },
                                      value: '',
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.delete,
                                            color: Colors.red,
                                          ),
                                          SizedBox(
                                            width: 5.w,
                                          ),
                                          Text("Delete",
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
                            )
                          ],
                        ),
                        FutureBuilder(
                          future: videoController?.initialize(),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.done) {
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
                                            if (videoController!
                                                .value.isPlaying) {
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
                                child: const Center(
                                    child: CircularProgressIndicator()),
                              );
                            }
                          },
                        ),
                      ],
                    );
                  }
                  return null;
                },
              ),
            ),
          ],
        );
      }),
    );
  }
}
