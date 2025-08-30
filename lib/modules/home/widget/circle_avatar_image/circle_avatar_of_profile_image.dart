/* import 'dart:developer';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../../utils/custom_colors.dart';
import 'circle_avatar_name.dart';

class CircleAvatarOfProfileImage extends StatefulWidget {
  final double bodyHeight;
  final bool thisForStoriesLine;
  final String nameOfCircle;
  final String hashTag;
  final bool moveTextMore;
  final bool showColorfulCircle;
  final bool disablePressed;
  final bool showLocation;

  const CircleAvatarOfProfileImage({
    this.hashTag = "",
    this.nameOfCircle = "",
    required this.userInfo,
    required this.bodyHeight,
    this.moveTextMore = false,
    this.disablePressed = false,
    this.thisForStoriesLine = false,
    this.showColorfulCircle = true,
    this.showLocation = true,
    super.key,
  });

  @override
  State<CircleAvatarOfProfileImage> createState() =>
      _CircleAvatarOfProfileImageState();
}

class _CircleAvatarOfProfileImageState extends State<CircleAvatarOfProfileImage>
    with SingleTickerProviderStateMixin {
  @override
  void didChangeDependencies() {
    if (widget.userInfo?.profileImage?.isNotEmpty ?? false) {
      precacheImage(NetworkImage(widget.userInfo!.profileImage ?? ''), context);
    }

    super.didChangeDependencies();
  }

  // final SharedPreferences _sharePrefs = injector<SharedPreferences>();
  Color topColor = Colors.red;
  Color middleColor = Colors.indigo;

  Color bottomColor = Colors.indigo;

  Alignment begin = Alignment.bottomLeft;
  Alignment end = Alignment.topRight;

  @override
  Widget build(BuildContext context) {
    String? profileImage = widget.userInfo?.profileImage;
    return SizedBox(
      child: widget.thisForStoriesLine
          ? buildColumn(profileImage, context)
          : buildStack(profileImage, context),
    );
  }

  Widget buildColumn(String? profileImage, BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          buildStack(profileImage, context),
          if (widget.thisForStoriesLine) ...[
            SizedBox(height: widget.bodyHeight * 0.004),
            if (widget.moveTextMore)
              SizedBox(height: widget.bodyHeight * 0.015),
            NameOfCircleAvatar(
                widget.nameOfCircle.isEmpty
                    ? widget.userInfo?.name ?? ""
                    : widget.nameOfCircle,
                widget.showLocation ? widget.nameOfCircle.isEmpty
                    ? widget.userInfo?.location ?? ""
                    : widget.nameOfCircle : '',
                widget.thisForStoriesLine),
          ]
        ],
      ),
    );
  }

  // onPressedImage(BuildContext context) async {
  //   if (!widget.showColorfulCircle) {
  //     await Go(context)
  //         .push(page: WhichProfilePage(userId: widget.userInfo?.userId));
  //   } else if (widget.userInfo?.stories.isNotEmpty ?? false) {
  //     Widget page = BlocBuilder<StoryCubit, StoryState>(
  //       bloc: StoryCubit.get(context)
  //         ..getSpecificStoriesInfo(userInfo: widget.userInfo!),
  //       buildWhen: (previous, current) {
  //         if (previous != current && current is SpecificStoriesInfoLoaded) {
  //           return true;
  //         }
  //         if (previous != current && current is CubitStoryFailed) {
  //           return true;
  //         }
  //         return false;
  //       },
  //       builder: (context, state) {
  //         if (state is SpecificStoriesInfoLoaded) {
  //           if (isThatMobile) {
  //             return StoryPageForMobile(
  //                 user: state.userInfo,
  //                 hashTag: "${widget.hashTag} for mobile",
  //                 storiesOwnersInfo: [state.userInfo]);
  //           } else {
  //             return StoryPageForWeb(
  //                 user: state.userInfo,
  //                 hashTag: "${widget.hashTag} for web",
  //                 storiesOwnersInfo: [state.userInfo]);
  //           }
  //         } else {
  //           return Scaffold(
  //               body: Center(
  //             child: CustomCircularProgress(Theme.of(context).focusColor),
  //           ));
  //         }
  //       },
  //     );
  //     Go(context).push(page: page);
  //     setState(() {});
  //   }
  // }

  Widget buildStack(String? profileImage, BuildContext context) {
    return widget.thisForStoriesLine
        ? stackOfImage(profileImage)
        : GestureDetector(
            // onTap:
            //     !widget.disablePressed ? () => onPressedImage(context) : null,
            child: stackOfImage(profileImage),
          );
  }

  Stack stackOfImage(String? profileImage) {
    bool isStorySeen = false;
    // if (widget.userInfo != null) {
    //   isStorySeen = _sharePrefs.getBool(widget.userInfo!.userId) == true;
    // }
    bool hasStory = widget.userInfo?.stories != null && widget.userInfo!.stories!.isNotEmpty ?? false;
    log('hasStory --- >${widget.userInfo?.stories}');
    // bool hasStory = false;
    return Stack(
      alignment: Alignment.center,
      children: [
        if (widget.showColorfulCircle && hasStory) ...[
          isStorySeen ? unColorfulContainer() : colorfulContainer(),
          customSpacer()
        ],
        CircleAvatar(
          backgroundColor: CustomColors.blackColor,
          radius: widget.bodyHeight * .055,
        ),
        CircleAvatar(
          backgroundColor: CustomColors.whiteColor,
          radius: widget.bodyHeight * .053,
        ),
        imageOfUser(profileImage)
      ],
    );
  }

  CircleAvatar unColorfulContainer() {
    return CircleAvatar(
      radius: widget.bodyHeight < 900
          ? widget.bodyHeight * .052
          : widget.bodyHeight * .0505,
      backgroundColor: Theme.of(context).hintColor,
    );
  }

  CircleAvatar customSpacer() {
    return CircleAvatar(
      radius: widget.bodyHeight < 900
          ? widget.bodyHeight * .05
          : widget.bodyHeight * .0485,
      backgroundColor: Theme.of(context).primaryColor,
    );
  }

  Widget imageOfUser(String? profileImage) {
    return CircleAvatar(
      backgroundColor: CustomColors.blackColor,
      backgroundImage: profileImage?.isNotEmpty ?? false
          ? CachedNetworkImageProvider(profileImage!,
              maxWidth: (widget.bodyHeight).toInt(),
              maxHeight: (widget.bodyHeight).toInt())
          : null,
      radius: widget.bodyHeight * .046,
      child: profileImage?.isEmpty ?? true
          ? Icon(
              Icons.person,
              color: Theme.of(context).primaryColor,
              size: widget.bodyHeight * 0.04,
            )
          : null,
    );
  }

  Container colorfulContainer() {
    return Container(
      decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
              begin: begin,
              end: end,
              colors: [bottomColor, middleColor, topColor])),
      child: CircleAvatar(
        radius: widget.bodyHeight < 900
            ? widget.bodyHeight * .0525
            : widget.bodyHeight * .0505,
        backgroundColor: CustomColors.transparentColor,
      ),
    );
  }
}
 */