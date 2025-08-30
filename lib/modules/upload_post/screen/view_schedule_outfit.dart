import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/models/schedule_outfit_user_model.dart';
import 'package:defalcor/modules/profile/screen/others_profile_screen.dart';
import 'package:defalcor/modules/upload_post/controller/upload_post_controller.dart';
import 'package:defalcor/utils/images_path.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../utils/text_style.dart';

class ViewScheduleOutfit extends StatefulWidget {
  final int? clientId;

  final String? ideaType;
  const ViewScheduleOutfit({super.key, this.ideaType = '0', this.clientId});

  @override
  State<ViewScheduleOutfit> createState() => ViewScheduleOutfitState();
}

class ViewScheduleOutfitState extends State<ViewScheduleOutfit>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final controller = Get.find<UploadPostController>();
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    controller.getUpcomingScheduledOutfitByUser(widget.clientId ?? getUserId());
    controller.getPastScheduledOutfitByUser(widget.clientId ?? getUserId());
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            title: Text(
              "Scheduled Outfit",
              style: CustomTextStyle.robotoSemiBoldTextStyle(fontSize: 18),
            ),
            backgroundColor: Colors.white,
            scrolledUnderElevation: 0,
          ),
          body: Column(
            children: [
              TabBar(
                  indicatorSize: TabBarIndicatorSize.label,
                  dividerColor: Colors.transparent,
                  controller: _tabController,
                  indicatorColor: Colors.black,
                  unselectedLabelColor: Colors.grey,
                  labelColor: Colors.black,
                  onTap: (index) {},
                  tabs: const [
                    Tab(
                      child: Text("Upcoming"),
                    ),
                    Tab(
                      child: Text("Past"),
                    )
                  ]),
              Expanded(
                child: TabBarView(controller: _tabController, children: [
                  GetBuilder<UploadPostController>(builder: (controller) {
                    if (controller.isUpcomingScheduledOutfitByUserLoading) {
                      return Center(child: loader(color: Colors.black));
                    }
                    if (controller.upcomingScheduledOutfit?.scheduledOutfits
                            ?.isEmpty ??
                        true) {
                      return const Center(child: Text("No data"));
                    }
                    return Column(
                      children: [
                        Text(
                          "User's upcoming outfits for next 15 days.",
                          style: CustomTextStyle.robotoMediumTextStyle(
                              fontSize: 15),
                        ).paddingSymmetric(vertical: 10.h),
                        Expanded(
                          child: ListView.separated(
                            // padding: EdgeInsets.symmetric(horizontal: 20.w),
                            shrinkWrap: true,
                            itemCount: controller.upcomingScheduledOutfit
                                    ?.scheduledOutfits?.length ??
                                0,
                            itemBuilder: (context, i0) {
                              final item0 = controller.upcomingScheduledOutfit
                                  ?.scheduledOutfits?[i0];

                              return Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                          DateFormat('MMM dd, yyyy').format(
                                              DateTime.parse(item0!.date!)),
                                          style: CustomTextStyle
                                              .robotoSemiBoldTextStyle(
                                                  fontSize: 18))
                                      .paddingOnly(left: 20.w),
                                  GridView.builder(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 15.w, vertical: 10.h),
                                    gridDelegate:
                                        SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount: 2,
                                            mainAxisExtent: 220.h,
                                            crossAxisSpacing: 10,
                                            mainAxisSpacing: 10),
                                    shrinkWrap: true,
                                    physics: const ScrollPhysics(),
                                    itemCount: item0.outfits?.length ?? 0,
                                    itemBuilder: (context, i1) {
                                      ScheduledOutfitByUserScheduledOutfitsOutfitsUserOutfitSchedules?
                                          result = item0.outfits![i1]!
                                              .userOutfitSchedules!
                                              .firstWhereOrNull((schedule) {
                                        final scheduledDate = DateTime.parse(
                                                schedule!.scheduledDate!)
                                            .toIso8601String()
                                            .substring(0, 10);
                                        return scheduledDate == item0.date;
                                      });

                                      return Stack(
                                        alignment: Alignment.topCenter,
                                        children: [
                                          Column(
                                            children: [
                                              item0.outfits?[i1]?.outfitImage ==
                                                      null
                                                  ? Container(
                                                      height: 200.h,
                                                      width: double.infinity,
                                                      color: Colors.grey
                                                          .withOpacity(0.4),
                                                      child: const Icon(
                                                        Icons.cancel_outlined,
                                                        color: Colors.grey,
                                                      ),
                                                    )
                                                  : Container(
                                                      decoration: BoxDecoration(
                                                          border: Border.all(
                                                              color:
                                                                  Colors.black,
                                                              width: 0.4)),
                                                      child: Image.network(
                                                        item0.outfits![i1]!
                                                            .outfitImage!,
                                                        fit: BoxFit.fill,
                                                        height: 200.h,
                                                        width: double.infinity,
                                                        loadingBuilder: (context,
                                                            child,
                                                            loadingProgress) {
                                                          if (loadingProgress ==
                                                              null) {
                                                            return child;
                                                          } else {
                                                            return Container(
                                                                height: 200.h,
                                                                width: double
                                                                    .infinity,
                                                                color: Colors
                                                                    .grey
                                                                    .withOpacity(
                                                                        0.4),
                                                                child: loader(
                                                                    color: Colors
                                                                        .black));
                                                          }
                                                        },
                                                        errorBuilder: (context,
                                                            error, stackTrace) {
                                                          return Container(
                                                            height: 200.h,
                                                            width:
                                                                double.infinity,
                                                            color: Colors.grey
                                                                .withOpacity(
                                                                    0.4),
                                                            child: const Icon(
                                                              Icons
                                                                  .cancel_outlined,
                                                              color:
                                                                  Colors.grey,
                                                            ),
                                                          );
                                                        },
                                                      ),
                                                    ),
                                              Container(
                                                  width: double.infinity,
                                                  decoration: BoxDecoration(
                                                      color: Colors.black,
                                                      borderRadius:
                                                          BorderRadius.only(
                                                              bottomLeft: Radius
                                                                  .circular(
                                                                      15.sp),
                                                              bottomRight: Radius
                                                                  .circular(
                                                                      15.sp))),
                                                  child: Center(
                                                    child: Text(
                                                      "${result?.time?.capitalizeFirst}",
                                                      style: CustomTextStyle
                                                          .robotoRegularTextStyle(
                                                              fontSize: 15,
                                                              textColor:
                                                                  Colors.white),
                                                    ),
                                                  ))
                                            ],
                                          ),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.end,
                                            children: [
                                              item0.outfits![i1]!
                                                      .userOutfitSchedules!
                                                      .any((schedule) {
                                                final scheduledDate =
                                                    DateTime.parse(schedule!
                                                            .scheduledDate!)
                                                        .toIso8601String()
                                                        .substring(0, 10);
                                                return scheduledDate ==
                                                        item0.date &&
                                                    schedule.stylistId != null;
                                              })
                                                  ? GestureDetector(
                                                      onTap: () {
                                                        ScheduledOutfitByUserScheduledOutfitsOutfitsUserOutfitSchedules?
                                                            result = item0
                                                                .outfits![i1]!
                                                                .userOutfitSchedules!
                                                                .firstWhereOrNull(
                                                                    (schedule) {
                                                          final scheduledDate =
                                                              DateTime.parse(
                                                                      schedule!
                                                                          .scheduledDate!)
                                                                  .toIso8601String()
                                                                  .substring(
                                                                      0, 10);
                                                          return scheduledDate ==
                                                                  item0.date &&
                                                              schedule.stylistId !=
                                                                  null;
                                                        });

                                                        Get.to(() =>
                                                            OtherProfileScreen(
                                                                id: result!
                                                                    .stylistId!));
                                                      },
                                                      child: SvgPicture.asset(
                                                          ImagesPath.stylist),
                                                    )
                                                  : const Offstage()
                                            ],
                                          )
                                        ],
                                      );
                                    },
                                  ),
                                ],
                              );
                            },
                            separatorBuilder: (context, index) => SizedBox(
                              height: 10.h,
                            ),
                          ),
                        ),
                      ],
                    );
                  }),
                  GetBuilder<UploadPostController>(builder: (controller) {
                    if (controller.isPastScheduledOutfitByUserLoading) {
                      return Center(child: loader(color: Colors.black));
                    }
                    if (controller.pastScheduledOutfitByUser?.scheduledOutfits
                            ?.isEmpty ??
                        true) {
                      return const Center(child: Text("No data"));
                    }
                    return Column(
                      children: [
                        Text(
                          "User's outfits for the past 15 days.",
                          style: CustomTextStyle.robotoMediumTextStyle(
                              fontSize: 15),
                        ).paddingSymmetric(vertical: 10.h),
                        Expanded(
                          child: ListView.separated(
                            // padding: EdgeInsets.symmetric(horizontal: 20.w),
                            shrinkWrap: true,
                            itemCount: controller.pastScheduledOutfitByUser
                                    ?.scheduledOutfits?.length ??
                                0,
                            itemBuilder: (context, i0) {
                              final item0 = controller.pastScheduledOutfitByUser
                                  ?.scheduledOutfits?[i0];
                              return Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                          DateFormat('MMM dd, yyyy').format(
                                              DateTime.parse(item0!.date!)),
                                          style: CustomTextStyle
                                              .robotoSemiBoldTextStyle(
                                                  fontSize: 18))
                                      .paddingOnly(left: 20.w),
                                  GridView.builder(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 15.w, vertical: 10.h),
                                    gridDelegate:
                                        SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount: 2,
                                            mainAxisExtent: 220.h,
                                            crossAxisSpacing: 10,
                                            mainAxisSpacing: 10),
                                    shrinkWrap: true,
                                    physics: const ScrollPhysics(),
                                    itemCount: item0.outfits?.length ?? 0,
                                    itemBuilder: (context, i1) {
                                      ScheduledOutfitByUserScheduledOutfitsOutfitsUserOutfitSchedules?
                                          result = item0.outfits![i1]!
                                              .userOutfitSchedules!
                                              .firstWhereOrNull((schedule) {
                                        final scheduledDate = DateTime.parse(
                                                schedule!.scheduledDate!)
                                            .toIso8601String()
                                            .substring(0, 10);
                                        return scheduledDate == item0.date;
                                      });
                                      return Column(
                                        children: [
                                          item0.outfits?[i1]?.outfitImage ==
                                                  null
                                              ? Container(
                                                  height: 200.h,
                                                  width: double.infinity,
                                                  color: Colors.grey
                                                      .withOpacity(0.4),
                                                  child: const Icon(
                                                    Icons.cancel_outlined,
                                                    color: Colors.grey,
                                                  ),
                                                )
                                              : Container(
                                                  decoration: BoxDecoration(
                                                      border: Border.all(
                                                          color: Colors.black,
                                                          width: 0.4)),
                                                  child: Image.network(
                                                    item0.outfits![i1]!
                                                        .outfitImage!,
                                                    fit: BoxFit.fill,
                                                    height: 200.h,
                                                    width: double.infinity,
                                                    loadingBuilder: (context,
                                                        child,
                                                        loadingProgress) {
                                                      if (loadingProgress ==
                                                          null) {
                                                        return child;
                                                      } else {
                                                        return Container(
                                                            height: 200.h,
                                                            width:
                                                                double.infinity,
                                                            color: Colors.grey
                                                                .withOpacity(
                                                                    0.4),
                                                            child: loader(
                                                                color: Colors
                                                                    .black));
                                                      }
                                                    },
                                                    errorBuilder: (context,
                                                        error, stackTrace) {
                                                      return Container(
                                                        height: 200.h,
                                                        width: double.infinity,
                                                        color: Colors.grey
                                                            .withOpacity(0.4),
                                                        child: const Icon(
                                                          Icons.cancel_outlined,
                                                          color: Colors.grey,
                                                        ),
                                                      );
                                                    },
                                                  ),
                                                ),
                                          Container(
                                              width: double.infinity,
                                              decoration: BoxDecoration(
                                                  color: Colors.black,
                                                  borderRadius:
                                                      BorderRadius.only(
                                                          bottomLeft:
                                                              Radius.circular(
                                                                  15.sp),
                                                          bottomRight:
                                                              Radius.circular(
                                                                  15.sp))),
                                              child: Center(
                                                child: Text(
                                                  "${result?.time?.capitalizeFirst}",
                                                  style: CustomTextStyle
                                                      .robotoRegularTextStyle(
                                                          fontSize: 15,
                                                          textColor:
                                                              Colors.white),
                                                ),
                                              ))
                                        ],
                                      );
                                    },
                                  ),
                                ],
                              );
                            },
                            separatorBuilder: (context, index) => SizedBox(
                              height: 10.h,
                            ),
                          ),
                        ),
                      ],
                    );
                  }),
                ]),
              ),
            ],
          ),
        ));
  }
}
