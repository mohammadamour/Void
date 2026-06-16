// flutter run -d 0004614AQ000415
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'features/navigation/navigation_shell.dart';
import 'core/theme/app_theme.dart';
import 'core/storage/storage_providers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize SharedPreferences
  final sharedPrefs = await SharedPreferences.getInstance();

  // Set System UI Overlay for Nothing Phone (2a)
  VoidTheme.setSystemUIOverlay();

  runApp(
    ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(sharedPrefs),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Void',
      debugShowCheckedModeBanner: false,
      theme: VoidTheme.darkTheme,
      home: const NavigationShell(),
    );
  }
}
