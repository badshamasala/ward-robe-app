import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/modules/home/controller/home_controller.dart';
import 'package:defalcor/utils/custom_colors.dart';
import 'package:defalcor/utils/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../constant/custom_appbar.dart';

class NotificationListScreen extends StatefulWidget {
  const NotificationListScreen({super.key});

  @override
  State<NotificationListScreen> createState() => NotificationListScreenState();
}

class NotificationListScreenState extends State<NotificationListScreen> {
  final controller = Get.find<HomeController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.getAllNotification();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Notification',
        leadingIcon: '',
        isProfilePic: false,
        isBackBtnOnPressed: () {
          Navigator.of(context).pop();
        },
        trailingOnPressed: () {},
        onPressed: () {},
      ),
      body: GetBuilder<HomeController>(builder: (controller) {
        if (controller.isNotificationLoading) {
          return Center(child: loader(color: Colors.black));
        }
        if (controller.notification?.notifications == null ||
            (controller.notification!.notifications!.isEmpty)) {
          return Center(
              child: Text(
            "You dont have any Notification!",
            style: CustomTextStyle.robotoSemiBoldTextStyle(fontSize: 20),
          ));
        }
        return ListView.separated(
          separatorBuilder: (context, index) => SizedBox(
            height: 10.h,
          ),
          padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 20.h),
          itemCount: controller.notification?.notifications?.length ?? 0,
          itemBuilder: (context, index) {
            final item = controller.notification?.notifications?[index];

            return ListTile(
                onTap: () {},
                tileColor: CustomColors.pageBackground,
                title: Text(
                  item?.message ?? "",
                  style: CustomTextStyle.robotoMediumTextStyle(fontSize: 14),
                ),
                subtitle: Text(item?.title ?? ""),
                trailing: Text(DateFormat(" dd MMM \n hh:mm a")
                    .format(DateTime.parse(item!.createdAt!).toLocal())));
          },
        );
      }),
    );
  }
}
