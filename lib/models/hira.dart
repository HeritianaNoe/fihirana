import '../utils/app_constants.dart';
import '../utils/caesar.dart';

class Hira {
  final int id;
  final String lohateny;
  final String sokajy;
  final Map<String, int> pejy;

  /// Tononkira voahodina (encrypted) avy amin'ny DB.
  /// Tsy alamina raha tsy ilaina (lazy decrypt) mba hahafana ny lisitra.
  final String _encryptedAndininy;

  /// Cache ny tononkira efa voala (decrypted).
  String? _andininyCache;

  bool isFavorite;

  Hira({
    required this.id,
    required this.lohateny,
    required this.sokajy,
    required this.pejy,
    required String encryptedAndininy,
    this.isFavorite = false,
  }) : _encryptedAndininy = encryptedAndininy;

  /// Tononkira (andininy) – alamina (decrypt) indray mandeha ihany
  /// ary voatahiry ao anaty cache.
  String get andininy {
    _andininyCache ??=
        Caesar.decrypt(_encryptedAndininy, AppConstants.caesarKey);
    return _andininyCache!;
  }

  /// Mamorona Hira avy amin'ny andalana (row) ao amin'ny tabilao "hira" +
  /// ny "pejyByHiraId".
  ///
  /// Ny saha `lohateny` sy `sokajy` dia alamina (decrypt) avy hatrany
  /// (ilaina amin'ny lisitra). Ny `andininy` dia tazonina encrypted
  /// ary alamina lazy fotsiny.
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
      encryptedAndininy: map['andininy'] as String? ?? '',
      pejy: pejyByHiraId[id] ?? const {},
      isFavorite: (map['is_favorite'] as int? ?? 0) == 1,
    );
  }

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
      encryptedAndininy: json['andininy'] as String? ?? '',
      isFavorite: json['is_favorite'] as bool? ?? false,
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
      encryptedAndininy: _encryptedAndininy,
      isFavorite: isFavorite ?? this.isFavorite,
    ).._andininyCache = _andininyCache;
  }
}
