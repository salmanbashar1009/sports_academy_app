// Player Model
class Player {
  final String name;
  final String position;
  final double attendance;
  final String? imageUrl;

  Player({
    required this.name,
    required this.position,
    required this.attendance,
    this.imageUrl,
  });
}
