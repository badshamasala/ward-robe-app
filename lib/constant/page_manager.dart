import 'package:flutter/cupertino.dart';

class PageManager {
  // ValueNotifier<StoryController> controller = ValueNotifier(StoryController());
  ValueNotifier<bool> play = ValueNotifier(true);
  ValueNotifier<bool> story = ValueNotifier(false);
  ValueNotifier<String> profileImage = ValueNotifier('');
  ValueNotifier<String> currentUserId = ValueNotifier('');
}
