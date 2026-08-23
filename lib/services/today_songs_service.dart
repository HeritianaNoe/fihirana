import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/today_selection.dart';

// Service mikarakara ny fitahirizana sy famakiana ireo "Hira androany"
// (rakitra JSON tsirairay mirakitra hira maromaro voafantina).
class TodaySongsService {
  static const String _folderName = 'hira_androany';

  static Future<Directory> _getFolder() async {
    final appDir = await getApplicationDocumentsDirectory();
    final folder = Directory('${appDir.path}/$_folderName');
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }
    return folder;
  }

  // Manadio ny anarana mba ho azo ampiasaina ho anaran-drakitra
  // (esorina ireo marika tsy eken'ny rafitra findrindriky).
  static String sanitizeFileName(String name) {
    final trimmed = name.trim();
    final cleaned = trimmed.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
    return cleaned.isEmpty ? 'hira_androany' : cleaned;
  }

  // Alaina avokoa ireo "Hira androany" voatahiry, alahatra araka ny
  // vaovao indrindra aloha.
  static Future<List<TodaySelection>> listSelections() async {
    final folder = await _getFolder();

    final files = folder
        .listSync()
        .whereType<File>()
        .where((f) => f.path.toLowerCase().endsWith('.json'))
        .toList();

    final List<TodaySelection> selections = [];
    for (final file in files) {
      try {
        final content = await file.readAsString();
        final Map<String, dynamic> data =
            json.decode(content) as Map<String, dynamic>;
        selections.add(TodaySelection.fromJson(data, filePath: file.path));
      } catch (_) {
        // Aleo tsy ampidirina raha misy rakitra simba na tsy azo vakiana.
      }
    }

    selections.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return selections;
  }

  // Mitahiry safidin-kira vaovao ho rakitra JSON.
  // Raha mbola misy rakitra mitondra anarana mitovy dia soloina.
  static Future<File> saveSelection({
    required String name,
    required List<int> hiraIds,
  }) async {
    final folder = await _getFolder();
    final safeName = sanitizeFileName(name);
    final file = File('${folder.path}/$safeName.json');

    final selection = TodaySelection(
      name: name.trim(),
      createdAt: DateTime.now(),
      hiraIds: hiraIds,
    );

    await file.writeAsString(json.encode(selection.toJson()));
    return file;
  }

  static Future<void> deleteSelection(String filePath) async {
    final file = File(filePath);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
