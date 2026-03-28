import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/character.dart';
import '../../../domain/repositories/character_repository.dart';

part 'favorites_state.dart';

class FavoritesCubit extends Cubit<FavoritesState> {
  final CharacterRepository repository;

  FavoritesCubit(this.repository) : super(FavoritesState(const [])) {
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    try {
      final favorites = await repository.getFavorites();
      emit(FavoritesState(favorites));
    } catch (e) {
      emit(FavoritesState(const [], error: e.toString()));
    }
  }

  Future<void> toggleFavorite(Character character) async {
    try {
      await repository.toggleFavorite(character);
      await loadFavorites();
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<bool> isFavorite(String characterId) async {
    return await repository.isFavorite(characterId);
  }
}
