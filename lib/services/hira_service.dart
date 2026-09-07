import '../database/database_helper.dart';
import '../models/hira.dart';

/// Service mikarakara ny famakiana sy fanovana ny angon-drakitry ny hira,
/// izay tahirizina ao anaty database SQLite (teo aloha dia rakitra
/// assets/data/hira.json no novakiana mivantana + SharedPreferences ho
/// an'ny hira tiana; ankehitriny dia ny database iray ihany no loharanom-baovao).
class HiraService {
  /// Alaina avokoa ireo hira rehetra ao amin'ny database, miaraka amin'ny
  /// pejin-tsirairay isaky ny boky (Hasina / Dera / Vaovao) sy ny sata
  /// "tiana" (favorite).
  static Future<List<Hira>> loadHira() async {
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

    return hiraRows.map((row) => Hira.fromMap(row, pejyByHiraId)).toList();
  }

  /// Mamadika ny satan'ny hira iray ho "tiana" na tsia, ao amin'ny database.
  /// Toy ny teo aloha, ny mpiantsehatra (screen) no mamadika ny
  /// `hira.isFavorite` eo an-toerana aorian'ny fiantsoana ity method ity.
  static Future<void> toggleFavorite(Hira hira) async {
    final db = await DatabaseHelper.instance.database;
    final newValue = hira.isFavorite ? 0 : 1;
    await db.update(
      'hira',
      {'is_favorite': newValue},
      where: 'id = ?',
      whereArgs: [hira.id],
    );
  }

  /// Alaina ny id-n'ireo hira voamarika ho "tiana".
  static Future<List<String>> getFavoriteIds() async {
    final db = await DatabaseHelper.instance.database;
    final rows = await db.query(
      'hira',
      columns: ['id'],
      where: 'is_favorite = 1',
    );
    return rows.map((row) => (row['id'] as int).toString()).toList();
  }
}
