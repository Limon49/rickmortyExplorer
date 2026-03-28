import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/models/local_edit_model.dart';
import '../../../domain/repositories/character_repository.dart';

part 'edit_state.dart';

class EditCubit extends Cubit<EditState> {
  final CharacterRepository repository;

  EditCubit(this.repository) : super(EditState(LocalEditModel(), false));

  Future<void> loadEdit(String characterId) async {
    try {
      final edit = await repository.getLocalEdit(characterId);
      emit(EditState(edit ?? LocalEditModel(), false));
    } catch (e) {
      emit(EditState(LocalEditModel(), false, error: e.toString()));
    }
  }

  void updateField(String field, String value) {
    final currentEdit = state.editData;
    LocalEditModel newEdit;

    switch (field) {
      case 'name':
        newEdit = LocalEditModel(
          name: value.isEmpty ? null : value,
          status: currentEdit.status,
          species: currentEdit.species,
          type: currentEdit.type,
          gender: currentEdit.gender,
          originName: currentEdit.originName,
          locationName: currentEdit.locationName,
        );
        break;
      case 'status':
        newEdit = LocalEditModel(
          name: currentEdit.name,
          status: value.isEmpty ? null : value,
          species: currentEdit.species,
          type: currentEdit.type,
          gender: currentEdit.gender,
          originName: currentEdit.originName,
          locationName: currentEdit.locationName,
        );
        break;
      case 'species':
        newEdit = LocalEditModel(
          name: currentEdit.name,
          status: currentEdit.status,
          species: value.isEmpty ? null : value,
          type: currentEdit.type,
          gender: currentEdit.gender,
          originName: currentEdit.originName,
          locationName: currentEdit.locationName,
        );
        break;
      case 'type':
        newEdit = LocalEditModel(
          name: currentEdit.name,
          status: currentEdit.status,
          species: currentEdit.species,
          type: value.isEmpty ? null : value,
          gender: currentEdit.gender,
          originName: currentEdit.originName,
          locationName: currentEdit.locationName,
        );
        break;
      case 'gender':
        newEdit = LocalEditModel(
          name: currentEdit.name,
          status: currentEdit.status,
          species: currentEdit.species,
          type: currentEdit.type,
          gender: value.isEmpty ? null : value,
          originName: currentEdit.originName,
          locationName: currentEdit.locationName,
        );
        break;
      case 'originName':
        newEdit = LocalEditModel(
          name: currentEdit.name,
          status: currentEdit.status,
          species: currentEdit.species,
          type: currentEdit.type,
          gender: currentEdit.gender,
          originName: value.isEmpty ? null : value,
          locationName: currentEdit.locationName,
        );
        break;
      case 'locationName':
        newEdit = LocalEditModel(
          name: currentEdit.name,
          status: currentEdit.status,
          species: currentEdit.species,
          type: currentEdit.type,
          gender: currentEdit.gender,
          originName: currentEdit.originName,
          locationName: value.isEmpty ? null : value,
        );
        break;
      default:
        return;
    }

    emit(EditState(newEdit, false));
  }

  Future<void> saveEdit(int characterId) async {
    try {
      await repository.saveLocalEdit(characterId.toString(), state.editData);
      emit(EditState(state.editData, true));
    } catch (e) {
      emit(EditState(state.editData, false, error: e.toString()));
    }
  }

  Future<void> resetToOriginal(int characterId) async {
    try {
      await repository.removeLocalEdit(characterId.toString());
      emit(EditState(LocalEditModel(), false));
    } catch (e) {
      emit(EditState(state.editData, false, error: e.toString()));
    }
  }
}
