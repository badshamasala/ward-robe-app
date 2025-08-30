import 'package:defalcor/modules/explore/controller/explore_search_controller.dart';
import 'package:get/get.dart';
import '../modules/auth/controller/auth_controller.dart';
import '../modules/category/controller/place_category_controller.dart';
import '../modules/chat/controller/chat_controller.dart';
import '../modules/mainPage/controller/main_controller.dart';
import '../modules/home/controller/home_controller.dart';
import '../modules/inbox/controller/inbox_controller.dart';
import '../modules/profile/controller/profile_controller.dart';
import '../modules/upload_post/controller/upload_post_controller.dart';

Future<void> init() async {
  Get.lazyPut<MainController>(() => MainController(), fenix: true);
  Get.lazyPut<HomeController>(() => HomeController(), fenix: true);
  Get.lazyPut<ExploreSearchController>(() => ExploreSearchController(),
      fenix: true);
  Get.lazyPut<AuthController>(() => AuthController(), fenix: true);
  Get.lazyPut<PlaceCategoryController>(() => PlaceCategoryController(),
      fenix: true);
  Get.lazyPut<UploadPostController>(() => UploadPostController(), fenix: true);
  Get.lazyPut<ProfileController>(() => ProfileController(), fenix: true);
  Get.lazyPut<InboxController>(() => InboxController());
  Get.lazyPut<ChatController>(() => ChatController());
}
