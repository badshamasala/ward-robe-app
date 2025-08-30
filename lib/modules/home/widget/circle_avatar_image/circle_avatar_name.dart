import 'package:defalcor/utils/custom_colors.dart';
import 'package:defalcor/utils/text_style.dart';
import 'package:flutter/material.dart';

class NameOfCircleAvatar extends StatelessWidget {
  final String circleAvatarName;
  final String? circleAvatarLocation;
  final bool isForStoriesLine;

  const NameOfCircleAvatar(
    this.circleAvatarName,
    this.circleAvatarLocation,
    this.isForStoriesLine, {
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: EdgeInsetsDirectional.only(start: isForStoriesLine ? 0 : 5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Text(
              ' $circleAvatarName',
              maxLines: 1,
              style: CustomTextStyle.robotoMediumTextStyle(
                      fontSize: 16, textColor: CustomColors.blackColor)
                  .copyWith(fontWeight: FontWeight.w500),
              overflow: TextOverflow.ellipsis,
              softWrap: false,
            ),
            circleAvatarLocation != null && circleAvatarLocation != ''
                ? Row(
                    children: [
                      const Icon(Icons.location_on, size: 16),
                      Text(
                        circleAvatarLocation ?? '',
                        style: CustomTextStyle.robotoRegularTextStyle(
                                fontSize: 14,
                                textColor: CustomColors.blackColor)
                            .copyWith(fontWeight: FontWeight.w400),
                      ),
                    ],
                  )
                : const SizedBox.shrink()
          ],
        ));
  }
}
