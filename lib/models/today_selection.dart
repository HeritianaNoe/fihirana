// Modely ho an'ny "Hira androany": fitambaran-kira maromaro voafantina,
// izay tahirizina anaty rakitra JSON iray manokana.
class TodaySelection {
  final String name; // anaran'ny "Hira androany" (sady lohateny no anaran-drakitra)
  final DateTime createdAt;
  final List<int> hiraIds; // ID-n'ireo hira voafantina

  // Lalan'ny rakitra eo amin'ny findrindriky (device), tsy ao anaty JSON.
  final String? filePath;

  TodaySelection({
    required this.name,
    required this.createdAt,
    required this.hiraIds,
    this.filePath,
  });

  factory TodaySelection.fromJson(
    Map<String, dynamic> json, {
    String? filePath,
  }) {
    return TodaySelection(
      name: json['name'] as String? ?? 'Hira androany',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now()
          : DateTime.now(),
      hiraIds: (json['hiraIds'] as List<dynamic>? ?? [])
          .map((e) => e as int)
          .toList(),
      filePath: filePath,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'createdAt': createdAt.toIso8601String(),
        'hiraIds': hiraIds,
      };
}
