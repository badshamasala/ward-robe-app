//
import 'dart:developer';

import 'package:defalcor/constant/constant.dart';
import 'package:defalcor/services/api_endpoint.dart';
import 'package:defalcor/utils/custom_snackbar.dart';
import 'package:dio/dio.dart';
// import 'package:http/http.dart' as http;

class Services {
  static Future<Response> registerUser(Map<String, dynamic> body) async {
    return await DioClient.dio.post('/users/register', data: body);
  }

  static Future<Response> loginUser(Map<String, dynamic> body) async {
    return await DioClient.dio.post('/users/login', data: body);
  }

  static Future<Response> getUserStories(int id) async {
    return await DioClient.client
        .get('/stories/all-by-user', queryParameters: {'id': id});
  }

  static Future<Response> getMyFollowingStories(int id) async {
    return await DioClient.client
        .get('/stories/my-following-stories', queryParameters: {'userId': id});
  }

  static Future<Response> getUserFeed(int id, int pageNo) async {
    return await DioClient.client
        .get('/posts/my-feed', queryParameters: {'userId': id, 'page': pageNo});
  }

  static Future<Response> createStory(Map<String, dynamic> body) async {
    return await DioClient.client.post('/stories/create', data: body);
  }

  static Future<Response> likePost(Map<String, dynamic> body) async {
    return await DioClient.client.post('/likes/like-post', data: body);
  }

  static Future<Response> unLikePost(Map<String, dynamic> body) async {
    return await DioClient.client.delete('/likes/unlike-post', data: body);
  }

  static Future<Response> myLikedPost(int id) async {
    return await DioClient.client
        .get('/likes/my-liked-post-ids', queryParameters: {'id': id});
  }

  static Future<Response> likeComment(Map<String, dynamic> body) async {
    return await DioClient.client.post('/comment-likes/like', data: body);
  }

  static Future<Response> unLikeComment(Map<String, dynamic> body) async {
    return await DioClient.client.post('/comment-likes/unlike', data: body);
  }

  static Future<Response> myLikedComment(int userId, int postId) async {
    return await DioClient.client
        .get('/comment-likes/liked-comment-ids', queryParameters: {
      'user_id': userId,
      'post_id': postId,
    });
  }

  static Future<Response> mySavedPost(int id) async {
    return await DioClient.client.get('/saved-posts/my-saved-post-ids',
        queryParameters: {'user_id': id});
  }

  static Future<Response> getPostComment(int id) async {
    return await DioClient.client
        .get('/comments/all-by-post', queryParameters: {'id': id});
  }

  static Future<Response> checkIsFollowing(int id) async {
    return await DioClient.client
        .get('/user-followers/my-following-list', queryParameters: {'id': id});
  }

  static Future<Response> createPostComment(Map<String, dynamic> body) async {
    return await DioClient.client.post('/comments/create', data: body);
  }

  static Future<Response> createPost(Map<String, dynamic> body) async {
    return await DioClient.client.post('/posts/create', data: body);
  }

  static Future<Response> createOutfitByUser(Map<String, dynamic> body) async {
    return await DioClient.client
        .post('/user-outfits/create-by-user', data: body);
  }

  static Future<Response> createOutfitByStylist(
      Map<String, dynamic> body) async {
    return await DioClient.client
        .post('/user-outfits/create-by-stylist', data: body);
  }

  static Future<Response> scheduleOutfitByUser(
      Map<String, dynamic> body) async {
    return await DioClient.client
        .post('/user-outfits/schedule-by-user', data: body);
  }

  static Future<Response> scheduleOutfitByStylist(
      Map<String, dynamic> body) async {
    return await DioClient.client
        .post('/user-outfits/schedule-by-stylist', data: body);
  }

  static Future<Response> getOutfitByUser(int id) async {
    return await DioClient.client
        .get('/user-outfits/all-by-user', queryParameters: {'id': id});
  }

  static Future<Response> getUpcomingScheduledOutfitByUser(int id) async {
    return await DioClient.client.get('/user-outfits/my-scheduled-outfits',
        queryParameters: {'userId': id});
  }

  static Future<Response> getScheduledOutfitByWorkId(int id) async {
    return await DioClient.client.get('/stylist-works/get-scheduled-outfits',
        queryParameters: {'stylist_work_id': id});
  }

  static Future<Response> getPastScheduledOutfitByUser(int id) async {
    return await DioClient.client.get('/user-outfits/past-scheduled-outfits',
        queryParameters: {'userId': id});
  }

  static Future<Response> uploadImageToS3(
      List<int> body, String url, String type,
      {String mediaType = "image"}) async {
    try {
      final Dio dio = Dio(BaseOptions(
        // baseUrl: ApiEndpoints.baseURL,
        validateStatus: (status) => true,
      ));
      final response = await dio.put(
        url,
        data: body,
        options: Options(
          headers: {
            'Content-Type': '$mediaType/$type',
          },
        ),
      );

      return response;
    } catch (e) {
      CustomSnackbars.showErrorSnackbar("$e");
      if (e is DioException) {
        CustomSnackbars.showErrorSnackbar("${e.message}");
      }
      rethrow;
    }
  }

  static Future<Response> makeOutfitFavourite(int id) async {
    return await DioClient.client.put(
      '/user-outfits/make-favourite?id=$id',
    );
  }

  static Future<Response> makeOutfitUnFavourite(int id) async {
    return await DioClient.client.put(
      '/user-outfits/make-unfavourite?id=$id',
    );
  }

  static Future<Response> getFavouriteOutfitByUser(int id) async {
    return await DioClient.client.get(
      '/user-outfits/favourites-by-user?id=$id',
    );
  }

  static Future<Response> getUserProfile(int id) async {
    return await DioClient.client.get(
      '/users/get?id=$id',
    );
  }

  static Future<Response> followOtherUser(Map<String, dynamic> body) async {
    return await DioClient.client.post(
      '/user-followers/follow',
      data: body,
    );
  }

  static Future<Response> unFollowOtherUser(Map<String, dynamic> body) async {
    return await DioClient.client.post(
      '/user-followers/unfollow',
      data: body,
    );
  }

  static Future<Response> getUserHighlights(int id) async {
    return await DioClient.client.get(
      '/highlights/all-by-user?id=$id',
    );
  }

  static Future<Response> getUserPosts(int id, int pageNo) async {
    return await DioClient.client.get(
      '/posts/all-by-user',
      queryParameters: {'id': id, 'page': pageNo},
    );
  }

  static Future<Response> getUserSavedPosts(int id) async {
    return await DioClient.client.get(
      '/saved-posts/all-by-user?id=$id',
    );
  }

  static Future<Response> getUserClothingCategory(int id) async {
    return await DioClient.client.get(
      '/user-clothing-categories/all-by-user?id=$id',
    );
  }

  static Future<Response> addUserClothingCategory(
      Map<String, dynamic> body) async {
    return await DioClient.client.post(
      '/user-clothing-categories/create',
      data: body,
    );
  }

  static Future<Response> getAllSeason() async {
    return await DioClient.client.get('/seasons/all');
  }

  static Future<Response> getAllOccasion() async {
    return await DioClient.client.get('/occasions/all');
  }

  static Future<Response> getAllBrand() async {
    return await DioClient.client.get('/brands/all');
  }

  static Future<Response> getAllColor() async {
    return await DioClient.client.get('/colors/all');
  }

  static Future<Response> getMediaUploadUrl(
    Map<String, dynamic> body,
  ) async {
    return await DioClient.client.post(
      '/media/get-upload-url',
      data: body,
    );
  }

  // Note: Direct S3 uploads typically bypass Dio and use http directly.
  static Future<Response> addUserClothing(Map<String, dynamic> body) async {
    return await DioClient.client.post(
      '/user-clothings/create',
      data: body,
    );
  }

  static Future<Response> getUserCloths(int id) async {
    return await DioClient.client.get(
      '/user-clothing-categories/get-by-user?id=$id',
    );
  }

  static Future<Response> getUserChatMessages(
      bool isSaleChat, int senderId, int receiverId, int? postId) async {
    final query = isSaleChat
        ? 'post_id=$postId&is_sale_chat=$isSaleChat&sender_id=$senderId&receiver_id=$receiverId'
        : 'is_sale_chat=$isSaleChat&sender_id=$senderId&receiver_id=$receiverId';
    return await DioClient.client.get('/user-chats/chat-with-messages?$query');
  }

  static Future<Response> sendChatMessage(Map<String, dynamic> body) async {
    return await DioClient.client.post(
      '/user-chat-messages/send-message',
      data: body,
    );
  }

  static Future<Response> getUserNoneSaleChatList(int id) async {
    return await DioClient.client.get(
      '/user-chats/non-sale-chats-by-user?id=$id',
    );
  }

  static Future<Response> getUserAllChatList(int id) async {
    return await DioClient.client.get(
      '/user-chats/all-by-user?id=$id',
    );
  }

  static Future<Response> getUserSalePurchaseChatList(int id) async {
    return await DioClient.client.get(
      '/user-chats/sale-chats-by-user?id=$id',
    );
  }

  static Future<Response> getAllStylistsOfClient(int id) async {
    return await DioClient.client.get(
      '/stylist-works/stylists-by-client?user_id=$id',
    );
  }

  static Future<Response> getAllClientsOfStylist(int id) async {
    return await DioClient.client.get(
      '/stylist-works/clients-by-stylist?stylist_id=$id',
    );
  }

  static Future<Response> getAllStylistWorkByClient(int id) async {
    return await DioClient.client.get(
      '/stylist-works/all-by-user?id=$id',
    );
  }

  static Future<Response> getAllStylistWorkByStylist(int id) async {
    return await DioClient.client.get(
      '/stylist-works/all-by-stylist?id=$id',
    );
  }

  static Future<Response> sendOfferToClient(Map<String, dynamic> body) async {
    return await DioClient.client.post(
      '/stylist-works/create',
      data: body,
    );
  }

  static Future<Response> editOfferToClient(
      Map<String, dynamic> body, int id) async {
    return await DioClient.client.put(
      '/stylist-works/update?id=$id',
      data: body,
    );
  }

  static Future<Response> addOutfitToStylistWork(
      Map<String, dynamic> body) async {
    return await DioClient.client.put(
      '/stylist-works/add-outfits',
      data: body,
    );
  }

// Update stylist work status
  static Future<Response> updateStylistWork(Map<String, dynamic> body) async {
    return await DioClient.client.put(
      '/stylist-works/update-work-status',
      data: body,
    );
  }

// Create payment for stylist
  static Future<Response> createPaymentForStylist(
      Map<String, dynamic> body) async {
    return await DioClient.client.post(
      '/stylist-payment-logs/create',
      data: body,
    );
  }

// Remove outfit from stylist work
  static Future<Response> removeOutfitFromStylistWork(
      Map<String, dynamic> body) async {
    return await DioClient.client.delete(
      '/stylist-works/remove-stylist-outfits',
      data: body,
    );
  }

// Update device token
  static Future<Response> updateDeviceToken(
      Map<String, dynamic> body, int id) async {
    return await DioClient.client.put(
      '/users/update',
      queryParameters: {'id': id},
      data: body,
    );
  }

// Make stylist
  static Future<Response> makeStylist(Map<String, dynamic> body, int id) async {
    return await DioClient.client.put(
      '/users/update',
      queryParameters: {'id': id},
      data: body,
    );
  }

// Get company details
  static Future<Response> getCompanyDetails() async {
    return await DioClient.client.get('/company/get');
  }

  static Future<Response> getSuggestion(int id) async {
    return await DioClient.client.get(
      '/suggestions/all-by-user',
      queryParameters: {'id': id},
    );
  }

  static Future<Response> createSuggestion(Map<String, dynamic> body) async {
    return await DioClient.client.post(
      '/suggestions/create',
      data: body,
    );
  }

  static Future<Response> paymentExecute(Map<String, dynamic> body) async {
    return await DioClient.client.post(
      '/payments/execute',
      data: body,
    );
  }

  static Future<Response> createItemSalePaymentLog(
      Map<String, dynamic> body) async {
    return await DioClient.client.post(
      '/item-sale-payments/create',
      data: body,
    );
  }

  static Future<Response> searchUsers(String userName) async {
    return await DioClient.client.get(
      '/users/search',
      queryParameters: {'username': userName},
    );
  }

  static Future<Response> explorePosts(int id, int pageNo) async {
    return await DioClient.client.get(
      '/posts/explore',
      queryParameters: {'userId': id, 'page': pageNo},
    );
  }

  static Future<Response> getAllCouponsByCategoryId(int categoryId) async {
    return await DioClient.client.get('/coupons/all?category_id=$categoryId');
  }

  static Future<Response> getCouponDetail(int id) async {
    return await DioClient.client.get(
      '/coupons/get',
      queryParameters: {'id': id},
    );
  }

  static Future<Response> getBankDetails(int id) async {
    return await DioClient.client.get(
      '/user-bank-account/user',
      queryParameters: {'id': id},
    );
  }

  static Future<Response> getBlockedUser() async {
    return await DioClient.client.get(
      '/user-blocks/blocked-users?page=1',
      // queryParameters: {'page': 1},
    );
  }

  static Future<Response> createBankDetails(Map<String, dynamic> body) async {
    return await DioClient.client.post(
      '/user-bank-account/create',
      data: body,
    );
  }

  static Future<Response> updateBankDetails(
      Map<String, dynamic> body, int id) async {
    return await DioClient.client.put(
      '/user-bank-account/update',
      queryParameters: {'id': id},
      data: body,
    );
  }

  static Future<Response> getOTPForResetPassword(
      Map<String, dynamic> body) async {
    return await DioClient.client.post(
      '/users/reset-password',
      data: body,
    );
  }

  static Future<Response> validateOTP(Map<String, dynamic> body) async {
    return await DioClient.client.post(
      '/users/validate-reset-password-otp',
      data: body,
    );
  }

  static Future<Response> updatePassword(Map<String, dynamic> body) async {
    return await DioClient.client.put(
      '/users/update-password',
      data: body,
    );
  }

  static Future<Response> updateProfile(
      Map<String, dynamic> body, int id) async {
    return await DioClient.client.put(
      '/users/update',
      queryParameters: {'id': id},
      data: body,
    );
  }

  static Future<Response> getfollowers(int id) async {
    return await DioClient.client.get(
      '/user-followers/followers',
      queryParameters: {'user_id': id},
    );
  }

  static Future<Response> getfollowing(int id) async {
    return await DioClient.client.get(
      '/user-followers/followings',
      queryParameters: {'user_id': id},
    );
  }

  static Future<Response> getBrandCloth(int id) async {
    return await DioClient.client.get(
      '/user-clothings/brands',
      queryParameters: {'user_id': id},
    );
  }

  static Future<Response> getColorCloth(int id) async {
    return await DioClient.client.get(
      '/user-clothings/colors',
      queryParameters: {'user_id': id},
    );
  }

  static Future<Response> getSeasonCloth(int id) async {
    return await DioClient.client.get(
      '/user-clothings/seasons',
      queryParameters: {'user_id': id},
    );
  }

  static Future<Response> getOccasionCloth(int id) async {
    return await DioClient.client.get(
      '/user-clothings/occasions',
      queryParameters: {'user_id': id},
    );
  }

  static Future<Response> savePost(Map<String, int> body) async {
    return await DioClient.client.post(
      '/saved-posts/create',
      data: body,
    );
  }

  static Future<Response> unSavePost(int id) async {
    return await DioClient.client.delete(
      '/saved-posts/remove',
      queryParameters: {'id': id},
    );
  }

  static Future<Response> deleteAccount(Map<String, String> body) async {
    return await DioClient.client.delete(
      '/users/delete-account',
      data: body,
    );
  }

  static Future<Response> getCities() async {
    return await DioClient.client.get('/cities/all');
  }

  static Future<Response> getAllNotification(int id) async {
    return await DioClient.client.get(
      '/notifications/all',
      queryParameters: {'user_id': id},
    );
  }

  static Future<Response> editComment(
      Map<String, dynamic> body, int commentId) async {
    return await DioClient.client.put(
      '/comments/update',
      queryParameters: {'id': commentId},
      data: body,
    );
  }

  static Future<Response> sharePostToChat(Map<String, dynamic> body) async {
    return await DioClient.client.post(
      '/user-chat-messages/send-message',
      data: body,
    );
  }

  static Future<Response> reportAPost(Map<String, dynamic> body) async {
    return await DioClient.client.post(
      '/post-reports/report',
      data: body,
    );
  }

  static Future<Response> archiveAPost(int postId) async {
    return await DioClient.client.put(
      '/posts/archive-post?post_id=$postId',
    );
  }

  static Future<Response> unArchiveAPost(int postId) async {
    return await DioClient.client.put(
      '/posts/unarchive-post?post_id=$postId',
    );
  }

  static Future<Response> reportAUser(Map<String, dynamic> body) async {
    return await DioClient.client.post(
      '/user-reports/report',
      data: body,
    );
  }

  static Future<Response> refreshToken(Map<String, dynamic> body) async {
    final dio = Dio(BaseOptions(
      baseUrl: ApiEndpoints.baseURL,
      headers: {
        'Content-Type': 'application/json',
      },
    ));
    return await dio.post(
      '/users/refresh-token',
      data: body,
    );
  }

  static Future<Response> deleteStory(int storyId) async {
    return await DioClient.client.delete(
      '/stories/remove',
      queryParameters: {'id': storyId},
    );
  }

  static Future<Response> blockUser(Map<String, dynamic> body) async {
    return await DioClient.client.post(
      '/user-blocks/block',
      data: body,
    );
  }

  static Future<Response> unblockUser(Map<String, dynamic> body) async {
    return await DioClient.client.put(
      '/user-blocks/unblock',
      data: body,
    );
  }

  static Future<Response> likeStory(Map<String, dynamic> body) async {
    return await DioClient.client.post(
      '/story-likes/like-story',
      data: body,
    );
  }

  static Future<Response> unLikeStory(Map<String, dynamic> body) async {
    return await DioClient.client.post(
      '/story-likes/unlike-story',
      data: body,
    );
  }

  static Future<Response> mylikedStoryIds(int id) async {
    return await DioClient.client.get(
      '/story-likes/my-liked-story-ids?id=$id',
    );
  }

  static Future<Response> checkOutfitExist(int id, String ids) async {
    return await DioClient.client
        .get('/user-outfits/outfits-exist?user_id=$id&user_clothing_ids=$ids');
  }

  static Future<Response> deleteComment(int commentId) async {
    return await DioClient.client
        .delete('/comments/remove', queryParameters: {"id": commentId});
  }

  static Future<Response> deleteOutfit(int outfitId) async {
    return await DioClient.client.delete('/user-outfits/remove',
        queryParameters: {"user_outfit_id": outfitId});
  }

  static Future<Response> editOutfit(
      int outfitId, String outfitImage, List<int> clothingIds) async {
    return await DioClient.client.put('/user-outfits/update',
        queryParameters: {"id": outfitId},
        data: {"outfit_image": outfitImage, "user_clothing_ids": null});
  }

  static Future<Response> getCouponCategories() async {
    return await DioClient.client.get(
      '/coupon-categories/all',
    );
  }
}

class DioClient {
  static final dio = Dio(BaseOptions(
    baseUrl: ApiEndpoints.baseURL,
    headers: {
      'Content-Type': 'application/json',
    },
    validateStatus: (status) => true,
  ));

  static final Dio _dio = Dio(BaseOptions(
    baseUrl: ApiEndpoints.baseURL,
    headers: {
      'Content-Type': 'application/json',
    },
  ));

  static Dio get client {
    _dio.interceptors.clear(); // Avoid duplicate interceptors

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        options.headers['Authorization'] = 'Bearer ${getAccessToken()}';
        return handler.next(options);
      },
      onError: (DioException e, handler) async {
        if (e.response?.statusCode == 401) {
          log('Access token expired, trying to refresh...');
          try {
            Map<String, dynamic> body = {"refresh_token": getRefreshToken()};
            final response = await Services.refreshToken(body);
            if (response.statusCode == 200 || response.statusCode == 201) {
              final userData = box.read('user');
              final newAccessToken = response.data['access_token'];
              userData['access_token'] = newAccessToken;
              box.write('user', userData);
              // Retry the original request
              final opts = e.requestOptions;
              opts.headers['Authorization'] =
                  'Bearer ${response.data["access_token"]}';

              final cloneReq = await _dio.fetch(opts);
              return handler.resolve(cloneReq);
            }
          } catch (refreshError) {
            logout();
            log('Token refresh failed: $refreshError');
            // Optional: redirect user to login
          }
        }
        return handler.next(e);
      },
    ));

    return _dio;
  }
}
