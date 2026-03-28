part of 'favorites_cubit.dart';

class FavoritesState extends Equatable {
  final List<Character> favorites;
  final String? error;

  const FavoritesState(this.favorites, {this.error});

  FavoritesState copyWith({
    List<Character>? favorites,
    String? error,
  }) {
    return FavoritesState(
      favorites ?? this.favorites,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [favorites, error];
}
