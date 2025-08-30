import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/modules/inbox/controller/inbox_controller.dart';
import 'package:defalcor/modules/upload_post/controller/upload_post_controller.dart';
import 'package:defalcor/services/services.dart';
import 'package:defalcor/utils/custom_snackbar.dart';
import 'package:defalcor/utils/images_path.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../utils/text_style.dart';

class ScheduledOutfitByStylist extends StatefulWidget {
  final int stylistWorkId;
  final String workStatus;

  const ScheduledOutfitByStylist(
      {super.key, required this.stylistWorkId, required this.workStatus});

  @override
  State<ScheduledOutfitByStylist> createState() =>
      ScheduledOutfitByStylistState();
}

class ScheduledOutfitByStylistState extends State<ScheduledOutfitByStylist> {
  final controller = Get.find<UploadPostController>();
  final inboxController = Get.find<InboxController>();
  @override
  void initState() {
    super.initState();
    controller.getScheduledOutfitByWorkId(widget.stylistWorkId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Scheduled Outfit By Stylist",
          style: CustomTextStyle.robotoSemiBoldTextStyle(fontSize: 18),
        ),
        backgroundColor: Colors.white,
        scrolledUnderElevation: 0,
      ),
      body: GetBuilder<UploadPostController>(builder: (controller) {
        if (controller.isScheduledOutfitByWorkIdLoading) {
          return Center(child: loader(color: Colors.black));
        }
        if (controller.outfitByWorkId?.userScheduledOutfits?.isEmpty ?? true) {
          return const Center(child: Text("No outfit has been Shceduled."));
        }
        return ListView.separated(
          padding: EdgeInsets.symmetric(horizontal: 10.w),
          shrinkWrap: true,
          itemCount:
              controller.outfitByWorkId?.userScheduledOutfits?.length ?? 0,
          itemBuilder: (context, i0) {
            final item0 = controller.outfitByWorkId?.userScheduledOutfits?[i0];
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                    DateFormat('MMM dd, yyyy').format(
                        DateTime.parse(item0!.scheduledDate!).toLocal()),
                    style:
                        CustomTextStyle.robotoSemiBoldTextStyle(fontSize: 18)),
                Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    Container(
                      height: 100.h,
                      width: double.infinity,
                      color: Colors.grey.withOpacity(0.2),
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        runAlignment: WrapAlignment.center,
                        alignment: WrapAlignment.center,
                        runSpacing: 20.w,
                        spacing: 20.w,
                        children: List.generate(
                            item0.userOutfit?.userClothingOutfits?.length ?? 0,
                            (int i1) {
                          final item1 =
                              item0.userOutfit?.userClothingOutfits?[i1];
                          return Image.network(
                            item1?.userClothing?.clothingImage ?? "",
                            fit: BoxFit.fill,
                            height: 40.h,
                            width: 40.h,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) {
                                return child;
                              } else {
                                return Container(
                                    height: 40.h,
                                    width: 40.h,
                                    color: Colors.grey.withOpacity(0.4),
                                    child: loader(color: Colors.black));
                              }
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                height: 40.h,
                                width: 40.h,
                                color: Colors.grey.withOpacity(0.4),
                                child: const Icon(
                                  Icons.cancel_outlined,
                                  color: Colors.grey,
                                ),
                              );
                            },
                          );
                        }),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        widget.workStatus != "completed"
                            ? IconButton(
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                style: IconButton.styleFrom(),
                                onPressed: () async {
                                  Map<String, dynamic> body = {
                                    "stylist_id": item0.stylistId,
                                    "stylist_work_id": widget.stylistWorkId,
                                    "user_scheduled_outfit_ids": [item0.id]
                                  };
                                  final response = await Services
                                      .removeOutfitFromStylistWork(body);
                                  if (response.statusCode == 200 ||
                                      response.statusCode == 201) {
                                    controller.getScheduledOutfitByWorkId(
                                        widget.stylistWorkId);

                                    CustomSnackbars.showSuccessSnackbar(
                                        response.data["message"]);
                                  } else {
                                    CustomSnackbars.showErrorSnackbar(
                                        response.data["message"]);
                                  }
                                },
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ))
                            : const Offstage(),
                        SvgPicture.asset(ImagesPath.stylist)
                      ],
                    )
                  ],
                )
              ],
            );
          },
          separatorBuilder: (context, index) => SizedBox(
            height: 20.h,
          ),
        );
      }),
    );
  }
}
