import 'package:flutter/material.dart';
import '../models/hira.dart';
import '../services/today_songs_service.dart';
import '../utils/malagasy_date.dart';

// Pejy hisafidianana hira maromaro mba hatao "Hira androany" vaovao.
class SelectHiraScreen extends StatefulWidget {
  final List<Hira> allHira;

  const SelectHiraScreen({super.key, required this.allHira});

  @override
  State<SelectHiraScreen> createState() => _SelectHiraScreenState();
}

class _SelectHiraScreenState extends State<SelectHiraScreen> {
  final Set<int> _selectedIds = {};
  final TextEditingController _searchCtrl = TextEditingController();
  List<Hira> _filtered = [];
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _filtered = widget.allHira;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _applySearch() {
    final q = _searchCtrl.text.toLowerCase().trim();
    setState(() {
      _filtered = widget.allHira
          .where((h) =>
              q.isEmpty ||
              h.lohateny.toLowerCase().contains(q) ||
              h.sokajy.toLowerCase().contains(q))
          .toList();
    });
  }

  void _toggle(int id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  Future<void> _saveSelection() async {
    if (_selectedIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Misafidiana hira iray farafahakeliny')),
      );
      return;
    }

    final defaultName = malagasyDateString(DateTime.now());
    final nameCtrl = TextEditingController(text: defaultName);

    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Tahiry Hira Androany'),
        content: TextField(
          controller: nameCtrl,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: "Anaran'ny rakitra",
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Aoka'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, nameCtrl.text.trim()),
            child: const Text('Tahiry'),
          ),
        ],
      ),
    );

    if (name == null || name.isEmpty) return;

    setState(() => _isSaving = true);
    try {
      await TodaySongsService.saveSelection(
        name: name,
        hiraIds: _selectedIds.toList(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Voatahiry ny "$name"')),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nisy olana tamin\'ny fitahirizana')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Misafidy hira (${_selectedIds.length})'),
        actions: [
          IconButton(
            icon: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.save),
            tooltip: 'Tahiry',
            onPressed: _isSaving ? null : _saveSelection,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Hitady hira...',
                prefixIcon: const Icon(Icons.search),
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 16,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              onChanged: (_) => _applySearch(),
            ),
          ),
          Expanded(
            child: _filtered.isEmpty
                ? Center(
                    child: Text(
                      'Tsy misy hira hita',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  )
                : ListView.builder(
                    itemCount: _filtered.length,
                    itemBuilder: (context, index) {
                      final hira = _filtered[index];
                      final selected = _selectedIds.contains(hira.id);
                      return CheckboxListTile(
                        value: selected,
                        onChanged: (_) => _toggle(hira.id),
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
                        secondary: CircleAvatar(
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          child: const Icon(
                            Icons.music_note,
                            color: Colors.white,
                            size: 18,
                          ),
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
