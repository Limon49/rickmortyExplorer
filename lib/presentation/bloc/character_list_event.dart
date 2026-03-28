part of 'character_list_bloc.dart';

abstract class CharacterListEvent extends Equatable {
  const CharacterListEvent();

  @override
  List<Object> get props => [];
}

class CharacterListFetched extends CharacterListEvent {}

class CharacterListRefreshed extends CharacterListEvent {}

class CharacterSearchChanged extends CharacterListEvent {
  final String query;

  const CharacterSearchChanged(this.query);

  @override
  List<Object> get props => [query];
}

class CharacterFilterChanged extends CharacterListEvent {
  final String status;

  const CharacterFilterChanged(this.status);

  @override
  List<Object> get props => [status];
}
