import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../core/di/injection.dart';
import '../../core/utils/debouncer.dart';
import '../../domain/repositories/character_repository.dart';
import '../bloc/character_list_bloc.dart';
import '../cubit/favorites_cubit.dart';
import '../widgets/character_card.dart';
import '../widgets/loading_shimmer.dart';
import '../widgets/empty_state_widget.dart';

class CharacterListPage extends StatefulWidget {
  const CharacterListPage({super.key});

  @override
  State<CharacterListPage> createState() => _CharacterListPageState();
}

class _CharacterListPageState extends State<CharacterListPage> {
  final TextEditingController _searchController = TextEditingController();
  final Debouncer _debouncer = Debouncer(delay: const Duration(milliseconds: 500));
  String _selectedStatus = '';

  @override
  void initState() {
    super.initState();
    context.read<CharacterListBloc>().add(CharacterListFetched());
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debouncer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rick & Morty Explorer'),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite),
            onPressed: () => context.push('/favorites'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search characters...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                _debouncer.run(() {
                  context.read<CharacterListBloc>().add(CharacterSearchChanged(value));
                });
              },
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _buildFilterChip('All', ''),
                _buildFilterChip('Alive', 'Alive'),
                _buildFilterChip('Dead', 'Dead'),
                _buildFilterChip('Unknown', 'Unknown'),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: BlocBuilder<CharacterListBloc, CharacterListState>(
              builder: (context, state) {
                if (state is CharacterListLoading) {
                  return ListView.builder(
                    itemCount: 5,
                    itemBuilder: (context, index) => const LoadingShimmer(),
                  );
                }

                if (state is CharacterListFailure) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 64,
                            color: Colors.red,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Error: ${state.message}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 16),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () {
                              context.read<CharacterListBloc>().add(CharacterListRefreshed());
                            },
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (state is CharacterListSuccess) {
                  if (state.characters.isEmpty) {
                    return const EmptyStateWidget(
                      title: 'No characters found',
                      subtitle: 'Try adjusting your search or filters',
                    );
                  }

                  return NotificationListener<ScrollNotification>(
                    onNotification: (notification) {
                      if (notification is ScrollEndNotification &&
                          notification.metrics.extentAfter < 200 &&
                          !state.hasReachedMax) {
                        context.read<CharacterListBloc>().add(CharacterListFetched());
                      }
                      return false;
                    },
                    child: ListView.builder(
                      itemCount: state.characters.length + (state.hasReachedMax ? 0 : 1),
                      itemBuilder: (context, index) {
                        if (index >= state.characters.length) {
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(
                              child: SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                            ),
                          );
                        }

                        final character = state.characters[index];
                        return CharacterCard(
                          key: ValueKey(character.id),
                          character: character,
                          hasLocalEdit: false, // Will be checked inside CharacterCard
                          onTap: () => context.push('/character/${character.id}'),
                        );
                      },
                    ),
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _selectedStatus == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _selectedStatus = value;
          });
          context.read<CharacterListBloc>().add(CharacterFilterChanged(value));
        },
      ),
    );
  }
}
