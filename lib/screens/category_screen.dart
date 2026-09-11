import 'package:flutter/material.dart';
import '../models/hira.dart';
import '../services/hira_service.dart';
import 'hira_detail_screen.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  List<Hira> _allHira = [];
  bool _isLoading = true;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    // Asehoy loading raha mbola tsy misy data ihany
    if (_allHira.isEmpty) {
      setState(() => _isLoading = true);
    }
    final data = await HiraService.loadHira();
    if (!mounted) return;
    setState(() {
      _allHira = data;
      _isLoading = false;
    });
  }

  List<String> get _categories {
    final cats = _allHira.map((h) => h.sokajy).toSet().toList();
    cats.sort();
    return cats;
  }

  IconData _getCategoryIcon(String category) {
    final cat = category.toLowerCase();

    if (cat.contains('fidirana') || cat.contains('famborahana')) {
      return Icons.door_front_door_outlined;
    } else if (cat.contains('fanolorana') || cat.contains('rakitra')) {
      return Icons.volunteer_activism;
    } else if (cat.contains('fanalandrano') || cat.contains('batisy')) {
      return Icons.water_drop;
    } else if (cat.contains('communion') || cat.contains('kamonio') || cat.contains('orimbato')) {
      return Icons.bakery_dining;
    } else if (cat.contains('fisaorana') || cat.contains('dera') || cat.contains('midera')) {
      return Icons.celebration;
    } else if (cat.contains('mariazy')) {
      return Icons.favorite;
    } else if (cat.contains('fampianadiana')) {
      return Icons.school;
    } else if (cat.contains('fandevenana') || cat.contains('fahafatesana') || cat.contains('alahelo')) {
      return Icons.church;
    } else if (cat.contains('paska') || cat.contains('fitsanganana')) {
      return Icons.wb_sunny;
    } else if (cat.contains('noely') || cat.contains('krismasy') || cat.contains('fahaterahana')) {
      return Icons.star;
    } else if (cat.contains('karesimy') || cat.contains('fibebahana')) {
      return Icons.self_improvement;
    } else if (cat.contains('maria')) {
      return Icons.local_florist;
    } else if (cat.contains('fialana') || cat.contains('famaranana')) {
      return Icons.exit_to_app;
    } else if (cat.contains('santo') || cat.contains('masina')) {
      return Icons.auto_awesome;
    } else if (cat.contains('fihavanana') || cat.contains('fiadanana')) {
      return Icons.handshake;
    }

    return Icons.music_note;
  }

  Color _getCategoryColor(String category) {
    final cat = category.toLowerCase();

    if (cat.contains('fidirana')) return Colors.blue;
    if (cat.contains('fanolorana')) return Colors.amber.shade800;
    if (cat.contains('fisaorana') || cat.contains('dera')) return Colors.orange;
    if (cat.contains('mariazy')) return Colors.pink;
    if (cat.contains('noely') || cat.contains('paska')) return Colors.deepPurple;
    if (cat.contains('kamonio')) return Colors.teal;
    if (cat.contains('maria')) return Colors.indigo;
    
    return Colors.indigoAccent;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sokajin\'ny Hira'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _categories.isEmpty
              ? const Center(child: Text('Tsy misy sokajy hita'))
              : Scrollbar(
                  controller: _scrollController,
                  thumbVisibility: true, // Asehoy mazava ny scrollbar
                  thickness: 6.0,
                  radius: const Radius.circular(10),
                  child: GridView.builder(
                    controller: _scrollController,
                     
                    padding: const EdgeInsets.fromLTRB(12, 12, 18, 12),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.1,
                    ),
                    itemCount: _categories.length,
                    itemBuilder: (context, index) {
                      final category = _categories[index];
                      final count = _allHira
                          .where((h) => h.sokajy == category)
                          .length;
                      final icon = _getCategoryIcon(category);
                      final color = _getCategoryColor(category);

                      return Card(
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CategorySongsScreen(
                                  category: category,
                                  songs: _allHira
                                      .where((h) => h.sokajy == category)
                                      .toList(),
                                ),
                              ),
                            ).then((_) => _loadData());
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CircleAvatar(
                                  radius: 28,
                                  backgroundColor: color.withValues(alpha:0.15),
                                  child: Icon(
                                    icon,
                                    color: color,
                                    size: 30,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  category,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '$count hira',
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}

// Page ho an'ny lisitry ny hira anatin'ilay sokajy
class CategorySongsScreen extends StatefulWidget {
  final String category;
  final List<Hira> songs;

  const CategorySongsScreen({
    super.key,
    required this.category,
    required this.songs,
  });

  @override
  State<CategorySongsScreen> createState() => _CategorySongsScreenState();
}

class _CategorySongsScreenState extends State<CategorySongsScreen> {
  late List<Hira> _songs;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _songs = widget.songs;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
/*
  Future<void> _toggleFavorite(Hira hira) async {
    await HiraService.toggleFavorite(hira);
    setState(() {
      hira.isFavorite = !hira.isFavorite;
    });
  }
*/
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category),
      ),
      body: Scrollbar(
        controller: _scrollController,
        thumbVisibility: true,
        thickness: 6.0,
        radius: const Radius.circular(10),
        child: ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.only(right: 6, top: 6, bottom: 6),
          itemCount: _songs.length,
          itemBuilder: (context, index) {
            final hira = _songs[index];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  child: const Icon(
                    Icons.music_note,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                title: Text(
                  hira.lohateny,
                  style: const TextStyle(fontWeight: FontWeight.w600,
                    fontSize: 14,
                    ),
                ),

                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => HiraDetailScreen(hira: hira),
                    ),
                  );
                  setState(() {});
                },
              ),
            );
          },
        ),
      ),
    );
  }
}


/// Ecran mampiseho ny lisitry ny hira araka ny boky (Hasina / Dera / Vaovao)
class BookSongsScreen extends StatefulWidget {
  final String bookName; // 'Hasina' | 'Dera' | 'Vaovao'
  final String title; // 'Hira Hasina' sns.

  const BookSongsScreen({
    super.key,
    required this.bookName,
    required this.title,
  });

  @override
  State<BookSongsScreen> createState() => _BookSongsScreenState();
}

class _BookSongsScreenState extends State<BookSongsScreen> {
  List<Hira> _allBookSongs = [];
  List<Hira> _songs = [];
  bool _isLoading = true;
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _pageCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _pageCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (_allBookSongs.isEmpty) {
      setState(() => _isLoading = true);
    }
    final all = await HiraService.loadHira();
    final filtered = all
        .where((h) => h.pejy.containsKey(widget.bookName))
        .toList();
    // Alahatra araka ny laharan'ny pejy
    filtered.sort((a, b) {
      final pa = a.pejy[widget.bookName] ?? 0;
      final pb = b.pejy[widget.bookName] ?? 0;
      return pa.compareTo(pb);
    });
    if (!mounted) return;
    setState(() {
      _allBookSongs = filtered;
      _isLoading = false;
    });
    _applyPageFilter();
  }

  void _applyPageFilter() {
    final q = _pageCtrl.text.trim();
    setState(() {
      if (q.isEmpty) {
        _songs = List.from(_allBookSongs);
      } else {
        final pageNum = int.tryParse(q);
        if (pageNum != null) {
          _songs = _allBookSongs
              .where((h) => h.pejy[widget.bookName] == pageNum)
              .toList();
        } else {
          // Raha tsy numéro dia tsy misy valiny
          _songs = [];
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Filter par numéro de page
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                  child: TextField(
                    controller: _pageCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: 'Laharana pejy (ohatra: 123)',
                      prefixIcon: const Icon(Icons.numbers),
                      suffixIcon: _pageCtrl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _pageCtrl.clear();
                                _applyPageFilter();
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
                    onChanged: (_) => _applyPageFilter(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${_songs.length} hira',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: _songs.isEmpty
                      ? Center(
                          child: Text(
                            _pageCtrl.text.trim().isEmpty
                                ? 'Tsy misy hira hita amin\'ity boky ity'
                                : 'Tsy misy hira amin\'ny pejy ${_pageCtrl.text.trim()}',
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        )
                      : Scrollbar(
                          controller: _scrollController,
                          thumbVisibility: true,
                          thickness: 6.0,
                          radius: const Radius.circular(10),
                          child: ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.only(
                                right: 6, top: 6, bottom: 6),
                            itemCount: _songs.length,
                            itemBuilder: (context, index) {
                              final hira = _songs[index];
                              final page = hira.pejy[widget.bookName];
                              return Card(
                                margin: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: Theme.of(context)
                                        .colorScheme
                                        .primary,
                                    child: Text(
                                      '${page ?? ''}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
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
                                  subtitle: Text(
                                    hira.sokajy,
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 12,
                                    ),
                                  ),
                                  onTap: () async {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            HiraDetailScreen(hira: hira),
                                      ),
                                    );
                                    setState(() {});
                                  },
                                ),
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
    );
  }
}
