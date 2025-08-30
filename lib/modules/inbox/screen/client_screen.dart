import 'package:defalcor/constant/custom_appbar.dart';
import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/modules/inbox/controller/inbox_controller.dart';
import 'package:defalcor/modules/inbox/screen/stylist_work_order.dart';
import 'package:defalcor/utils/custom_colors.dart';
import 'package:defalcor/utils/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class ClientScreen extends StatefulWidget {
  const ClientScreen({super.key});

  @override
  State<ClientScreen> createState() => _ClientScreenState();
}

class _ClientScreenState extends State<ClientScreen> {
  final controller = Get.find<InboxController>();
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    controller.getAllClientsOfStylist();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        leadingIcon: "",
        title: "Clients",
        isBackBtnOnPressed: () {
          Get.back();
        },
        trailingOnPressed: () {},
        onPressed: () {},
        isProfilePic: false,
      ),
      body: GetBuilder<InboxController>(builder: (controller) {
        if (controller.isClientsOfStylistLoading) {
          return Center(child: loader(color: Colors.black));
        }
        if (controller.clients?.clients?.isEmpty ?? true) {
          return Center(
              child: Text(
            "You dont have any clients !",
            style: CustomTextStyle.robotoSemiBoldTextStyle(fontSize: 20),
          ));
        }
        return ListView.separated(
          separatorBuilder: (context, index) => SizedBox(
            height: 10.h,
          ),
          padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 20.h),
          itemCount: controller.clients?.clients?.length ?? 0,
          itemBuilder: (context, index) {
            final item = controller.clients?.clients?[index];

            return ListTile(
              onTap: () {
                controller.getAllStylistWorkByClient(item!.id!);
                Get.to(() => StylistWorkOrders(
                      isToShowWardrobe: true,
                      item: item,
                    ));
              },
              tileColor: CustomColors.pageBackground,
              leading: CircleAvatar(
                radius: 14.sp,
                backgroundColor: Colors.black,
                backgroundImage: NetworkImage(
                  item?.profilePicture ?? "",
                  // Ensures the image fits within the circle without being cropped
                ),
              ),
              title: Text(item?.username ?? ""),
              // trailing: item!.isSaleChat!
              //     ? const Icon(Icons.monetization_on_outlined)
              //     : const Offstage(),
            );
          },
        );
      }),
    );
  }
}
