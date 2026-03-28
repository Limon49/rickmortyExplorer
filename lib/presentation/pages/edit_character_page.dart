import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../core/di/injection.dart';
import '../../domain/entities/character.dart';
import '../../domain/repositories/character_repository.dart';
import '../cubit/edit_cubit.dart';
import '../widgets/edit_shimmer.dart';

class EditCharacterPage extends StatelessWidget {
  final String characterId;

  const EditCharacterPage({super.key, required this.characterId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => EditCubit(sl())..loadEdit(characterId),
      child: EditCharacterView(characterId: characterId),
    );
  }
}

class EditCharacterView extends StatefulWidget {
  final String characterId;

  const EditCharacterView({super.key, required this.characterId});

  @override
  State<EditCharacterView> createState() => _EditCharacterViewState();
}

class _EditCharacterViewState extends State<EditCharacterView> {
  late TextEditingController _nameController;
  late TextEditingController _statusController;
  late TextEditingController _speciesController;
  late TextEditingController _typeController;
  late TextEditingController _genderController;
  late TextEditingController _originController;
  late TextEditingController _locationController;

  Character? _originalCharacter;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _loadOriginalCharacter();
  }

  void _initializeControllers() {
    _nameController = TextEditingController();
    _statusController = TextEditingController();
    _speciesController = TextEditingController();
    _typeController = TextEditingController();
    _genderController = TextEditingController();
    _originController = TextEditingController();
    _locationController = TextEditingController();
  }

  Future<void> _loadOriginalCharacter() async {
    try {
      final character = await sl<CharacterRepository>().getCharacterById(widget.characterId);
      if (mounted) {
        setState(() {
          _originalCharacter = character;
        });
        _populateControllers(character);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading character: $e')),
        );
      }
    }
  }

  void _populateControllers(Character character) {
    final editCubit = context.read<EditCubit>();
    final currentEdit = editCubit.state.editData;

    _nameController.text = currentEdit.name ?? character.name;
    _statusController.text = currentEdit.status ?? character.status;
    _speciesController.text = currentEdit.species ?? character.species;
    _typeController.text = currentEdit.type ?? character.type;
    _genderController.text = currentEdit.gender ?? character.gender;
    _originController.text = currentEdit.originName ?? character.originName;
    _locationController.text = currentEdit.locationName ?? character.locationName;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _statusController.dispose();
    _speciesController.dispose();
    _typeController.dispose();
    _genderController.dispose();
    _originController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Character'),
        actions: [
          TextButton(
            onPressed: () => _resetToOriginal(),
            child: const Text('Reset to Original'),
          ),
        ],
      ),
      body: BlocConsumer<EditCubit, EditState>(
        listener: (context, state) {
          if (state.saved) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Character saved successfully'),
                backgroundColor: Colors.green,
              ),
            );
            // Navigate back and refresh the previous page
            if (mounted) {
              context.pop();
              // Force refresh by pushing a dummy route and popping
              Future.delayed(const Duration(milliseconds: 100), () {
                if (context.mounted) {
                  // This will trigger a rebuild of the detail page
                  context.push('/character/${widget.characterId}').then((_) {
                    if (context.mounted) {
                      context.pop();
                    }
                  });
                }
              });
            }
          }
          if (state.error != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error: ${state.error}'),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          if (_originalCharacter == null) {
            return const EditShimmer();
          }

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    children: [
                      _buildTextField('Name', _nameController, 'name'),
                      const SizedBox(height: 16),
                      _buildTextField('Status', _statusController, 'status'),
                      const SizedBox(height: 16),
                      _buildTextField('Species', _speciesController, 'species'),
                      const SizedBox(height: 16),
                      _buildTextField('Type', _typeController, 'type'),
                      const SizedBox(height: 16),
                      _buildTextField('Gender', _genderController, 'gender'),
                      const SizedBox(height: 16),
                      _buildTextField('Origin', _originController, 'originName'),
                      const SizedBox(height: 16),
                      _buildTextField('Location', _locationController, 'locationName'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: state.saved ? null : () => _saveEdit(),
                    child: state.saved 
                        ? const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                              SizedBox(width: 8),
                              Text('Saving...'),
                            ],
                          )
                        : const Text('Save'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, String field) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      onChanged: (value) {
        context.read<EditCubit>().updateField(field, value);
      },
    );
  }

  void _saveEdit() async {
    await context.read<EditCubit>().saveEdit(int.parse(widget.characterId));
  }

  void _resetToOriginal() async {
    if (_originalCharacter != null) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Reset to Original'),
          content: const Text('This will remove all local edits. Are you sure?'),
          actions: [
            TextButton(
              onPressed: () => context.pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => context.pop(true),
              child: const Text('Reset'),
            ),
          ],
        ),
      );

      if (confirmed == true) {
        await context.read<EditCubit>().resetToOriginal(int.parse(widget.characterId));
        await _loadOriginalCharacter();
        _populateControllers(_originalCharacter!);
      }
    }
  }
}
