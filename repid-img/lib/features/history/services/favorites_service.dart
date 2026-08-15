import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesService extends ChangeNotifier {
  static const String _favToolsKey = 'favorite_tool_ids_v1';
  static const String _favSessionsKey = 'favorite_session_ids_v1';

  static final FavoritesService instance = FavoritesService._internal();
  FavoritesService._internal();

  Set<String> _favoriteToolIds = {
    'compress',
    'crop',
    'resize',
    'image_to_pdf',
    'rotate',
    'background_removal',
  };

  Set<String> _favoriteSessionIds = {};

  Set<String> get favoriteToolIds => _favoriteToolIds;
  Set<String> get favoriteSessionIds => _favoriteSessionIds;

  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final toolsList = prefs.getStringList(_favToolsKey);
      if (toolsList != null && toolsList.isNotEmpty) {
        _favoriteToolIds = toolsList.toSet();
      }
      final sessionsList = prefs.getStringList(_favSessionsKey);
      if (sessionsList != null) {
        _favoriteSessionIds = sessionsList.toSet();
      }
      notifyListeners();
    } catch (_) {}
  }

  bool isToolFavorite(String toolId) => _favoriteToolIds.contains(toolId);

  bool isSessionFavorite(String sessionId) =>
      _favoriteSessionIds.contains(sessionId);

  Future<void> toggleToolFavorite(String toolId) async {
    if (_favoriteToolIds.contains(toolId)) {
      _favoriteToolIds.remove(toolId);
    } else {
      _favoriteToolIds.add(toolId);
    }
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_favToolsKey, _favoriteToolIds.toList());
    } catch (_) {}
  }

  Future<void> toggleSessionFavorite(String sessionId) async {
    if (_favoriteSessionIds.contains(sessionId)) {
      _favoriteSessionIds.remove(sessionId);
    } else {
      _favoriteSessionIds.add(sessionId);
    }
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_favSessionsKey, _favoriteSessionIds.toList());
    } catch (_) {}
  }
}
