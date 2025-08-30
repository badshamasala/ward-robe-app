import 'package:defalcor/constant/custom_appbar.dart';
import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/modules/profile/controller/profile_controller.dart';
import 'package:defalcor/utils/custom_colors.dart';
import 'package:defalcor/utils/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class Bankdetails extends StatefulWidget {
  const Bankdetails({super.key});

  @override
  State<Bankdetails> createState() => _BankdetailsState();
}

class _BankdetailsState extends State<Bankdetails> {
  final controller = Get.find<ProfileController>();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.getBankDetails();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        leadingIcon: "",
        title: "Bank Details",
        isBackBtnOnPressed: () {
          Get.back();
        },
        trailingOnPressed: () {},
        onPressed: () {},
        isProfilePic: false,
      ),
      floatingActionButton:
          GetBuilder<ProfileController>(builder: (controller) {
        if (controller.bankDetails?.userBankAccounts == null ||
            controller.bankDetails!.userBankAccounts!.isEmpty) {
          return const Offstage();
        }

        return FloatingActionButton(
          onPressed: () {
            controller.bankNameController.text =
                controller.bankDetails!.userBankAccounts![0]!.bankName!.trim();
            controller.accountHolderNameController.text = controller
                .bankDetails!.userBankAccounts![0]!.accountHolderName!
                .trim();
            controller.accountNumberController.text = controller
                .bankDetails!.userBankAccounts![0]!.accountNumber!
                .trim();
            controller.ibanController.text =
                controller.bankDetails!.userBankAccounts![0]!.iban!.trim();

            updateBankDetail(isEdit: true);
          },
          backgroundColor: Colors.black,
          child: const Icon(
            Icons.edit,
            color: Colors.white,
          ),
        );
      }),
      body: GetBuilder<ProfileController>(builder: (controller) {
        if (controller.isBankDetailsLoading) {
          return Center(child: loader(color: Colors.black));
        }
        if (controller.bankDetails?.userBankAccounts == null ||
            controller.bankDetails!.userBankAccounts!.isEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Center(
                child: Text(
                  "Please Add your bank details.",
                  style: CustomTextStyle.robotoLightTextStyle(fontSize: 20),
                ),
              ),
              FloatingActionButton(
                  backgroundColor: Colors.black,
                  child: const Icon(
                    Icons.add,
                    color: Colors.white,
                  ),
                  onPressed: () {
                    controller.bankNameController.clear();
                    controller.accountHolderNameController.clear();
                    controller.accountNumberController.clear();
                    controller.ibanController.clear();
                    updateBankDetail(isEdit: false);
                  })
            ],
          );
        }
        return ListView.separated(
          separatorBuilder: (context, index) => SizedBox(
            height: 10.h,
          ),
          padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 20.h),
          itemCount: controller.bankDetails?.userBankAccounts?.length ?? 0,
          itemBuilder: (context, index) {
            final item = controller.bankDetails?.userBankAccounts?[index];

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                    textAlign: TextAlign.end,
                    text: TextSpan(
                        style: CustomTextStyle.robotoLightTextStyle(
                            fontSize: 15, textColor: CustomColors.black54),
                        text: "Account Holder Name : ",
                        children: [
                          TextSpan(
                            text: item?.accountHolderName ?? "",
                            style: CustomTextStyle.robotoMediumTextStyle(
                                fontSize: 18,
                                textColor: CustomColors.blackColor),
                          )
                        ])),
                SizedBox(
                  height: 20.h,
                ),
                RichText(
                    textAlign: TextAlign.end,
                    text: TextSpan(
                        style: CustomTextStyle.robotoLightTextStyle(
                            fontSize: 15, textColor: CustomColors.black54),
                        text: "Bank Name : ",
                        children: [
                          TextSpan(
                            text: item?.bankName ?? "",
                            style: CustomTextStyle.robotoMediumTextStyle(
                                fontSize: 18,
                                textColor: CustomColors.blackColor),
                          )
                        ])),
                SizedBox(
                  height: 20.h,
                ),
                RichText(
                    text: TextSpan(
                        style: CustomTextStyle.robotoLightTextStyle(
                            fontSize: 15, textColor: CustomColors.black54),
                        text: "Account Number : ",
                        children: [
                      TextSpan(
                        text: item?.accountNumber ?? "",
                        style: CustomTextStyle.robotoMediumTextStyle(
                            fontSize: 18, textColor: CustomColors.blackColor),
                      )
                    ])),
                SizedBox(
                  height: 20.h,
                ),
                RichText(
                    text: TextSpan(
                        style: CustomTextStyle.robotoLightTextStyle(
                            fontSize: 15, textColor: CustomColors.black54),
                        text: "IBAN : ",
                        children: [
                      TextSpan(
                        text: item?.iban ?? "",
                        style: CustomTextStyle.robotoMediumTextStyle(
                            fontSize: 18, textColor: CustomColors.blackColor),
                      )
                    ])),
              ],
            );
          },
        );
      }),
    );
  }

  updateBankDetail({required bool isEdit}) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          titlePadding: EdgeInsets.zero,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                    constraints: const BoxConstraints(),
                    visualDensity: VisualDensity.compact,
                    // padding: EdgeInsets.zero,
                    onPressed: () {
                      Get.back();
                    },
                    icon: const Icon(Icons.cancel)),
              ),
              Text(
                "Bank Details",
                textAlign: TextAlign.center,
                style: CustomTextStyle.robotoMediumTextStyle(fontSize: 18),
              ),
            ],
          ),
          content: SizedBox(
            height: 250.h,
            child: GetBuilder<ProfileController>(builder: (controller) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextFormField(
                      onChanged: (value) {
                        controller.update();
                      },
                      controller: controller.bankNameController,
                      cursorColor: Colors.black,
                      keyboardType: TextInputType.name,
                      decoration: InputDecoration(
                        isDense: true,
                        hintStyle: CustomTextStyle.robotoMediumTextStyle(
                            fontSize: 14, textColor: CustomColors.hintColor),
                        contentPadding: const EdgeInsets.symmetric(
                            vertical: 10, horizontal: 20),
                        enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.sp)),
                        focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.sp)),
                        errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.sp)),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.sp)),
                        hintText: "Bank Name",
                      )),
                  TextFormField(
                      onChanged: (value) {
                        controller.update();
                      },
                      controller: controller.accountHolderNameController,
                      cursorColor: Colors.black,
                      keyboardType: TextInputType.name,
                      decoration: InputDecoration(
                        isDense: true,
                        hintStyle: CustomTextStyle.robotoMediumTextStyle(
                            fontSize: 14, textColor: CustomColors.hintColor),
                        contentPadding: const EdgeInsets.symmetric(
                            vertical: 10, horizontal: 20),
                        enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.sp)),
                        focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.sp)),
                        errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.sp)),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.sp)),
                        hintText: "Account Holder Name",
                      )),
                  TextFormField(
                      onChanged: (value) {
                        controller.update();
                      },
                      controller: controller.accountNumberController,
                      cursorColor: Colors.black,
                      keyboardType: TextInputType.datetime,
                      decoration: InputDecoration(
                        isDense: true,
                        hintStyle: CustomTextStyle.robotoMediumTextStyle(
                            fontSize: 14, textColor: CustomColors.hintColor),
                        contentPadding: const EdgeInsets.symmetric(
                            vertical: 10, horizontal: 20),
                        enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.sp)),
                        focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.sp)),
                        errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.sp)),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.sp)),
                        hintText: "Account Number",
                      )),
                  TextFormField(
                      onChanged: (value) {
                        controller.update();
                      },
                      controller: controller.ibanController,
                      cursorColor: Colors.black,
                      keyboardType: TextInputType.datetime,
                      decoration: InputDecoration(
                        isDense: true,
                        hintStyle: CustomTextStyle.robotoMediumTextStyle(
                            fontSize: 14, textColor: CustomColors.hintColor),
                        contentPadding: const EdgeInsets.symmetric(
                            vertical: 10, horizontal: 20),
                        enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.sp)),
                        focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.sp)),
                        errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.sp)),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.sp)),
                        hintText: "Iban",
                      )),
                  SizedBox(
                    height: 10.h,
                  ),
                  ElevatedButton(
                      onPressed:
                          (controller.bankNameController.value.text.isEmpty ||
                                  controller.accountHolderNameController.value
                                      .text.isEmpty ||
                                  controller.accountNumberController.value.text
                                      .isEmpty ||
                                  controller.ibanController.value.text.isEmpty)
                              ? null
                              : () async {
                                  controller.createBankDetails(isEdit);
                                },
                      style: ElevatedButton.styleFrom(
                        minimumSize: Size(double.infinity, 25.h),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30.sp)),
                        backgroundColor: CustomColors.blackColor,
                        foregroundColor: Colors.white,
                      ),
                      child: controller.isBankDetailsLoading
                          ? loader()
                          : Text(
                              "Save",
                              style: CustomTextStyle.robotoMediumTextStyle(
                                  fontSize: 14, textColor: Colors.white),
                            ))
                ],
              );
            }),
          ),
        );
      },
    );
  }
}
