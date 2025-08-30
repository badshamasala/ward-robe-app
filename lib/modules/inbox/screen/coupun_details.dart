import 'package:defalcor/constant/base_image_network.dart';
import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/utils/custom_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../constant/custom_appbar.dart';
import '../../../utils/text_style.dart';
import '../controller/inbox_controller.dart';

class CouponDetails extends StatefulWidget {
  final int couponId;

  const CouponDetails({super.key, required this.couponId});

  @override
  State<CouponDetails> createState() => CouponDetailsState();
}

class CouponDetailsState extends State<CouponDetails> {
  final controller = Get.find<InboxController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.getCouponDetail(widget.couponId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: CustomAppBar(
          title: 'Coupon details',
          leadingIcon: '',
          isProfilePic: false,
          isBackBtnOnPressed: () {
            Navigator.of(context).pop();
          },
          trailingOnPressed: () {},
          onPressed: () {},
        ),
        body: GetBuilder<InboxController>(builder: (controller) {
          if (controller.isCouponDetailLoading) {
            return Center(
              child: loader(color: Colors.black),
            );
          }
          if (controller.coupon?.coupon == null) {
            return const Center(
              child: Text("No Coupon"),
            );
          }
          final couponDetail = controller.coupon?.coupon;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
            child: Column(
              children: [
                const SizedBox(
                  height: 20,
                ),
                Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                      color: CustomColors.couponDetailsBG,
                      boxShadow: [
                        BoxShadow(
                          color: CustomColors.textGreyColor,
                          spreadRadius: 0.9,
                          blurRadius: 5.0,
                        ),
                      ]),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                                decoration: const BoxDecoration(
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(5)),
                                    color: CustomColors.backGroundColor),
                                child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: BaseImageNetwork(
                                            link: couponDetail
                                                    ?.brand?.brandLogo ??
                                                '',
                                            boxShape: BoxShape.rectangle,
                                            height: 70,
                                            width: 70,
                                            fit: BoxFit.fill,
                                            errorWidget: const Icon(Icons.error,
                                                size: 30))
                                        .marginOnly(left: 0))),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${couponDetail?.couponDiscount}',
                                  style:
                                      CustomTextStyle.robotoSemiBoldTextStyle(
                                              fontSize: 22,
                                              textColor:
                                                  CustomColors.blackColor)
                                          .copyWith(
                                              fontWeight: FontWeight.w400),
                                ),
                                Row(
                                  children: [
                                    Text(
                                      'Code - ',
                                      style:
                                          CustomTextStyle.robotoMediumTextStyle(
                                                  fontSize: 16,
                                                  textColor:
                                                      CustomColors.blackColor)
                                              .copyWith(
                                                  fontWeight: FontWeight.w400),
                                    ),
                                    Text(
                                      '${couponDetail?.couponCode}',
                                      style:
                                          CustomTextStyle.robotoMediumTextStyle(
                                                  fontSize: 16,
                                                  textColor: CustomColors
                                                      .textGreyColor)
                                              .copyWith(
                                                  fontWeight: FontWeight.w400),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(
                          height: 20,
                        ),
                        Text(
                          '${couponDetail?.couponTitle}',
                          textAlign: TextAlign.start,
                          style: CustomTextStyle.robotoSemiBoldTextStyle(
                                  fontSize: 18,
                                  textColor: CustomColors.blackColor)
                              .copyWith(fontWeight: FontWeight.w400),
                        ),
                        const SizedBox(
                          height: 20,
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              couponDetail?.couponDescription ?? '',
                              style: CustomTextStyle.robotoMediumTextStyle(
                                      fontSize: 16,
                                      textColor: CustomColors.blackColor)
                                  .copyWith(fontWeight: FontWeight.w400),
                            ),
                          ],
                        ),
                        const SizedBox(
                          height: 20,
                        ),
                        Text(
                          'Valid until ${couponDetail?.validTill}',
                          style: CustomTextStyle.robotoMediumTextStyle(
                                  fontSize: 16,
                                  textColor: CustomColors.textGreyColor)
                              .copyWith(fontWeight: FontWeight.w400),
                        )
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }));
  }
}
