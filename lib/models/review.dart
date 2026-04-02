import 'user.dart';

Map<String, dynamic> _attr(Map<String, dynamic> json) {
  if (json.containsKey('attributes') && json['attributes'] is Map) {
    return json['attributes'] as Map<String, dynamic>;
  }
  return json;
}

class Review {
  final int id;
  final int rating;
  final String comment;
  final AppUser? author;

  const Review({
    required this.id,
    required this.rating,
    this.comment = '',
    this.author,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    final int id = json['id'] as int? ?? 0;
    final attr = _attr(json);

    AppUser? author;
    final authorData = attr['author'];
    if (authorData is Map) {
      final data = authorData['data'];
      if (data is Map) {
        final authorAttr = _attr(data as Map<String, dynamic>);
        author = AppUser(
          id: data['id'] as int? ?? 0,
          username: authorAttr['username'] as String? ?? '',
          email: authorAttr['email'] as String? ?? '',
        );
      } else if (authorData['id'] != null) {
        // v5 flat
        author = AppUser(
          id: authorData['id'] as int? ?? 0,
          username: authorData['username'] as String? ?? '',
          email: authorData['email'] as String? ?? '',
        );
      }
    }

    return Review(
      id: id,
      rating: attr['rating'] as int? ?? 0,
      comment: attr['comment'] as String? ?? '',
      author: author,
    );
  }
}
