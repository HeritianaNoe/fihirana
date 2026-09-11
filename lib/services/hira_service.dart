import '../database/database_helper.dart';
import '../models/hira.dart';

/// Service mikarakara ny famakiana sy fanovana ny angon-drakitry ny hira,
/// izay tahirizina ao anaty database SQLite.
///
/// Misy cache ao anaty fahatsiarovana (memory) mba tsy hiverina hamaky
/// sy hanala (decrypt) ny hira rehetra isaky ny miditra na miverina
/// amin'ny lisitra. Izany no mahatonga ny app haingana kokoa.
class HiraService {
  static List<Hira>? _cache;

  /// Mamerina ny lisitra efa voatahiry (cache). Raha mbola tsy misy dia
  /// mamaky ny database indray mandeha ary manala (decrypt) ny saha
  /// ilaina amin'ny lisitra (lohateny + sokajy). Ny tononkira (andininy)
  /// dia alaina lazy (rehefa ilaina ihany).
  static Future<List<Hira>> loadHira({bool forceReload = false}) async {
    if (_cache != null && !forceReload) {
      return _cache!;
    }

    final db = await DatabaseHelper.instance.database;

    final hiraRows = await db.query('hira', orderBy: 'id ASC');
    final pejyRows = await db.query('hira_pejy');

    // Alahatra ny pejin'ny boky isaky ny hira (id -> {boky: pejy})
    final Map<int, Map<String, int>> pejyByHiraId = {};
    for (final row in pejyRows) {
      final hiraId = row['hira_id'] as int;
      final boky = row['boky'] as String;
      final pejy = row['pejy'] as int;
      pejyByHiraId.putIfAbsent(hiraId, () => {})[boky] = pejy;
    }

    _cache = hiraRows
        .map((row) => Hira.fromMap(row, pejyByHiraId))
        .toList(growable: false);

    return _cache!;
  }

  /// Mamadika ny satan'ny hira iray ho "tiana" na tsia, ao amin'ny database
  /// sy ao amin'ny cache.
  static Future<void> toggleFavorite(Hira hira) async {
    final db = await DatabaseHelper.instance.database;
    final newValue = hira.isFavorite ? 0 : 1;
    await db.update(
      'hira',
      {'is_favorite': newValue},
      where: 'id = ?',
      whereArgs: [hira.id],
    );
    // Havaozina ny cache eo an-toerana (tsy mila reload feno)
    hira.isFavorite = !hira.isFavorite;
  }

  /// Alaina ny id-n'ireo hira voamarika ho "tiana".
  static Future<List<String>> getFavoriteIds() async {
    final list = await loadHira();
    return list
        .where((h) => h.isFavorite)
        .map((h) => h.id.toString())
        .toList();
  }

  /// Manala ny cache (mampiasa raha ilaina force reload).
  static void clearCache() {
    _cache = null;
  }
}
