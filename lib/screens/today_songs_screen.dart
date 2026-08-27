import 'package:flutter/material.dart';
import '../models/hira.dart';
import '../models/today_selection.dart';
import '../services/hira_service.dart';
import '../services/today_songs_service.dart';
import 'select_hira_screen.dart';
import 'hira_detail_screen.dart';

// Pejy mampiseho ny lisitry ny "Hira androany" rehetra voatahiry.
class TodaySongsScreen extends StatefulWidget {
  const TodaySongsScreen({super.key});

  @override
  State<TodaySongsScreen> createState() => _TodaySongsScreenState();
}

class _TodaySongsScreenState extends State<TodaySongsScreen> {
  List<TodaySelection> _selections = [];
  List<Hira> _allHira = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final hira = await HiraService.loadHira();
    final selections = await TodaySongsService.listSelections();
    setState(() {
      _allHira = hira;
      _selections = selections;
      _isLoading = false;
    });
  }

  Future<void> _openCreate() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => SelectHiraScreen(allHira: _allHira)),
    );
    if (created == true) {
      _load();
    }
  }

  Future<void> _openSelection(TodaySelection selection) async {
    final songs =
        _allHira.where((h) => selection.hiraIds.contains(h.id)).toList();
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TodaySelectionDetailScreen(
          selection: selection,
          songs: songs,
        ),
      ),
    );
  }

  Future<void> _deleteSelection(TodaySelection selection) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Fanafoanana'),
        content: Text('Hofoanana ve ny "${selection.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Tsia'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eny, foano'),
          ),
        ],
      ),
    );
    if (confirm == true && selection.filePath != null) {
      await TodaySongsService.deleteSelection(selection.filePath!);
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hira Androany'),
        actions: [
          IconButton(
            icon: const Icon(Icons.playlist_add),
            tooltip: 'Mamorona Hira Androany vaovao',
            onPressed: _isLoading ? null : _openCreate,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _selections.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.today, size: 64, color: Colors.grey.shade400),
                      const SizedBox(height: 12),
                      Text(
                        'Mbola tsy misy "Hira androany" voatahiry',
                        style: TextStyle(color: Colors.grey.shade600),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Kitiho ny + eo ambony hamorona vaovao',
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 12,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: _selections.length,
                  itemBuilder: (context, index) {
                    final selection = _selections[index];
                    return Card(
                      margin:
                          const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          child: const Icon(
                            Icons.today,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                        title: Text(
                          selection.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            '${selection.hiraIds.length} hira',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        trailing: IconButton(
                          iconSize: 20.0,
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.grey,
                          ),
                          onPressed: () => _deleteSelection(selection),
                        ),
                        onTap: () => _openSelection(selection),
                      ),
                    );
                  },
                ),
    );
  }
}

// Pejy mampiseho ny lisitry ny hira ao anatin'ny "Hira androany" iray voafantina.
class TodaySelectionDetailScreen extends StatelessWidget {
  final TodaySelection selection;
  final List<Hira> songs;

  const TodaySelectionDetailScreen({
    super.key,
    required this.selection,
    required this.songs,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(selection.name)),
      body: songs.isEmpty
          ? Center(
              child: Text(
                "Tsy misy hira ao anatin'ity Hira androany ity",
                style: TextStyle(color: Colors.grey.shade600),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: songs.length,
              itemBuilder: (context, index) {
                final hira = songs[index];
                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(
                      hira.lohateny,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        hira.sokajy,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => HiraDetailScreen(hira: hira),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
