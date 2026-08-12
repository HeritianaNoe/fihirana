import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/hira.dart';

class HiraService {
  static const String _favoritesKey = 'favorite_hira_ids';

  static Future<List<Hira>> loadHira() async {
    final String response =
        await rootBundle.loadString('assets/data/hira.json');
    final List<dynamic> data = json.decode(response);
    final List<Hira> hiraList =
        data.map((e) => Hira.fromJson(e as Map<String, dynamic>)).toList();

    // Load favorites
    final prefs = await SharedPreferences.getInstance();
    final favoriteIds = prefs.getStringList(_favoritesKey) ?? [];

    for (var hira in hiraList) {
      hira.isFavorite = favoriteIds.contains(hira.id.toString());
    }

    return hiraList;
  }

  static Future<void> toggleFavorite(Hira hira) async {
    final prefs = await SharedPreferences.getInstance();
    final favoriteIds = prefs.getStringList(_favoritesKey) ?? [];

    if (hira.isFavorite) {
      favoriteIds.remove(hira.id.toString());
    } else {
      favoriteIds.add(hira.id.toString());
    }

    await prefs.setStringList(_favoritesKey, favoriteIds);
  }

  static Future<List<String>> getFavoriteIds() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_favoritesKey) ?? [];
  }
}
