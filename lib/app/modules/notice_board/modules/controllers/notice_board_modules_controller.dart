// ignore_for_file: prefer_interpolation_to_compose_strings

import 'package:bikelog_strive_app/app/core/services/storage_service/storage_service.dart';
import 'package:get/get.dart';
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

  Post({
    required this.id,
    this.teamId,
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
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    final creator = json['creatorId'] ?? {};
    final firstName = creator['firstName'] ?? '';
    final lastName = creator['lastName'] ?? '';
    final List mediaList = (json['media'] is List) ? json['media'] : [];
    final List lovedBy = (json['lovedBy'] is List) ? json['lovedBy'] : [];
    final List commentsList = (json['comments'] is List)
        ? json['comments']
        : [];

    return Post(
      id: json['_id'] ?? '',
      teamId: json['teamId'],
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

    // If fetchPosts didn't populate anything (e.g. no token or network error), show sample posts
    if (posts.isEmpty) {
      posts.value = [
        Post(
          id: '1',
          author: 'Fergus (Coach)',
          role: 'Admin',
          time: '1h ago',
          content:
              'Lineup published for Saturday vs Rivals. Check positions and arrive 45 mins early.',
          likes: 12,
          comments: 0,
        ),
        Post(
          id: '2',
          author: 'Sarah O',
          role: 'Player',
          time: '24m ago',
          content: 'Heads up – training kit pick-up tomorrow!',
          likes: 12,
          comments: 0,
        ),
        Post(
          id: '3',
          author: 'Sarah O',
          role: 'Player',
          time: '3h ago',
          content:
              'Great work today – thanks everyone! Shared some drills in the photos.',
          likes: 12,
          comments: 0,
          imageUrl:
              'https://images.unsplash.com/photo-1461896836934-ffe607ba8211?w=400',
        ),
      ];
    }
  }

  // Create a new post
  void createPost(String title, String content) {
    final newPost = Post(
      id: DateTime.now().toString(),
      author: 'Coach Liam',
      role: 'Admin',
      time: 'Just now',
      content: '$title\n\n$content',
      likes: 0,
      comments: 0,
    );
    posts.insert(0, newPost);
  }

  // Increment likes for a post
  void likePost(int index) {
    if (index >= 0 && index < posts.length) {
      posts[index].likes++;
      posts.refresh();
    }
  }

  // Increment comments for a post
  void addComment(int index) {
    if (index >= 0 && index < posts.length) {
      posts[index].comments++;
      posts.refresh();
    }
  }

  // Search functionality (to be implemented)
  void searchPosts(String query) {
    // Implement search logic
    // Filter posts based on query
  }

  // Refresh posts
  void refreshPosts() {
    // Fetch new posts from API
    fetchPosts();
  }

  /// Fetch posts for the team from the API and map them into `Post` objects.
  Future<void> fetchPosts() async {
    if (authToken.isEmpty) {
      // No token configured; skip remote fetch.
      return;
    }

    try {
      const String url =
          'http://206.162.244.131:5100/api/v1/post/team/6950c926376d8c8ed189b562';
      final response = await _dio.get(
        url,
        options: Options(headers: {'Authorization': authToken}),
      );

      if (response.statusCode == 200) {
        final body = response.data;
        if (body is Map && (body['success'] == true || body['data'] != null)) {
          final data = body['data'] as List<dynamic>;
          final fetched = data
              .map((e) => Post.fromJson(Map<String, dynamic>.from(e)))
              .toList();
          posts.value = fetched;
        }
      }
    } catch (e) {
      // ignore: avoid_print
      print('Error fetching posts: $e');
    }
  }

  /// Fetch a single post's details (including comments) from the API.
  /// Returns `null` on error or when token is not set.
  Future<PostDetail?> fetchPostDetails(String postId) async {
    if (authToken.isEmpty) return null;

    try {
      final String url = 'http://206.162.244.131:5100/api/v1/post/$postId';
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
      // ignore: avoid_print
      print('Error fetching post details: $e');
    }

    return null;
  }
}

final count = 0.obs;

void increment() => count.value++;
