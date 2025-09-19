import 'dart:convert';

import '../../domain/entities/character.dart';
import '../../domain/repo/character_repository.dart';
import '../../domain/repo/datasource/character_local_data_source.dart';
import '../../domain/repo/datasource/character_remote_data_source.dart';

class CharacterRepositoryImpl implements CharacterRepository {
  final CharacterRemoteDataSource _remoteDataSource;
  final CharacterLocalDataSource _localDataSource;

  CharacterRepositoryImpl({
    required CharacterRemoteDataSource remoteDataSource,
    required CharacterLocalDataSource localDataSource,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource;

  @override
  Future<List<Character>> getCharacters({
    required int page,
    String? query,
  }) async {
    try {
      final characters = await _remoteDataSource.getCharacters(
        page: page,
        query: query,
      );

      if (query == null) {
        await cacheCharacters(characters);
      }

      return characters;
    } catch (e) {
      if (query == null) {
        final hasCache = await hasCachedData();
        if (hasCache) {
          final cached = await getCachedCharacters();
          final startIndex = (page - 1) * 20;
          if (startIndex < cached.length) {
            final endIndex = startIndex + 20;
            return cached.sublist(
              startIndex,
              endIndex.clamp(0, cached.length),
            );
          }
        }
      }
      rethrow;
    }
  }

  @override
  Future<Character> getCharacterById(int id) async {
    try {
      return await _remoteDataSource.getCharacterById(id);
    } catch (e) {
      final cached = await _localDataSource.getCharacterById(id);
      if (cached != null) return cached;
      rethrow;
    }
  }

  @override
  Future<List<Character>> getCharactersByIds(List<int> ids) async {
    try {
      return await _remoteDataSource.getCharactersByIds(ids);
    } catch (e) {
      final cachedCharacters = await getCachedCharacters();
      return cachedCharacters.where((char) => ids.contains(char.id)).toList();
    }
  }

  @override
  Future<List<Character>> searchCharacters(String query) async {
    try {
      return await _remoteDataSource.searchCharacters(query);
    } catch (e) {
      final cachedCharacters = await getCachedCharacters();
      return cachedCharacters
          .where((char) => char.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
  }

  @override
  Future<void> cacheCharacters(List<Character> characters) async {
    await _localDataSource.cacheCharacters(characters);
  }

  @override
  Future<List<Character>> getCachedCharacters() async {
    return await _localDataSource.getCachedCharacters();
  }

  @override
  Future<bool> hasCachedData() async {
    return await _localDataSource.hasCachedData();
  }
}