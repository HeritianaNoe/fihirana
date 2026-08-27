class Hira {
  final int id;
  final String lohateny;
  final String sokajy;
  final Map<String, int> pejy;
  final String andininy;
  bool isFavorite;

  Hira({
    required this.id,
    required this.lohateny,
    required this.sokajy,
    required this.pejy,
    required this.andininy,
    this.isFavorite = false,
  });

  factory Hira.fromJson(Map<String, dynamic> json) {
    return Hira(
      id: json['id'] as int,
      lohateny: json['lohateny'] as String,
      sokajy: json['sokajy'] as String? ?? 'Tsy voasokajy',
      pejy: (json['pejy'] as Map<String, dynamic>? ?? {})
          .map((key, value) => MapEntry(key, value as int)),
      andininy: json['andininy'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'lohateny': lohateny,
        'sokajy': sokajy,
        'pejy': pejy,
        'andininy': andininy,
      };

  Hira copyWith({bool? isFavorite}) {
    return Hira(
      id: id,
      lohateny: lohateny,
      sokajy: sokajy,
      pejy: pejy,
      andininy: andininy,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
