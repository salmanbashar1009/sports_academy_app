// // Models
// class MediaItem {
//   final String id;
//   final String url;
//   final MediaType type;
//
//   MediaItem({
//     required this.id,
//     required this.url,
//     required this.type,
//   });
// }
//
// enum MediaType { photo, video }
//
// enum FilterType { all, photos, videos }

class MediaItem {
  final String id;
  final String url;        // image or video URL
  final bool isVideo;

  MediaItem({
    required this.id,
    required this.url,
    required this.isVideo,
  });
}

final List<MediaItem> dummyMedia = [
  MediaItem(id: '1', url: 'https://picsum.photos/300/300?random=1', isVideo: false),
  MediaItem(id: '2', url: 'https://picsum.photos/300/300?random=2', isVideo: false),
  MediaItem(id: '3', url: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4', isVideo: true),
  MediaItem(id: '4', url: 'https://picsum.photos/300/300?random=4', isVideo: false),
  MediaItem(id: '5', url: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4', isVideo: true),
  MediaItem(id: '6', url: 'https://picsum.photos/300/300?random=6', isVideo: false),
  MediaItem(id: '7', url: 'https://picsum.photos/300/300?random=7', isVideo: false),
  MediaItem(id: '8', url: 'https://picsum.photos/300/300?random=8', isVideo: false),
  MediaItem(id: '9', url: 'https://picsum.photos/300/300?random=9', isVideo: false),
  MediaItem(id: '10', url: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4', isVideo: true),
];