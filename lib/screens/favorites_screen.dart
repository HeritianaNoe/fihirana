import 'package:flutter/material.dart';
import '../models/hira.dart';
import '../services/hira_service.dart';
import 'hira_detail_screen.dart';

// Pejy manokana mampiseho ny lisitry ny hira tiana (coeur)
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<Hira> _favorites = [];
  bool _isLoading = true;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadFavorites() async {
    setState(() => _isLoading = true);
    final data = await HiraService.loadHira();
    setState(() {
      _favorites = data.where((h) => h.isFavorite).toList();
      _isLoading = false;
    });
  }

  Future<void> _toggleFavorite(Hira hira) async {
    // HiraService.toggleFavorite efa manova hira.isFavorite
    await HiraService.toggleFavorite(hira);
    setState(() {
      _favorites.removeWhere((h) => h.id == hira.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hira Tiana'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _favorites.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.favorite_border,
                          size: 64, color: Colors.grey.shade400),
                      const SizedBox(height: 12),
                      Text(
                        'Tsy mbola misy hira tiana',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                )
              : Scrollbar(
                  controller: _scrollController,
                  thumbVisibility: true,
                  thickness: 6.0,
                  radius: const Radius.circular(10),
                  child: ListView.builder(
                    controller: _scrollController,
                    padding:
                        const EdgeInsets.only(right: 6, top: 6, bottom: 6),
                    itemCount: _favorites.length,
                    itemBuilder: (context, index) {
                      final hira = _favorites[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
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
                              hira.sokajy,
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
                            icon: const Icon(Icons.favorite,
                                color: Colors.redAccent),
                            onPressed: () => _toggleFavorite(hira),
                          ),
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => HiraDetailScreen(hira: hira),
                              ),
                            );
                            _loadFavorites();
                          },
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
