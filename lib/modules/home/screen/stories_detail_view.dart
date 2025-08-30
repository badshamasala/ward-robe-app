import 'dart:async';
import 'dart:developer';

import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/models/stories_model.dart';
import 'package:defalcor/modules/home/controller/home_controller.dart';
import 'package:defalcor/modules/home/screen/user_story_per_item_view.dart';
import 'package:defalcor/services/services.dart';
import 'package:defalcor/utils/custom_colors.dart';
import 'package:defalcor/utils/custom_snackbar.dart';
import 'package:defalcor/utils/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

class StoriesDetailView extends StatefulWidget {
  // final List<StoriesModalStories?>? stories;

  const StoriesDetailView({
    super.key,
    /* required this.stories */
  });

  @override
  _StoriesDetailViewState createState() => _StoriesDetailViewState();
}

class _StoriesDetailViewState extends State<StoriesDetailView>
    with SingleTickerProviderStateMixin {
  final controller = Get.find<HomeController>();

  late PageController _pageController;
  late AnimationController _animationController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    controller.myLikedStories();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.getUserStories();
    });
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

  void _goToNextPage() {
    if (_currentPage < (controller.userStories?.stories?.length ?? 0) - 1) {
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

  VideoPlayerController? videoController;
  @override
  void dispose() {
    _pageController.dispose();
    _animationController.dispose();
    if (videoController != null) {
      videoController?.dispose();
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          AppBar(backgroundColor: Colors.white, title: const Text('Stories')),
      body: GetBuilder<HomeController>(builder: (controller) {
        if (controller.isUserStoriesLoading) {
          return Center(child: loader(color: Colors.black));
        }
        if (controller.userStories == null ||
            controller.userStories!.stories!.isEmpty) {
          return const Center(child: Text("No items to display."));
        }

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
                  itemCount: controller.userStories?.stories?.length ?? 0,
                  itemBuilder: (context, index) {
                    StoriesModalStories? story =
                        controller.userStories?.stories?[index];
                    if (story?.post?.postItems?[0]?.type == "image") {
                      if (story?.post?.postItems?[0]?.url != null &&
                          story!.post!.postItems![0]!.url!.isNotEmpty &&
                          story.post?.postItems?[0]?.type == "image") {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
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
                                            postItems: story.post!.postItems!,
                                            singleStory: story,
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
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  onPressed: () async {
                                    bool isAlreadyLiked = controller
                                        .likedStories!.likedStoryIds!
                                        .contains(story.id);

                                    if (isAlreadyLiked) {
                                      // Prevent decreasing the likes below 0
                                      if (story.post!.totalLikes != null &&
                                          story.post!.totalLikes! > 0) {
                                        story.post!.totalLikes =
                                            story.post!.totalLikes! - 1;
                                      }
                                      controller.likedStories?.likedStoryIds
                                          ?.remove(story.id);
                                    } else {
                                      // Prevent incrementing beyond the current value
                                      story.post!.totalLikes = story
                                              .post!.totalLikes! +
                                          1; // To avoid null errors and start from 1 if null
                                      controller.likedStories?.likedStoryIds
                                          ?.add(story.id);
                                    }

                                    controller.update();

                                    controller.debounceTimer?.cancel();

                                    // Set a new timer to wait for the user to stop pressing
                                    controller.debounceTimer =
                                        Timer(const Duration(milliseconds: 500),
                                            () async {
                                      Map<String, dynamic> body = {
                                        "story_id": story.id,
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
                                              .contains(story.id) ??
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
                                                    story.id!);

                                            if (response.statusCode == 201 ||
                                                response.statusCode == 200) {
                                              Get.back();
                                              CustomSnackbars
                                                  .showSuccessSnackbar(
                                                      response.data["message"]);
                                            } else {
                                              Get.back();

                                              CustomSnackbars
                                                  .showSuccessSnackbar(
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
                            Image.network(
                              story.post!.postItems![0]!.url!,
                              fit: BoxFit.cover,
                              height: MediaQuery.of(context).size.height / 1.5,
                              width: MediaQuery.of(context).size.width,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  height: 300.h,
                                  color: Colors.grey.withOpacity(0.5),
                                  child: const Center(child: Text("No Image")),
                                );
                              },
                            ),
                          ],
                        );
                      } else {
                        Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                story!.post!.postItems!.length.isGreaterThan(1)
                                    ? const Icon(Icons.copy)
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
                                          onTap: () async {
                                            final response =
                                                await Services.deleteStory(
                                                    story.id!);

                                            if (response.statusCode == 201 ||
                                                response.statusCode == 200) {
                                              Get.back();
                                              CustomSnackbars
                                                  .showSuccessSnackbar(
                                                      response.data["message"]);
                                            } else {
                                              Get.back();

                                              CustomSnackbars
                                                  .showSuccessSnackbar(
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
                            Container(
                              height: 300.h,
                              color: Colors.grey.withOpacity(0.5),
                              child: const Center(child: Text("No Image")),
                            ),
                          ],
                        );
                      }
                    } else {
                      videoController = VideoPlayerController.networkUrl(
                          Uri.parse(story!.post!.postItems![0]!.url!));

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
                                          postItems: story.post!.postItems!,
                                          singleStory: story,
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
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                onPressed: () async {
                                  bool isAlreadyLiked = controller
                                      .likedStories!.likedStoryIds!
                                      .contains(story.id);

                                  if (isAlreadyLiked) {
                                    // Prevent decreasing the likes below 0
                                    if (story.post!.totalLikes != null &&
                                        story.post!.totalLikes! > 0) {
                                      story.post!.totalLikes =
                                          story.post!.totalLikes! - 1;
                                    }
                                    controller.likedStories?.likedStoryIds
                                        ?.remove(story.id);
                                  } else {
                                    // Prevent incrementing beyond the current value
                                    story.post!.totalLikes = story
                                            .post!.totalLikes! +
                                        1; // To avoid null errors and start from 1 if null
                                    controller.likedStories?.likedStoryIds
                                        ?.add(story.id);
                                  }

                                  controller.update();

                                  controller.debounceTimer?.cancel();

                                  // Set a new timer to wait for the user to stop pressing
                                  controller.debounceTimer =
                                      Timer(const Duration(milliseconds: 500),
                                          () async {
                                    Map<String, dynamic> body = {
                                      "story_id": story.id,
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
                                            .contains(story.id) ??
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
                                                  story.id!);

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
                                          aspectRatio: videoController!
                                              .value.aspectRatio,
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
                  }),
            ),
          ],
        );
      }),
    );
  }
}
