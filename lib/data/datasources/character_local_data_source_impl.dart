import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/character.dart';
import '../../domain/repo/datasource/character_local_data_source.dart';
import '../../features/core/constants/app_constants.dart';

class CharacterLocalDataSourceImpl implements CharacterLocalDataSource {
  static const String _cachedCharactersKey = AppConstants.cachedCharactersKey;

  @override
  Future<void> cacheCharacters(List<Character> characters) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = characters.map((char) => char.toJson()).toList();
    await prefs.setString(_cachedCharactersKey, json.encode(jsonList));
  }

  @override
  Future<List<Character>> getCachedCharacters() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_cachedCharactersKey);

    if (jsonString != null) {
      try {
        final jsonList = json.decode(jsonString) as List;
        return jsonList.map((json) => Character.fromJson(json)).toList();
      } catch (e) {
        return [];
      }
    }
    return [];
  }

  @override
  Future<Character?> getCharacterById(int id) async {
    final characters = await getCachedCharacters();
    return characters.firstWhere((char) => char.id == id, orElse: () => Character.empty() );
  }

  @override
  Future<bool> hasCachedData() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_cachedCharactersKey);
  }

  @override
  Future<void> clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cachedCharactersKey);
  }
}