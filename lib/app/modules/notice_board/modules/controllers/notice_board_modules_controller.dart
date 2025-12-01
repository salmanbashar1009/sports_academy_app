import 'package:get/get.dart';

class Post {
  final String id;
  final String author;
  final String role;
  final String time;
  final String content;
  int likes;
  int comments;
  final String? imageUrl;

  Post({
    required this.id,
    required this.author,
    required this.role,
    required this.time,
    required this.content,
    required this.likes,
    required this.comments,
    this.imageUrl,
  });
}

class NoticeBoardModulesController extends GetxController {
  // Observable list of posts
  final RxList<Post> posts = <Post>[].obs;


  @override
  void onInit() {
    super.onInit();
    _loadInitialPosts();
  }

  // Load initial posts
  void _loadInitialPosts() {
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
    // TODO: Implement search logic
    // Filter posts based on query
  }

  // Refresh posts
  void refreshPosts() {
    // TODO: Implement refresh logic
    // Fetch new posts from API
  }

  @override
  void onClose() {
    super.onClose();
  }
}

  final count = 0.obs;



  void increment() => count.value++;


