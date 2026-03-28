import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/di/injection.dart';
import '../../domain/repositories/character_repository.dart';
import '../bloc/character_detail_bloc.dart';
import '../cubit/favorites_cubit.dart';
import '../widgets/status_badge.dart';
import '../widgets/loading_shimmer.dart';

class CharacterDetailPage extends StatelessWidget {
  final String characterId;

  const CharacterDetailPage({super.key, required this.characterId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CharacterDetailBloc(sl())..add(CharacterDetailFetched(characterId)),
      child: CharacterDetailView(characterId: characterId),
    );
  }
}

class CharacterDetailView extends StatefulWidget {
  final String characterId;

  const CharacterDetailView({super.key, required this.characterId});

  @override
  State<CharacterDetailView> createState() => _CharacterDetailViewState();
}

class _CharacterDetailViewState extends State<CharacterDetailView> {
  bool hasLocalEdit = false;

  @override
  void initState() {
    super.initState();
    _checkForLocalEdit();
  }

  Future<void> _checkForLocalEdit() async {
    final edit = await sl<CharacterRepository>().getLocalEdit(widget.characterId);
    if (mounted) {
      setState(() {
        hasLocalEdit = edit != null;
      });
    }
  }

  Future<void> _refreshCharacter() async {
    // Check for local edits again
    await _checkForLocalEdit();
    // Refresh the character data
    if (mounted) {
      context.read<CharacterDetailBloc>().add(CharacterDetailFetched(widget.characterId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<CharacterDetailBloc, CharacterDetailState>(
        listener: (context, state) {
          if (state is CharacterDetailFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error: ${state.message}')),
            );
          }
        },
        builder: (context, state) {
          if (state is CharacterDetailLoading) {
            return const CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 300,
                  pinned: true,
                  flexibleSpace: Placeholder(
                    color: Colors.grey,
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LoadingShimmer(height: 24),
                        SizedBox(height: 16),
                        LoadingShimmer(height: 20),
                        SizedBox(height: 12),
                        LoadingShimmer(height: 20),
                        SizedBox(height: 12),
                        LoadingShimmer(height: 20),
                        SizedBox(height: 12),
                        LoadingShimmer(height: 20),
                        SizedBox(height: 12),
                        LoadingShimmer(height: 20),
                        SizedBox(height: 12),
                        LoadingShimmer(height: 20),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }

          if (state is CharacterDetailFailure) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${state.message}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<CharacterDetailBloc>().add(CharacterDetailFetched(widget.characterId));
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is CharacterDetailLoaded) {
            return RefreshIndicator(
              onRefresh: _refreshCharacter,
              child: CustomScrollView(
                slivers: [
                  SliverAppBar(
                    expandedHeight: 300,
                    pinned: true,
                    flexibleSpace: FlexibleSpaceBar(
                      background: CachedNetworkImage(
                        imageUrl: state.character.imageUrl,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: Colors.grey[300],
                          child: const Center(child: CircularProgressIndicator()),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: Colors.grey[300],
                          child: const Icon(Icons.error, size: 64),
                        ),
                      ),
                    ),
                    actions: [
                      BlocBuilder<FavoritesCubit, FavoritesState>(
                        builder: (context, favoritesState) {
                          return FutureBuilder<bool>(
                            future: sl<FavoritesCubit>().isFavorite(state.character.id),
                            builder: (context, snapshot) {
                              final isFavorite = snapshot.data ?? false;
                              return IconButton(
                                icon: Icon(
                                  isFavorite ? Icons.favorite : Icons.favorite_border,
                                  color: isFavorite ? Colors.red : null,
                                ),
                                onPressed: () {
                                  context.read<FavoritesCubit>().toggleFavorite(state.character);
                                },
                              );
                            },
                          );
                        },
                      ),
                    ],
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  state.character.name,
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              if (hasLocalEdit)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.orange,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Text(
                                    'Edited',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildInfoRow('Status', StatusBadge(status: state.character.status)),
                          const SizedBox(height: 12),
                          _buildInfoRow('Species', Text(state.character.species)),
                          const SizedBox(height: 12),
                          _buildInfoRow('Type', Text(state.character.type.isEmpty ? 'None' : state.character.type)),
                          const SizedBox(height: 12),
                          _buildInfoRow('Gender', Text(state.character.gender)),
                          const SizedBox(height: 12),
                          _buildInfoRow('Origin', Text(state.character.originName)),
                          const SizedBox(height: 12),
                          _buildInfoRow('Location', Text(state.character.locationName)),
                          const SizedBox(height: 100), // Extra space for FAB
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/character/${widget.characterId}/edit'),
        child: const Icon(Icons.edit),
      ),
    );
  }

  Widget _buildInfoRow(String label, Widget value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 80,
          child: Text(
            '$label:',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
        Expanded(child: value),
      ],
    );
  }
}
