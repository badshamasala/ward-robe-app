// ignore_for_file: empty_catches

import 'dart:convert';
import 'dart:developer';
import 'package:defalcor/modules/chat/screen/chat_page.dart';
import 'package:defalcor/routes/route_name.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:io' show Platform;
import 'package:get/get.dart';

class PushNotifications {
  static final FirebaseMessaging _firebaseMessaging =
      FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin
      _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  static RxBool isOnChatPage = false.obs;

  static Future<void> initFirebaseMessaging() async {
    try {
      await _firebaseMessaging.requestPermission(
        alert: true,
        announcement: true,
        badge: true,
        carPlay: true,
        criticalAlert: true,
        provisional: false,
        sound: true,
      );
    } catch (e) {}
  }

  static Future<String?> getDeviceToken() async {
    try {
      final token = await _firebaseMessaging.getToken();
      return token;
    } catch (e) {
      log("$e");
    }
    return null;
    // print("Device Token: $token");
  }

  static Future initLocalNotifications() async {
    // initialise the plugin. app_icon needs to be a added as a drawable resource to the Android head project
    try {
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@drawable/ic_stat_logo');

      const DarwinInitializationSettings initializationSettingsDarwin =
          DarwinInitializationSettings();

      const InitializationSettings initializationSettings =
          InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsDarwin,
      );

      //req permission for Android 13 and above
      if (Platform.isAndroid) {
        _flutterLocalNotificationsPlugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()!
            .requestNotificationsPermission();
      }

      //init plugin with onTap Handler
      _flutterLocalNotificationsPlugin.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: onNotificationTap,
        onDidReceiveBackgroundNotificationResponse: onNotificationTap,
      );
    } catch (e) {}
  }

  //------FOREGROUND TAP
  static void onNotificationTap(NotificationResponse notificationResponse) {
    Map<String, dynamic>? payload = notificationResponse.payload == null
        ? null
        : jsonDecode(notificationResponse.payload!);
    log("----PUSHNOTIFICATION INSIDE FILE-----------------$payload-----------${notificationResponse.payload}----${notificationResponse.data}");

    if (payload != null) {
      final redirectUrl = payload["redirect_url"] ?? "";
      final uri = Uri.parse(
          "https://dummy.com/$redirectUrl"); // Use dummy base to parse query

      final path = uri.path; // This will be 'user_chats'
      final queryParams = uri.queryParameters;

      if (path == "/notifications") {
        Get.toNamed(RouteName.notificationListScreen);
      } else if (path.contains("/stylist_works")) {
        Get.toNamed(RouteName.inboxScreen);
      } else if (path == "/user_chats") {
        final isSaleChat = queryParams["is_sale_chat"] == "true";
        final receiverId = int.tryParse(queryParams["sender_id"] ?? "0") ?? 0;
        final postId = queryParams["post_id"] == "null"
            ? null
            : int.tryParse(queryParams["post_id"] ?? "");

        Get.to(() => ChatPage(
              isSaleChat: isSaleChat,
              receiverId: receiverId,
              postId: postId,
              receiverName: null, // Provide actual data if available
              profilePicture: null,
              postUserId: receiverId,
              isStylist: null, // Set based on your app logic
            ));
      } else {
        Get.toNamed(RouteName.mainScreen);
      }
    }
  }

  //show foreground notification
  static Future showNotification({
    required String title,
    required String body,
    required String payload,
  }) async {
    const AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
      "my channel",
      "channel name",
      channelDescription: "description",
      playSound: true,
      importance: Importance.max,
      priority: Priority.high,
      ticker: "ticker",
    );

    const DarwinNotificationDetails darwinNotificationDetails =
        DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidNotificationDetails,
      iOS: darwinNotificationDetails,
    );
    if (isOnChatPage.value) return;

    await _flutterLocalNotificationsPlugin.show(
      0,
      title,
      body,
      notificationDetails,
      payload: payload,
    );
  }

  // static handleNotificationTapRouting
}
