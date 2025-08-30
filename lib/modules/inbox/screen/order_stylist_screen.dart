/* import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import '../../../common/base_image_network.dart';
import '../../../common/custom_appbar.dart';
import '../../../utils/custom_colors.dart';
import '../../../utils/text_style.dart';
import '../../../utils/utils_method.dart';
import '../controller/inbox_controller.dart';

class OrderStylishScreen extends StatefulWidget {
  const OrderStylishScreen({super.key});

  @override
  State<OrderStylishScreen> createState() => OrderStylishScreenState();
}

class OrderStylishScreenState extends State<OrderStylishScreen> {
  final controller = Get.find<InboxController>();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      getStyListMethod(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Styler',
        leadingIcon: '',
        isProfilePic: true,
        isPayShow: false,
        isBackBtnOnPressed: () {
          Navigator.of(context).pop();
        },
        trailingOnPressed: () {},
        onPressed: () {},
      ),
      body: SmartRefresher(
          enablePullDown: true,
          enablePullUp: true,
          onRefresh: () async {
            try {
              controller.refreshStyListCtr.resetNoData();
              // var map = <String, dynamic>{};
              // await controller.getMailDashBoardData(context, map,isRefresh: true);
              controller.refreshStyListCtr.refreshCompleted();
            } catch (e) {
              Get.back();
              controller.refreshStyListCtr.refreshFailed();
            }
          },
          onLoading: () async {
            // controller.currentPage++;
            // try {
            // await controller.getFavoriteList(context, {}, isShowLoader: false);
            // if (controller.favoriteListItems.length >= controller.totalPages) {
            // controller.refreshUsrPrfDBordCtr.loadNoData();
            // } else {
            // controller.refreshUsrPrfDBordCtr.loadComplete();
            // }
            // } catch (e) {
            // // controller.currentPage--;
            // controller.refreshUsrPrfDBordCtr.loadFailed();
            // }
          },
          // header: const WaterDropHeader(),
          footer: const ClassicFooter(),
          controller: controller.refreshStyListCtr,
          child: Obx(() => controller.styUserList.isNotEmpty
              ? ListView.builder(
                  physics: const ScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: controller.styUserList.length,
                  itemBuilder: (context, index) {
                    return InkWell(
                        onTap: () {
                          // Get.to(() => const ChatPaymentScreen());
                        },
                        child: Column(
                          children: [
                            Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 10),
                                child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      SizedBox(
                                        height: 45,
                                        width: 45,
                                        // decoration: BoxDecoration(
                                        //     shape: BoxShape.circle,
                                        //     // image: DecorationImage(
                                        //     //     image:
                                        //     //     NetworkImage(
                                        //     //         controller.posts[index]['profileImg']),
                                        //     //     fit: BoxFit.cover)
                                        // ),
                                        child: Stack(
                                          alignment: Alignment.center,
                                          children: <Widget>[
                                            Container(
                                              width: 43.0,
                                              height: 43.0,
                                              decoration: const BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color:
                                                      CustomColors.storeColor),
                                            ),
                                            Container(
                                              width: 40.0,
                                              height: 40.0,
                                              decoration: const BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: Colors.white),
                                            ),
                                            BaseImageNetwork(
                                                link: controller
                                                        .styUserList[index]
                                                        .profile ??
                                                    '',
                                                boxShape: BoxShape.circle,
                                                height: 45,
                                                width: 45,
                                                fit: BoxFit.cover,
                                                borderRadius: 100,
                                                errorWidget: Icon(
                                                    controller
                                                                .styUserList[
                                                                    index]
                                                                .gender
                                                                ?.toLowerCase() ==
                                                            'male'
                                                        ? Icons.person
                                                        : Icons.person_2,
                                                    size: 30)),
                                            // ClipOval(
                                            //   child: Image.asset(
                                            //     ImagesPath.store1,
                                            //     fit: BoxFit.cover,
                                            //     width: 43.0,
                                            //   ),
                                            // ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(
                                        width: 10,
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            (controller.styUserList[index]
                                                        .name ??
                                                    '')
                                                .capitalizeFirst!,
                                            style: CustomTextStyle
                                                    .robotoSemiBoldTextStyle(
                                                        fontSize: 16,
                                                        textColor: CustomColors
                                                            .blackColor)
                                                .copyWith(
                                                    fontWeight:
                                                        FontWeight.w400),
                                          ),
                                          // Text(
                                          //   'Started following you. 10:04 AM',
                                          //   style: CustomTextStyle
                                          //           .robotoRegularTextStyle(
                                          //               fontSize: 14,
                                          //               textColor: CustomColors
                                          //                   .textGreyColor)
                                          //       .copyWith(
                                          //           fontWeight:
                                          //               FontWeight.w400),
                                          // ),
                                        ],
                                      ),
                                      const Spacer(),
                                      const Icon(
                                        Icons.remove_red_eye_outlined,
                                        color: CustomColors.textGreyColor,
                                      )
                                    ])),
                            PreferredSize(
                              preferredSize: const Size.fromHeight(4.0),
                              child: Container(
                                color: CustomColors.backGroundColor,
                                height: 1.5,
                                width: mediaQueryWidth(context, 1),
                              ),
                            )
                          ],
                        ));
                  })
              : noRecordAvailable(msg: 'No User Found!', fontSize: 22))),
    );
  }
}

extension HelperCalls on OrderStylishScreenState {
  void getStyListMethod(context) async {
    var map = <String, dynamic>{};
    try {
      await controller.getOrderStyList(context, map, isRefresh: false);
    } catch (e) {
      myCustomErrorToast(e, context);
      Navigator.pop(context);
    }
  }
}
 */