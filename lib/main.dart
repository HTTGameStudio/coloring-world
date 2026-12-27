import 'dart:async';

import 'package:flutter/material.dart';

import 'screens/age_signal_service.dart';
import 'screens/sound_service.dart';
import 'screens/studio_intro_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Read the saved sound setting first, then start loading the intro jingle.
  await SoundService.loadSettings();
  unawaited(SoundService.prepareIntro());
  runApp(const ColoringWorldApp());
  // Request the age-range signal once the first frame is up. The result is
  // not stored, logged or used, and failures are ignored.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    unawaited(AgeSignalService.requestIfRequired());
  });
}

class ColoringWorldApp extends StatelessWidget {
  const ColoringWorldApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Coloring World',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF7043),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFFF8F0),
      ),
      home: const StudioIntroScreen(),
    );
  }
}