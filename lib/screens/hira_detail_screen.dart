import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import '../models/hira.dart';
import '../services/hira_service.dart';

class HiraDetailScreen extends StatefulWidget {
  final Hira hira;

  const HiraDetailScreen({super.key, required this.hira});

  @override
  State<HiraDetailScreen> createState() => _HiraDetailScreenState();
}

class _HiraDetailScreenState extends State<HiraDetailScreen> {
  double _fontSize = 14.0;
  late bool _isFavorite;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.hira.isFavorite;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _toggleFavorite() async {
    // HiraService.toggleFavorite efa manova widget.hira.isFavorite
    await HiraService.toggleFavorite(widget.hira);
    setState(() {
      _isFavorite = widget.hira.isFavorite;
    });
  }

  // Manala ny marika Markdown (**) mba ho tononkira madio no kopiaina/zaraina
  String get _plainLyrics => widget.hira.andininy.replaceAll('**', '');

  void _copyLyrics() {
    final text = '${widget.hira.lohateny}\n\n$_plainLyrics';
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Nokopiana ny tononkira'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _shareLyrics() async {
    final text = '${widget.hira.lohateny}\n\n$_plainLyrics';

    // Fomba vaovao tsy misy fampitandremana (deprecated)
    await SharePlus.instance.share(
      ShareParams(
        text: text,
        subject: widget.hira.lohateny,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.hira.lohateny,
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            tooltip: 'Safidy hafa',
            onSelected: (value) {
              switch (value) {
                case 'favorite':
                  _toggleFavorite();
                  break;
                case 'copy':
                  _copyLyrics();
                  break;
                case 'share':
                  _shareLyrics();
                  break;
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'favorite',
                child: Row(
                  children: [
                    Icon(
                      _isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: _isFavorite ? Colors.redAccent : null,
                    ),
                    const SizedBox(width: 12),
                    Text(_isFavorite ? 'Esory amin\'ny tiana' : 'Hira tiana'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'copy',
                child: Row(
                  children: [
                    Icon(Icons.copy),
                    SizedBox(width: 12),
                    Text('Kopia'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'share',
                child: Row(
                  children: [
                    Icon(Icons.share),
                    SizedBox(width: 12),
                    Text('Partage'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Control size text
          Container(
            color: Theme.of(context).colorScheme.surface,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                const Text('Haben\'ny litera:'),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: () {
                    setState(() {
                      _fontSize = (_fontSize - 2).clamp(14.0, 32.0);
                    });
                  },
                ),
                Text(
                  '${_fontSize.toInt()}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: () {
                    setState(() {
                      _fontSize = (_fontSize + 2).clamp(14.0, 32.0);
                    });
                  },
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Tononkira sy Scrollbar mitsangana havanana
          Expanded(
            child: Scrollbar(
              controller: _scrollController,
              thumbVisibility: true, // Asehoy foana ny scrollbar
              thickness: 6.0,
              radius: const Radius.circular(10),
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(20, 20, 24,
                    20), // Asiana padding lehibe kely eo ankavanana ny text
                child: SizedBox(
                  width: double.infinity,
                  child: MarkdownBody(
                    data: widget.hira.andininy,
                    selectable: true,
                    softLineBreak: true,
                    styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context))
                        .copyWith(
                      p: TextStyle(
                        fontSize: _fontSize,
                        height: 1.46,
                        letterSpacing: 0.2,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                      strong: TextStyle(
                        fontSize: _fontSize,
                        height: 1.46,
                        letterSpacing: 0.2,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
