import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

// A tiny shared sound manager used across every screen so UI taps and the
// coloring canvas each have their own consistent sound effect, without
// every screen needing to create and dispose its own AudioPlayer.
class SoundService {
  SoundService._();

  static const String _enabledKey = 'sound_enabled';

  // Whether sound is on. Shared with the settings dialog.
  static final ValueNotifier<bool> enabled = ValueNotifier<bool>(true);

  static final AudioPlayer _popPlayer = AudioPlayer();
  static final AudioPlayer _clickPlayer = AudioPlayer();
  static final AudioPlayer _introPlayer = AudioPlayer();
  static Future<void>? _introPrep;
  static bool _introLoaded = false;

  // Reads the saved on/off choice. Call once before the first screen.
  static Future<void> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      enabled.value = prefs.getBool(_enabledKey) ?? true;
    } catch (_) {
      // Keep the default (sound on) if the setting cannot be read.
    }
  }

  // Turns all sound on or off and remembers the choice.
  static Future<void> setEnabled(bool value) async {
    enabled.value = value;
    if (!value) await _stopAll();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_enabledKey, value);
    } catch (_) {
      // Saving is a nice-to-have; the choice still applies for this session.
    }
  }

  static Future<void> _stopAll() async {
    try {
      await _popPlayer.stop();
      await _clickPlayer.stop();
      await _introPlayer.stop();
    } catch (_) {
      // Ignore playback errors.
    }
  }

  // Played when a region on the coloring canvas is filled.
  static Future<void> playPop() async {
    if (!enabled.value) return;
    try {
      await _popPlayer.stop();
      await _popPlayer.play(AssetSource('sounds/pop.mp3'));
    } catch (_) {
      // Sound is a nice-to-have; never let playback issues interrupt the app.
    }
  }

  // Played for general UI button taps (colors, Undo, Reset, category cards,
  // navigation buttons, etc.).
  static Future<void> playClick() async {
    if (!enabled.value) return;
    try {
      await _clickPlayer.stop();
      await _clickPlayer.play(AssetSource('sounds/click.mp3'));
    } catch (_) {
      // Sound is a nice-to-have; never let playback issues interrupt the app.
    }
  }

  // Loads the intro jingle ahead of time so it can start without a delay.
  static Future<void> prepareIntro() => _introPrep ??= _loadIntro();

  static Future<void> _loadIntro() async {
    if (!enabled.value) return;
    try {
      await _introPlayer.setReleaseMode(ReleaseMode.stop);
      await _introPlayer.setSource(AssetSource('sounds/htt_intro_jingle.mp3'));
      _introLoaded = true;
    } catch (_) {
      // Playback falls back to loading the file on demand.
    }
  }

  // Short studio jingle played once while the HTT Game Studio intro runs.
  static Future<void> playIntro() async {
    if (!enabled.value) return;
    try {
      if (_introLoaded) {
        await _introPlayer.resume();
      } else {
        await _introPlayer.play(AssetSource('sounds/htt_intro_jingle.mp3'));
      }
    } catch (_) {
      // Sound is a nice-to-have; never let playback issues interrupt the app.
    }
  }

  // Stops the jingle, used when the intro is skipped with a tap.
  static Future<void> stopIntro() async {
    try {
      await _introPlayer.stop();
    } catch (_) {
      // Ignore playback errors.
    }
  }
}
