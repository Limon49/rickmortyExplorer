import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../presentation/pages/character_list_page.dart';
import '../presentation/pages/character_detail_page.dart';
import '../presentation/pages/favorites_page.dart';
import '../presentation/pages/edit_character_page.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const CharacterListPage(),
    ),
    GoRoute(
      path: '/favorites',
      builder: (context, state) => const FavoritesPage(),
    ),
    GoRoute(
      path: '/character/:id',
      builder: (context, state) {
        final characterId = state.pathParameters['id']!;
        return CharacterDetailPage(characterId: characterId);
      },
    ),
    GoRoute(
      path: '/character/:id/edit',
      builder: (context, state) {
        final characterId = state.pathParameters['id']!;
        return EditCharacterPage(characterId: characterId);
      },
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text('Page not found: ${state.uri}'),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => context.go('/'),
            child: const Text('Go Home'),
          ),
        ],
      ),
    ),
  ),
);
