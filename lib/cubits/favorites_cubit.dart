import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Cubit to manage the list of favorite Pokémon.
/// The state is represented as a list of Pokémon IDs (strings).
class FavoritesCubit extends Cubit<List<String>> {
  FavoritesCubit() : super([]) {
    _loadFavorites(); // Load favorites from SharedPreferences when the cubit is initialized
  }

  /// Load the saved list of favorites from SharedPreferences
  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = prefs.getStringList("favorites") ?? [];
    emit(favorites); // Update state with saved favorites
  }

  /// Add or remove a Pokémon from favorites
  Future<void> toggleFavorite(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = List<String>.from(state);

    if (favorites.contains(id)) {
      favorites.remove(id); // If already a favorite, remove it
    } else {
      favorites.add(id); // If not a favorite, add it
    }

    // Save updated list to SharedPreferences
    await prefs.setStringList("favorites", favorites);

    // Emit new state so the UI rebuilds
    emit(favorites);
  }

  /// Check if a given Pokémon ID is in the favorites list
  bool isFavorite(String id) => state.contains(id);
}
