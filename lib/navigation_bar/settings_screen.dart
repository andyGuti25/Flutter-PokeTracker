import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  final Function(String) onThemeChanged; // Callback to notify theme change
  final String currentTheme; // Stores the currently selected theme option

  const SettingsScreen({
    super.key,
    required this.onThemeChanged,
    required this.currentTheme,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Option for Light Theme
        ListTile(
          title: const Text("Tema claro"),
          leading: Radio<String>(
            value: "light",
            groupValue: currentTheme, // Selected value
            onChanged: (value) {
              if (value != null) onThemeChanged(value); // Notify parent
            },
          ),
        ),

        // Option for Dark Theme
        ListTile(
          title: const Text("Tema oscuro"),
          leading: Radio<String>(
            value: "dark",
            groupValue: currentTheme,
            onChanged: (value) {
              if (value != null) onThemeChanged(value);
            },
          ),
        ),

        // Option to use System Theme
        ListTile(
          title: const Text("Usar tema del sistema"),
          leading: Radio<String>(
            value: "system",
            groupValue: currentTheme,
            onChanged: (value) {
              if (value != null) onThemeChanged(value);
            },
          ),
        ),
      ],
    );
  }
}
