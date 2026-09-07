import '../utils/app_constants.dart';
import '../utils/caesar.dart';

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

  /// Mamorona Hira avy amin'ny andalana (row) ao amin'ny tabilao "hira" +
  /// ny "pejyByHiraId" (id -> {boky: pejy}) nalaina tao amin'ny tabilao
  /// "hira_pejy" ao amin'ny database SQLite.
  ///
  /// Ny saha `lohateny`, `sokajy` ary `andininy` dia voahodina (encrypted)
  /// ao anaty database, ka alefa amin'ny [Caesar.decrypt] alohan'ny
  /// fampiasana azy.
  factory Hira.fromMap(
    Map<String, Object?> map,
    Map<int, Map<String, int>> pejyByHiraId,
  ) {
    final id = map['id'] as int;
    final key = AppConstants.caesarKey;
    final decryptedSokajy =
        Caesar.decrypt(map['sokajy'] as String? ?? '', key);
    return Hira(
      id: id,
      lohateny: Caesar.decrypt(map['lohateny'] as String? ?? '', key),
      sokajy: decryptedSokajy.isEmpty ? 'Tsy voasokajy' : decryptedSokajy,
      andininy: Caesar.decrypt(map['andininy'] as String? ?? '', key),
      pejy: pejyByHiraId[id] ?? const {},
      isFavorite: (map['is_favorite'] as int? ?? 0) == 1,
    );
  }

  /// Ny sasin-drakitra ho an'ny tabilao "hira" (tsy misy ny "pejy", satria
  /// tabilao "hira_pejy" manokana no mitahiry azy io).
  /// Tandremo: ity dia mamerina ny sanda efa voadika (plaintext).
  /// Raha te-hanoratra indray ao anaty DB dia mila encrypt aloha.
  Map<String, Object?> toMap() => {
        'id': id,
        'lohateny': lohateny,
        'sokajy': sokajy,
        'andininy': andininy,
        'is_favorite': isFavorite ? 1 : 0,
      };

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
