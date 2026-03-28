part of 'character_detail_bloc.dart';

abstract class CharacterDetailState extends Equatable {
  const CharacterDetailState();

  @override
  List<Object> get props => [];
}

class CharacterDetailInitial extends CharacterDetailState {}

class CharacterDetailLoading extends CharacterDetailState {}

class CharacterDetailLoaded extends CharacterDetailState {
  final Character character;

  const CharacterDetailLoaded(this.character);

  @override
  List<Object> get props => [character];
}

class CharacterDetailFailure extends CharacterDetailState {
  final String message;

  const CharacterDetailFailure(this.message);

  @override
  List<Object> get props => [message];
}
