import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import 'pokemon_screen/pokemon_info.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  // Dio instance to perform HTTP requests to PokeAPI
  final Dio _dio = Dio(BaseOptions(baseUrl: "https://pokeapi.co/api/v2/"));

  // List of favorite Pokémon data
  List<Map<String, dynamic>> _favorites = [];

  // Loading state
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites(); // Load favorites when the screen initializes
  }

  // Load favorites from SharedPreferences and fetch their details from the API
  Future<void> _loadFavorites() async {
    setState(() {
      _loading = true;
    });

    // Get saved favorite Pokémon IDs
    final prefs = await SharedPreferences.getInstance();
    final favoriteIds = prefs.getStringList("favorites") ?? [];

    if (favoriteIds.isEmpty) {
      setState(() {
        _favorites = [];
        _loading = false;
      });
      return;
    }

    try {
      // Parallel requests to fetch Pokémon details faster
      final responses = await Future.wait(
        favoriteIds.map((id) => _dio.get("pokemon/$id")),
      );

      final favList = responses.map((res) {
        return {
          "id": res.data["id"],
          "name": res.data["name"],
          "image":
              res.data["sprites"]["other"]["official-artwork"]["front_default"],
        };
      }).toList();

      setState(() {
        _favorites = favList;
        _loading = false;
      });
    } catch (e) {
      debugPrint("Error cargando favoritos: $e");
      setState(() {
        _favorites = [];
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Show loading spinner while fetching favorites
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    // Show message if no favorites have been saved
    if (_favorites.isEmpty) {
      return const Center(
        child: Text(
          "No tienes Pokémon favoritos aún.",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      );
    }

    // Display list of favorite Pokémon
    return RefreshIndicator(
      onRefresh: _loadFavorites,
      child: ListView.builder(
        itemCount: _favorites.length,
        itemBuilder: (context, index) {
          final pokemon = _favorites[index];
          return Card(
            elevation: 4,
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: ListTile(
              leading: Image.network(
                pokemon["image"],
                width: 60,
                height: 60,
                fit: BoxFit.contain,
              ),
              title: Text(
                pokemon["name"].toString().toUpperCase(),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.info, color: Colors.red),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PokemonInfo(id: pokemon["id"]),
                    ),
                  );
                  // Refresh favorites list after returning in case the user updated favorites
                  _loadFavorites();
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
