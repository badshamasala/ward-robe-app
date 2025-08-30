// ignore_for_file: use_build_context_synchronously, deprecated_member_use
import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/models/user_outfit_model.dart';
import 'package:defalcor/modules/inbox/controller/inbox_controller.dart';
import 'package:defalcor/modules/upload_post/screen/view_schedule_outfit.dart';
import 'package:defalcor/utils/custom_snackbar.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../constant/custom_appbar.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../../utils/custom_colors.dart';
import '../../../utils/text_style.dart';
import '../controller/upload_post_controller.dart';
import 'all_outfit_screen.dart';

class ScheduleOutfit extends StatefulWidget {
  final int? clientId;
  const ScheduleOutfit({
    super.key,
    this.clientId,
  });

  @override
  State<ScheduleOutfit> createState() => ScheduleOutfitState();
}

class ScheduleOutfitState extends State<ScheduleOutfit> {
  late UploadPostController controller;
  UserOutfitModalUserOutfits? outfit;

  bool isControllerLoading = true;
  @override
  void initState() {
    super.initState();
    outfit = Get.arguments;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.isRegistered<UploadPostController>()) {
        controller = Get.find<UploadPostController>();
      } else {
        controller = Get.put(UploadPostController());
      }

      final now = DateTime.now();

      // Reset to today
      controller.focusedDay.value = now;
      controller.selectedDay = Rx<DateTime>(now); // Also update selected day
      // controller.selectedMonth.value = DateFormat('MMMM').format(now);

      setState(() {
        isControllerLoading = false;
      });
    });
  }

  // final List<String> months = [
  //   'January',
  //   'February',
  //   'March',
  //   'April',
  //   'May',
  //   'June',
  //   'July',
  //   'August',
  //   'September',
  //   'October',
  //   'November',
  //   'December'
  // ];
  // DateTime now = DateTime.now();

  // List<int> getAvailableYears() {
  //   return List.generate(6, (i) => now.year + i); // Current year + next 5
  // }

  // List<String> getAvailableMonths(int selectedYear) {
  //   if (selectedYear == now.year) {
  //     // Only allow current and future months for current year
  //     return months.sublist(now.month - 1);
  //   } else {
  //     // All months for future years
  //     return months;
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    if (isControllerLoading) {
      return Center(child: loader(color: Colors.black));
    }
    return Scaffold(
        appBar: CustomAppBar(
          title: 'Schedule outfit',
          leadingIcon: '',
          isProfilePic: false,
          isBtnShow: true,
          isBackBtnOnPressed: () {
            Get.back();
          },
          trailingOnPressed: () {},
          onPressed: () {
            Get.to(() => ViewScheduleOutfit(
                  clientId: widget.clientId,
                ));
          },
          isAction: false,
          btnChild: Container(
              width: 120,
              height: 40,
              margin: EdgeInsets.zero,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  color: CustomColors.blackColor,
                  borderRadius: BorderRadius.circular(32)),
              child: Text(
                'View Outfit',
                textAlign: TextAlign.center,
                style: CustomTextStyle.robotoMediumTextStyle(
                  fontSize: 15,
                ).copyWith(
                    fontWeight: FontWeight.w400,
                    color: CustomColors.whiteColor),
              )),
        ),
        body: SingleChildScrollView(
            child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Obx(() {
            //   int selectedYear = controller.focusedDay.value.year;
            //   String selectedMonth = controller.selectedMonth.value;
            //   return Row(children: [
            //     Expanded(
            //         child: Padding(
            //       padding: const EdgeInsets.all(16.0),
            //       child: DropdownButtonFormField2<String>(
            //         key: ValueKey(
            //             '$selectedYear-$selectedMonth'), //  Force rebuild
            //         items: getAvailableMonths(selectedYear)
            //             .map((element) => DropdownMenuItem(
            //                   value: element,
            //                   child: Text(
            //                     element,
            //                     style: const TextStyle(
            //                         fontWeight: FontWeight.w500,
            //                         color: CustomColors.blackColor
            //                         /*  fontSize: 18.sp */
            //                         ),
            //                   ),
            //                 ))
            //             .toList(),
            //         value: selectedMonth,
            //         onChanged: (selectedMonth) {
            //           int index = months.indexOf(selectedMonth!);
            //           int selectedMonthIndex = index + 1;

            //           if (selectedYear == now.year &&
            //               selectedMonthIndex < now.month) {
            //             return;
            //           }

            //           controller.focusedDay.value = DateTime(
            //             selectedYear,
            //             selectedMonthIndex,
            //             controller.focusedDay.value.day,
            //           );

            //           controller.selectedMonth.value =
            //               selectedMonth; //  update here
            //           controller.update();
            //         },
            //       ),
            //     )),
            //     Expanded(
            //         child: Padding(
            //       padding: const EdgeInsets.all(16.0),
            //       child: DropdownButtonFormField2<int>(
            //         items: getAvailableYears()
            //             .map((e) => DropdownMenuItem(
            //                   value: e,
            //                   child: Text(
            //                     e.toString(),
            //                     style: const TextStyle(
            //                         fontWeight: FontWeight.w500,
            //                         color: CustomColors.blackColor
            //                         /*  fontSize: 18.sp */
            //                         ),
            //                   ),
            //                 ))
            //             .toList(),
            //         onChanged: (selectedYear) {
            //           int currentMonth = controller.focusedDay.value.month;
            //           int currentDay = controller.focusedDay.value.day;

            //           int newMonth = selectedYear == now.year
            //               ? (currentMonth < now.month
            //                   ? now.month
            //                   : currentMonth)
            //               : 1;

            //           int newDay = selectedYear == now.year &&
            //                   newMonth == now.month &&
            //                   currentDay < now.day
            //               ? now.day
            //               : currentDay;

            //           DateTime newFocusedDay =
            //               DateTime(selectedYear!, newMonth, newDay);
            //           controller.focusedDay.value = newFocusedDay;

            //           controller.selectedMonth.value = DateFormat('MMMM')
            //               .format(newFocusedDay); // 👈 update here

            //           controller.update();
            //         },
            //         value: controller.focusedDay.value.year,
            //       ),
            //     )),
            //   ]);
            // }),
            GetBuilder<UploadPostController>(builder: (controller) {
              return TableCalendar(
                firstDay: DateTime.utc(DateTime.now().year,
                    DateTime.now().month, DateTime.now().day),
                lastDay: DateTime.utc(2100, 12, 31),
                focusedDay: controller.focusedDay.value,
                calendarFormat: CalendarFormat.month,
                headerVisible: true,
                daysOfWeekHeight: 20.h,
                headerStyle: const HeaderStyle(
                    formatButtonVisible: false, titleCentered: true),
                // onFormatChanged: (format) {
                //   _calendarFormat = format;
                //   controller.update();
                // },
                // onPageChanged: (focusedDay) {
                //   controller.focusedDay.value = focusedDay;
                //   controller.selectedMonth.value =
                //       DateFormat('MMMM').format(focusedDay);
                // },
                onDaySelected: (selectedDay, focusedDay) {
                  controller.selectedDay?.value = selectedDay;
                  controller.focusedDay.value =
                      focusedDay; // update `_focusedDay` as well

                  controller.update();
                },
                selectedDayPredicate: (day) {
                  return isSameDay(controller.selectedDay?.value, day);
                },
                calendarStyle: CalendarStyle(
                  outsideDaysVisible: false,
                  isTodayHighlighted: true,
                  todayDecoration: BoxDecoration(
                    color: CustomColors.blackColor.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                  selectedDecoration: const BoxDecoration(
                    color: CustomColors.blackColor,
                    shape: BoxShape.circle,
                  ),
                  todayTextStyle: CustomTextStyle.robotoMediumTextStyle(
                      fontSize: 14, textColor: CustomColors.whiteColor),
                  selectedTextStyle: CustomTextStyle.robotoMediumTextStyle(
                      fontSize: 14, textColor: CustomColors.whiteColor),
                  defaultTextStyle: CustomTextStyle.robotoMediumTextStyle(
                          fontSize: 14, textColor: CustomColors.blackColor)
                      .copyWith(fontWeight: FontWeight.w400),
                  weekendTextStyle: CustomTextStyle.robotoMediumTextStyle(
                          fontSize: 14, textColor: CustomColors.blackColor)
                      .copyWith(fontWeight: FontWeight.w400),
                  weekNumberTextStyle: CustomTextStyle.robotoMediumTextStyle(
                          fontSize: 14, textColor: CustomColors.blackColor)
                      .copyWith(fontWeight: FontWeight.w400),
                ),
                daysOfWeekStyle: DaysOfWeekStyle(
                    dowTextFormatter: (date, locale) =>
                        DateFormat.E(locale).format(date)[0],
                    weekdayStyle: CustomTextStyle.robotoMediumTextStyle(
                        fontSize: 14, textColor: CustomColors.blackColor),
                    weekendStyle: CustomTextStyle.robotoMediumTextStyle(
                        fontSize: 14, textColor: CustomColors.blackColor)),
              );
            }),

            // SizedBox(height: 10.h),

            GetBuilder<UploadPostController>(builder: (controller) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                      'Outfit Preview on ${DateFormat('MMMM dd, yyyy').format(controller.selectedDay?.value ?? DateTime.now())}',
                      style: CustomTextStyle.robotoLightTextStyle(
                              fontSize: 14, textColor: CustomColors.blackColor)
                          .copyWith(fontWeight: FontWeight.w600)),
                  SizedBox(
                    width: 100.w,
                    child: DropdownButtonFormField2<String>(
                      isDense: true,
                      isExpanded: true,
                      value: controller.selectedTime,
                      hint: Text('Time'.tr),
                      dropdownStyleData: DropdownStyleData(
                          elevation: 5,
                          decoration: BoxDecoration(
                              color: Colors.white,
                              border:
                                  Border.all(color: const Color(0xff050315)),
                              borderRadius: BorderRadius.circular(10.sp))),
                      iconStyleData: const IconStyleData(
                          icon: Icon(Icons.keyboard_arrow_down),
                          iconDisabledColor: CustomColors.primaryColor,
                          iconEnabledColor: CustomColors.primaryColor),
                      items: controller.timeList
                          .map((item) => DropdownMenuItem(
                                value: item,
                                child: Text(
                                  item.capitalizeFirst ?? "",
                                  style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      color: CustomColors.blackColor,
                                      fontSize: 11.sp),
                                ),
                              ))
                          .toList(),
                      onChanged: (newValue) {
                        controller.selectedTime = newValue;
                        controller.update();
                      },
                      autovalidateMode: AutovalidateMode.onUnfocus,
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                        // The decoration to apply to the field
                        focusColor: CustomColors.priceColor,
                        border: OutlineInputBorder(
                            borderSide:
                                const BorderSide(color: Color(0xff050315)),
                            borderRadius: BorderRadius.circular(20.sp)),
                        focusedBorder: OutlineInputBorder(
                          borderSide:
                              const BorderSide(color: Color(0xff050315)),
                          borderRadius: BorderRadius.circular(20.sp),
                        ),
                      ),
                    ),
                  )
                ],
              ).paddingSymmetric(horizontal: 20.w);
            }),
            const SizedBox(height: 10),
            GetBuilder<UploadPostController>(builder: (controller) {
              return outfit != null
                  ? Container(
                      decoration: BoxDecoration(
                          border: Border.all(color: Colors.black, width: 0.4)),
                      child: outfit?.outfitImage == null
                          ? Container(
                              height: 200.h,
                              width: double.infinity,
                              color: Colors.grey.withOpacity(0.4),
                              child: const Icon(
                                Icons.cancel_outlined,
                                color: Colors.grey,
                              ),
                            )
                          : Image.network(
                              outfit!.outfitImage!,
                              fit: BoxFit.fill,
                              height: MediaQuery.of(context).size.height / 3,
                              width: double.infinity,
                              loadingBuilder:
                                  (context, child, loadingProgress) {
                                if (loadingProgress == null) {
                                  return child;
                                } else {
                                  return Container(
                                      height:
                                          MediaQuery.of(context).size.height /
                                              3,
                                      width: double.infinity,
                                      color: Colors.grey.withOpacity(0.4),
                                      child: loader(color: Colors.black));
                                }
                              },
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  height:
                                      MediaQuery.of(context).size.height / 3,
                                  width: double.infinity,
                                  color: Colors.grey.withOpacity(0.4),
                                  child: const Icon(
                                    Icons.cancel_outlined,
                                    color: Colors.grey,
                                  ),
                                );
                              },
                            ),
                    )
                  : Container(
                      height: MediaQuery.of(context).size.height / 3,
                      width: double.infinity,
                      color: Colors.grey,
                      child: GestureDetector(
                        onTap: () {
                          Get.to(() => const AllOutFitScreen());
                        },
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: Colors.white, width: 2)),
                              child: Icon(
                                Icons.add,
                                size: 30.sp,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(
                              height: 5,
                            ),
                            Text(
                              "Add Outfit",
                              style: CustomTextStyle.robotoMediumTextStyle(
                                  fontSize: 15, textColor: Colors.white),
                            )
                          ],
                        ),
                      ),
                    );
            }),
            GetBuilder<UploadPostController>(builder: (controller) {
              return ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white,
                          minimumSize: Size(double.infinity, 35.h)),
                      onPressed: outfit == null
                          ? null
                          : () async {
                              if (controller.selectedTime == null) {
                                CustomSnackbars.showInfoSnackbar(
                                    "Please select time");
                                return;
                              }
                              if (widget.clientId != null) {
                                final inboxController =
                                    Get.put(InboxController());
                                if (getUserData().isStylist!) {
                                  await inboxController
                                      .getAllStylistWorkByClient(
                                          widget.clientId!);
                                }

                                if (inboxController.stylistWork != null &&
                                    getUserData().isStylist!) {
                                  if (inboxController
                                          .stylistWork
                                          ?.stylistWorks?[0]
                                          ?.userScheduledOutfits
                                          ?.length ==
                                      inboxController
                                          .stylistWork
                                          ?.stylistWorks?[0]
                                          ?.totalScheduledOutfits) {
                                    CustomSnackbars.showInfoSnackbar(
                                        "You have already scheduled ${inboxController.stylistWork?.stylistWorks?[0]?.totalScheduledOutfits} outfits.");
                                    return;
                                  }
                                }

                                controller.scheduleOutfit(
                                    outfit?.id, widget.clientId);
                              } else {
                                controller.scheduleOutfit(
                                    outfit?.id, widget.clientId);
                              }
                            },
                      child: controller.isScheduleOutfitLoading
                          ? loader()
                          : Text(
                              "Schedule Outfit",
                              style: CustomTextStyle.robotoMediumTextStyle(
                                  fontSize: 14),
                            ))
                  .paddingSymmetric(horizontal: 15.w, vertical: 10.h);
            })
          ],
        )));
  }
}
