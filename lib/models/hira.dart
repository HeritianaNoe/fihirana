class Hira {
  final int id;
  final String title;
  final String category;
  final String lyrics;
  bool isFavorite;

  Hira({
    required this.id,
    required this.title,
    required this.category,
    required this.lyrics,
    this.isFavorite = false,
  });

  factory Hira.fromJson(Map<String, dynamic> json) {
    return Hira(
      id: json['id'] as int,
      title: json['title'] as String,
      category: json['category'] as String? ?? 'Tsy voasokajy',
      lyrics: json['lyrics'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'lyrics': lyrics,
      };

  Hira copyWith({bool? isFavorite}) {
    return Hira(
      id: id,
      title: title,
      category: category,
      lyrics: lyrics,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
