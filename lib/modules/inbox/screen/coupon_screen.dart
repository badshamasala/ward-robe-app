// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../constant/custom_appbar.dart';
import '../../../utils/custom_colors.dart';
import '../../../utils/text_style.dart';
import '../controller/inbox_controller.dart';
import '../widget/coupon_tab_widget.dart';

class CouponScreen extends StatefulWidget {
  const CouponScreen({super.key});

  @override
  State<CouponScreen> createState() => CouponScreenState();
}

class CouponScreenState extends State<CouponScreen>
    with SingleTickerProviderStateMixin {
  final controller = Get.find<InboxController>();
  // late TabController _tabController;

  @override
  void initState() {
    super.initState();
    // _tabController = TabController(length: 4, vsync: this);
    controller.getCouponCategories();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<InboxController>(builder: (controller) {
      if (controller.couponCategories == null) {
        return Scaffold(
            backgroundColor: Colors.white,
            appBar: CustomAppBar(
              title: 'Coupon',
              leadingIcon: '',
              isProfilePic: false,
              isBackBtnOnPressed: () {
                Navigator.of(context).pop();
              },
              trailingOnPressed: () {},
              onPressed: () {},
            ),
            body: const Center(
              child: Text("No coupon"),
            ));
      }
      return DefaultTabController(
        length: controller.couponCategories?.couponCategories?.length ?? 0,
        initialIndex: 0,
        child: Scaffold(
            appBar: CustomAppBar(
              title: 'Coupon',
              leadingIcon: '',
              isProfilePic: false,
              isBackBtnOnPressed: () {
                Navigator.of(context).pop();
              },
              trailingOnPressed: () {},
              onPressed: () {},
            ),
            body: Column(
              children: [
                TabBar(
                    isScrollable: true,
                    padding: EdgeInsets.zero,
                    indicatorPadding: EdgeInsets.zero,
                    tabAlignment: TabAlignment.start,
                    indicatorColor: Colors.black,
                    indicatorWeight: 0.1,
                    tabs:
                        controller.couponCategories!.couponCategories!.map((e) {
                      return Tab(
                          child: Text(
                        '${e?.couponCategory}',
                        style: CustomTextStyle.robotoRegularTextStyle(
                                fontSize: 16,
                                textColor: CustomColors.blackColor)
                            .copyWith(fontWeight: FontWeight.w500),
                      ));
                    }).toList()),
                Expanded(
                  child: TabBarView(
                    children: List.generate(
                      controller.couponCategories?.couponCategories?.length ??
                          0,
                      (int index) {
                        return CouponTabWidget(
                          categoryId: controller
                              .couponCategories!.couponCategories![index]!.id!,
                        );
                      },
                    ),
                  ),
                )
              ],
            )),
        // ),
      );
    });
  }
}
