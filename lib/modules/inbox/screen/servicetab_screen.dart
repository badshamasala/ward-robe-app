// ignore_for_file: use_build_context_synchronously

import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/modules/inbox/screen/coupon_screen.dart';
import 'package:defalcor/modules/inbox/screen/purchase_screen.dart';
import 'package:defalcor/modules/inbox/screen/sales_screen.dart';
import 'package:defalcor/modules/inbox/screen/suggestion_screen.dart';
import 'package:defalcor/routes/route_name.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/images_path.dart';
import '../../upload_post/widget/comman_method.dart';

class ServiceTabScreen extends StatefulWidget {
  const ServiceTabScreen({super.key});

  @override
  State<ServiceTabScreen> createState() => ServiceTabScreenState();
}

class ServiceTabScreenState extends State<ServiceTabScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
          child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            (getUserData().isStylist ?? false)
                ? cardViewWidget(
                    image: ImagesPath.orderIcon,
                    title: 'Clients',
                    onTap: () {
                      Get.toNamed(RouteName.clientScreen);
                    })
                : const Offstage(),
            (getUserData().isStylist == false)
                ? cardViewWidget(
                    image: ImagesPath.stylist,
                    title: 'Stylists',
                    onTap: () {
                      Get.toNamed(RouteName.stylistScreen);
                    })
                : const Offstage(),
          ]),
          const SizedBox(height: 20),
          Row(children: [
            cardViewWidget(
                image: "assets/images/dollar.svg",
                title: 'Sales',
                height: 30,
                width: 30,
                onTap: () {
                  Get.to(() => const SalesScreen());
                }),
            const SizedBox(width: 20),
            cardViewWidget(
                image: "assets/images/shop-bag.svg",
                title: 'Purchases',
                onTap: () {
                  Get.to(() => const PurchaseScreen());
                })
          ]),
          const SizedBox(height: 20),
          Row(children: [
            cardViewWidget(
                image: ImagesPath.suggestionIcon,
                title: 'Suggestion',
                onTap: () {
                  Get.to(() => const SuggestionScreen());
                }),
            const SizedBox(width: 20),
            cardViewWidget(
                image: ImagesPath.discountIcon,
                title: 'Coupon',
                onTap: () {
                  Get.to(() => const CouponScreen());
                })
          ]),
        ],
      ).marginOnly(left: 20, right: 20)),
    );
  }
}
