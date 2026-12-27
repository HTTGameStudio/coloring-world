import 'package:coloring_game/screens/saved_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const red = Color(0xFFAA0000);
  const green = Color(0xFF00AA00);

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('the newest color comes first', () {
    final colors = SavedColors.withAdded([red], green);
    expect(colors, [green, red]);
  });

  test('picking a saved color again moves it to the front', () {
    final colors = SavedColors.withAdded([green, red], red);
    expect(colors, [red, green]);
  });

  test('the oldest color drops out when every slot is used', () {
    var colors = <Color>[];
    for (var i = 0; i <= SavedColors.maxCount; i++) {
      colors = SavedColors.withAdded(colors, Color(0xFF000000 + i));
    }
    expect(colors.length, SavedColors.maxCount);
    expect(colors.first, const Color(0xFF000000 + SavedColors.maxCount));
    expect(colors.last, const Color(0xFF000001));
  });

  test('colors are still there after a restart', () async {
    await SavedColors.save([green, red]);
    expect(await SavedColors.load(), [green, red]);
  });
}
