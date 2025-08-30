// import 'package:defalcor/utils/custom_colors.dart';
// import 'package:defalcor/utils/images_path.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:get/get.dart';
//
// import '../../../common/base_card.dart';
// import '../../../common/custom_appbar.dart';
// import '../../../common/custom_button.dart';
// import '../../../common/custom_dialog.dart';
// import '../../../common/textfieldwidget.dart';
// import '../../../routes/route_name.dart';
// import '../../../utils/text_style.dart';
// import '../../../utils/utils_method.dart';
// import '../controller/upload_post_controller.dart';
// import '../widget/comman_method.dart';
//
// class WardRodeListScreen extends StatefulWidget {
//   const WardRodeListScreen({super.key});
//
//   @override
//   State<WardRodeListScreen> createState() => _WardRodeListScreenState();
// }
//
// class _WardRodeListScreenState extends State<WardRodeListScreen> {
//   final controller = Get.find<UploadPostController>();
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//         appBar: CustomAppBar(
//             title: 'Wardrobe',
//             leadingIcon: '',
//             isProfilePic: false,
//             isBtnShow: true,
//             isBackBtnOnPressed: () {
//               Navigator.of(context).pop();
//             },
//             trailingOnPressed: () {},
//             onPressed: () {
//               Get.toNamed(RouteName.allOutFitScreen);
//             },
//             btnChild: Container(
//                 width: 100,
//                 height: 40,
//                 margin: EdgeInsets.zero,
//                 alignment: Alignment.center,
//                 decoration: BoxDecoration(
//                     color: CustomColors.blackColor,
//                     borderRadius: BorderRadius.circular(32)),
//                 child: Text(
//                   'Save Outfit',
//                   style: CustomTextStyle.robotoMediumTextStyle(
//                     fontSize: 15,
//                   ).copyWith(
//                       fontWeight: FontWeight.w400,
//                       color: CustomColors.whiteColor),
//                 ))),
//         body: SingleChildScrollView(
//             child: Column(
//           children: [
//             const SizedBox(height: 20),
//             titleBtnWidget(
//                 titleName: 'Select Shirt',
//                 viewAll: true,
//                 icon: ImagesPath.editIC,
//                 onTap: () {
//                   controller.categoryNameController.text = 'Shirt';
//                   editCategoryName(context);
//                 },
//                 onPressed: () {
//                   Get.toNamed(RouteName.wardRodeListScreen);
//                 }).marginOnly(left: 20, right: 20),
//             const SizedBox(height: 10),
//             SizedBox(
//                 height: 120,
//                 child: Obx(() => ListView(
//                     scrollDirection: Axis.horizontal,
//                     children: List.generate(
//                         controller.shirtList.length > 4
//                             ? 4
//                             : controller.shirtList.length,
//                         (index) => Container(
//                             height: 120,
//                             width: 120,
//                             margin: const EdgeInsets.only(right: 2),
//                             padding: const EdgeInsets.symmetric(
//                                 horizontal: 5, vertical: 5),
//                             decoration: const BoxDecoration(
//                               color: CustomColors.containerBGColor,
//                             ),
//                             child: InkWell(
//                                 onTap: () {
//                                   controller.shirtList[index]['isSelected']
//                                           .value =
//                                       !controller
//                                           .shirtList[index]['isSelected'].value;
//                                 },
//                                 child: Stack(
//                                   children: [
//                                     Image.asset(
//                                         controller.shirtList[index]['image']),
//                                     Visibility(
//                                         visible: controller
//                                             .shirtList[index]['isSelected']
//                                             .value,
//                                         child: Positioned(
//                                             left: 0,
//                                             top: 0,
//                                             child: SvgPicture.asset(
//                                                 ImagesPath.selectIC,
//                                                 height: 15))),
//                                     Visibility(
//                                         visible: true,
//                                         child: Positioned(
//                                             right: 0,
//                                             top: 0,
//                                             child: InkWell(
//                                                 onTap: () {
//                                                   controller.shirtList
//                                                       .removeAt(index);
//                                                   setState(() {});
//                                                 },
//                                                 child: const Padding(
//                                                     padding: EdgeInsets.only(
//                                                         left: 10, bottom: 10),
//                                                     child: Icon(
//                                                         Icons
//                                                             .delete_forever_rounded,
//                                                         size: 20,
//                                                         color: CustomColors
//                                                             .errorRedColor))))),
//                                   ],
//                                 ))))))),
//             const SizedBox(height: 20),
//             titleBtnWidget(
//                 titleName: 'Select Pants',
//                 viewAll: true,
//                 icon: ImagesPath.editIC,
//                 onTap: () {
//                   controller.categoryNameController.text = 'Pants';
//                   editCategoryName(context);
//                 },
//                 onPressed: () {
//                   Get.toNamed(RouteName.wardRodeListScreen);
//                 }).marginOnly(left: 20, right: 20),
//             const SizedBox(height: 10),
//             SizedBox(
//                 height: 120,
//                 child: Obx(() => ListView(
//                     scrollDirection: Axis.horizontal,
//                     children: List.generate(
//                         4, //controller.pantList.length,
//                         (index) => Container(
//                             height: 120,
//                             width: 120,
//                             margin: const EdgeInsets.only(right: 2),
//                             padding: const EdgeInsets.symmetric(
//                                 horizontal: 5, vertical: 5),
//                             decoration: const BoxDecoration(
//                               color: CustomColors.containerBGColor,
//                             ),
//                             child: InkWell(
//                                 onTap: () {
//                                   controller
//                                           .pantList[index]['isSelected'].value =
//                                       !controller
//                                           .pantList[index]['isSelected'].value;
//                                 },
//                                 child: Stack(
//                                   children: [
//                                     Image.asset(
//                                         controller.pantList[index]['image']),
//                                     Visibility(
//                                         visible: controller
//                                             .pantList[index]['isSelected']
//                                             .value,
//                                         child: Positioned(
//                                             left: 0,
//                                             top: 0,
//                                             child: SvgPicture.asset(
//                                                 ImagesPath.selectIC,
//                                                 height: 15))),
//                                     Visibility(
//                                         visible: true,
//                                         child: Positioned(
//                                             right: 0,
//                                             top: 0,
//                                             child: InkWell(
//                                                 onTap: () {
//                                                   controller.pantList
//                                                       .removeAt(index);
//                                                   setState(() {});
//                                                 },
//                                                 child: const Padding(
//                                                     padding: EdgeInsets.only(
//                                                         left: 10, bottom: 10),
//                                                     child: Icon(
//                                                         Icons
//                                                             .delete_forever_rounded,
//                                                         size: 20,
//                                                         color: CustomColors
//                                                             .errorRedColor))))),
//                                   ],
//                                 ))))))),
//             const SizedBox(height: 20),
//             titleBtnWidget(
//                 titleName: 'Select Shoes',
//                 viewAll: true,
//                 icon: ImagesPath.editIC,
//                 onTap: () {
//                   controller.categoryNameController.text = 'Shoes';
//                   editCategoryName(context);
//                 },
//                 onPressed: () {
//                   Get.toNamed(RouteName.wardRodeListScreen);
//                 }).marginOnly(left: 20, right: 20),
//             const SizedBox(height: 10),
//             SizedBox(
//                 height: 100,
//                 child: Obx(() => ListView(
//                     scrollDirection: Axis.horizontal,
//                     children: List.generate(
//                         controller.shoesList.length,
//                         growable: true,
//                         (index) => Container(
//                             height: 120,
//                             width: 150,
//                             margin: const EdgeInsets.only(right: 2),
//                             padding: const EdgeInsets.symmetric(
//                                 horizontal: 5, vertical: 5),
//                             decoration: const BoxDecoration(
//                               color: CustomColors.containerBGColor,
//                             ),
//                             child: InkWell(
//                                 onTap: () {
//                                   controller.shoesList[index]['isSelected']
//                                           .value =
//                                       !controller
//                                           .shoesList[index]['isSelected'].value;
//                                 },
//                                 child: Stack(
//                                   alignment: AlignmentDirectional.center,
//                                   children: [
//                                     Image.asset(
//                                         controller.shoesList[index]['image']),
//                                     Visibility(
//                                         visible: controller
//                                             .shoesList[index]['isSelected']
//                                             .value,
//                                         child: Positioned(
//                                             left: 0,
//                                             top: 0,
//                                             child: SvgPicture.asset(
//                                                 ImagesPath.selectIC,
//                                                 height: 15))),
//                                     Visibility(
//                                         visible: true,
//                                         child: Positioned(
//                                             right: 0,
//                                             top: 0,
//                                             child: InkWell(
//                                                 onTap: () {
//                                                   controller.shoesList
//                                                       .removeAt(index);
//                                                   setState(() {});
//                                                 },
//                                                 child: const Padding(
//                                                     padding: EdgeInsets.only(
//                                                         left: 10, bottom: 10),
//                                                     child: Icon(
//                                                         Icons
//                                                             .delete_forever_rounded,
//                                                         size: 20,
//                                                         color: CustomColors
//                                                             .errorRedColor))))),
//                                   ],
//                                 ))))))),
//           ],
//         )));
//   }
//
//   void editCategoryName(BuildContext context) {
//     showCustomDialog(
//       Get.context,
//       title: '',
//       isCenter: true,
//       padding: EdgeInsets.zero,
//       children: [
//         const SizedBox(height: 15),
//         Text(
//           'Edit Category Name',
//           textAlign: TextAlign.center,
//           style: CustomTextStyle.robotoRegularTextStyle(
//               fontSize: 18, textColor: CustomColors.blackColor)
//               .copyWith(fontWeight: FontWeight.w600),
//         ).marginSymmetric(horizontal: 10),
//         const SizedBox(height: 15),
//         PreferredSize(
//           preferredSize: const Size.fromHeight(4.0),
//           child: Container(
//             color: CustomColors.dividerColor,
//             height: 1.5,
//             width: mediaQueryWidth(context, 1),
//           ),
//         ),
//         const SizedBox(height: 20),
//         TextFieldWidget(
//           height: 45,
//           borderRadius: BorderRadius.circular(32),
//           margin: const EdgeInsets.symmetric(vertical: 10),
//           borderWidth: 1,
//           controller: controller.categoryNameController,
//           focusNode: controller.categoryNameFocusNode,
//           readOnly: false,
//           isEmail: false,
//           textAlign: TextAlign.center,
//           inputAction: TextInputAction.next,
//           onFieldSubmitted: (val) {
//             // FocusScope.of(context).requestFocus(_passwordFocusNode);
//             FocusScope.of(context).unfocus();
//           },
//           validationMessage: 'Please Enter Valid Email',
//           onTap: () {},
//           hintText: 'Category Name',
//           hintStyle: CustomTextStyle.robotoMediumTextStyle(fontSize: 18, textColor: CustomColors.hintColor),
//           inputStyle: CustomTextStyle.robotoMediumTextStyle(fontSize: 18, textColor: CustomColors.blackColor),
//         ).paddingSymmetric(horizontal: 50),
//         Row(
//           children: [
//             Expanded(
//                 child: Container(
//                   padding: const EdgeInsetsDirectional.symmetric(
//                       horizontal: 8, vertical: 0),
//                   width: MediaQuery.of(context).size.width,
//                   child: baseCard(
//                     borderWidth: 1,
//                     firstContainerLeftPadding: 0,
//                     firstContainerRightPadding: 0,
//                     firstContainerTopPadding: 0,
//                     firstContainerBottomPadding: 0,
//                     color: CustomColors.blackColor,
//                     leftPadding: 0.0,
//                     topPadding: 0.0,
//                     rightPadding: 0.0,
//                     bottomPadding: 0.0,
//                     borderRadius: 32,
//                     gradient: const LinearGradient(colors: [
//                       CustomColors.blackColor,
//                       CustomColors.blackColor,
//                       CustomColors.blackColor,
//                     ]),
//                     child: CustomButton(
//                         radius: 32,
//                         fontSize: 17.0,
//                         btnShadow: Colors.transparent,
//                         btnTxtColor: CustomColors.whiteColor,
//                         borderWidth: 2,
//                         borderColor: Colors.transparent,
//                         btnColor: Colors.transparent,
//                         gradient: const LinearGradient(colors: [
//                           CustomColors.blackColor,
//                           CustomColors.blackColor,
//                           CustomColors.blackColor,
//                         ]),
//                         onPressed: () {
//                           controller.categoryController.clear();
//                           Get.back();
//                         },
//                         child: Center(
//                             child: Text("Update",
//                                 style: CustomTextStyle.robotoMediumTextStyle(
//                                     fontSize: 16)
//                                     .copyWith(
//                                     letterSpacing: 1,
//                                     color: CustomColors.whiteColor)))),
//                   ),
//                 )),
//           ],
//         ).marginSymmetric(horizontal: 20, vertical: 20),
//         const SizedBox(height: 15),
//       ],
//     );
//   }
// }
