// ignore_for_file: must_be_immutable

import 'package:defalcor/constant/constant.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../constant/base_image_network.dart';
import '../../../utils/custom_colors.dart';
import '../../../utils/text_style.dart';
import '../screen/coupun_details.dart';
import '../controller/inbox_controller.dart';

class CouponTabWidget extends StatefulWidget {
  final int categoryId;
  const CouponTabWidget({super.key, required this.categoryId});

  @override
  State<CouponTabWidget> createState() => _ForYouTabState();
}

class _ForYouTabState extends State<CouponTabWidget> {
  final controller = Get.find<InboxController>();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.getAllCouponsByCategoryId(categoryId: widget.categoryId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<InboxController>(builder: (controller) {
      if (controller.isAllCouponsLoading) {
        return Center(
          child: loader(color: Colors.black),
        );
      }
      if (controller.coupons?.coupons == null ||
          controller.coupons!.coupons!.isEmpty) {
        return const Center(
          child: Text("No Coupon"),
        );
      }

      return ListView.separated(
          separatorBuilder: (context, index) => SizedBox(
                height: 10.h,
              ),
          shrinkWrap: true,
          itemCount: controller.coupons?.coupons?.length ?? 0,
          padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 20.w),
          itemBuilder: (context, index) {
            final item = controller.coupons?.coupons?[index];
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  onTap: () => Get.to(() => CouponDetails(couponId: item!.id!)),
                  leading: SizedBox(
                    height: 45,
                    width: 45,
                    child: Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        Container(
                            decoration: const BoxDecoration(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(5)),
                                color: CustomColors.backGroundColor),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: BaseImageNetwork(
                                  link: item?.brand?.brandLogo ?? '',
                                  boxShape: BoxShape.rectangle,
                                  height: 45,
                                  width: 45,
                                  fit: BoxFit.fill,
                                  errorWidget:
                                      const Icon(Icons.error, size: 30)),
                            )),
                      ],
                    ),
                  ),
                  title: Text(
                    "${(item?.couponTitle ?? '').capitalizeFirst!} ",
                    style: CustomTextStyle.robotoRegularTextStyle(
                            fontSize: 14, textColor: CustomColors.blackColor)
                        .copyWith(fontWeight: FontWeight.w400),
                  ),
                  subtitle: Text(
                    (item?.couponDescription ?? '').capitalizeFirst!,
                    style: CustomTextStyle.robotoRegularTextStyle(
                            fontSize: 10, textColor: CustomColors.textGreyColor)
                        .copyWith(fontWeight: FontWeight.w400),
                  ),
                  trailing: const Icon(
                    Icons.remove_red_eye_outlined,
                    color: CustomColors.textGreyColor,
                  ),
                ),
                const Divider(
                  thickness: 1.0,
                  color: CustomColors.backGroundColor,
                ),
                Text(
                  item!.isActive! ? "" : "Expired",
                  style: const TextStyle(color: Colors.red),
                )
              ],
            );
          });
    });
  }
}
