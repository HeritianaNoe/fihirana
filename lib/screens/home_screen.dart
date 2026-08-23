import 'package:flutter/material.dart';
import '../models/hira.dart';
import '../services/hira_service.dart';
import 'category_screen.dart';
import 'favorites_screen.dart';
import 'hira_detail_screen.dart';
import 'today_songs_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Hira> _allHira = [];
  List<Hira> _filtered = [];
  bool _isLoading = true;
  bool _sortAlphabetically = false;
  final TextEditingController _searchCtrl = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final data = await HiraService.loadHira();
    setState(() {
      _allHira = data;
      _isLoading = false;
    });
    _applyFilters();
  }

  void _applyFilters() {
    setState(() {
      _filtered = _allHira.where((h) {
        // Search
        final q = _searchCtrl.text.toLowerCase().trim();
        final matchesSearch = q.isEmpty ||
            h.title.toLowerCase().contains(q);

        return matchesSearch;
      }).toList();

      // Alaogana araka ny abidia (A-Z)
      if (_sortAlphabetically) {
        _filtered.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
      }
    });
  }

  Future<void> _toggleFavorite(Hira hira) async {
    await HiraService.toggleFavorite(hira);
    setState(() {
      hira.isFavorite = !hira.isFavorite;
    });
    _applyFilters();
  }

  // Dialog mampiseho ny mombamomba ny fampiharana (About Dialog)
  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Icon(
                Icons.menu_book,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 10),
              const Text('Fihirana Katolika'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Dikan-teny: 1.0.0',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text(
                'Fampiharana ahitana ireo tononkira fihirana katolika malagasy.',
              ),
              const Divider(height: 24),
              Row(
                children: [
                  Icon(Icons.code, size: 18, color: Colors.grey.shade600),
                  const SizedBox(width: 8),
                  Text(
                    'RASOLOMANANA Heritiana Noe',
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(Icons.copyright, size: 18, color: Colors.grey.shade600),
                  const SizedBox(width: 8),
                  Text(
                    '2026 - Zo rehetra voaaro',
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Akatona'),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // Drawer any amin'ny havanan'ny appbar (Sokajy, Hira tiana, Mombamomba)
  Widget _buildDrawer() {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
              ),
              child: const Row(
                children: [
                  Icon(Icons.menu_book, color: Colors.white, size: 32),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Fihirana Katolika',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: Icon(
                Icons.category_outlined,
                color: Theme.of(context).colorScheme.primary,
              ),
              title: const Text('Sokajy'),
              onTap: () async {
                Navigator.pop(context);
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CategoryScreen()),
                );
                _load();
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.favorite,
                color: Colors.redAccent,
              ),
              title: const Text('Hira tiana'),
              onTap: () async {
                Navigator.pop(context);
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const FavoritesScreen()),
                );
                _load();
              },
            ),
            ListTile(
              leading: Icon(
                Icons.today,
                color: Theme.of(context).colorScheme.primary,
              ),
              title: const Text('Hira androany'),
              onTap: () async {
                Navigator.pop(context);
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TodaySongsScreen()),
                );
                _load();
              },
            ),
            const Divider(),
            ListTile(
              leading: Icon(
                Icons.info_outline,
                color: Theme.of(context).colorScheme.primary,
              ),
              title: const Text('Mombamomba ny app'),
              onTap: () {
                Navigator.pop(context);
                _showAboutDialog();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: const Text('Fihirana Katolika'),
        leading: IconButton(
          icon: const Icon(Icons.menu),
          tooltip: 'Safidy',
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
      ),
      drawer: _buildDrawer(),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                  child: Row(
                    children: [
                      
                      Expanded(
                        child: TextField(
                          controller: _searchCtrl,
                          decoration: InputDecoration(
                            hintText: 'Hitady hira...',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: _searchCtrl.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear),
                                    onPressed: () {
                                      _searchCtrl.clear();
                                      _applyFilters();
                                    },
                                  )
                                : null,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 10,
                              horizontal: 16,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          onChanged: (_) => _applyFilters(),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Icon Alaogana Abidia A-Z (ao anaty boribory)
                      Material(
                        color: _sortAlphabetically
                            ? Theme.of(context)
                                .colorScheme
                                .primary
                                .withValues(alpha:0.2)
                            : Theme.of(context)
                                .colorScheme
                                .surfaceContainerHighest,
                        shape: const CircleBorder(),
                        clipBehavior: Clip.antiAlias,
                        child: IconButton(
                          icon: Icon(
                            Icons.sort_by_alpha,
                            color: _sortAlphabetically
                                ? Theme.of(context).colorScheme.primary
                                : Colors.grey.shade700,
                          ),
                          tooltip: 'Alahatra araka ny abidia (A-Z)',
                          onPressed: () {
                            setState(() =>
                                _sortAlphabetically = !_sortAlphabetically);
                            _applyFilters();
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // Isan'ny hira hita
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${_filtered.length} hira',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),

                // Lisitry ny Hira
                Expanded(
                  child: _filtered.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.music_off,
                                  size: 64, color: Colors.grey.shade400),
                              const SizedBox(height: 12),
                              Text(
                                'Tsy misy hira hita',
                                style: TextStyle(color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: _filtered.length,
                          itemBuilder: (context, index) {
                            final hira = _filtered[index];
                            return Card(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 4),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 4),
                                leading: CircleAvatar(
                                  backgroundColor:
                                      Theme.of(context).colorScheme.primary,
                                  child: const Icon(
                                    Icons.music_note,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                ),
                                title: Text(
                                  hira.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                                subtitle: Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    hira.category,
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                trailing: IconButton(
                                  iconSize: 20.0,
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  icon: Icon(
                                    hira.isFavorite ? Icons.favorite : Icons.favorite_border,
                                    color: hira.isFavorite ? Colors.redAccent : Colors.grey,
                                  ),
                                  onPressed: () => _toggleFavorite(hira),
                                ),
                                onTap: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          HiraDetailScreen(hira: hira),
                                    ),
                                  );
                                  _load();
                                },
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}