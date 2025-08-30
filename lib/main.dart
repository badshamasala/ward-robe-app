import 'dart:convert';
import 'dart:developer';

import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/modules/chat/screen/chat_page.dart';
import 'package:defalcor/modules/home/controller/home_controller.dart';
import 'package:defalcor/routes/dependencies.dart';
import 'package:defalcor/routes/route_controller.dart';
import 'package:defalcor/routes/route_name.dart';
import 'package:defalcor/services/push_notification.dart';
import 'package:defalcor/utils/custom_colors.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'constant/service_locator.dart';

//function for handling background notification
Future _firebaseBackgroundMessage(RemoteMessage remoteMessage) async {
  if (remoteMessage.notification != null) {}
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
Future<void> instantiate() async {
  await init();
  await setupServiceLocator(); //Get It init
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    log("firebase initialization error");
  }
  await GetStorage.init();
  await instantiate();

  //init firebase messaging & local notifications
  await PushNotifications.initFirebaseMessaging();
  await PushNotifications.initLocalNotifications();

  //-----NOTIFICATION TAP
  FirebaseMessaging.onBackgroundMessage(_firebaseBackgroundMessage);
  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    log("----NOTIFICATION TAP----------------------------${message.notification}----${message.data}");

    Get.find<HomeController>().increment();

    if (message.notification != null) {
      final redirectUrl = message.data["redirect_url"] ?? "";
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
  });

  //----FORE GROUND
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    String data = jsonEncode(message.data);
    log("----FOREGROUND LISTEN-----------------$data-----------${message.notification}----${message.data}");
    if (PushNotifications.isOnChatPage.value) return;
    if (message.notification != null) {
      PushNotifications.showNotification(
        title: message.notification!.title!,
        body: message.notification!.body!,
        payload: data,
      );
      Get.find<HomeController>().increment();
    }
  });

  //-----TERMINATED
  final RemoteMessage? message =
      await FirebaseMessaging.instance.getInitialMessage();

  if (message != null) {
    log("----TERMINATED LISTEN- AND TAP---------------------------${message.notification}----${message.data}");

    Get.find<HomeController>().increment();
    Future.delayed(const Duration(seconds: 1), () {
      if (message.notification != null) {
        final redirectUrl = message.data["redirect_url"] ?? "";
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
    });
  }

  runApp(const MyApp());
}

final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // This widget is the root of your application.
  final box = GetStorage();

  bool isTokenExpired() {
    if (JwtDecoder.isExpired(getRefreshToken())) {
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
        child: GetMaterialApp(
      title: 'Defalcor',
      navigatorKey: navigatorKey,
      navigatorObservers: [routeObserver],
      debugShowCheckedModeBanner: false,
      onGenerateRoute: getPageRoute,
      initialRoute: /* box.read("isLogin") == null || box.read("isLogin") == false */
          (box.read("isLogin") != null &&
                  box.read("isLogin") == true &&
                  !isTokenExpired())
              ? RouteName.mainScreen
              : RouteName.loginScreen,
      theme: ThemeData(
          scaffoldBackgroundColor: Colors.white,
          primarySwatch: CustomColors.appPrimaryColor,
          useMaterial3: true),
    ));
  }
}
