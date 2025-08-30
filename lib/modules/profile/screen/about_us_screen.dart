import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../constant/custom_appbar.dart';

class AboutUsScreen extends StatefulWidget {
  const AboutUsScreen({super.key});

  @override
  State<AboutUsScreen> createState() => AboutUsScreenState();
}

class AboutUsScreenState extends State<AboutUsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: CustomAppBar(
          title: 'About us',
          leadingIcon: '',
          isPayShow: false,
          isProfilePic: false,
          isBackBtnOnPressed: () {
            Navigator.of(context).pop();
          },
          trailingOnPressed: () {},
          onPressed: () {},
        ),
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
          child: Column(
            children: [
              const Text(
                "At Defalcor, we are committed to empowering the next generation through our focus on youth skills in fashion. We believe that fashion is not just about clothing; it's a powerful medium for self-expression and creativity. Our initiatives aim to provide young individuals with the tools and knowledge they need to thrive in this dynamic industry.",
              ),
              SizedBox(
                height: 20.h,
              ),
              const Text(
                  "In addition to fostering talent, Defalcor is deeply dedicated to sustainability. We recognize the importance of environmentally responsible practices in fashion, and we actively promote the use of sustainable materials and ethical production methods. Our goal is to create stylish, high-quality clothing that minimizes environmental impact and supports a healthier planet."),
              SizedBox(
                height: 20.h,
              ),
              const Text(
                  "Moreover, we understand that fashion plays a vital role in connecting people. Through our community-oriented programs and events, we encourage individuals to express their unique styles while fostering connections with others. By blending creativity with sustainability, Defalcor is not just a fashion brand; we are a lifestyle movement that champions both personal expression and social responsibility.")
            ],
          ),
        ));
  }
}
