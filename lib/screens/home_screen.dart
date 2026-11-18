import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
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
  String _appVersion = '1.0.0';
  List<Hira> _allHira = [];
  List<Hira> _filtered = [];
  bool _isLoading = true;
  /// 0 = tsy voalahatra, 1 = A→Z, 2 = Z→A
  int _sortMode = 0;
  final TextEditingController _searchCtrl = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool showLoading = true}) async {
    // Tsy aseho ny loading raha efa misy data (miverina avy amin'ny
    // pejy hafa) – mba tsy hahatsapa mihisatra ny lisitra.
    if (showLoading && _allHira.isEmpty) {
      setState(() => _isLoading = true);
    }
    final data = await HiraService.loadHira();
    final version = await getAppVersion();
    if (!mounted) return;
    setState(() {
      _allHira = data;
      _isLoading = false;
      _appVersion = version;
    });
    _applyFilters();
  }

  // Azonao atao ao amin'ny initState na ao anatin'ny FutureBuilder
  Future<String> getAppVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();

    // packageInfo.version -> "1.6.9"
    // packageInfo.buildNumber -> "1"
    return packageInfo.version;
  }

  void _applyFilters() {
    setState(() {
      _filtered = _allHira.where((h) {
        // Search
        final q = _searchCtrl.text.toLowerCase().trim();
        final matchesSearch = q.isEmpty ||
            h.lohateny.toLowerCase().contains(q);

        return matchesSearch;
      }).toList();

      // Alaogana araka ny abidia
      if (_sortMode == 1) {
        // A → Z
        _filtered.sort(
          (a, b) => a.lohateny.toLowerCase().compareTo(b.lohateny.toLowerCase()),
        );
      } else if (_sortMode == 2) {
        // Z → A
        _filtered.sort(
          (a, b) => b.lohateny.toLowerCase().compareTo(a.lohateny.toLowerCase()),
        );
      }
    });
  }

  Future<void> _toggleFavorite(Hira hira) async {
    // HiraService.toggleFavorite efa manova hira.isFavorite
    await HiraService.toggleFavorite(hira);
    setState(() {});
    _applyFilters();
  }

  // Manokatra ny tranokalan'ny LakaBe ao amin'ny browser ivelany
  Future<void> _openLakaBe() async {
    final uri = Uri.parse('https://lakabe.vercel.app/');
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tsy afaka nanokatra ny lien.')),
      );
    }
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
              Text(
                'Dikan-teny: $_appVersion',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text(
                'Fampiharana ahitana ireo tononkira fihirana katolika malagasy. Ho an\'Andriamanitra irery ny voninahitra',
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
                        fontSize: 18,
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
                // Cache efa misy → tsy mila loading, fa havaozina ny sata tiana
                _load(showLoading: false);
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
                _load(showLoading: false);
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
                _load(showLoading: false);
              },
            ),
            const Divider(),
            // --- Hira araka ny boky ---
            ListTile(
              leading: Icon(
                Icons.menu_book,
                color: Theme.of(context).colorScheme.primary,
              ),
              title: const Text('Fihirana Hasina'),
              onTap: () async {
                Navigator.pop(context);
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const BookSongsScreen(
                      bookName: 'Hasina',
                      title: 'Fihirana Hasina',
                    ),
                  ),
                );
                _load(showLoading: false);
              },
            ),
            ListTile(
              leading: Icon(
                Icons.auto_stories,
                color: Theme.of(context).colorScheme.primary,
              ),
              title: const Text('Fihirana Dera'),
              onTap: () async {
                Navigator.pop(context);
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const BookSongsScreen(
                      bookName: 'Dera',
                      title: 'Fihirana Dera',
                    ),
                  ),
                );
                _load(showLoading: false);
              },
            ),
            ListTile(
              leading: Icon(
                Icons.library_books,
                color: Theme.of(context).colorScheme.primary,
              ),
              title: const Text('Fihirana Vaovao'),
              onTap: () async {
                Navigator.pop(context);
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const BookSongsScreen(
                      bookName: 'Vaovao',
                      title: 'Fihirana Vaovao',
                    ),
                  ),
                );
                _load(showLoading: false);
              },
            ),
            const Divider(),
            ListTile(
              leading: Icon(
                Icons.storefront_outlined,
                color: Theme.of(context).colorScheme.primary,
              ),
              title: const Text('Vokatra LakaBe'),
              trailing: const Icon(Icons.open_in_new, size: 18),
              onTap: () {
                Navigator.pop(context);
                _openLakaBe();
              },
            ),
            const Divider(),
            ListTile(
              leading: Icon(
                Icons.info_outline,
                color: Theme.of(context).colorScheme.primary,
              ),
              title: const Text('Momba ny app'),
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

                      // Icon Alaogana Abidia: none → A-Z → Z-A
                      Material(
                        color: _sortMode != 0
                            ? Theme.of(context)
                                .colorScheme
                                .primary
                                .withValues(alpha: 0.2)
                            : Theme.of(context)
                                .colorScheme
                                .surfaceContainerHighest,
                        shape: const CircleBorder(),
                        clipBehavior: Clip.antiAlias,
                        child: IconButton(
                          icon: _sortMode == 0
                              ? Icon(
                                  Icons.sort_by_alpha,
                                  color: Colors.grey.shade700,
                                )
                              : Text(
                                  _sortMode == 1 ? 'A-Z' : 'Z-A',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                                ),
                          tooltip: _sortMode == 0
                              ? 'Alahatra A → Z'
                              : _sortMode == 1
                                  ? 'Alahatra Z → A'
                                  : 'Ajanony ny alahatra',
                          onPressed: () {
                            setState(() {
                              _sortMode = (_sortMode + 1) % 3;
                            });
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
                                  hira.lohateny,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                                subtitle: Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    "${hira.sokajy} . ${hira.pejy}",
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
                                  // Cache efa misy + isFavorite efa voahavao
                                  // ao amin'ny object → tsy mila reload feno
                                  _applyFilters();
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