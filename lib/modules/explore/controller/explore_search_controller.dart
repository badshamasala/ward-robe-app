import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/models/user_post_model.dart';
import 'package:defalcor/services/services.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

class ExploreSearchController extends GetxController {
  final Rx<TextEditingController> searchUserController =
      TextEditingController().obs;
  bool isExplorePostLoading = false;
  UserPostsModal? explorePosts;
  ScrollController scrollController = ScrollController();
  int currentPage = 1;
  int totalPages = 1;
  bool isFetchingMore = false;

  @override
  void onInit() {
    super.onInit();
    getExplorePosts();
    scrollController.addListener(() {
      if (scrollController.position.maxScrollExtent ==
              scrollController.offset &&
          !isFetchingMore &&
          currentPage < totalPages) {
        fetchExploreMorePosts();
      }
    });
  }

  getExplorePosts() async {
    try {
      isExplorePostLoading = true;
      update();
      final response = await Services.explorePosts(getUserId(), currentPage);
      if (response.statusCode == 200) {
        final data = UserPostsModal.fromJson(response.data);
        explorePosts = data;
        totalPages = data.totalPages!;

        isExplorePostLoading = false;
        update();
      } else {
        isExplorePostLoading = false;
        update();
      }
    } catch (e) {
      isExplorePostLoading = false;
      update();
    }
  }

  void fetchExploreMorePosts() async {
    if (currentPage >= totalPages) return;

    isFetchingMore = true;
    update();

    currentPage++;
    final response = await Services.explorePosts(getUserId(), currentPage);
    if (response.statusCode == 200) {
      final data = UserPostsModal.fromJson(response.data);
      explorePosts?.posts?.addAll(data.posts ?? []);
    }

    isFetchingMore = false;
    update();
  }
}
