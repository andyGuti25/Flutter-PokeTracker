import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'pocketracker.dart';
import 'cubits/theme_cubit.dart';
import 'cubits/favorites_cubit.dart';

void main() {
  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ThemeCubit()),
        BlocProvider(create: (_) => FavoritesCubit()),
      ],
      child: const PokeTrackerApp(),
    ),
  );
}
