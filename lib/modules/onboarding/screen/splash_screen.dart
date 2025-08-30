import 'package:defalcor/utils/images_path.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../controller/onboarding_controller.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => SplashScreenState();
}

class SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  final controller = Get.put(OnBoardingController());

  @override
  void initState() {
    super.initState();
    // _handleLocationPermission();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );
    _animation = Tween<double>(
      begin: 0.0,
      end: 200.0,
    ).animate(_controller)
      ..addListener(() async {
        setState(() {});
        if (_controller.isCompleted) {}
      });

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: _animation.value,
              height: _animation.value,
              child: SvgPicture.asset(ImagesPath.splashLogo1),
            ),
          ],
        ),
      ),
    );
  }
}
