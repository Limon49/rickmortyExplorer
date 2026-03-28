import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/character.dart';
import '../../../domain/repositories/character_repository.dart';

part 'character_list_event.dart';
part 'character_list_state.dart';

class CharacterListBloc extends Bloc<CharacterListEvent, CharacterListState> {
  final CharacterRepository repository;

  CharacterListBloc(this.repository) : super(CharacterListInitial()) {
    on<CharacterListFetched>(_onFetched);
    on<CharacterListRefreshed>(_onRefreshed);
    on<CharacterSearchChanged>(_onSearchChanged);
    on<CharacterFilterChanged>(_onFilterChanged);
  }

  Future<void> _onFetched(
    CharacterListFetched event,
    Emitter<CharacterListState> emit,
  ) async {
    if (state is CharacterListLoading) return;

    final currentState = state;
    if (currentState is CharacterListSuccess && currentState.hasReachedMax) {
      return;
    }

    try {
      if (currentState is CharacterListInitial) {
        emit(CharacterListLoading());
        final characters = await repository.getCharacters(
          page: 1,
          name: _currentSearchQuery,
          status: _currentStatusFilter,
        );
        emit(CharacterListSuccess(
          characters: characters,
          hasReachedMax: characters.isEmpty,
          page: 1,
        ));
      } else if (currentState is CharacterListSuccess) {
        final nextPage = currentState.page + 1;
        final characters = await repository.getCharacters(
          page: nextPage,
          name: _currentSearchQuery,
          status: _currentStatusFilter,
        );
        emit(CharacterListSuccess(
          characters: [...currentState.characters, ...characters],
          hasReachedMax: characters.isEmpty,
          page: nextPage,
        ));
      }
    } catch (e) {
      emit(CharacterListFailure(e.toString()));
    }
  }

  Future<void> _onRefreshed(
    CharacterListRefreshed event,
    Emitter<CharacterListState> emit,
  ) async {
    emit(CharacterListLoading());
    try {
      final characters = await repository.getCharacters(
        page: 1,
        name: _currentSearchQuery,
        status: _currentStatusFilter,
      );
      emit(CharacterListSuccess(
        characters: characters,
        hasReachedMax: characters.isEmpty,
        page: 1,
      ));
    } catch (e) {
      emit(CharacterListFailure(e.toString()));
    }
  }

  Future<void> _onSearchChanged(
    CharacterSearchChanged event,
    Emitter<CharacterListState> emit,
  ) async {
    _currentSearchQuery = event.query;
    emit(CharacterListInitial());
    add(CharacterListFetched());
  }

  Future<void> _onFilterChanged(
    CharacterFilterChanged event,
    Emitter<CharacterListState> emit,
  ) async {
    _currentStatusFilter = event.status;
    emit(CharacterListInitial());
    add(CharacterListFetched());
  }

  String _currentSearchQuery = '';
  String _currentStatusFilter = '';
}
