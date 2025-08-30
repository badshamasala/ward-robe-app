import 'package:defalcor/constant/custom_appbar.dart';
import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/modules/inbox/controller/inbox_controller.dart';
import 'package:defalcor/utils/custom_colors.dart';
import 'package:defalcor/utils/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class SuggestionScreen extends StatefulWidget {
  const SuggestionScreen({super.key});

  @override
  State<SuggestionScreen> createState() => _SuggestionScreenState();
}

class _SuggestionScreenState extends State<SuggestionScreen> {
  final controller = Get.find<InboxController>();
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    controller.getUserSuggestion();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        leadingIcon: "",
        title: "Suggestions",
        isBackBtnOnPressed: () {
          Get.back();
        },
        trailingOnPressed: () {},
        onPressed: () {},
        isProfilePic: false,
      ),
      floatingActionButton: FloatingActionButton(
          backgroundColor: Colors.black,
          child: const Icon(
            Icons.add,
            color: Colors.white,
          ),
          onPressed: () {
            controller.suggestionController.clear();
            showAdaptiveDialog(
              context: context,
              builder: (context) {
                return AlertDialog(
                  backgroundColor: Colors.white,
                  titlePadding: EdgeInsets.zero,
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Align(
                        alignment: Alignment.topRight,
                        child: IconButton(
                            constraints: const BoxConstraints(),
                            visualDensity: VisualDensity.compact,
                            // padding: EdgeInsets.zero,
                            onPressed: () {
                              Get.back();
                            },
                            icon: const Icon(Icons.cancel)),
                      ),
                      Text(
                        "Suggestions",
                        textAlign: TextAlign.center,
                        style:
                            CustomTextStyle.robotoMediumTextStyle(fontSize: 18),
                      ),
                    ],
                  ),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      GetBuilder<InboxController>(builder: (controller) {
                        return TextFormField(
                            onChanged: (text) {
                              // Trigger a rebuild to update the suffix icon color
                              controller.update();
                              // This will rebuild the UI and check the text condition.
                            },
                            controller: controller.suggestionController,
                            cursorColor: Colors.black,
                            keyboardType: TextInputType.datetime,
                            decoration: InputDecoration(
                              // fillColor: CustomColors.dropBGColor,
                              // filled: true,
                              isDense: true,
                              hintStyle: CustomTextStyle.robotoMediumTextStyle(
                                  fontSize: 14,
                                  textColor: CustomColors.hintColor),
                              contentPadding: const EdgeInsets.symmetric(
                                  vertical: 10, horizontal: 20),
                              enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10.sp)),
                              focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10.sp)),
                              errorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10.sp)),
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10.sp)),
                              hintText: "Your Suggestion...",
                            ));
                      }),
                      SizedBox(
                        height: 10.h,
                      ),
                      Text(
                        "We will work, what you suggest",
                        style: CustomTextStyle.robotoLightTextStyle(
                          fontSize: 10,
                        ),
                      ),
                      SizedBox(
                        height: 10.h,
                      ),
                      GetBuilder<InboxController>(builder: (controller) {
                        return ElevatedButton(
                            onPressed:
                                controller.suggestionController.text.isEmpty
                                    ? null
                                    : () async {
                                        controller.createSuggestion();
                                      },
                            style: ElevatedButton.styleFrom(
                              minimumSize: Size(double.infinity, 25.h),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30.sp)),
                              backgroundColor: CustomColors.blackColor,
                              foregroundColor: Colors.white,
                            ),
                            child: controller.isCreateSuggestionLoading
                                ? loader()
                                : Text(
                                    "Send",
                                    style:
                                        CustomTextStyle.robotoMediumTextStyle(
                                            fontSize: 14,
                                            textColor: Colors.white),
                                  ));
                      })
                    ],
                  ),
                );
              },
            );
          }),
      body: GetBuilder<InboxController>(builder: (controller) {
        if (controller.isSuggestionLoading) {
          return Center(child: loader(color: Colors.black));
        }
        if (controller.suggestion!.suggestions!.isEmpty) {
          return Center(
              child: Text(
            "You  have not Suggested Anything!",
            style: CustomTextStyle.robotoSemiBoldTextStyle(fontSize: 20),
          ));
        }
        return ListView.separated(
          separatorBuilder: (context, index) => SizedBox(
            height: 10.h,
          ),
          padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 20.h),
          itemCount: controller.suggestion?.suggestions?.length ?? 0,
          itemBuilder: (context, index) {
            final item = controller.suggestion?.suggestions?[index];

            return ListTile(
              tileColor: CustomColors.pageBackground,
              leading: item?.user?.profilePicture != null
                  ? CircleAvatar(
                      radius: 14.sp,
                      backgroundColor: Colors.black,
                      backgroundImage: NetworkImage(
                        item!.user!.profilePicture!,
                        // Ensures the image fits within the circle without being cropped
                      ),
                    )
                  : CircleAvatar(
                      radius: 14.sp,
                      backgroundColor: Colors.white,
                      child: const Icon(Icons.person),
                    ),
              title: Text(item?.suggestion ?? ""),
            );
          },
        );
      }),
    );
  }
}
