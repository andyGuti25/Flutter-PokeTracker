import 'package:flutter/material.dart';
import 'pokemon_info.dart';
import 'package:dio/dio.dart';

class PokemonScreen extends StatefulWidget {
  const PokemonScreen({super.key});

  @override
  State<PokemonScreen> createState() => _PokemonScreenState();
}

class _PokemonScreenState extends State<PokemonScreen> {
  // Dio instance to make HTTP requests to PokeAPI
  final Dio _dio = Dio(BaseOptions(baseUrl: "https://pokeapi.co/api/v2/"));

  // Controller for scroll events (used for infinite scrolling)
  final ScrollController _scrollController = ScrollController();

  // Controller for the search input field
  final TextEditingController _searchController = TextEditingController();

  // List of Pokémon data
  List<Map<String, dynamic>> _pokemons = [];

  // Loading states
  bool _loading = true; // Initial loading state
  bool _loadingMore = false; // Indicates if more Pokémon are being loaded
  bool _searching = false; // Indicates if a search is active

  // Pagination values
  int _offset = 0;
  final int _limit = 20;
  int _totalPokemons = 0;

  // Extract Pokémon ID from the provided API URL
  int extractIdFromUrl(String url) {
    final m = RegExp(r'\/pokemon\/(\d+)\/').firstMatch(url);
    return m != null ? int.parse(m.group(1)!) : 0;
  }

  @override
  void initState() {
    super.initState();
    _loadPokemons();

    // Add listener to detect when the user scrolls near the bottom of the list
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 200 &&
          !_loadingMore &&
          _pokemons.length < _totalPokemons &&
          !_searching) {
        _loadMorePokemons();
      }
    });
  }

  // Fetch initial list of Pokémon or refresh it
  Future<void> _loadPokemons({bool reset = false}) async {
    if (reset) {
      setState(() {
        _offset = 0;
        _pokemons.clear();
        _loading = true;
      });
    }

    try {
      final response = await _dio.get(
        "pokemon",
        queryParameters: {"limit": _limit, "offset": _offset},
      );

      List results = response.data["results"];
      _totalPokemons = response.data["count"];

      setState(() {
        _pokemons.addAll(
          results.map((pokemon) {
            final id = extractIdFromUrl(pokemon["url"]);
            return {
              "name": pokemon["name"],
              "id": id,
              "image":
                  "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/$id.png",
            };
          }).toList(),
        );
        _loading = false;
      });
    } catch (e) {
      debugPrint("Error al obtener Pokémon: $e");
      setState(() => _loading = false);
    }
  }

  // Fetch additional Pokémon when scrolling
  Future<void> _loadMorePokemons() async {
    setState(() => _loadingMore = true);
    _offset += _limit;

    try {
      final response = await _dio.get(
        "pokemon",
        queryParameters: {"limit": _limit, "offset": _offset},
      );

      List results = response.data["results"];

      setState(() {
        _pokemons.addAll(
          results.map((pokemon) {
            final id = extractIdFromUrl(pokemon["url"]);
            return {
              "name": pokemon["name"],
              "id": id,
              "image":
                  "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/$id.png",
            };
          }).toList(),
        );
      });
    } catch (e) {
      debugPrint("Error al cargar más Pokémon: $e");
    }

    setState(() => _loadingMore = false);
  }

  // Search for a specific Pokémon by name or ID
  Future<void> _searchPokemon(String query) async {
    if (query.isEmpty) {
      setState(() => _searching = false);
      return;
    }

    setState(() {
      _searching = true;
      _loading = true;
      _pokemons.clear();
    });

    try {
      final response = await _dio.get("pokemon/${query.toLowerCase()}");
      final data = response.data;

      setState(() {
        _pokemons = [
          {
            "name": data["name"],
            "id": data["id"],
            "image":
                "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/${data["id"]}.png",
          },
        ];
        _loading = false;
      });
    } catch (e) {
      debugPrint("Pokémon no encontrado: $e");
      setState(() {
        _loading = false;
        _pokemons = [];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Show loading indicator if data is being fetched
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        // Search bar for Pokémon by name or ID
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: TextField(
            controller: _searchController,
            onSubmitted: _searchPokemon,
            decoration: const InputDecoration(
              hintText: "Buscar Pokémon",
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async => _loadPokemons(reset: true),
            child: ListView.builder(
              controller: _scrollController,
              itemCount: _pokemons.length + (_searching ? 0 : 1),
              itemBuilder: (context, index) {
                // Show loading indicator at the end of the list while loading more
                if (!_searching && index == _pokemons.length) {
                  return _loadingMore
                      ? const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      : const SizedBox.shrink();
                }

                // Show message if no Pokémon found
                if (_pokemons.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Text("No se encontró ningún Pokémon"),
                    ),
                  );
                }

                // Render each Pokémon card with image, name, and info button
                final pokemon = _pokemons[index];
                return Card(
                  elevation: 4,
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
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
                    trailing: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                PokemonInfo(id: pokemon["id"]),
                          ),
                        );
                      },
                      child: const Text("Info"),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
