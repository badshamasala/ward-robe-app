import 'dart:async';
import 'package:defalcor/models/search_user_modal.dart';
import 'package:defalcor/models/user_post_model.dart';
import 'package:defalcor/modules/explore/controller/explore_search_controller.dart';
import 'package:defalcor/modules/profile/screen/others_profile_screen.dart';
import 'package:defalcor/services/services.dart';
import 'package:defalcor/utils/custom_colors.dart';
import 'package:defalcor/utils/images_path.dart';
import 'package:defalcor/utils/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

class SearchUserScreen extends StatefulWidget {
  const SearchUserScreen({super.key});

  @override
  State<SearchUserScreen> createState() => _SearchUserScreenState();
}

class _SearchUserScreenState extends State<SearchUserScreen> {
  final controller = Get.find<ExploreSearchController>();

  SearchUserModal? result;
  Timer? _debounce;
  FocusNode? focusNode;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    controller.searchUserController.value.clear();
    focusNode = FocusNode();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    focusNode?.dispose(); // ✅ Dispose focusNode
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (focusNode!.hasFocus) {
          focusNode?.unfocus();
        }
      },
      child: Scaffold(
          resizeToAvoidBottomInset: false,
          appBar: AppBar(
            titleSpacing: 0,
            backgroundColor: CustomColors.pageBackground,
            leadingWidth: 20.w,
            leading: IconButton(
                onPressed: () {
                  controller.searchUserController.value.clear();

                  if (focusNode!.hasFocus) {
                    focusNode?.unfocus();
                  }
                  Get.back();
                },
                icon: const Icon(Icons.arrow_back_ios)),
            title: Obx(
              () => TextField(
                      focusNode: focusNode,
                      style: CustomTextStyle.robotoRegularTextStyle(
                          fontSize: 15, textColor: Colors.black),
                      controller: controller.searchUserController.value,
                      cursorColor: Colors.black,
                      onChanged: (value) {
                        if (_debounce?.isActive ?? false) _debounce?.cancel();
                        _debounce =
                            Timer(const Duration(milliseconds: 300), () async {
                          final trimmedValue =
                              controller.searchUserController.value.text.trim();

                          if (trimmedValue.isNotEmpty) {
                            final response =
                                await Services.searchUsers(trimmedValue);

                            if (response.statusCode == 200 ||
                                response.statusCode == 201) {
                              // final response.data = jsonDecode(response.body);
                              setState(() {
                                result =
                                    SearchUserModal.fromJson(response.data);
                              });
                            } else {
                              setState(() {
                                result = null;
                              });
                            }
                          } else {
                            setState(() {
                              result = null;
                            });
                          }
                        });
                      },
                      decoration: InputDecoration(
                          fillColor: CustomColors.textFieldBGColor,
                          filled: true,
                          isDense: true,
                          hintStyle: CustomTextStyle.robotoLightTextStyle(
                              fontSize: 14, textColor: CustomColors.black54),
                          contentPadding: const EdgeInsets.symmetric(
                              vertical: 10, horizontal: 20),
                          hintText: "Search...",
                          enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide.none,
                              borderRadius: BorderRadius.circular(32.sp)),
                          focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide.none,
                              borderRadius: BorderRadius.circular(32.sp)),
                          errorBorder: OutlineInputBorder(
                              borderSide: BorderSide.none,
                              borderRadius: BorderRadius.circular(32.sp)),
                          border: OutlineInputBorder(
                              borderSide: BorderSide.none,
                              borderRadius: BorderRadius.circular(32.sp)),
                          suffixIcon: const Icon(Icons.search)))
                  .paddingSymmetric(horizontal: 20.w),
            ),
            scrolledUnderElevation: 0,
            centerTitle: false,
          ),
          body: GetBuilder<ExploreSearchController>(builder: (controller) {
            return (controller.searchUserController.value.text.isNotEmpty &&
                    result != null)
                ? Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                        color: CustomColors.pageBackground,
                        border: Border.all(color: Colors.black)),
                    height: 200.h,
                    child: ListView.separated(
                      separatorBuilder: (context, index) => SizedBox(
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
                                Get.to(() => OtherProfileScreen(
                                      id: item.id ?? 0,
                                    ));
                              },
                              tileColor: CustomColors.pageBackground,
                              leading: (item?.profilePicture == null)
                                  ? CircleAvatar(
                                      radius: 14.sp,
                                      backgroundColor: Colors.white,
                                      child: const Icon(
                                        Icons.person,
                                        color: Colors.grey,
                                      ))
                                  : CircleAvatar(
                                      radius: 14.sp,
                                      backgroundColor: Colors.black,
                                      backgroundImage: NetworkImage(
                                        item!.profilePicture!,
                                        // Ensures the image fits within the circle without being cropped
                                      ),
                                    ),
                              title: Row(
                                children: [
                                  Text(
                                    item?.username ?? "",
                                    style:
                                        CustomTextStyle.robotoSemiBoldTextStyle(
                                            fontSize: 16,
                                            textColor: CustomColors.blackColor),
                                  ),
                                  item!.isStylist!
                                      ? SvgPicture.asset(ImagesPath.stylist)
                                          .paddingOnly(left: 10.w)
                                      : const Offstage()
                                ],
                              ),
                              trailing: const Icon(Icons.check_circle_outline),
                            ),
                            const Divider(
                              height: 1,
                            )
                          ],
                        );
                      },
                    ),
                  )
                : GestureDetector(
                    onTap: () {
                      if (focusNode!.hasFocus) {
                        focusNode?.unfocus();
                      }
                    },
                    child: Container(
                      color: Colors.white,
                      child: const Center(
                        child: Text(
                          "No user",
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  );
          })),
    );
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
}
