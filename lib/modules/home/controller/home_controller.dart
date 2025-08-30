// ignore_for_file: use_build_context_synchronously

import 'dart:async';
//
import 'dart:developer';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/models/comment_model.dart';
import 'package:defalcor/models/company_details.dart';
import 'package:defalcor/models/my_liked_comment_model.dart';
import 'package:defalcor/models/my_liked_post_modal.dart';
import 'package:defalcor/models/my_liked_stories.dart';
import 'package:defalcor/models/my_saved_post_ids_model.dart';
import 'package:defalcor/models/notification_model.dart';
import 'package:defalcor/models/saved_post_model.dart';
import 'package:defalcor/models/stories_model.dart';
import 'package:defalcor/models/user_post_model.dart';
import 'package:defalcor/modules/chat/screen/chat_page.dart';
import 'package:defalcor/modules/profile/controller/profile_controller.dart';
import 'package:defalcor/services/api_endpoint.dart';
import 'package:defalcor/services/services.dart';
import 'package:defalcor/utils/custom_snackbar.dart';
import 'package:defalcor/utils/text_style.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

class HomeController extends GetxController {
  TextEditingController commentController = TextEditingController();
  bool isUserPostsLoading = false;
  bool isUserStoriesLoading = false;
  bool isPostCommentLoading = false;
  UserPostsModal? userPosts;
  StoriesModal? userStories;
  StoriesModal? myFollowingStories;
  CommentModal? commentOfPost;
  List<List<UserPostsModalPostsPostItems?>?> listOfVideoPosts = [];
  List<List<VideoPlayerController?>?> listOfVideoController = [];
  List<int> activeIndices = []; // Store active indices
  MyLikedPostModal? likedPosts;
  MyLikedStories? likedStories;
  MyLikedCommentModal? likedComments;
  MySavedPostId? savedPosts;
  bool itemSaleGoToChatPageLoading = false;
  Timer? debounceTimer;
  NotificationModel? notification;
  bool isNotificationLoading = false;
  bool isEdit = false;
  int? commentId;
  TextEditingController reasonController = TextEditingController();
  bool isUserSavedPostsLoading = false;
  List<List<SavedPostSavedPostsPostPostItems?>?> saveListOfVideoPosts = [];
  List<List<VideoPlayerController?>?> saveListOfVideoController = [];
  List<int> saveActiveIndices = [];
  SavedPost? savedPost;
  bool isReportingAPostLoading = false;
  bool isReportingAUserLoading = false;
  bool isBlockinggAUserLoading = false;
  bool isArchivePostLoading = false;
  ScrollController scrollController = ScrollController();
  int currentPage = 1;
  int totalPages = 1;
  bool isFetchingMore = false;
  List<int> mentionsIds = [];
  List<VideoPlayerController?> videoControllers = [];

  @override
  void onClose() {
    for (var controller in videoControllers) {
      controller?.dispose();
    }
    super.onClose();
  }

  @override
  void onInit() async {
    super.onInit();
    getUserFeedData();
    myLikedPosts();
    mySavedPosts();
    getUserStories();
    getMyFollowingStories();

    await connectSocket();

    socket?.onConnect((_) {
      log('✅ Socket connected: ${socket?.id}');
    });

    socket!.onConnectError((error) {
      log('❌ Connection error: $error');
    });

    socket?.onError((error) {
      log('❌ Socket error: $error');
    });

    socket?.onDisconnect((_) {
      log('🔌 Socket disconnected');
    });

    socket?.emit("register-socket", {'user_id': getUserId()});
    socket?.on('new-chat-msg', (data) {
      socket!.emit("message-received", {
        "sender_id": data["sender_id"],
        "message_id": data["id"],
        "user_chat_id": data["user_chat_id"]
      });
    });
    scrollController.addListener(() {
      if (scrollController.position.maxScrollExtent ==
              scrollController.offset &&
          !isFetchingMore &&
          currentPage < totalPages) {
        fetchMorePosts();
      }
    });
  }

  getUserFeedData() async {
    videoControllers.clear();

    await getUserFeed();
    final posts = userPosts?.posts ?? [];
    try {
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
    } catch (e) {
      log("$e");
    }
  }

  @override
  void dispose() {
    // Dispose of video controllers to free up resources
    for (var i = 0; i < listOfVideoController.length; i++) {
      for (var j = 0; j < listOfVideoController[i]!.length; j++) {
        listOfVideoController[i]![j]!.dispose();
      }
    }
    super.dispose();
  }

  Future<void> connectSocket() async {
    String socketURL = ApiEndpoints.socketURL;
    socket = io.io(socketURL, {
      "transports": ["websocket"],
      "autoConnect": false
    });
    try {
      socket?.connect();
    } catch (e) {
      log('Unexpected socket error: $e');
    }
  }

  void getUserStories() async {
    try {
      isUserStoriesLoading = true;
      update();
      final response = await Services.getUserStories(getUserId());

      if (response.statusCode == 200 || response.statusCode == 201) {
        // // final response.data = jsonDecode(response.body);

        userStories = StoriesModal.fromJson(response.data);
        isUserStoriesLoading = false;
        update();
      } else {
        isUserStoriesLoading = false;
        update();
      }
    } catch (e) {
      isUserStoriesLoading = false;
      update();
    }
  }

  void getMyFollowingStories() async {
    try {
      isUserStoriesLoading = true;
      update();
      final response = await Services.getMyFollowingStories(getUserId());

      if (response.statusCode == 200 || response.statusCode == 201) {
        // final response.data = jsonDecode(response.body);

        myFollowingStories = StoriesModal.fromJson(response.data);
        isUserStoriesLoading = false;
        update();
      } else {
        isUserStoriesLoading = false;
        update();
      }
    } catch (e) {
      isUserStoriesLoading = false;
      update();
    }
  }

  void getPostComments(int postId) async {
    try {
      isPostCommentLoading = true;
      update();
      final response = await Services.getPostComment(postId);

      if (response.statusCode == 200 || response.statusCode == 201) {
        // final response.data = jsonDecode(response.body);

        commentOfPost = CommentModal.fromJson(response.data);
        isPostCommentLoading = false;
        update();
      } else {
        isPostCommentLoading = false;
        update();
      }
    } catch (e) {
      isPostCommentLoading = false;
      update();
    }
  }

  String? getFirstImageUrlOrNull(
      List<StoriesModalStoriesPostPostItems?>? postItems) {
    try {
      // Use firstWhere to find the first postItem with type "image"
      StoriesModalStoriesPostPostItems? imageItem = postItems?.firstWhereOrNull(
          (item) =>
              item?.type == 'image' // if no "image" type, return an empty map
          );
      return imageItem?.url;
    } catch (e) {
      // If there's an error (like no "image" found), return null
      return null;
    }
  }

  getUserFeed() async {
    try {
      isUserPostsLoading = true;
      update();
      final response = await Services.getUserFeed(getUserId(), currentPage);

      if (response.statusCode == 200) {
        final data = UserPostsModal.fromJson(response.data);
        userPosts = data;
        totalPages = data.totalPages!;
        isUserPostsLoading = false;
        update();
      } else {
        isUserPostsLoading = false;
        update();
      }
    } catch (e) {
      isUserPostsLoading = false;
      update();
    }
  }

  void fetchMorePosts() async {
    if (currentPage >= totalPages) return;

    isFetchingMore = true;
    update();

    currentPage++;
    final response = await Services.getUserFeed(getUserId(), currentPage);
    if (response.statusCode == 200) {
      final data = UserPostsModal.fromJson(response.data);
      final newPosts = data.posts ?? [];
      userPosts?.posts?.addAll(newPosts);
      for (var post in newPosts) {
        if (post?.postItems?[0]?.type == "video") {
          final controller = VideoPlayerController.networkUrl(
            Uri.parse(post?.postItems?[0]?.videoMetadata?.processedUrl ?? ""),
            videoPlayerOptions: VideoPlayerOptions(),
          );

          if (post?.postItems?[0]?.videoMetadata != null) {
            videoControllers.add(controller);
            if (!controller.value.hasError) {
              controller.initialize(); // no need to await here
            }
          } else {
            videoControllers.add(null);
          }

          // optional: await for smoother UX
        } else {
          videoControllers.add(null); // Maintain alignment with posts list
        }
      }
    }

    isFetchingMore = false;
    update();
  }

  void fetchMorePostsForExplore(
      List<VideoPlayerController?> videoControllers) async {
    if (currentPage >= totalPages) return;

    isFetchingMore = true;
    update();

    currentPage++;

    final response = await Services.getUserFeed(getUserId(), currentPage);
    if (response.statusCode == 200) {
      final data = UserPostsModal.fromJson(response.data);
      final newPosts = data.posts ?? [];
      userPosts?.posts?.addAll(newPosts);
      for (var post in newPosts) {
        if (post?.postItems?[0]?.type == "video") {
          final controller = VideoPlayerController.networkUrl(
            Uri.parse(post?.postItems?[0]?.videoMetadata?.processedUrl ?? ""),
            videoPlayerOptions: VideoPlayerOptions(),
          );
          videoControllers.add(controller);
          controller.initialize(); // optional: await for smoother UX
        } else {
          videoControllers.add(null); // Maintain alignment with posts list
        }
      }
    }

    isFetchingMore = false;
    update();
  }

  void myLikedPosts() async {
    try {
      final response = await Services.myLikedPost(getUserId());
      if (response.statusCode == 200 || response.statusCode == 201) {
        // final response.data = jsonDecode(response.body);
        likedPosts = MyLikedPostModal.fromJson(response.data);
      }
      update();
    } catch (e) {
      log("$e");
    }
  }

  void myLikedStories() async {
    try {
      final response = await Services.mylikedStoryIds(getUserId());
      if (response.statusCode == 200) {
        // final response.data = jsonDecode(response.body);
        likedStories = MyLikedStories.fromJson(response.data);
      }
      update();
    } catch (e) {
      log("$e");
    }
  }

  myLikedComments(int postId) async {
    try {
      final response = await Services.myLikedComment(getUserId(), postId);
      if (response.statusCode == 200 || response.statusCode == 201) {
        // final response.data = jsonDecode(response.body);
        likedComments = MyLikedCommentModal.fromJson(response.data);
      }
      update();
    } catch (e) {
      log("$e");
    }
  }

  void mySavedPosts() async {
    try {
      final response = await Services.mySavedPost(getUserId());
      if (response.statusCode == 200 || response.statusCode == 201) {
        // final response.data = jsonDecode(response.body);
        savedPosts = MySavedPostId.fromJson(response.data);
      }
      update();
    } catch (e) {
      log("$e");
    }
  }

  void getAllNotification() async {
    isNotificationLoading = true;
    update();
    try {
      final response = await Services.getAllNotification(getUserId());
      if (response.statusCode == 200 || response.statusCode == 201) {
        // final response.data = jsonDecode(response.body);
        notification = NotificationModel.fromJson(response.data);
        isNotificationLoading = false;
        update();
      }
    } catch (e) {
      isNotificationLoading = false;
      update();
      log("$e");
    }
  }

  void itemSaleGoToChatPage(
      BuildContext context, UserPostsModalPosts? post) async {
    if (itemSaleGoToChatPageLoading) {
      return;
    }

    itemSaleGoToChatPageLoading = true;
    update();
    CompanyDetails? companyDetails;
    final response = await Services.getCompanyDetails();
    if (response.statusCode == 200 || response.statusCode == 201) {
      // final response.data = jsonDecode(res.body);
      companyDetails = CompanyDetails.fromJson(response.data);
    }

    final response1 = await Services.getUserChatMessages(
        true, getUserId(), post!.userId!, post.id);
    if (response1.statusCode == 200) {
      // final response.data = jsonDecode(response.body);
      if (response1.data["chat"] == null) {
        itemSaleGoToChatPageLoading = false;
        showAdaptiveDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              titlePadding: EdgeInsets.zero,
              // insetPadding: EdgeInsets.zero,
              backgroundColor: Colors.white,
              title: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Align(
                    alignment: Alignment.topRight,
                    child: IconButton(
                        onPressed: () {
                          Get.back();
                        },
                        icon: const Icon(Icons.cancel)),
                  ),
                  Text(
                    "Acknowledgment",
                    textAlign: TextAlign.center,
                    style: CustomTextStyle.robotoMediumTextStyle(fontSize: 18),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    "By proceeding further, you agree to pay a nominal commission fee of ${companyDetails?.company?.buyerFees}% of the item sale amount to Defalcor upon successful completion of the item purchase.",
                    textAlign: TextAlign.center,
                    style: CustomTextStyle.robotoLightTextStyle(fontSize: 12),
                  ),
                  SizedBox(
                    height: 10.h,
                  ),
                  ElevatedButton(
                      onPressed: () {
                        Get.back();
                        Get.to(() => ChatPage(
                              isSaleChat: true,
                              receiverId: post.userId!,
                              postId: post.id,
                              receiverName: post.user?.name,
                              profilePicture: post.user?.profilePicture,
                              postUserId: post.userId,
                              isStylist: post.user!.isStylist!,
                            ));
                      },
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white),
                      child: Text(
                        "Prcoeed To Chat",
                        style:
                            CustomTextStyle.robotoMediumTextStyle(fontSize: 15),
                      ))
                ],
              ),
            );
          },
        );
      } else {
        itemSaleGoToChatPageLoading = false;
        Get.to(() => ChatPage(
              isSaleChat: true,
              receiverId: post.userId!,
              postId: post.id,
              receiverName: post.user?.name,
              profilePicture: post.user?.profilePicture,
              postUserId: post.userId,
              isStylist: post.user!.isStylist!,
            ));
      }
    }
  }

  savePost(int postId) async {
    bool isAlreadySaved = savedPosts!.savedPostIds!.contains(postId);

    debounceTimer?.cancel();

    // Set a new timer to wait for the user to stop pressing
    debounceTimer = Timer(const Duration(milliseconds: 500), () async {
      if (isAlreadySaved) {
        try {
          final response = await Services.getUserSavedPosts(getUserId());
          if (response.statusCode == 200 || response.statusCode == 201) {
            // final response.data = jsonDecode(response.body);

            savedPost = SavedPost.fromJson(response.data);
          }

          SavedPostSavedPosts? result =
              savedPost!.savedPosts!.firstWhere((e) => e?.postId == postId);

          await Services.unSavePost(result!.id!);

          mySavedPosts();
        } catch (e) {
          log("$e");
        }
        return;
      } else {
        try {
          Map<String, int> body = {"post_id": postId, "saved_by": getUserId()};

          await Services.savePost(body);

          mySavedPosts();
        } catch (e) {
          log("$e");
        }
        return;
      }
    });
  }

  void saveItemSaleGoToChatPage(
      BuildContext context, SavedPostSavedPosts? post) async {
    if (itemSaleGoToChatPageLoading) {
      return;
    }

    itemSaleGoToChatPageLoading = true;
    update();
    CompanyDetails? companyDetails;
    final response = await Services.getCompanyDetails();
    if (response.statusCode == 200 || response.statusCode == 201) {
      // final response.data = jsonDecode(res.body);
      companyDetails = CompanyDetails.fromJson(response.data);
    }

    final response1 = await Services.getUserChatMessages(
        true, getUserId(), post!.post!.userId!, post.postId);
    if (response1.statusCode == 200) {
      // final response.data = jsonDecode(response.body);
      if (response1.data["chat"] == null) {
        itemSaleGoToChatPageLoading = false;
        showAdaptiveDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              titlePadding: EdgeInsets.zero,
              // insetPadding: EdgeInsets.zero,
              backgroundColor: Colors.white,
              title: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Align(
                    alignment: Alignment.topRight,
                    child: IconButton(
                        onPressed: () {
                          Get.back();
                        },
                        icon: const Icon(Icons.cancel)),
                  ),
                  Text(
                    "Acknowledgment",
                    textAlign: TextAlign.center,
                    style: CustomTextStyle.robotoMediumTextStyle(fontSize: 18),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    "By proceeding further, you agree to pay a nominal commission fee of ${companyDetails?.company?.buyerFees}% of the item sale amount to Defalcor upon successful completion of the item purchase.",
                    textAlign: TextAlign.center,
                    style: CustomTextStyle.robotoLightTextStyle(fontSize: 12),
                  ),
                  SizedBox(
                    height: 10.h,
                  ),
                  ElevatedButton(
                      onPressed: () {
                        Get.back();
                        Get.to(() => ChatPage(
                              isSaleChat: true,
                              receiverId: post.post!.userId!,
                              postId: post.postId,
                              receiverName: "post.user!.username",
                              profilePicture: null,
                              postUserId: post.post!.userId,
                              isStylist: false,
                            ));
                      },
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white),
                      child: Text(
                        "Prcoeed To Chat",
                        style:
                            CustomTextStyle.robotoMediumTextStyle(fontSize: 15),
                      ))
                ],
              ),
            );
          },
        );
      } else {
        itemSaleGoToChatPageLoading = false;
        Get.to(() => ChatPage(
              isSaleChat: true,
              receiverId: post.post!.userId!,
              postId: post.postId,
              receiverName: "post.user!.username",
              profilePicture: null,
              postUserId: post.post!.userId,
              isStylist: false,
            ));
      }
    }
  }

  void getUserSavedPosts() async {
    try {
      isUserSavedPostsLoading = true;
      update();
      final response = await Services.getUserSavedPosts(getUserId());
      if (response.statusCode == 200 || response.statusCode == 201) {
        // final response.data = jsonDecode(response.body);

        savedPost = SavedPost.fromJson(response.data);

        List<List<VideoPlayerController?>?> allVideoControllers = [];

        if (savedPost!.savedPosts!.isNotEmpty) {
          saveListOfVideoPosts.clear(); // Clear any previous data
          saveListOfVideoController.clear();

          // Populate listOfVideoPosts
          for (var i = 0; i < savedPost!.savedPosts!.length; i++) {
            saveListOfVideoPosts.add(savedPost?.savedPosts?[i]!.post!.postItems!
                .where((post) => post!.type == 'video')
                .toList());
          }

          // Initialize controllers
          for (var i = 0; i < saveListOfVideoPosts.length; i++) {
            List<VideoPlayerController?> videoControllersForPost = [];

            for (int j = 0; j < saveListOfVideoPosts[i]!.length; j++) {
              try {
                VideoPlayerController controller =
                    VideoPlayerController.networkUrl(
                        Uri.parse(saveListOfVideoPosts[i]![j]!.url!));

                // Initialize controller and await the result
                controller.value.hasError
                    ? null
                    : await controller.initialize();
                videoControllersForPost.addIf(
                    controller.value.hasError == false, controller);
              } catch (e) {
                log("Error initializing controller for post index $i, video index $j: $e");
              }
            }

            allVideoControllers.add(videoControllersForPost);
          }

          saveListOfVideoController = allVideoControllers;
        }
        isUserSavedPostsLoading = false;
        update();
      } else {
        isUserSavedPostsLoading = false;
        update();
      }
    } catch (e) {
      isUserSavedPostsLoading = false;
      update();
    }
  }

  reportAPost(int postId) async {
    if (isReportingAPostLoading) {
      return;
    }
    try {
      isReportingAPostLoading = true;
      update();

      Map<String, dynamic> body = {
        "post_id": postId,
        "reported_by_id": getUserId(),
        "reason":
            reasonController.text.isEmpty ? null : reasonController.text.trim()
      };
      final response = await Services.reportAPost(body);
      if (response.statusCode == 200) {
        isReportingAPostLoading = false;
        update();
        Get.back();

        getUserFeed();

        CustomSnackbars.showSuccessSnackbar(response.data["message"]);
      } else {
        isReportingAPostLoading = false;
        update();
        Get.back();
        CustomSnackbars.showInfoSnackbar(response.data["message"]);
      }
    } catch (e) {
      isReportingAPostLoading = false;
      update();
    }
  }

  archiveAPost(int postId, bool isArchived) async {
    if (isArchivePostLoading) {
      return;
    }
    try {
      isArchivePostLoading = true;
      update();

      final response = !isArchived
          ? await Services.archiveAPost(postId)
          : await Services.unArchiveAPost(postId);
      Get.back();
      if (response.statusCode == 200) {
        final controller = Get.find<ProfileController>();
        controller.getUserPosts();
        isArchivePostLoading = false;
        update();
        Get.back();

        CustomSnackbars.showSuccessSnackbar(response.data["message"]);
      } else {
        isArchivePostLoading = false;
        update();
        Get.back();
        CustomSnackbars.showInfoSnackbar(response.data["message"]);
      }
    } catch (e) {
      CustomSnackbars.showInfoSnackbar("$e");

      isArchivePostLoading = false;
      update();
    }
  }

  reportAUser(int userId) async {
    if (isReportingAUserLoading) {
      return;
    }
    try {
      isReportingAUserLoading = true;
      update();

      Map<String, dynamic> body = {
        "user_id": userId,
        "reported_by_id": getUserId(),
        "reason":
            reasonController.text.isEmpty ? null : reasonController.text.trim()
      };
      final response = await Services.reportAUser(body);
      if (response.statusCode == 201) {
        isReportingAUserLoading = false;
        update();
        Get.back();

        getUserFeed();

        CustomSnackbars.showSuccessSnackbar(response.data["message"]);
      } else {
        isReportingAUserLoading = false;
        update();
        Get.back();
        CustomSnackbars.showInfoSnackbar(response.data["message"]);
      }
    } catch (e) {
      isReportingAUserLoading = false;
      update();
    }
  }

  blockAUser(int userId) async {
    if (isBlockinggAUserLoading) {
      return;
    }
    try {
      isBlockinggAUserLoading = true;
      update();

      Map<String, dynamic> body = {
        "blocked_user_id": userId,
        "blocked_by_id": getUserId(),
        "remarks":
            reasonController.text.isEmpty ? null : reasonController.text.trim()
      };

      final response = await Services.blockUser(body);
      if (response.statusCode == 201) {
        isBlockinggAUserLoading = false;
        update();
        Get.back();

        getUserFeed();

        CustomSnackbars.showSuccessSnackbar(response.data["message"]);
      } else {
        isBlockinggAUserLoading = false;
        update();
        Get.back();
        CustomSnackbars.showInfoSnackbar(response.data["message"]);
      }
    } catch (e) {
      isBlockinggAUserLoading = false;
      update();
    }
  }

  var notificationCount = 0.obs;

  void increment() {
    notificationCount++;
  }

  void clear() {
    notificationCount.value = 0;
  }

  bool isCreatingCommentLoading = false;
  createComment(int postId) async {
    if (isCreatingCommentLoading) {
      return;
    }
    try {
      isCreatingCommentLoading = true;
      update();
      Map<String, dynamic> body = {"comment": commentController.text.trim()};
      if (!isEdit) {
        body["commented_by"] = getUserId();
        body["post_id"] = postId;
        body["comment_mentions"] = mentionsIds;
      }

      final response = isEdit
          ? await Services.editComment(body, commentId!)
          : await Services.createPostComment(body);
      if (response.statusCode == 201 || response.statusCode == 200) {
        commentController.clear();
        isEdit = false;
        isCreatingCommentLoading = false;
        mentionsIds.clear();
        update();
        getPostComments(postId);
      }
    } catch (e) {
      isCreatingCommentLoading = false;
      update();
      if (e is DioException) {
        Get.back();
        CustomSnackbars.showInfoSnackbar("${e.response?.data["message"]}");
        return;
      }
      CustomSnackbars.showInfoSnackbar("$e");
    }
  }
}
