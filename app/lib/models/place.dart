class Place {
  final int id;
  final String name;
  final String imageUrl;
  final double rating;
  final bool favorite;

  const Place({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.rating,
    required this.favorite,
  });

  /// [baseUrl] turns a relative image path from the API
  /// (e.g. "/images/hoi-an.jpg") into a full URL.
  factory Place.fromJson(Map<String, dynamic> json, {String baseUrl = ''}) {
    final String image = json['imageUrl'] as String? ?? '';

    return Place(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String? ?? '',
      imageUrl: image.startsWith('http') ? image : '$baseUrl$image',
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      favorite: json['favorite'] as bool? ?? false,
    );
  }
}
