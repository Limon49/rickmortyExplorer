import 'package:hive/hive.dart';
import '../../domain/entities/character.dart';
import '../../domain/models/local_edit_model.dart';

abstract class LocalDataSource {
  Future<void> cacheCharacters(List<Character> characters);
  Future<List<Character>> getCachedCharacters();
  Future<void> cacheCharacter(Character character);
  Future<Character?> getCachedCharacter(String id);
  
  Future<void> saveLocalEdit(String characterId, LocalEditModel edit);
  Future<LocalEditModel?> getLocalEdit(String characterId);
  Future<void> removeLocalEdit(String characterId);
  
  Future<void> toggleFavorite(String characterId);
  Future<List<String>> getFavoriteIds();
  Future<bool> isFavorite(String characterId);
}

class LocalDataSourceImpl implements LocalDataSource {
  final Box charactersCacheBox;
  final Box localEditsBox;
  final Box favoritesBox;

  LocalDataSourceImpl({
    required this.charactersCacheBox,
    required this.localEditsBox,
    required this.favoritesBox,
  });

  @override
  Future<void> cacheCharacters(List<Character> characters) async {
    for (final character in characters) {
      await charactersCacheBox.put(
        character.id,
        _characterToMap(character),
      );
    }
  }

  @override
  Future<List<Character>> getCachedCharacters() async {
    final characters = <Character>[];
    
    for (final key in charactersCacheBox.keys) {
      final dynamicMap = charactersCacheBox.get(key) as Map<dynamic, dynamic>;
      final map = Map<String, dynamic>.from(dynamicMap);
      characters.add(_mapToCharacter(map));
    }
    
    return characters;
  }

  @override
  Future<void> cacheCharacter(Character character) async {
    await charactersCacheBox.put(character.id, _characterToMap(character));
  }

  @override
  Future<Character?> getCachedCharacter(String id) async {
    final dynamicMap = charactersCacheBox.get(id) as Map<dynamic, dynamic>?;
    
    if (dynamicMap == null) return null;
    
    final map = Map<String, dynamic>.from(dynamicMap);
    return _mapToCharacter(map);
  }

  @override
  Future<void> saveLocalEdit(String characterId, LocalEditModel edit) async {
    await localEditsBox.put(characterId, edit.toMap());
  }

  @override
  Future<LocalEditModel?> getLocalEdit(String characterId) async {
    final dynamicMap = localEditsBox.get(characterId) as Map<dynamic, dynamic>?;
    
    if (dynamicMap == null) return null;
    
    final map = Map<String, dynamic>.from(dynamicMap);
    return LocalEditModel.fromMap(map);
  }

  @override
  Future<void> removeLocalEdit(String characterId) async {
    await localEditsBox.delete(characterId);
  }

  @override
  Future<void> toggleFavorite(String characterId) async {
    final favorites = await getFavoriteIds();
    
    if (favorites.contains(characterId)) {
      favorites.remove(characterId);
    } else {
      favorites.add(characterId);
    }
    
    await favoritesBox.put('favorites', favorites);
  }

  @override
  Future<List<String>> getFavoriteIds() async {
    final dynamicFavorites = favoritesBox.get('favorites') as List<dynamic>? ?? [];
    return dynamicFavorites.cast<String>();
  }

  @override
  Future<bool> isFavorite(String characterId) async {
    final favorites = await getFavoriteIds();
    return favorites.contains(characterId);
  }

  Map<String, dynamic> _characterToMap(Character character) {
    return {
      'id': character.id,
      'name': character.name,
      'status': character.status,
      'species': character.species,
      'type': character.type,
      'gender': character.gender,
      'originName': character.originName,
      'locationName': character.locationName,
      'imageUrl': character.imageUrl,
    };
  }

  Character _mapToCharacter(Map<String, dynamic> map) {
    return Character(
      id: map['id'],
      name: map['name'],
      status: map['status'],
      species: map['species'],
      type: map['type'],
      gender: map['gender'],
      originName: map['originName'],
      locationName: map['locationName'],
      imageUrl: map['imageUrl'],
    );
  }
}
