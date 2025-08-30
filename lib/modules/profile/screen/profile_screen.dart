// ignore_for_file: deprecated_member_use, use_build_context_synchronously

import 'dart:developer';
import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/models/highlight_model.dart';
import 'package:defalcor/models/user_post_model.dart';
import 'package:defalcor/modules/profile/screen/detail_post_view.dart';
import 'package:defalcor/modules/profile/screen/follower_list_screen.dart';
import 'package:defalcor/modules/profile/screen/following_list_screen.dart';
import 'package:defalcor/modules/profile/screen/highlight_detail_view.dart';
import 'package:defalcor/modules/profile/screen/profile_photo_view_screen.dart';
import 'package:defalcor/modules/profile/screen/saved_post.dart';
import 'package:defalcor/modules/profile/screen/setting_screen.dart';
import 'package:defalcor/utils/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import '../../../constant/base_image_network.dart';
import '../../../routes/route_name.dart';
import '../../../utils/custom_colors.dart';
import '../../../utils/images_path.dart';
import '../controller/profile_controller.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
  });

  @override
  State<ProfileScreen> createState() => ProfileScreenState();
}

class ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  final controller = Get.find<ProfileController>();
  late TabController _tabController;
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.getUserProfileData();
    });
  }

  int selectedIndex = 0;
  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProfileController>(builder: (controller) {
      if (controller.isUserProfileLoading) {
        return Scaffold(
          body: Center(child: loader(color: Colors.black)),
        );
      }
      if (controller.userProfile == null ||
          controller.userProfile?.user == null) {
        return const Offstage();
      }

      return Scaffold(
          resizeToAvoidBottomInset: true,
          backgroundColor: Colors.white,
          appBar: AppBar(
            scrolledUnderElevation: 0,
            backgroundColor: Colors.white,
            centerTitle: true,
            title: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  controller.userProfile?.user?.name ?? "",
                  style: CustomTextStyle.robotoSemiBoldTextStyle(
                          fontSize: 18, textColor: CustomColors.blackColor)
                      .copyWith(fontWeight: FontWeight.w600),
                ),
                (!controller.userProfile!.user!.isStylist! &&
                        !controller.userProfile!.user!.isCompany!)
                    ? const Offstage()
                    : (controller.userProfile!.user!.isStylist! &&
                            controller.userProfile!.user!.isCompany!)
                        ? Row(
                            children: [
                              SizedBox(
                                width: 5.w,
                              ),
                              SvgPicture.asset(
                                ImagesPath.stylist,
                                height: 20.h,
                                width: 20.w,
                                // fit: BoxFit.contain,
                              ),
                              SizedBox(
                                width: 5.w,
                              ),
                              Image.asset(
                                ImagesPath.company,
                                height: 20.h,
                                width: 20.w,
                              ),
                            ],
                          )
                        : controller.userProfile!.user!.isStylist!
                            ? SvgPicture.asset(
                                ImagesPath.stylist,
                                height: 20.h,
                                width: 20.w,
                                // fit: BoxFit.contain,
                              ).paddingOnly(left: 10.w)
                            : Image.asset(
                                ImagesPath.company,
                                height: 20.h,
                                width: 20.w,
                              ).paddingOnly(left: 10.w),
              ],
            ),
            actions: [
              PopupMenuButton(
                color: Colors.white,
                icon: const Icon(
                  Icons.more_horiz,
                  color: Colors.black,
                ),
                itemBuilder: (context) {
                  return [
                    PopupMenuItem(
                        onTap: () {
                          Get.toNamed(RouteName.wardRodeListScreen);
                        },
                        value: 'wardrobe',
                        child: Text("Wardrobe",
                            style: CustomTextStyle.robotoRegularTextStyle(
                                    fontSize: 16,
                                    textColor: CustomColors.blackColor)
                                .copyWith(fontWeight: FontWeight.w400))),
                    PopupMenuItem(
                        onTap: () {
                          Get.toNamed(RouteName.scheduleOutfit);
                        },
                        value: 'calender',
                        child: Text("Calender",
                            style: CustomTextStyle.robotoRegularTextStyle(
                                    fontSize: 16,
                                    textColor: CustomColors.blackColor)
                                .copyWith(fontWeight: FontWeight.w400))),
                    PopupMenuItem(
                        onTap: () {
                          Get.to(() => const SavedPostScreen());
                        },
                        value: 'saved',
                        child: Text("Saved Posts",
                            style: CustomTextStyle.robotoRegularTextStyle(
                                    fontSize: 16,
                                    textColor: CustomColors.blackColor)
                                .copyWith(fontWeight: FontWeight.w400))),
                    PopupMenuItem(
                        onTap: () {
                          Get.to(() => SettingScreen(
                                user: controller.userProfile?.user,
                              ));
                        },
                        value: 'setting',
                        child: Text("Setting",
                            style: CustomTextStyle.robotoRegularTextStyle(
                                    fontSize: 16,
                                    textColor: CustomColors.blackColor)
                                .copyWith(fontWeight: FontWeight.w400))),
                  ];
                },
                onSelected: (String value) {
                  log('You Click on po up menu item');
                },
              )
            ],
          ),
          body: ListView(
            controller: controller.scrollController,
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            children: <Widget>[
              userProfileDetailsWidget(controller),
              controller.isUserHighlightLoading
                  ? loader()
                  : (controller.userHighlights?.highlights?.isEmpty ?? true)
                      ? const Offstage()
                      : SizedBox(
                          height: 100.h,
                          child: buildUsersHighLight(controller)),
              TabBar(
                indicatorColor: Colors.black,
                indicatorSize: TabBarIndicatorSize.label,
                dividerColor: Colors.transparent,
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
    });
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
                          link: controller.userProfile?.user?.profilePicture ??
                              '',
                          errorWidget: const Icon(Icons.person, size: 60))),
                ),
                Positioned(
                  right: -4,
                  bottom: -4,
                  child: InkWell(
                    onTap: () {
                      if (controller.userProfile?.user != null &&
                          controller.userProfile?.user?.profilePicture !=
                              null &&
                          controller
                              .userProfile!.user!.profilePicture!.isNotEmpty) {
                        Get.to(() => ProfilePictureView(
                            currentUser: controller.userProfile!));
                      }
                    },
                    child: Container(
                        width: 30.0,
                        height: 30.0,
                        decoration: BoxDecoration(
                            border: Border.all(color: Colors.white, width: 2),
                            shape: BoxShape.circle,
                            color: Colors.indigo),
                        child: const Icon(
                          Icons.add,
                          color: Colors.white,
                        )),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 2),
            Column(
              children: [
                Text(
                  '${controller.userProfile?.user?.posts ?? 0}',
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
                Get.to(() => Followers(id: getUserId()));
              },
              child: Column(
                children: [
                  Text(
                    '${controller.userProfile?.user?.followers ?? 0}',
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
              ),
            ),
            GestureDetector(
              onTap: () {
                Get.to(() => Following(id: getUserId()));
              },
              child: Column(
                children: [
                  Text(
                    '${controller.userProfile?.user?.following ?? 0}',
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
              ),
            ),
          ],
        ).marginSymmetric(horizontal: 20),
        const SizedBox(
          height: 10,
        ),
        Text(
          (controller.userProfile?.user?.username ?? ''),
          style: CustomTextStyle.robotoLightTextStyle(
                  fontSize: 17, textColor: CustomColors.blackColor)
              .copyWith(fontWeight: FontWeight.w700),
        ).marginSymmetric(horizontal: 20),
        Text(
          controller.userProfile?.user?.bio ?? '',
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
          style: CustomTextStyle.robotoRegularTextStyle(
                  fontSize: 16, textColor: CustomColors.blackColor)
              .copyWith(fontWeight: FontWeight.w400),
        ).marginSymmetric(horizontal: 20),
        SizedBox(
          height: 10.h,
        ),
        ElevatedButton(
                onPressed: () {
                  Get.to(() => EditProfileScreen(
                        controller: controller,
                      ));
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 25.h),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5.sp)),
                  backgroundColor: CustomColors.grayBGColor,
                  foregroundColor: Colors.black,
                ),
                child: const Text("Edit profile"))
            .marginSymmetric(horizontal: 20),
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
      itemCount: controller.userHighlights?.highlights?.length ?? 0,
      itemBuilder: (context, index) {
        var imageUrl = getFirstImageUrlOrNull(controller.userHighlights!
            .highlights![index]!.highlightPosts![0]!.post!.postItems);
        if (imageUrl != null) {
          return GestureDetector(
            onTap: () {
              Get.to(() => HighlightDetailView(
                    postItems: controller.userHighlights!.highlights![index]!
                        .highlightPosts![0]!.post!.postItems,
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
                    "${controller.userHighlights!.highlights![index]!.highlightName}",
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
                    postItems: controller.userHighlights!.highlights![index]!
                        .highlightPosts![0]!.post!.postItems,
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
                    "${controller.userHighlights!.highlights![index]!.highlightName}",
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
        physics: const ScrollPhysics(),
        padding: EdgeInsets.only(bottom: 100.h),
        itemCount: controller.userPosts?.posts?.length == null
            ? 0
            : controller.userPosts!.posts!.length +
                (controller.isFetchingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index < (controller.userPosts?.posts?.length ?? 0)) {
            final postItems = controller.userPosts!.posts![index]!.postItems!;
            final post = controller.userPosts!.posts![index]!;
            final devicePixelRatio = MediaQuery.of(context).devicePixelRatio;
            final logicalWidth = MediaQuery.of(context).size.width / 3;
            final logicalHeight = 100.h;
            if (postItems[0]?.type == "image") {
              return GestureDetector(
                onTap: () {
                  Get.to(() => DetailPostView(
                        postItems: postItems,
                        singlePost: post,
                        showTimer: false,
                      ));
                },
                child: Stack(
                  alignment: Alignment.topRight,
                  children: [
                    Image.network(
                      postItems[0]?.url ?? "",
                      fit: BoxFit.cover,
                      height: logicalHeight,
                      width: logicalWidth,
                      cacheWidth: (logicalWidth * devicePixelRatio).round(),
                      cacheHeight: (logicalHeight * devicePixelRatio).round(),
                    ),
                    post.isArchived!
                        ? const Icon(Icons.unarchive_outlined)
                        : const Offstage()
                  ],
                ),
              );
            } else {
              return GestureDetector(
                onTap: () {
                  Get.to(() => DetailPostView(
                        postItems: postItems,
                        singlePost: post,
                        showTimer: false,
                      ));
                },
                child: Stack(
                  alignment: Alignment.topRight,
                  children: [
                    Image.network(
                      postItems[0]?.videoMetadata?.thumbnailUrl ?? "",
                      height: logicalHeight,
                      width: logicalWidth,
                      cacheWidth: (logicalWidth * devicePixelRatio).round(),
                      cacheHeight: (logicalHeight * devicePixelRatio).round(),
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Text("No Image"),
                        );
                      },
                    ),
                    SvgPicture.asset(
                      ImagesPath.profileTab2,
                      color: Colors.grey,
                    )
                  ],
                ),
              );
            }
          }
          return null;
        });
  }
}
