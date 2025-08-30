// ignore_for_file: deprecated_member_use, use_build_context_synchronously
import 'dart:developer';
import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/constant/custom_appbar.dart';
import 'package:defalcor/models/highlight_model.dart';
import 'package:defalcor/models/user_post_model.dart';
import 'package:defalcor/modules/chat/screen/chat_page.dart';
import 'package:defalcor/modules/home/controller/home_controller.dart';
import 'package:defalcor/modules/profile/screen/detail_post_view.dart';
import 'package:defalcor/modules/profile/screen/edit_profile_screen.dart';
import 'package:defalcor/modules/profile/screen/follower_list_screen.dart';
import 'package:defalcor/modules/profile/screen/following_list_screen.dart';
import 'package:defalcor/modules/profile/screen/highlight_detail_view.dart';
import 'package:defalcor/services/services.dart';
import 'package:defalcor/utils/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import '../../../constant/base_image_network.dart';
import '../../../utils/custom_colors.dart';
import '../../../utils/images_path.dart';
import '../controller/profile_controller.dart';

class OtherProfileScreen extends StatefulWidget {
  final int id;

  const OtherProfileScreen({super.key, required this.id});

  @override
  State<OtherProfileScreen> createState() => OtherProfileScreenState();
}

class OtherProfileScreenState extends State<OtherProfileScreen>
    with SingleTickerProviderStateMixin {
  final controller = Get.find<ProfileController>();
  final homeController = Get.find<HomeController>();
  late TabController _tabController;
  ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      homeController.reasonController.clear();
      controller.checkIsFollowing(widget.id);
      controller.getOtherUserProfileData(widget.id);
      controller.getOtherUserHighlights(widget.id);
      controller.getOtherUserPosts(widget.id);
    });
    scrollController.addListener(() {
      if (scrollController.position.maxScrollExtent ==
              scrollController.offset &&
          !controller.isFetchingMore &&
          controller.currentPage < controller.totalPages) {
        controller.fetchMoreOtherPosts(widget.id);
      }
    });
  }

  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      initialIndex: 0,
      child: GetBuilder<ProfileController>(builder: (controller) {
        if (controller.isOtherUserProfileLoading) {
          return Container(
              color: Colors.white,
              child: Center(child: loader(color: Colors.black)));
        }
        if (controller.otherUserProfile == null ||
            controller.otherUserProfile?.user == null) {
          return Scaffold(
              appBar: CustomAppBar(
                title: 'Blocked User',
                leadingIcon: '',
                isProfilePic: false,
                isBtnShow: false,
                isBackBtnOnPressed: () {
                  Navigator.of(context).pop();
                },
                trailingOnPressed: () {},
                onPressed: () {},
              ),
              body: const Center(child: Text("You have blocked this user.")));
        }
        return Scaffold(
            backgroundColor: Colors.white,
            appBar: AppBar(
              scrolledUnderElevation: 0,
              backgroundColor: Colors.white,
              centerTitle: true,
              leading: IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.arrow_back_ios_new_rounded)),
              title: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    controller.otherUserProfile?.user?.name ?? '',
                    style: CustomTextStyle.robotoSemiBoldTextStyle(
                            fontSize: 18, textColor: CustomColors.blackColor)
                        .copyWith(fontWeight: FontWeight.w600),
                  ),
                  SizedBox(
                    width: 10.w,
                  ),
                  (!controller.otherUserProfile!.user!.isStylist! &&
                          !controller.otherUserProfile!.user!.isCompany!)
                      ? const Offstage()
                      : controller.otherUserProfile!.user!.isStylist!
                          ? SvgPicture.asset(
                              ImagesPath.stylist,
                              height: 20.h,
                              width: 20.w,
                              // fit: BoxFit.contain,
                            )
                          : Image.asset(
                              ImagesPath.company,
                              height: 20.h,
                              width: 20.w,
                            ),
                ],
              ),
              actions: [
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
                            showDialog(
                              context: context,
                              builder: (context) {
                                return AlertDialog(
                                  backgroundColor: Colors.white,
                                  title: Text(
                                    "Report this user?",
                                    style:
                                        CustomTextStyle.robotoMediumTextStyle(
                                            fontSize: 14),
                                  ),
                                  content: TextFormField(
                                      controller:
                                          homeController.reasonController,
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
                                                    CustomColors.black54),
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                                vertical: 10, horizontal: 20),
                                        hintText: "Reason",
                                        enabledBorder: OutlineInputBorder(
                                            borderSide: const BorderSide(
                                                color: Colors.black,
                                                width: 0.5),
                                            borderRadius:
                                                BorderRadius.circular(10.sp)),
                                        focusedBorder: OutlineInputBorder(
                                            borderSide: const BorderSide(
                                                color: Colors.black),
                                            borderRadius:
                                                BorderRadius.circular(10.sp)),
                                        errorBorder: OutlineInputBorder(
                                            borderSide: const BorderSide(
                                                color: Colors.black),
                                            borderRadius:
                                                BorderRadius.circular(10.sp)),
                                        border: OutlineInputBorder(
                                            borderSide: const BorderSide(
                                                color: Colors.black),
                                            borderRadius:
                                                BorderRadius.circular(10.sp)),
                                      )),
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
                                            child: const Text("Cancel")),
                                        GetBuilder<HomeController>(
                                            builder: (controller) {
                                          return TextButton(
                                              style: TextButton.styleFrom(
                                                foregroundColor: Colors.green,
                                              ),
                                              onPressed: () async {
                                                controller
                                                    .reportAUser(widget.id);
                                              },
                                              child: controller
                                                      .isReportingAPostLoading
                                                  ? loader(color: Colors.black)
                                                  : const Text("Report"));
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
                                  style: CustomTextStyle.robotoRegularTextStyle(
                                          fontSize: 16,
                                          textColor: CustomColors.redColor)
                                      .copyWith(fontWeight: FontWeight.w400)),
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
                                    "Block this user?",
                                    style:
                                        CustomTextStyle.robotoMediumTextStyle(
                                            fontSize: 14),
                                  ),
                                  content: TextFormField(
                                      controller:
                                          homeController.reasonController,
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
                                                    CustomColors.black54),
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                                vertical: 10, horizontal: 20),
                                        hintText: "Reason",
                                        enabledBorder: OutlineInputBorder(
                                            borderSide: const BorderSide(
                                                color: Colors.black,
                                                width: 0.5),
                                            borderRadius:
                                                BorderRadius.circular(10.sp)),
                                        focusedBorder: OutlineInputBorder(
                                            borderSide: const BorderSide(
                                                color: Colors.black),
                                            borderRadius:
                                                BorderRadius.circular(10.sp)),
                                        errorBorder: OutlineInputBorder(
                                            borderSide: const BorderSide(
                                                color: Colors.black),
                                            borderRadius:
                                                BorderRadius.circular(10.sp)),
                                        border: OutlineInputBorder(
                                            borderSide: const BorderSide(
                                                color: Colors.black),
                                            borderRadius:
                                                BorderRadius.circular(10.sp)),
                                      )),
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
                                            child: const Text("Cancel")),
                                        GetBuilder<HomeController>(
                                            builder: (controller) {
                                          return TextButton(
                                              style: TextButton.styleFrom(
                                                foregroundColor: Colors.green,
                                              ),
                                              onPressed: () async {
                                                controller
                                                    .blockAUser(widget.id);
                                              },
                                              child: controller
                                                      .isReportingAPostLoading
                                                  ? loader(color: Colors.black)
                                                  : const Text("Block"));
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
                                Icons.block,
                                color: Colors.black,
                              ),
                              SizedBox(
                                width: 5.w,
                              ),
                              Text("Block",
                                  style: CustomTextStyle.robotoRegularTextStyle(
                                          fontSize: 16,
                                          textColor: CustomColors.blackColor)
                                      .copyWith(fontWeight: FontWeight.w400)),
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
            body: ListView(
              controller: scrollController,
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              // physics: const NeverScrollableScrollPhysics(),
              children: <Widget>[
                userProfileDetailsWidget(controller),
                controller.isOtherUserHighlightLoading
                    ? loader()
                    : (controller.otherUserHighlights?.highlights?.isEmpty ??
                            true)
                        ? const Offstage()
                        : SizedBox(
                            height: 100.h,
                            // color: Colors.transparent,
                            child: buildUsersHighLight(controller)),
                TabBar(
                  indicatorSize: TabBarIndicatorSize.label,
                  indicatorColor: Colors.black,
                  dividerColor: Colors.transparent,
                  unselectedLabelColor: CustomColors.storeColor1,
                  labelColor: CustomColors.blackColor,
                  controller: _tabController,
                  onTap: (index) {
                    selectedIndex = index;
                    controller.update();
                  },
                  tabs: <Widget>[
                    Tab(
                        icon: SvgPicture.asset(
                      ImagesPath.profileTab1,
                      height: 30,
                      color: selectedIndex == 0
                          ? Colors.black
                          : CustomColors.storeColor1,
                    )),
                    Tab(
                        icon: SvgPicture.asset(
                      ImagesPath.profileTab2,
                      color: selectedIndex == 1
                          ? Colors.black
                          : CustomColors.storeColor1,
                      height: 30,
                    )),
                    Tab(
                        icon: SvgPicture.asset(
                      ImagesPath.profileTab3,
                      height: 30,
                      color: selectedIndex == 2
                          ? Colors.black
                          : CustomColors.storeColor1,
                    )),
                  ],
                ),
                Center(
                  child: [
                    buildUsersPosts(controller),
                    const Center(child: Text("No Videos")),
                    const Center(child: Text("No Data"))
                  ][_tabController.index],
                )
              ],
            ));
      }),
    );
  }

  userProfileDetailsWidget(ProfileController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Stack(
              clipBehavior: Clip.none,
              alignment: AlignmentDirectional.center,
              children: <Widget>[
                Container(
                    width: 75, // Width of the container
                    height: 75, // Height of the container
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      // Make it a circle
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Colors.red, Colors.indigo], // Gradient colors
                      ),
                    )),
                Container(
                  width: 70.0,
                  height: 70.0,
                  decoration: const BoxDecoration(
                      shape: BoxShape.circle, color: Colors.white),
                  child: ClipOval(
                      child: BaseImageNetwork(
                          link: controller
                                  .otherUserProfile?.user?.profilePicture ??
                              '',
                          errorWidget: const Icon(Icons.person, size: 60))),
                ),
              ],
            ),
            const SizedBox(width: 2),
            Column(
              children: [
                Text(
                  '${controller.otherUserProfile?.user?.posts ?? 0}',
                  style: CustomTextStyle.robotoSemiBoldTextStyle(
                          fontSize: 17, textColor: CustomColors.blackColor)
                      .copyWith(fontWeight: FontWeight.w500),
                ),
                Text(
                  'Posts',
                  style: CustomTextStyle.robotoMediumTextStyle(
                          fontSize: 15, textColor: CustomColors.blackColor)
                      .copyWith(fontWeight: FontWeight.w500),
                ),
              ],
            ),
            GestureDetector(
                onTap: () {
                  Get.to(() => Followers(id: widget.id));
                },
                child: Column(
                  children: [
                    Text(
                      '${controller.otherUserProfile?.user?.followers ?? 0}',
                      style: CustomTextStyle.robotoSemiBoldTextStyle(
                              fontSize: 17, textColor: CustomColors.blackColor)
                          .copyWith(fontWeight: FontWeight.w500),
                    ),
                    Text(
                      'Followers',
                      style: CustomTextStyle.robotoMediumTextStyle(
                              fontSize: 15, textColor: CustomColors.blackColor)
                          .copyWith(fontWeight: FontWeight.w500),
                    ),
                  ],
                )),
            GestureDetector(
                onTap: () {
                  Get.to(() => Following(id: widget.id));
                },
                child: Column(
                  children: [
                    Text(
                      '${controller.otherUserProfile?.user?.following ?? 0}',
                      style: CustomTextStyle.robotoSemiBoldTextStyle(
                              fontSize: 17, textColor: CustomColors.blackColor)
                          .copyWith(fontWeight: FontWeight.w500),
                    ),
                    Text(
                      'Following',
                      style: CustomTextStyle.robotoMediumTextStyle(
                              fontSize: 15, textColor: CustomColors.blackColor)
                          .copyWith(fontWeight: FontWeight.w500),
                    ),
                  ],
                )),
          ],
        ).marginSymmetric(horizontal: 20),
        const SizedBox(
          height: 10,
        ),
        Text(
          (controller.otherUserProfile?.user?.username ?? ''),
          style: CustomTextStyle.robotoSemiBoldTextStyle(
                  fontSize: 17, textColor: CustomColors.blackColor)
              .copyWith(fontWeight: FontWeight.w700),
        ).marginSymmetric(horizontal: 20),
        Text(
          controller.otherUserProfile?.user?.bio ?? '',
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
          style: CustomTextStyle.robotoRegularTextStyle(
                  fontSize: 16, textColor: CustomColors.blackColor)
              .copyWith(fontWeight: FontWeight.w400),
        ).marginSymmetric(horizontal: 20),
        SizedBox(
          height: 10.h,
        ),
        widget.id == getUserId()
            ? ElevatedButton(
                    onPressed: () {
                      Get.to(() => EditProfileScreen(controller: controller));
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: Size(double.infinity, 25.h),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5.sp)),
                      backgroundColor: CustomColors.grayBGColor,
                      foregroundColor: Colors.black,
                    ),
                    child: const Text("Edit profile"))
                .marginSymmetric(horizontal: 20)
            : Row(
                // mainAxisSize: MainAxisSize.sp,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton(
                      onPressed: () async {
                        Map<String, dynamic> body = {
                          "user_id": widget.id,
                          "follower_id": getUserId()
                        };
                        if (controller.isFollowing!) {
                          await Services.unFollowOtherUser(body);
                          controller.checkIsFollowing(widget.id);
                        } else {
                          await Services.followOtherUser(body);
                          controller.checkIsFollowing(widget.id);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        minimumSize:
                            Size(MediaQuery.of(context).size.width / 2.3, 25.h),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5.sp)),
                        backgroundColor: CustomColors.blackColor,
                        foregroundColor: Colors.white,
                      ),
                      child: Text((controller.isFollowing ?? true)
                          ? "Following"
                          : "Follow")),
                  ElevatedButton(
                      onPressed: () {
                        Get.to(() => ChatPage(
                              isSaleChat: false,
                              receiverId:
                                  controller.otherUserProfile!.user!.id!,
                              postId: null,
                              receiverName:
                                  controller.otherUserProfile!.user!.name!,
                              profilePicture: controller
                                  .otherUserProfile?.user?.profilePicture,
                              postUserId: null,
                              isStylist:
                                  controller.otherUserProfile!.user!.isStylist!,
                            ));
                      },
                      style: ElevatedButton.styleFrom(
                        minimumSize:
                            Size(MediaQuery.of(context).size.width / 2.3, 25.h),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5.sp)),
                        backgroundColor: CustomColors.grayBGColor,
                        foregroundColor: Colors.black,
                      ),
                      child: const Text("Message")),
                ],
              ).marginSymmetric(horizontal: 20),
      ],
    );
  }

  String? getFirstImageUrlOrNull(
      List<HighlightModalHighlightsHighlightPostsPostPostItems?>? postItems) {
    try {
      // Use firstWhere to find the first postItem with type "image"
      HighlightModalHighlightsHighlightPostsPostPostItems? imageItem =
          postItems?.firstWhereOrNull((item) =>
                  item?.type ==
                  'image' // if no "image" type, return an empty map
              );
      return imageItem?.url;
    } catch (e) {
      // If there's an error (like no "image" found), return null
      return null;
    }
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

  Widget buildUsersHighLight(
    ProfileController controller,
  ) {
    return ListView.separated(
      separatorBuilder: (context, index) => SizedBox(
        width: 10.w,
      ),
      shrinkWrap: true,
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      itemCount: controller.otherUserHighlights?.highlights?.length ?? 0,
      itemBuilder: (context, index) {
        var imageUrl = getFirstImageUrlOrNull(controller.otherUserHighlights!
            .highlights![index]!.highlightPosts![0]!.post!.postItems);
        if (imageUrl != null) {
          return GestureDetector(
            onTap: () {
              Get.to(() => HighlightDetailView(
                    postItems: controller
                        .otherUserHighlights!
                        .highlights![index]!
                        .highlightPosts![0]!
                        .post!
                        .postItems,
                  ));
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 35.sp,
                  backgroundImage: NetworkImage(
                    imageUrl,
                    // Ensures the image fits within the circle without being cropped
                  ),
                ),
                SizedBox(
                  width: 70.w,
                  child: Text(
                    "${controller.otherUserHighlights!.highlights![index]!.highlightName}",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        overflow: TextOverflow.ellipsis, fontSize: 10.sp),
                  ),
                )
              ],
            ),
          );
        } else {
          return GestureDetector(
            onTap: () {
              Get.to(() => HighlightDetailView(
                    postItems: controller
                        .otherUserHighlights!
                        .highlights![index]!
                        .highlightPosts![0]!
                        .post!
                        .postItems,
                  ));
            },
            child: Column(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.grey.withOpacity(0.5),
                  radius: 35.sp,
                  child: Icon(
                    Icons.person,
                    size: 45.sp,
                    color: Colors.black,
                  ),
                ),
                SizedBox(
                  width: 70.w,
                  child: Text(
                    "${controller.otherUserHighlights!.highlights![index]!.highlightName}",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        overflow: TextOverflow.ellipsis, fontSize: 10.sp),
                  ),
                )
              ],
            ),
          );
        }
      },
    );
  }

  Widget buildUsersPosts(
    ProfileController controller,
  ) {
    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisExtent: 100.h,
          crossAxisSpacing: 0,
          mainAxisSpacing: 0),
      shrinkWrap: true,
      padding: EdgeInsets.only(bottom: 100.h),
      physics: const ScrollPhysics(),
      itemCount: controller.otherUserPosts?.posts?.length == null
          ? 0
          : controller.otherUserPosts!.posts!.length +
              (controller.isFetchingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index < (controller.otherUserPosts?.posts?.length ?? 0)) {
          final postItems =
              controller.otherUserPosts!.posts![index]!.postItems!;
          var imageUrl = getFirstImageUrlOrNullforPost(postItems);
          if (imageUrl != null) {
            return Container(
              color: Colors.white,
              child: GestureDetector(
                onTap: () {
                  Get.to(() => DetailPostView(
                        postItems: postItems,
                        singlePost: controller.otherUserPosts!.posts![index]!,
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
                    ),
                    (postItems.length == 1 && postItems[0]?.type == "video")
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
                Get.to(() => DetailPostView(
                      postItems: postItems,
                      singlePost: controller.otherUserPosts!.posts![index]!,
                      showTimer: false,
                    ));
              },
              child: Stack(
                alignment: Alignment.topRight,
                children: [
                  Container(
                    // height: 60.h,
                    // width: 60.w,
                    color: Colors.black,
                  ),
                  (postItems.length == 1 && postItems[0]?.type == "video")
                      ? const Icon(
                          Icons.camera,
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
      },
    );
  }
}
