part of 'character_list_bloc.dart';

abstract class CharacterListState extends Equatable {
  const CharacterListState();

  @override
  List<Object> get props => [];
}

class CharacterListInitial extends CharacterListState {}

class CharacterListLoading extends CharacterListState {}

class CharacterListSuccess extends CharacterListState {
  final List<Character> characters;
  final bool hasReachedMax;
  final int page;

  const CharacterListSuccess({
    required this.characters,
    required this.hasReachedMax,
    required this.page,
  });

  @override
  List<Object> get props => [characters, hasReachedMax, page];

  CharacterListSuccess copyWith({
    List<Character>? characters,
    bool? hasReachedMax,
    int? page,
  }) {
    return CharacterListSuccess(
      characters: characters ?? this.characters,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      page: page ?? this.page,
    );
  }
}

class CharacterListFailure extends CharacterListState {
  final String message;

  const CharacterListFailure(this.message);

  @override
  List<Object> get props => [message];
}
