// ignore_for_file: prefer_interpolation_to_compose_strings

import 'package:bikelog_strive_app/app/core/services/storage_service/storage_service.dart';
import 'package:bikelog_strive_app/app/core/urls/urls.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart' hide FormData, MultipartFile;
import 'package:dio/dio.dart';

class Comment {
  final String authorId;
  final String authorName;
  final String? authorImageUrl;
  final String text;
  final DateTime createdAt;

  Comment({
    required this.authorId,
    required this.authorName,
    this.authorImageUrl,
    required this.text,
    required this.createdAt,
  });
}

class PostDetail {
  final Post post;
  final List<Comment> comments;

  PostDetail({required this.post, this.comments = const []});
}

class Post {
  final String id;
  final String? teamId;
  final String creatorId; // Creator's user ID
  final String author;
  final String role;
  final DateTime? dateTime;
  final String time; // friendly time label used in UI (e.g. "1h ago")
  final String title;
  final String content;
  int likes;
  int comments;
  final List<String> media;
  final bool isPinned;
  final String? imageUrl; // convenience: first media item or null
  final String? authorImageUrl; // creator's profile image URL
  final List<String> likedBy; // List of user IDs who liked this post

  Post({
    required this.id,
    this.teamId,
    required this.creatorId,
    required this.author,
    this.role = 'Player',
    this.dateTime,
    this.time = '',
    this.title = '',
    required this.content,
    this.likes = 0,
    this.comments = 0,
    this.media = const [],
    this.isPinned = false,
    this.imageUrl,
    this.authorImageUrl,
    this.likedBy = const [],
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    final creator = json['creatorId'] ?? {};
    final firstName = creator['firstName'] ?? '';
    final lastName = creator['lastName'] ?? '';
    final creatorId = creator['_id'] ?? '';
    final List mediaList = (json['media'] is List) ? json['media'] : [];
    final List lovedBy = (json['lovedBy'] is List) ? json['lovedBy'] : [];
    final List commentsList = (json['comments'] is List)
        ? json['comments']
        : [];

    final List<String> likedByUserIds = lovedBy
        .map((user) => (user is Map ? user['_id'] : user).toString())
        .toList();

    return Post(
      id: json['_id'] ?? '',
      teamId: json['teamId'],
      creatorId: creatorId,
      author: (firstName + (lastName.isNotEmpty ? ' ' + lastName : '')).trim(),
      role: creator['role'] ?? 'Player',
      dateTime: DateTime.tryParse(json['dateTime'] ?? ''),
      time: json['time'] ?? '',
      title: json['title'] ?? '',
      content: json['textContent'] ?? json['content'] ?? '',
      likes: lovedBy.length,
      comments: commentsList.length,
      media: mediaList.map((e) => e.toString()).toList(),
      isPinned: json['isPinned'] == true,
      imageUrl: mediaList.isNotEmpty ? mediaList.first.toString() : null,
      authorImageUrl: creator['imageUrl'],
      likedBy: likedByUserIds,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'teamId': teamId,
      'creatorId': author,
      'dateTime': dateTime?.toIso8601String(),
      'time': time,
      'title': title,
      'textContent': content,
      'media': media,
      'isPinned': isPinned,
    };
  }
}

class NoticeBoardModulesController extends GetxController {
  // Observable list of posts
  final RxList<Post> posts = <Post>[].obs;
  final RxBool hasNewPosts = false.obs;

  /// Set this token before calling `fetchPosts()` or replace with your
  /// app's auth mechanism. If empty, fetch will be skipped.
  String authToken = '';

  final Dio _dio = Dio();

  @override
  void onInit() {
    super.onInit();
    // Read persisted auth token (if any) from StorageService
    final storageService = StorageService();
    final stored = storageService.authToken;
    if (stored != null && stored.isNotEmpty) {
      authToken = stored;
    }

    _loadInitialPosts();
  }

  // Load initial posts from API if possible, otherwise fall back to sample data
  Future<void> _loadInitialPosts() async {
    // Try to fetch from API (will no-op if authToken is empty)
    await fetchPosts();
  }

  // Create a new post
  Future<void> createPost(String title, String content) async {
    // Refresh posts from API to show the newly created post
    await fetchPosts();
  }

  // Increment likes for a post
  Future<void> likePost(int index) async {
    if (index >= 0 && index < posts.length) {
      final userId = await _getUserId();
      if (userId == null) return;

      final post = posts[index];
      final alreadyLiked = post.likedBy.contains(userId);

      if (alreadyLiked) {
        // Unlike: remove user from likedBy list
        post.likedBy.remove(userId);
        post.likes--;
      } else {
        // Like: add user to likedBy list
        post.likedBy.add(userId);
        post.likes++;
      }
      posts.refresh();

      // Make API call in background
      final success = await lovePost(post.id);

      if (!success) {
        // Revert if API call fails
        if (alreadyLiked) {
          post.likedBy.add(userId);
          post.likes++;
        } else {
          post.likedBy.remove(userId);
          post.likes--;
        }
        posts.refresh();
      }
    }
  }

  // Increment comments for a post
  void addComment(int index) {
    if (index >= 0 && index < posts.length) {
      posts[index].comments++;
      posts.refresh();
    }
  }

  /// Post a comment to a post
  Future<bool> postComment(String postId, String commentText) async {
    if (authToken.isEmpty) return false;

    try {
      final String url = '${Urls.baseUrl}/post/$postId/comment';
      debugPrint('💬 Posting comment to: $url');

      final response = await _dio.post(
        url,
        options: Options(headers: {'Authorization': authToken}),
        data: {'commentText': commentText},
      );

      debugPrint('📋 Comment response status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint('✅ Comment posted successfully');
        return true;
      }
      debugPrint('❌ Comment failed with status: ${response.statusCode}');
      return false;
    } catch (e) {
      debugPrint('❌ Error posting comment: $e');
      return false;
    }
  }

  // Search functionality (to be implemented)
  void searchPosts(String query) {
    // Implement search logic
    // Filter posts based on query
  }

  // Refresh posts
  Future<void> refreshPosts() async {
    // Fetch new posts from API
    await fetchPosts();
    // Clear the new posts flag after refresh
    hasNewPosts.value = false;
  }

  /// Fetch posts for the team from the API and map them into `Post` objects.
  /// Set [forceRefresh] to true to bypass the "new posts" banner and update immediately
  /// (used after creating or updating a post).
  Future<void> fetchPosts({bool forceRefresh = false}) async {
    if (authToken.isEmpty) {
      // No token configured; skip remote fetch.
      debugPrint('❌ Error: authToken is empty');
      return;
    }

    try {
      final storageService = StorageService();
      final teamId = storageService.teamId;

      debugPrint('🔍 fetchPosts called - teamId from StorageService: $teamId');

      if (teamId == null || teamId.isEmpty) {
        // No team ID available; skip fetch
        debugPrint('❌ Error: teamId not found in StorageService');
        return;
      }

      final String url = '${Urls.baseUrl}/post/team/$teamId';
      debugPrint('📡 Fetching posts from: $url');
      final response = await _dio.get(
        url,
        options: Options(headers: {'Authorization': authToken}),
      );

      if (response.statusCode == 200) {
        final body = response.data;
        if (body is Map && (body['success'] == true || body['data'] != null)) {
          final data = body['data'] as List<dynamic>;
          debugPrint('✅ Fetched ${data.length} posts');
          final fetched = data
              .map((e) => Post.fromJson(Map<String, dynamic>.from(e)))
              .toList();

          // Check if there are new posts (only if not forcing refresh)
          if (!forceRefresh && posts.isNotEmpty && fetched.isNotEmpty) {
            // If the first post in the new fetch is different from current first post, show banner
            if (fetched.first.id != posts.first.id) {
              hasNewPosts.value = true;
              return; // Don't update posts yet, wait for user to tap refresh
            }
          }

          posts.value = fetched;
          hasNewPosts.value = false;
        }
      }
    } catch (e) {
      // avoid_print
      debugPrint('Error fetching posts: $e');
    }
  }

  /// Fetch a single post's details (including comments) from the API.
  /// Returns `null` on error or when token is not set.
  Future<PostDetail?> fetchPostDetails(String postId) async {
    if (authToken.isEmpty) return null;

    try {
      final String url = '${Urls.baseUrl}/post/$postId';
      final response = await _dio.get(
        url,
        options: Options(headers: {'Authorization': authToken}),
      );

      if (response.statusCode == 200) {
        final body = response.data;
        if (body is Map && body['data'] != null) {
          final data = body['data'];
          Map<String, dynamic> postJson;

          if (data is List && data.isNotEmpty) {
            postJson = Map<String, dynamic>.from(data.first);
          } else if (data is Map) {
            postJson = Map<String, dynamic>.from(data);
          } else {
            return null;
          }

          final post = Post.fromJson(postJson);

          final List commentsRaw = (postJson['comments'] is List)
              ? postJson['comments'] as List
              : [];
          final comments = commentsRaw.map<Comment>((c) {
            final by = c['commentBy'] ?? {};
            final first = by['firstName'] ?? '';
            final last = by['lastName'] ?? '';
            final name = (first + (last.isNotEmpty ? ' ' + last : '')).trim();
            return Comment(
              authorId: by['_id'] ?? '',
              authorName: name,
              authorImageUrl: by['imageUrl'],
              text: c['commentText'] ?? '',
              createdAt:
                  DateTime.tryParse(c['createdAt'] ?? '') ?? DateTime.now(),
            );
          }).toList();

          return PostDetail(post: post, comments: comments);
        }
      }
    } catch (e) {
      // avoid_print
      debugPrint('Error fetching post details: $e');
    }

    return null;
  }

  /// Update an existing post (only owner can update)
  Future<bool> updatePost(
    String postId,
    String title,
    String content,
    List<String> mediaFiles,
  ) async {
    if (authToken.isEmpty) return false;

    try {
      final formData = FormData();

      // Add media files if provided
      if (mediaFiles.isNotEmpty) {
        for (int i = 0; i < mediaFiles.length; i++) {
          final multipartFile = await MultipartFile.fromFile(
            mediaFiles[i],
            filename: 'file$i',
          );
          formData.files.add(MapEntry('files', multipartFile));
        }
      }

      // Add other fields
      formData.fields.addAll([
        MapEntry('title', title),
        MapEntry('textContent', content),
        MapEntry('dateTime', DateTime.now().toIso8601String()),
      ]);

      final String url = '${Urls.baseUrl}/post/$postId';
      final response = await _dio.patch(
        url,
        data: formData,
        options: Options(headers: {'Authorization': authToken}),
      );

      if (response.statusCode == 200) {
        // Refresh posts after successful update with forceRefresh=true
        // to bypass the "new posts" banner and update immediately
        await fetchPosts(forceRefresh: true);
        return true;
      }
      return false;
    } catch (e) {
      // avoid_print
      debugPrint('Error updating post: $e');
      return false;
    }
  }

  /// Delete an existing post (only owner can delete)
  Future<bool> deletePost(String postId) async {
    if (authToken.isEmpty) return false;

    try {
      final String url = '${Urls.baseUrl}/post/$postId';
      debugPrint('🗑️ Deleting post: $postId from $url');

      final response = await _dio.delete(
        url,
        options: Options(headers: {'Authorization': authToken}),
      );

      debugPrint('📋 Delete response status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 204) {
        debugPrint('✅ Post deleted successfully');
        // Refresh posts after successful deletion
        await fetchPosts(forceRefresh: true);
        return true;
      }
      debugPrint('❌ Delete failed with status: ${response.statusCode}');
      return false;
    } catch (e) {
      debugPrint('❌ Error deleting post: $e');
      return false;
    }
  }

  /// Share a post
  Future<bool> sharePost(String postId) async {
    if (authToken.isEmpty) return false;

    try {
      final String url = '${Urls.baseUrl}/post/$postId/share';
      debugPrint('📤 Sharing post: $postId to $url');

      final response = await _dio.post(
        url,
        options: Options(headers: {'Authorization': authToken}),
      );

      debugPrint('📋 Share response status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint('✅ Post shared successfully');
        return true;
      }
      debugPrint('❌ Share failed with status: ${response.statusCode}');
      return false;
    } catch (e) {
      debugPrint('❌ Error sharing post: $e');
      return false;
    }
  }

  /// Like/Love a post
  Future<bool> lovePost(String postId) async {
    if (authToken.isEmpty) return false;

    try {
      final String url = '${Urls.baseUrl}/post/$postId/love';
      print('❤️ Loving post: $postId to $url');

      final response = await _dio.post(
        url,
        options: Options(headers: {'Authorization': authToken}),
      );

      print('📋 Love response status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ Post loved successfully');
        return true;
      }
      print('❌ Love failed with status: ${response.statusCode}');
      return false;
    } catch (e) {
      print('❌ Error loving post: $e');
      return false;
    }
  }

  /// Get current user ID from secure storage
  Future<String?> _getUserId() async {
    const storage = FlutterSecureStorage();
    return await storage.read(key: 'userId');
  }
}

final count = 0.obs;

void increment() => count.value++;
