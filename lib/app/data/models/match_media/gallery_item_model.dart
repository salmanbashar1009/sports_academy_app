class GalleryItem {
  final String url;
  final bool isVideo;
  final bool isLarge;

  GalleryItem({
    required this.url,
    required this.isVideo,
    this.isLarge = false,
  });
}