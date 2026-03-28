import '../entities/character.dart';
import '../models/local_edit_model.dart';

abstract class CharacterRepository {
  Future<List<Character>> getCharacters({
    int page = 1,
    String? name,
    String? status,
  });
  
  Future<Character> getCharacterById(String id);
  
  Future<void> toggleFavorite(Character character);
  
  Future<List<Character>> getFavorites();
  
  Future<bool> isFavorite(String characterId);
  
  Future<void> saveLocalEdit(String characterId, LocalEditModel edit);
  
  Future<LocalEditModel?> getLocalEdit(String characterId);
  
  Future<void> removeLocalEdit(String characterId);
}
