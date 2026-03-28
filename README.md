# Rick & Morty Explorer

A comprehensive Flutter application that explores characters from the Rick & Morty universe with offline support, local editing capabilities, and modern state management.

## Features

- **Character Browsing**: Browse through all Rick & Morty characters with infinite scroll pagination
- **Search & Filter**: Search characters by name and filter by status (Alive, Dead, Unknown)
- **Offline Support**: View cached characters when offline using Hive local storage
- **Favorites System**: Mark characters as favorites and view them in a dedicated grid
- **Local Editing**: Edit character information locally with visual "Edited" indicators
- **Modern UI**: Clean Material Design 3 interface with loading states and error handling
- **Responsive Design**: Optimized for both mobile and tablet layouts

## Technical Architecture

### State Management: BLoC/Cubit

The app uses BLoC pattern for complex state management and Cubit for simpler state:

- **CharacterListBloc**: Handles character list pagination, search, and filtering
- **CharacterDetailBloc**: Manages individual character detail loading
- **FavoritesCubit**: Simple state management for favorite characters
- **EditCubit**: Handles local character editing functionality

**Why BLoC/Cubit?**
- **Scalability**: Clear separation of events, states, and business logic
- **Testability**: Easy to unit test BLoCs and Cubits independently
- **Predictable State**: Unidirectional data flow with explicit state transitions
- **Complex Logic**: CharacterListBloc handles complex pagination logic elegantly

### Storage: Hive Local Database

Three Hive boxes for different data types:

1. **characters_cache**: Stores raw API character data for offline access
2. **local_edits**: Stores user modifications to character data
3. **favorites**: Stores list of favorite character IDs

**Why Hive?**
- **Performance**: Fast key-value reads with minimal overhead
- **Simplicity**: No complex setup or schema migrations required
- **Offline-First**: Perfect for Flutter's offline-first architecture
- **Type Safety**: Works seamlessly with Dart's type system

### API Integration

- **Base URL**: https://rickandmortyapi.com/api
- **Endpoint**: GET /character with pagination and filtering support
- **Error Handling**: Graceful fallback to cached data on network failures
- **Caching Strategy**: API-first with local cache fallback

## Project Structure

```
lib/
├── core/
│   ├── constants/
│   │   └── api_constants.dart
│   ├── di/
│   │   └── injection.dart          # Dependency injection setup
│   └── utils/
│       └── debouncer.dart          # Search debouncing utility
├── data/
│   ├── data_sources/
│   │   ├── local_data_source.dart  # Hive operations
│   │   └── remote_data_source.dart # API calls
│   ├── models/
│   │   ├── character_response_model.dart
│   │   └── local_edit_model.dart
│   └── repositories/
│       └── character_repository_impl.dart
├── domain/
│   ├── entities/
│   │   └── character.dart
│   ├── models/
│   │   └── local_edit_model.dart
│   └── repositories/
│       └── character_repository.dart
├── presentation/
│   ├── bloc/
│   │   ├── character_list_bloc.dart
│   │   └── character_detail_bloc.dart
│   ├── cubit/
│   │   ├── favorites_cubit.dart
│   │   └── edit_cubit.dart
│   ├── pages/
│   │   ├── character_list_page.dart
│   │   ├── character_detail_page.dart
│   │   ├── favorites_page.dart
│   │   └── edit_character_page.dart
│   └── widgets/
│       ├── character_card.dart
│       ├── status_badge.dart
│       ├── loading_shimmer.dart
│       └── empty_state_widget.dart
├── routing/
│   └── app_router.dart             # GoRouter configuration
└── main.dart
```

## Setup Instructions

1. **Prerequisites**
   - Flutter SDK (>=3.0.0)
   - Dart SDK
   - Android Studio / VS Code with Flutter extensions

2. **Clone and Install**
   ```bash
   git clone <repository-url>
   cd rickymortyexp
   flutter pub get
   ```

3. **Run the Application**
   ```bash
   flutter run
   ```

4. **Build for Production**
   ```bash
   flutter build apk --release
   flutter build ios --release
   ```

## Key Dependencies

- **flutter_bloc**: ^8.1.5 - State management
- **go_router**: ^13.2.0 - Navigation and routing
- **dio**: ^5.4.3 - HTTP client with error handling
- **hive**: ^2.2.3 & hive_flutter: ^1.1.0 - Local storage
- **cached_network_image**: ^3.3.1 - Image caching and loading
- **get_it**: ^7.7.0 - Dependency injection
- **equatable**: ^2.0.5 - Value equality

## Usage Guide

### Browsing Characters
- Pull to refresh or use refresh button to reload data
- Scroll down automatically loads more characters (infinite scroll)
- Tap on any character to view detailed information

### Search and Filter
- Use the search bar to find characters by name (500ms debounced)
- Filter by status using the filter chips (All, Alive, Dead, Unknown)
- Search and filter work together seamlessly

### Favorites
- Tap the heart icon on character cards or detail pages to add/remove favorites
- Access favorites from the app bar heart icon
- Favorites are persisted locally and survive app restarts

### Local Editing
- Tap the edit button (pencil icon) on character detail pages
- Modify any character field and save changes locally
- "Edited" badge appears on modified characters
- Use "Reset to Original" to remove all local edits

## Known Limitations

- **Read-Only API**: Local edits are not synced back to the API (by design - the Rick & Morty API is read-only)
- **Pagination Reset**: Changing search or filter parameters resets pagination to page 1
- **Image Caching**: Relies on cached_network_image for image storage; no custom image caching strategy
- **No Multi-Language**: Currently English-only interface

## Error Handling

- **Network Errors**: Graceful fallback to cached data with user notification
- **API Failures**: Clear error messages with retry options
- **Local Storage Errors**: Safe defaults and error logging
- **Invalid Routes**: Automatic redirect to home page with error message

## Performance Considerations

- **Lazy Loading**: Images and data loaded only when needed
- **Efficient Caching**: Hive provides fast local data access
- **Memory Management**: Proper disposal of controllers and listeners
- **Debounced Search**: Prevents excessive API calls during typing

## Contributing

1. Fork the repository
2. Create a feature branch
3. Implement changes with proper testing
4. Submit a pull request with detailed description

## License

This project is for educational purposes. The Rick & Morty API is a public demo API.
# rickmortyExplorer
