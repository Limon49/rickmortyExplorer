import '../../domain/entities/character.dart';
import '../../domain/models/local_edit_model.dart';
import '../../domain/repositories/character_repository.dart';
import '../data_sources/local_data_source.dart';
import '../data_sources/remote_data_source.dart';

class CharacterRepositoryImpl implements CharacterRepository {
  final RemoteDataSource remoteDataSource;
  final LocalDataSource localDataSource;

  CharacterRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<List<Character>> getCharacters({
    int page = 1,
    String? name,
    String? status,
  }) async {
    try {
      final response = await remoteDataSource.getCharacters(
        page: page,
        name: name,
        status: status,
      );

      final characters = response.results.map((result) {
        return Character(
          id: result.id.toString(),
          name: result.name,
          status: result.status,
          species: result.species,
          type: result.type,
          gender: result.gender,
          originName: result.origin.name,
          locationName: result.location.name,
          imageUrl: result.image,
        );
      }).toList();

      await localDataSource.cacheCharacters(characters);

      return await Future.wait(
        characters.map((character) async {
          return await _merge(character, character.id);
        }),
      );
    } catch (e) {
      final cachedCharacters = await localDataSource.getCachedCharacters();
      return await Future.wait(
        cachedCharacters.map((character) async {
          return await _merge(character, character.id);
        }),
      );
    }
  }

  @override
  Future<Character> getCharacterById(String id) async {
    try {
      final result = await remoteDataSource.getCharacterById(id);
      
      final character = Character(
        id: result.id.toString(),
        name: result.name,
        status: result.status,
        species: result.species,
        type: result.type,
        gender: result.gender,
        originName: result.origin.name,
        locationName: result.location.name,
        imageUrl: result.image,
      );

      await localDataSource.cacheCharacter(character);

      return await _merge(character, id);
    } catch (e) {
      final cachedCharacter = await localDataSource.getCachedCharacter(id);
      if (cachedCharacter != null) {
        return await _merge(cachedCharacter, id);
      }
      rethrow;
    }
  }

  @override
  Future<void> toggleFavorite(Character character) async {
    await localDataSource.toggleFavorite(character.id);
  }

  @override
  Future<List<Character>> getFavorites() async {
    final favoriteIds = await localDataSource.getFavoriteIds();
    final favorites = <Character>[];

    for (final id in favoriteIds) {
      final cachedCharacter = await localDataSource.getCachedCharacter(id);
      if (cachedCharacter != null) {
        favorites.add(await _merge(cachedCharacter, id));
      }
    }

    return favorites;
  }

  @override
  Future<bool> isFavorite(String characterId) async {
    return await localDataSource.isFavorite(characterId);
  }

  @override
  Future<void> saveLocalEdit(String characterId, LocalEditModel edit) async {
    await localDataSource.saveLocalEdit(characterId, edit);
  }

  @override
  Future<LocalEditModel?> getLocalEdit(String characterId) async {
    return await localDataSource.getLocalEdit(characterId);
  }

  @override
  Future<void> removeLocalEdit(String characterId) async {
    await localDataSource.removeLocalEdit(characterId);
  }

  Future<Character> _merge(Character base, String characterId) async {
    final edit = await localDataSource.getLocalEdit(characterId);
    return _mergeSync(base, edit);
  }

  Character _mergeSync(Character base, LocalEditModel? edit) {
    if (edit == null) return base;
    return base.copyWith(
      name: edit.name ?? base.name,
      status: edit.status ?? base.status,
      species: edit.species ?? base.species,
      type: edit.type ?? base.type,
      gender: edit.gender ?? base.gender,
      originName: edit.originName ?? base.originName,
      locationName: edit.locationName ?? base.locationName,
    );
  }
}
