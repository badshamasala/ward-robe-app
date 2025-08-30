// ignore_for_file: must_be_immutable

import 'package:defalcor/constant/custom_appbar.dart';
import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/models/get_all_stylists_of_client.dart';
import 'package:defalcor/modules/chat/screen/chat_page.dart';
import 'package:defalcor/modules/inbox/controller/inbox_controller.dart';
import 'package:defalcor/modules/inbox/screen/receipt_view.dart';
import 'package:defalcor/modules/inbox/screen/scheduled_outfit_by_stylist.dart';
import 'package:defalcor/modules/upload_post/screen/wardrode_list_screen.dart';
import 'package:defalcor/services/services.dart';
import 'package:defalcor/utils/custom_colors.dart';
import 'package:defalcor/utils/custom_snackbar.dart';
import 'package:defalcor/utils/images_path.dart';
import 'package:defalcor/utils/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class StylistWorkOrders extends StatefulWidget {
  final bool isToShowWardrobe;
  CommonModal? item;
  StylistWorkOrders(
      {super.key, required this.isToShowWardrobe, required this.item});

  @override
  State<StylistWorkOrders> createState() => _StylistWorkOrdersState();
}

class _StylistWorkOrdersState extends State<StylistWorkOrders> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        leadingIcon: "",
        title: widget.item!.username!,
        isBackBtnOnPressed: () {
          Get.back();
        },
        trailingOnPressed: () {},
        onPressed: () {},
      ),
      body: GetBuilder<InboxController>(builder: (controller) {
        if (controller.isStylistWorkLoading) {
          return Center(child: loader(color: Colors.black));
        }

        final isStylist = getUserData().isStylist ?? false;
        final workStatus = controller.stylistWork?.stylistWorks?[0]?.workStatus;
        final isConfirmed = workStatus == "confirmed";
        final stylistWorkId = controller.stylistWork?.stylistWorks?[0]?.id;

// Determine if button should be enabled
        final isButtonEnabled =
            (isStylist && !isConfirmed) || (!isStylist && isConfirmed);
        Future<void> handleConfirm() async {
          if (getUserData().isStylist!) {
            await controller.getAllStylistWorkByClient(widget.item!.id!);
          } else {
            await controller.getAllStylistWorkByStylist(widget.item!.id!);
          }
          if (controller.stylistWork?.stylistWorks?[0]?.totalScheduledOutfits !=
              controller.stylistWork?.stylistWorks?[0]?.userScheduledOutfits
                  ?.length) {
            CustomSnackbars.showInfoSnackbar(
                "You have not scheduled ${controller.stylistWork?.stylistWorks?[0]?.totalScheduledOutfits} outfits.");
            return;
          }
          Map<String, dynamic> body = {
            "work_status": isStylist ? "confirmed" : "completed",
            "user_id": isStylist ? null : getUserId(),
            "stylist_id": isStylist ? getUserId() : null,
            "stylist_work_id": stylistWorkId,
          };

          final response = await Services.updateStylistWork(body);
          Get.back();

          final message = response.data["message"];
          if (response.statusCode == 200 || response.statusCode == 201) {
            CustomSnackbars.showSuccessSnackbar(message);
          } else {
            CustomSnackbars.showErrorSnackbar(message);
          }
        }

        return ListView(
          children: [
            SizedBox(
              height: 20.h,
            ),
            Text(
              "Stylist Work Orders",
              style: CustomTextStyle.robotoMediumTextStyle(fontSize: 18),
              textAlign: TextAlign.center,
            ),
            SizedBox(
              height: 20.h,
            ),
            Row(
                mainAxisAlignment: widget.isToShowWardrobe
                    ? MainAxisAlignment.spaceEvenly
                    : MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () {
                      Get.to(() => ChatPage(
                            isSaleChat: false,
                            receiverId: widget.item!.id!,
                            postId: null,
                            receiverName: widget.item!.username,
                            profilePicture: widget.item!.profilePicture,
                            postUserId: null,
                            isStylist: widget.item!.isStylist!,
                          ));
                    },
                    child: SvgPicture.asset(
                      ImagesPath.chatIC,
                      height: 42,
                      width: 42,
                    ),
                  ),
                  widget.isToShowWardrobe
                      ? GestureDetector(
                          onTap: () {
                            if (controller.stylistWork?.stylistWorks?[0]
                                    ?.userScheduledOutfits?.length ==
                                controller.stylistWork?.stylistWorks?[0]
                                    ?.totalScheduledOutfits) {
                              CustomSnackbars.showInfoSnackbar(
                                  "You have already scheduled ${controller.stylistWork?.stylistWorks?[0]?.totalScheduledOutfits} outfits.");
                              return;
                            }

                            if (controller.stylistWork?.stylistWorks?[0]
                                        ?.workStatus ==
                                    "accepted" ||
                                controller.stylistWork?.stylistWorks?[0]
                                        ?.workStatus ==
                                    "confirmed") {
                              Get.to(() =>
                                  WardrobeScreen(clientId: widget.item!.id));
                            } else {
                              CustomSnackbars.showInfoSnackbar(
                                  "There is no accepted order as of now.",
                                  title: "Access Denied");
                            }
                          },
                          child: SvgPicture.asset(ImagesPath.wardRopIC1))
                      : const Offstage(),
                ]),
            ListView.separated(
              shrinkWrap: true,
              separatorBuilder: (context, index) => SizedBox(
                height: 10.h,
              ),
              padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 20.h),
              itemCount: controller.stylistWork?.stylistWorks?.length ?? 0,
              itemBuilder: (context, index) {
                final item = controller.stylistWork?.stylistWorks?[index];

                return Container(
                  color: CustomColors.pageBackground,
                  child: Column(
                    children: [
                      ListTile(
                          onTap: () {
                            Get.to(() => ScheduledOutfitByStylist(
                                  stylistWorkId: item.id!,
                                  workStatus: item.workStatus!,
                                ));
                          },
                          tileColor: CustomColors.pageBackground,
                          leading: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Icon(
                                item?.workStatus == "completed"
                                    ? Icons.check_circle_outline
                                    : Icons.hourglass_bottom,
                                color: Colors.green,
                              ),
                              item?.workStatus == "completed"
                                  ? GestureDetector(
                                      onTap: () {
                                        Get.to(() => ReceiptView(item: item));
                                      },
                                      child: const Icon(
                                        Icons.attachment_rounded,
                                        color: Colors.grey,
                                      ),
                                    )
                                  : const Offstage(),
                            ],
                          ),
                          subtitle: Text("Status : ${item?.workStatus}"),
                          title: Text(DateFormat("dd MMM hh:mm a").format(
                              DateTime.parse(item!.createdAt!).toLocal())),
                          trailing: SizedBox(
                            width: 80.w,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    SvgPicture.asset(
                                      ImagesPath.wardRopIC1,
                                      height: 20,
                                      width: 20,
                                    ),
                                    const SizedBox(
                                      width: 10,
                                    ),
                                    Text(
                                      "${item.totalScheduledOutfits}",
                                      style:
                                          CustomTextStyle.robotoMediumTextStyle(
                                              fontSize: 15),
                                    ),
                                  ],
                                ),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    const Icon(Icons.monetization_on_outlined),
                                    const SizedBox(
                                      width: 10,
                                    ),
                                    Text(
                                      "${item.workAmount}",
                                      style:
                                          CustomTextStyle.robotoMediumTextStyle(
                                              fontSize: 15),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          )),
                      index == 0
                          ? ElevatedButton(
                              onPressed: isButtonEnabled ? handleConfirm : null,
                              style: ElevatedButton.styleFrom(
                                minimumSize: Size(double.infinity, 25.h),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30.sp)),
                                backgroundColor: CustomColors.blackColor,
                                foregroundColor: Colors.white,
                              ),
                              child: Text(
                                "Confirm",
                                style: CustomTextStyle.robotoMediumTextStyle(
                                    fontSize: 14, textColor: Colors.white),
                              ))
                          : const Offstage()
                    ],
                  ),
                );
              },
            ),
          ],
        );
      }),
    );
  }
}
