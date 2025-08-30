// ignore_for_file: must_be_immutable

import 'package:defalcor/constant/custom_appbar.dart';
import 'package:defalcor/models/get_all_stylist_work.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ReceiptView extends StatefulWidget {
  GetAllStylistWorkStylistWorks? item;
  ReceiptView({super.key, required this.item});

  @override
  State<ReceiptView> createState() => _ReceiptViewState();
}

class _ReceiptViewState extends State<ReceiptView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        isProfilePic: false,
        leadingIcon: "",
        title: "Receipt",
        isBackBtnOnPressed: () {
          Get.back();
        },
        trailingOnPressed: () {},
        onPressed: () {},
      ),
      body: Image.network(
        "${widget.item?.stylistPaymentLogs?[0]?.receipt}",
        height: double.infinity,
        width: double.infinity,
        errorBuilder: (context, error, stackTrace) {
          return const Center(child: Text("No Receipt"));
        },
      ),
    );
  }
}
