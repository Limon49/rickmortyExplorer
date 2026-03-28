part of 'character_detail_bloc.dart';

abstract class CharacterDetailEvent extends Equatable {
  const CharacterDetailEvent();

  @override
  List<Object> get props => [];
}

class CharacterDetailFetched extends CharacterDetailEvent {
  final String id;

  const CharacterDetailFetched(this.id);

  @override
  List<Object> get props => [id];
}
