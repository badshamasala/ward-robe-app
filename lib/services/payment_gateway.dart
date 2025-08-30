// ignore_for_file: prefer_typing_uninitialized_variables

import 'package:defalcor/modules/chat/controller/chat_controller.dart';
import 'package:defalcor/services/services.dart';
import 'package:defalcor/utils/custom_colors.dart';
import 'package:defalcor/utils/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PaymentGatewayScreen extends StatefulWidget {
  final int? chatId;
  final int? receiverId;
  final int? postId;
  final int? stylistWorkId;
  final String paymentUrl;
  final String paymentFrom;
  final double paymentAmount;
  final bool itemSalePayment;

  const PaymentGatewayScreen(
      {this.chatId,
      required this.paymentUrl,
      required this.stylistWorkId,
      required this.receiverId,
      required this.postId,
      required this.paymentAmount,
      required this.paymentFrom,
      required this.itemSalePayment,
      super.key});

  @override
  State<PaymentGatewayScreen> createState() => _PaymentGatewayScreen();
}

class _PaymentGatewayScreen extends State<PaymentGatewayScreen> {
  WebViewController? controller;
  final cntr = Get.find<ChatController>();

  @override
  void initState() {
    super.initState();
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color.fromARGB(255, 255, 255, 255))
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            // Update loading bar.
          },
          onPageStarted: (String url) async {
            if (widget.itemSalePayment) {
              if (url.contains("/success")) {
                Map<String, dynamic> body = {
                  "user_chat_id": widget.chatId,
                  "payment_method": "online",
                  "payment_from": widget.paymentFrom, // or "seller"
                  "payment_amount": widget.paymentAmount,
                  "is_payment_successful": true, // or false, optional
                  "payment_id": null, // Payment ID of payment provider
                  "remarks": null // Max 500 chars
                };
                final response = await Services.createItemSalePaymentLog(body);
                Get.back();
                if (response.statusCode == 201) {
                  cntr.getUserChatMessages(
                      true, widget.receiverId!, widget.postId);
                  CustomSnackbars.showSuccessSnackbar('Payment Successful');
                } else {
                  CustomSnackbars.showErrorSnackbar('Payment Unsuccessful');
                }
              } else if (url.contains("/error")) {
                CustomSnackbars.showErrorSnackbar('Payment Unsuccessful');
              }
            } else {
              if (url.contains("/success")) {
                Map<String, dynamic> body = {
                  "stylist_work_id": widget.stylistWorkId,
                  "payment_method": "online",
                  "payment_from": "client",
                  "payment_amount": widget.paymentAmount,
                  "is_payment_successful": true
                };

                final response = await Services.createPaymentForStylist(body);
                Get.back();
                if (response.statusCode == 201) {
                  cntr.getUserChatMessages(
                      true, widget.receiverId!, widget.postId);
                  CustomSnackbars.showSuccessSnackbar(response.data["message"]);
                } else {
                  CustomSnackbars.showErrorSnackbar(response.data["message"]);
                }
              } else if (url.contains("/error")) {
                CustomSnackbars.showErrorSnackbar('Payment Unsuccessful');
              }
            }
          },
          onUrlChange: (change) {},
          onPageFinished: (String url) {},
          onWebResourceError: (WebResourceError error) {},
          onNavigationRequest: (NavigationRequest request) {
            if (request.url.startsWith('https://www.youtube.com/')) {
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.paymentUrl));
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: CustomColors.pageBackground,
      appBar: AppBar(
        backgroundColor: CustomColors.pageBackground,
        elevation: 0,
        title: Text(
          'Payment',
          style: TextStyle(
              color: CustomColors.blackColor,
              fontWeight: FontWeight.bold,
              fontSize: size.height * 0.02),
        ),
        centerTitle: true,
      ),
      body: WebViewWidget(controller: controller!),
    );
  }
}
