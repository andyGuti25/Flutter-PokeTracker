import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'cubits/theme_cubit.dart';
import 'navigation_bar/pokemon_screen/pokemon_screen.dart';
import 'navigation_bar/favorite_screen.dart';
import 'navigation_bar/camera_screen.dart';
import 'navigation_bar/gps_screen.dart';
import 'navigation_bar/settings_screen.dart';

class PokeTrackerApp extends StatelessWidget {
  const PokeTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, themeMode) {
        return MaterialApp(
          // The app theme is controlled by the ThemeCubit
          themeMode: themeMode,

          // Light theme configuration
          theme: ThemeData.light().copyWith(
            appBarTheme: const AppBarTheme(backgroundColor: Colors.red),
            colorScheme: ColorScheme.fromSwatch().copyWith(primary: Colors.red),
          ),

          // Dark theme configuration
          darkTheme: ThemeData.dark().copyWith(
            appBarTheme: const AppBarTheme(backgroundColor: Colors.red),
            cardTheme: const CardThemeData(
              color: Color(0xFF1E1E1E),
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
            listTileTheme: const ListTileThemeData(
              textColor: Colors.white,
              iconColor: Colors.white,
            ),
          ),

          // The main scaffold of the app with navigation
          home: const _MainScaffold(),
        );
      },
    );
  }
}

class _MainScaffold extends StatefulWidget {
  const _MainScaffold();

  @override
  State<_MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<_MainScaffold> {
  int _selectedIndex = 0; // Keeps track of the currently selected tab

  @override
  Widget build(BuildContext context) {
    // Screens that will be displayed in the body depending on the selected index
    final screens = [
      const PokemonScreen(),
      const FavoriteScreen(),
      const CameraScreen(),
      const GPSScreen(),
      SettingsScreen(
        currentTheme: context.read<ThemeCubit>().state == ThemeMode.light
            ? "light"
            : context.read<ThemeCubit>().state == ThemeMode.dark
            ? "dark"
            : "system",
        onThemeChanged: (theme) {
          context.read<ThemeCubit>().setTheme(theme);
        },
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Image.asset("assets/images/PokeTracker.png", height: 40),
        centerTitle: true,
      ),
      body: screens[_selectedIndex], // Displays the selected screen
      // Bottom navigation bar to switch between app sections
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.red,
        selectedItemColor: Colors.white,
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.catching_pokemon),
            label: "Pokémon",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.star), label: "Favoritos"),
          BottomNavigationBarItem(
            icon: Icon(Icons.camera_alt),
            label: "Camara",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.map), label: "Mapa"),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: "Ajustes"),
        ],
      ),
    );
  }
}
