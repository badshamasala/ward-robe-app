import 'package:defalcor/modules/auth/screen/register_screen.dart';
import 'package:defalcor/modules/inbox/screen/client_screen.dart';
import 'package:defalcor/modules/inbox/screen/inbox_screen.dart';
import 'package:defalcor/modules/inbox/screen/stylist_screen.dart';
import 'package:defalcor/routes/route_name.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../modules/auth/screen/forget_password_screen.dart';
import '../modules/auth/screen/login_screen.dart';
import '../modules/auth/screen/stylist_screen.dart';
import '../modules/mainPage/screen/main_screen.dart';
import '../modules/home/screen/notification_list_screen.dart';
import '../modules/upload_post/screen/favorite_screen.dart';
import '../modules/inbox/screen/coupon_screen.dart';
import '../modules/onboarding/screen/onboarding_screen.dart';
import '../modules/onboarding/screen/splash_screen.dart';
import '../modules/profile/screen/change_password_screen.dart';
import '../modules/upload_post/screen/sell_item_screen.dart';
import '../modules/upload_post/screen/add_clothes_screen.dart';
import '../modules/upload_post/screen/all_outfit_screen.dart';
import '../modules/category/screen/place_category_screen.dart';
import '../modules/upload_post/screen/schedule_outfit_screen.dart';
import '../modules/upload_post/screen/uploads_category_screen.dart';
import '../modules/upload_post/screen/wardrode_list_screen.dart';

GetPageRoute<dynamic> getPageRoute(RouteSettings settings) {
  switch (settings.name) {
    case RouteName.splashScreen:
      return GetPageRoute(page: () => const SplashScreen());

    case RouteName.onboardingScreen:
      return GetPageRoute(page: () => const OnBoardingScreen());

    case RouteName.registerScreen:
      return GetPageRoute(page: () => const RegisterScreen());

    case RouteName.loginScreen:
      return GetPageRoute(page: () => const LoginScreen());

    case RouteName.styListScreen:
      return GetPageRoute(page: () => const StyListScreen());

    case RouteName.mainScreen:
      return GetPageRoute(page: () => const MainScreen());

    case RouteName.addClothesScreen:
      return GetPageRoute(page: () => const AddClothesScreen());

    case RouteName.uploadsCategoryScreen:
      return GetPageRoute(page: () => UploadsCategoryScreen());

    // case RouteName.createIdeaScreen:
    //   return GetPageRoute(page: () => const CreateIdeaScreen());

    case RouteName.allOutFitScreen:
      return GetPageRoute(page: () => const AllOutFitScreen());

    case RouteName.favoriteScreen:
      return GetPageRoute(page: () => const FavoriteScreen());

    case RouteName.scheduleOutfit:
      return GetPageRoute(
        page: () => const ScheduleOutfit(),
      );

    case RouteName.placeCategoryScreen:
      return GetPageRoute(page: () => const PlaceCategoryScreen());

    case RouteName.wardRodeListScreen:
      return GetPageRoute(page: () => const WardrobeScreen());

    case RouteName.sellItemScreen:
      return GetPageRoute(page: () => const SellItemScreen());

    case RouteName.changePasswordScreen:
      return GetPageRoute(
          page: () => const ChangePasswordScreen(
                isFromReset: false,
                email: "",
              ));

    case RouteName.forgetPasswordScreen:
      return GetPageRoute(page: () => const ForgetPasswordScreen());

    case RouteName.couponScreen:
      return GetPageRoute(page: () => const CouponScreen());

    case RouteName.notificationListScreen:
      return GetPageRoute(page: () => const NotificationListScreen());
    case RouteName.clientScreen:
      return GetPageRoute(page: () => const ClientScreen());
    case RouteName.stylistScreen:
      return GetPageRoute(page: () => const StylistScreen());
    case RouteName.inboxScreen:
      return GetPageRoute(page: () => const InboxScreen());

    // case RouteName.chatPage:
    //   return GetPageRoute(page: () =>  ChatPage());

    // case RouteName.videoTrimView:
    //   return GetPageRoute(page: () => const VideoTrimView());

    default:
      return GetPageRoute(page: () => const SplashScreen());
  }
}
