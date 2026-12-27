import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Colors chosen with the color wheel, newest first. They are kept on the
/// device so a custom color does not have to be mixed again.
class SavedColors {
  SavedColors._();

  /// Number of slots shown in the color picker.
  static const int maxCount = 45;

  static const String _key = 'saved_colors';

  static Future<List<Color>> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getStringList(_key) ?? const <String>[];
      return raw
          .map(int.tryParse)
          .whereType<int>()
          .map(Color.new)
          .take(maxCount)
          .toList();
    } catch (_) {
      return <Color>[];
    }
  }

  static Future<void> save(List<Color> colors) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        _key,
        colors.map((c) => c.toARGB32().toString()).toList(),
      );
    } catch (_) {
      // Remembering colors is a nice-to-have; ignore failures silently.
    }
  }

  /// Returns [colors] with [color] at the front. A color that is already in
  /// the list moves to the front, and the oldest one drops out when full.
  static List<Color> withAdded(List<Color> colors, Color color) {
    return [color, ...without(colors, color)].take(maxCount).toList();
  }

  static List<Color> without(List<Color> colors, Color color) {
    return colors.where((c) => c.toARGB32() != color.toARGB32()).toList();
  }
}
