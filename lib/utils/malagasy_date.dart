// Mamorona ny daty amin'ny teny malagasy.
// Ohatra: DateTime(2026, 8, 23) -> "alahady 23 aogositra 2026"
String malagasyDateString(DateTime date) {
  const List<String> days = [
    'Alatsinainy',
    'Talata',
    'Alarobia',
    'Alakamisy',
    'Zoma',
    'Sabotsy',
    'Alahady',
  ];

  const List<String> months = [
    'Janoary',
    'Febroary',
    'Martsa',
    'Aprily',
    'Mey',
    'Jona',
    'Jolay',
    'Aogositra',
    'Septambra',
    'Oktobra',
    'Novambra',
    'Desambra',
  ];

  // DateTime.weekday: Alatsinainy=1 ... Alahady=7
  final String dayName = days[date.weekday - 1];
  final String monthName = months[date.month - 1];

  return '${dayName.toLowerCase()} ${date.day} ${monthName.toLowerCase()} ${date.year}';
}
