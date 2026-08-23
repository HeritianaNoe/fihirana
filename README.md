# Fihirana Katolika

Fihirana Katolika Malagasy – Offline Flutter app.

## Features

- Offline 100% (JSON local)
- Search (title, number, lyrics, category)
- Category filter (chips)
- Favorites (persistent with SharedPreferences)
- Font size +/- on detail page
- Copy lyrics to clipboard
- Material 3 + liturgical colors (purple + gold)
- Light / Dark mode (system)
- Clean architecture

## Structure

```
lib/
├── main.dart
├── models/hira.dart
├── services/hira_service.dart
├── screens/
│   ├── home_screen.dart
│   └── hira_detail_screen.dart
└── theme/app_theme.dart

assets/data/hira.json
```

## How to run

1. Extract the zip
2. `cd fihirana_katolika`
3. `flutter pub get`
4. `flutter run`

## Add more hymns

Edit `assets/data/hira.json` and add objects following the existing format:

```json
{
  "id": 11,
  "number": "11",
  "title": "Title of the hymn",
  "category": "Category",
  "lyrics": "Lyrics here..."
}
```

## Dependencies.

- provider
- shared_preferences
- google_fonts

---

Made with ❤️ for the Malagasy Catholic community.
"# fihirana" 
