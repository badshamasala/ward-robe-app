import 'package:animated_notch_bottom_bar/animated_notch_bottom_bar/animated_notch_bottom_bar.dart';
import 'package:get/get.dart';

class MainController extends GetxController {
  RxInt selectedIndex = 0.obs;

  RxBool isNotification = true.obs;
  final NotchBottomBarController notchBottomBarController =
      NotchBottomBarController(index: 0);
}
