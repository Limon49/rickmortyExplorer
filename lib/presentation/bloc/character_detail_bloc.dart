import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/character.dart';
import '../../../domain/repositories/character_repository.dart';

part 'character_detail_event.dart';
part 'character_detail_state.dart';

class CharacterDetailBloc extends Bloc<CharacterDetailEvent, CharacterDetailState> {
  final CharacterRepository repository;

  CharacterDetailBloc(this.repository) : super(CharacterDetailInitial()) {
    on<CharacterDetailFetched>(_onFetched);
  }

  Future<void> _onFetched(
    CharacterDetailFetched event,
    Emitter<CharacterDetailState> emit,
  ) async {
    emit(CharacterDetailLoading());
    try {
      final character = await repository.getCharacterById(event.id);
      emit(CharacterDetailLoaded(character));
    } catch (e) {
      emit(CharacterDetailFailure(e.toString()));
    }
  }
}
