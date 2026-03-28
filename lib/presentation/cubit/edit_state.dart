part of 'edit_cubit.dart';

class EditState extends Equatable {
  final LocalEditModel editData;
  final bool saved;
  final String? error;

  const EditState(this.editData, this.saved, {this.error});

  EditState copyWith({
    LocalEditModel? editData,
    bool? saved,
    String? error,
  }) {
    return EditState(
      editData ?? this.editData,
      saved ?? this.saved,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [editData, saved, error];
}
