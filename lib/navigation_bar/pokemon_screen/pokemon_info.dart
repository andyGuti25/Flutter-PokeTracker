import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import '../../cubits/favorites_cubit.dart';
import 'pokemon_type.dart';

class PokemonInfo extends StatefulWidget {
  final int id;

  const PokemonInfo({super.key, required this.id});

  @override
  State<PokemonInfo> createState() => _PokemonInfoState();
}

class _PokemonInfoState extends State<PokemonInfo> {
  // Dio instance to perform HTTP requests to PokeAPI
  final Dio _dio = Dio(BaseOptions(baseUrl: "https://pokeapi.co/api/v2/"));

  // Pokémon detail data
  Map<String, dynamic>? _pokemon;

  // Loading and error states
  bool _loading = true;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _loadPokemon(); // Load Pokémon details when the screen initializes
  }

  // Fetch Pokémon details from the API
  Future<void> _loadPokemon() async {
    try {
      final response = await _dio.get("pokemon/${widget.id}");
      setState(() {
        _pokemon = response.data;
        _loading = false;
      });
    } catch (e) {
      debugPrint("Error al obtener detalle: $e");
      setState(() {
        _error = true;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Show loading spinner while data is being fetched
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    // Show error message and retry button if API request fails
    if (_error || _pokemon == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("Error cargando información del Pokémon"),
            ElevatedButton(
              onPressed: _loadPokemon,
              child: const Text("Reintentar"),
            ),
          ],
        ),
      );
    }

    // Extract Pokémon data from API response
    final name = _pokemon!["name"];
    final weight = _pokemon!["weight"];
    final height = _pokemon!["height"];
    final types = (_pokemon!["types"] as List)
        .map((t) {
          final typeName = t["type"]["name"];
          return typeTranslations[typeName] ?? typeName;
        })
        .join(", ");

    final image =
        _pokemon!["sprites"]["other"]["official-artwork"]["front_default"];

    // Build the UI with Pokémon details
    return Scaffold(
      appBar: AppBar(
        title: Text(name.toString().toUpperCase()),
        backgroundColor: const Color(0xFFEF5350),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Pokémon image
            SizedBox(height: 200, child: Center(child: Image.network(image))),
            const SizedBox(height: 50),

            // Pokémon details (name, weight, height, types)
            Text(
              "Nombre: $name",
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              "Peso: ${weight / 10} Kg",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              "Altura: ${height / 10} Mts",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              "Tipos: $types",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 50),

            // Favorite button handled with FavoritesCubit
            BlocBuilder<FavoritesCubit, List<String>>(
              builder: (context, favorites) {
                final isFav = favorites.contains(widget.id.toString());
                return ElevatedButton.icon(
                  onPressed: () {
                    context.read<FavoritesCubit>().toggleFavorite(
                      widget.id.toString(),
                    );
                  },
                  icon: Icon(isFav ? Icons.star : Icons.star_border),
                  label: Text(
                    isFav ? "Quitar de Favoritos" : "Agregar a Favoritos",
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEF5350),
                    foregroundColor: Colors.white,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
